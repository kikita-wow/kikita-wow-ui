local UI=KikitaUI

local function labelled(parent,role,text,variant)
    local f=UI.Frame("Frame",nil,parent)
    local s,paint=UI.Widget(f,role,{variant=variant})
    f.label=UI.Overlay(f,2):CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
    f.label.kuiObject="GameFontHighlightSmall"
    f.label:SetText(text or "")
    return f,s,paint
end

function UI.Pill(parent,text,variant)
    local f,s,paint=labelled(parent,"pill",text,variant)
    f.label:SetPoint("CENTER",f,"CENTER",0,0)
    local function fit() f:SetSize(math.max(24,math.ceil(f.label:GetStringWidth())+20),24) end
    f.Set=function(_,t,v) f.label:SetText(t or "");s.variant=v or s.variant;fit();paint() end
    UI.OnTheme(f,function() paint();fit() end)
    return f
end

-- A message block that grows with its wrapped text.
function UI.Alert(parent,width,text,variant,opts)
    local f,s,paint=labelled(parent,"alert",text,variant)
    f.label:SetJustifyH("LEFT")
    opts=opts or {}
    if opts.title then
        f.title=UI.Overlay(f,2):CreateFontString(nil,"OVERLAY","GameFontNormalSmall")
        f.title.kuiObject="GameFontNormalSmall"
        f.title:SetJustifyH("LEFT");f.title:SetText(opts.title)
    end
    if opts.action then
        f.action=UI.Button(f,{label=opts.action.label,size="sm",width=90,onClick=opts.action.onClick})
        f.action:SetPoint("RIGHT",f,"RIGHT",-8,0)
    end
    local function fit()
        f:SetSize(f:GetWidth(),math.max(opts.action and 44 or 36,(f.label:GetStringHeight() or 12)+(f.title and 42 or 24)))
    end
    f.Set=function(_,t,v) f.label:SetText(t or "");s.variant=v or s.variant;paint();fit() end
    f:SetSize(width,36)
    UI.OnTheme(f,function() paint();fit() end)
    return f
end

function UI.WithBadge(target,count,variant)
    local f,_,paint=labelled(target,"badge","",variant)
    f:SetSize(18,18);f:SetPoint("TOPRIGHT",target,"TOPRIGHT",6,6)
    f:SetFrameLevel(target:GetFrameLevel()+5)
    f.inline=target.kui and target.kui.style=="nav" -- sidebar counters have no ring
    f.label:SetPoint("CENTER",f,"CENTER",0,0)
    f.SetCount=function(self,n)
        self.label:SetText(tostring(n or 0))
        if n and n>0 then self:Show() else self:Hide() end
    end
    f:SetCount(count)
    UI.OnTheme(f,paint)
    return f
end

-- value is 0..1.
function UI.Progress(parent,width,value,text,variant)
    local f,s,paint=labelled(parent,"progress",text,variant)
    f:SetSize(width,18)
    f.label:SetPoint("CENTER",f,"CENTER",0,0)
    local travel=0
    local function move(_,elapsed)
        travel=(travel+elapsed/1.2)%1
        s.start=travel*1.4-.4
        paint()
    end
    local function clamp(v) return math.max(0,math.min(1,tonumber(v) or 0)) end
    s.value=clamp(value)
    f.SetValue=function(_,v,t,kind)
        if v==nil then
            s.unknown,s.start=true,0
            f:SetScript("OnUpdate",move)
        else
            s.unknown,s.start=false,nil
            f:SetScript("OnUpdate",nil)
        end
        s.value=clamp(v)
        if t then f.label:SetText(t) end
        s.variant=kind or s.variant
        paint()
    end
    f.GetValue=function() return s.value end
    UI.OnTheme(f,paint)
    return f
end

-- Shown while something runs. It turns only when the client has rotation animations.
function UI.Spinner(parent,size)
    local f=UI.Frame("Frame",nil,parent)
    f:SetSize(size or 18,size or 18)
    local _,paint=UI.Widget(f,"spinner")
    UI.OnTheme(f,paint)
    local spin=f:CreateAnimationGroup()
    local turn=spin:CreateAnimation("Rotation")
    turn:SetDegrees(-360);turn:SetDuration(.8)
    spin:SetLooping("REPEAT")
    f.spin=spin
    f:HookScript("OnShow",function() spin:Play() end)
    f:HookScript("OnHide",function() spin:Stop() end)
    spin:Play()
    return f
end

-- Transient messages stack in the corner, three at most; the oldest is reused.
local toasts,turn={},0
local function toastFrame()
    for _,t in ipairs(toasts) do if not t:IsShown() then return t end end
    if #toasts>=3 then
        turn=turn%3+1
        return toasts[turn]
    end
    local t,s,paint=labelled(UIParent,"toast","","ok")
    t:SetFrameStrata("FULLSCREEN_DIALOG")
    t:SetSize(320,40)
    UI.Scaled(t)
    t.label:SetJustifyH("LEFT")
    t.close=UI._newButton(t,{style="dismiss",width=20,height=20,onClick=function() t:Hide() end})
    t.close:SetPoint("TOPRIGHT",t,"TOPRIGHT",-11,-10)
    t.paint,t.state=paint,s
    t:Hide()
    t:HookScript("OnHide",function(self) self:SetScript("OnUpdate",nil);UI.LayoutToasts() end)
    UI.OnTheme(t,function() paint() end)
    toasts[#toasts+1]=t
    return t
end
function UI.LayoutToasts()
    local y
    for _,t in ipairs(toasts) do
        if t:IsShown() then
            y=y or 190/UI.PixelScale() -- above the action bars at any scale
            t:ClearAllPoints();t:SetPoint("BOTTOMRIGHT",UIParent,"BOTTOMRIGHT",-12,y)
            y=y+t:GetHeight()+8
        end
    end
end
function UI.Toast(text,variant,seconds)
    local t=toastFrame()
    t.label:SetText(text or "")
    t.state.variant=variant or "ok"
    t.paint()
    t:SetHeight(math.max(40,(t.label:GetStringHeight() or 13)+27))
    local left=seconds or 4.5
    t:SetScript("OnUpdate",function(self,elapsed)
        left=left-elapsed
        if left<=0 then self:Hide() elseif left<.2 then self:SetAlpha(left/.2) end
    end)
    t:Show()
    t:SetAlpha(1)
    UI.LayoutToasts()
    local appear=UI.Skin().appear;if appear then appear(t,6) end
    return t
end

function UI.Empty(parent,width,title,text,actionLabel,onAction,icon)
    local f=UI.Frame("Frame",nil,parent)
    local top=32
    if icon and UI.hasMedia then
        f.icon=f:CreateTexture(nil,"ARTWORK")
        f.icon:SetTexture(UI.MEDIA..icon);f.icon:SetSize(40,40);f.icon:SetPoint("TOP",f,"TOP",0,-32)
        UI.OnTheme(f.icon,function(t) local c=UI.Pal().textMuted;t:SetVertexColor(c[1],c[2],c[3],1) end)
        top=80
    end
    local head=UI.Label(f,title,16,"textMain","GameFontNormal")
    head:SetPoint("TOP",f,"TOP",0,-top);head:SetWidth(width-32)
    local body=UI.Label(f,text,13,"textMuted","GameFontHighlightSmall")
    body:SetPoint("TOP",head,"BOTTOM",0,-8);body:SetWidth(math.min(360,width-32))
    local function fit()
        f:SetSize(width,top+32+(head:GetStringHeight() or 16)+8+(body:GetStringHeight() or 13)+(f.action and 50 or 0))
    end
    if actionLabel then
        f.action=UI.Button(f,{label=actionLabel,variant="primary",width=math.min(width-32,180),onClick=onAction})
        f.action:SetPoint("TOP",body,"BOTTOM",0,-16)
    end
    f.Set=function(_,a,b) head:SetText(a or "");body:SetText(b or "");fit() end
    fit()
    return f
end

-- Which tooltip is drawn is the skin's choice.
-- text may be a function: it is asked each time the tooltip opens.
function UI.Tooltip(target,title,text)
    target:HookScript("OnEnter",function(self)
        local body=text
        if type(body)=="function" then body=body() end
        UI.Skin().showTooltip(self,title,body)
    end)
    local function hide() for _,skin in pairs(UI.Skins) do skin.hideTooltip() end end
    target:HookScript("OnLeave",hide)
    target:HookScript("OnMouseDown",hide)
    target:HookScript("OnHide",hide)
end

-- Confirmation, for deletion and passwords only.
-- spec: {title,text,acceptLabel,onAccept,onCancel}
local dialog
function UI.Confirm(spec)
    spec.acceptLabel=spec.acceptLabel or ACCEPT
    UI.CloseAllMenus()
    local skin=UI.Skin()
    if skin.confirm then skin.confirm(spec);return end
    if not dialog then
        local f=UI.Dialog(nil,"",340,170)
        f.text=UI.Label(f,"",12,nil,"GameFontHighlightSmall")
        f.text:SetPoint("TOPLEFT",f,"TOPLEFT",16,-67);f.text:SetWidth(308);f.text:SetJustifyH("LEFT")
        f.cancel=UI.Button(f,{label=CANCEL,width=100,onClick=function() f:Hide() end})
        f.accept=UI.Button(f,{label="",width=120,variant="danger",onClick=function()
            local s=f.spec;f.spec=nil;f:Hide()
            if s and s.onAccept then s.onAccept() end
        end})
        f.accept:SetPoint("BOTTOMRIGHT",f,"BOTTOMRIGHT",-16,16)
        f.cancel:SetPoint("RIGHT",f.accept,"LEFT",-8,0)
        -- Closing by button, cross or Escape cancels exactly once.
        f:HookScript("OnHide",function()
            local s=f.spec;f.spec=nil
            if s and s.onCancel then s.onCancel() end
        end)
        dialog=f
    end
    local f=dialog
    if f:IsShown() then f:Hide() end
    f.spec=spec
    f:SetTitle(spec.title or "")
    f.text:SetText(spec.text or "")
    f.accept:SetText(spec.acceptLabel)
    f:SetHeight(math.max(150,67+(f.text:GetStringHeight() or 14)+64))
    f:Show()
end

-- A button on the minimap edge. One per id; the caller stores the angle and shows it.
-- opts: {icon,title,text,angle,onClick(mouse),onMove(angle)}
local minimap={}
function UI.MinimapButton(id,opts)
    if minimap[id] then return minimap[id] end
    local b=UI.Frame("Button","KikitaMinimap_"..id,Minimap)
    b:SetSize(32,32);b:SetFrameStrata("MEDIUM");b:SetFrameLevel(8)
    b:RegisterForClicks("LeftButtonUp","RightButtonUp")
    b:RegisterForDrag("LeftButton")
    local s,paint=UI.Widget(b,"minimap")
    b.icon=UI.Overlay(b,1):CreateTexture(nil,"ARTWORK")
    b.icon:SetTexture(opts.icon or (UI.hasMedia and UI.MEDIA.."Kikita-logo") or "Interface\\Icons\\INV_Misc_Gear_01")
    local angle=opts.angle or 220
    local function place()
        local rad=math.rad(angle)
        local r=(Minimap:GetWidth() or 140)/2+5
        b:ClearAllPoints();b:SetPoint("CENTER",Minimap,"CENTER",math.cos(rad)*r,math.sin(rad)*r)
    end
    UI.Interactive(b,s,paint)
    b:SetScript("OnClick",function(_,mouse) UI.CloseAllMenus();if opts.onClick then opts.onClick(mouse) end end)
    local function stop(self)
        if not self.dragging then return end
        self.dragging=false;self:SetScript("OnUpdate",nil)
        if opts.onMove then opts.onMove(angle) end
    end
    b:SetScript("OnDragStart",function(self)
        self.dragging=true
        self:SetScript("OnUpdate",function()
            local x,y=GetCursorPosition()
            local scale=Minimap:GetEffectiveScale()
            local mx,my=Minimap:GetCenter()
            angle=math.deg(math.atan2(y/scale-my,x/scale-mx))%360
            place()
        end)
    end)
    b:SetScript("OnDragStop",stop)
    b:HookScript("OnHide",stop)
    if opts.title then UI.Tooltip(b,opts.title,opts.text) end
    b.SetAngle=function(_,a) angle=a or angle;place() end
    b.GetAngle=function() return angle end
    b.SetError=function(_,v) s.error=v and true or false;paint() end
    place()
    UI.OnTheme(b,paint)
    minimap[id]=b
    return b
end
