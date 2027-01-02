local UI=KikitaUI

-- Every clickable text control is this one. style: button, segment, tab, close, key.
-- The native skin keeps the caption on its stock button, the full one on the overlay.
function UI.HostCaption(b,host)
    for _,key in ipairs({"label","hint","icon"}) do
        local part=b[key]
        if part then part:SetParent(host);part:SetDrawLayer("OVERLAY") end
    end
end

local function newButton(parent,opts)
    local h=opts.height or UI.CtrlH(opts.size)
    local iconName=opts.iconName
    local iconOnly=opts.iconOnly or ((opts.iconTex or iconName) and not opts.label)
    local b=UI.Frame("Button",nil,parent)
    b:SetSize(opts.width or (iconOnly and h or 120),h)
    local s,paint=UI.Widget(b,"button",{style=opts.style or "button",variant=opts.variant,size=opts.size,iconOnly=iconOnly})
    local over=UI.Overlay(b,2)
    b.textHost=over
    b.label=over:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
    b.label:SetJustifyH("CENTER");b.label:SetJustifyV("MIDDLE");b.label:SetHeight(16)
    if opts.iconTex or iconName then
        b.icon=over:CreateTexture(nil,"OVERLAY")
        if opts.iconTex then b.icon:SetTexture(opts.iconTex) else UI.SetIconTexture(b.icon,iconName) end
        b.icon:SetSize(16,16)
    end
    if s.style=="key" then
        b.hint=over:CreateFontString(nil,"OVERLAY","GameFontDisableSmall")
        b.hint.kuiObject="GameFontDisableSmall"
        b.hint:SetPoint("RIGHT",b,"RIGHT",-13,0)
    end
    local text=opts.label or ""
    local function layout()
        local width=b:GetWidth()
        b.label:ClearAllPoints()
        if s.style=="nav" then
            b.label:SetJustifyH("LEFT")
            b.label:SetWidth(math.max(1,width-(b.icon and 48 or 22)))
            b.label:SetPoint("LEFT",b,"LEFT",b.icon and 37 or 11,0);b.label:Show()
            if b.icon then b.icon:ClearAllPoints();b.icon:SetPoint("LEFT",b,"LEFT",11,0);b.icon:SetSize(16,16) end
        elseif b.hint and text=="" then
            -- A key button without a caption: the key itself in the middle.
            b.label:Hide()
            b.hint:ClearAllPoints();b.hint:SetPoint("CENTER",b,"CENTER",0,0)
        elseif b.hint then
            b.hint:ClearAllPoints();b.hint:SetPoint("RIGHT",b,"RIGHT",-13,0)
            b.label:Show()
            b.label:SetJustifyH("LEFT")
            b.label:SetWidth(math.max(1,width-34-b.hint:GetStringWidth()))
            b.label:SetPoint("LEFT",b,"LEFT",13,0)
        elseif b.icon and iconName=="x" and not UI.hasMedia then
            -- The game has no cross icon of its own: a letter stands for it.
            b.icon:Hide();b.label:SetText("X")
            b.label:SetWidth(math.max(1,width-4))
            b.label:SetPoint("CENTER",b,"CENTER",0,0);b.label:Show()
        elseif b.icon and (iconOnly or text=="") then
            b.icon:ClearAllPoints();b.icon:SetPoint("CENTER",b,"CENTER",0,0)
            b.label:Hide()
        elseif b.icon then
            -- The client measures inside the width set before: free it first.
            b.label:SetWidth(0)
            b.label:SetWidth(math.min(b.label:GetStringWidth(),math.max(1,width-34)))
            b.label:SetPoint("CENTER",b,"CENTER",10,0);b.label:Show()
            b.icon:ClearAllPoints();b.icon:SetPoint("RIGHT",b.label,"LEFT",-6,0)
        else
            b.label:SetWidth(math.max(1,width-14))
            b.label:SetPoint("CENTER",b,"CENTER",0,0);b.label:Show()
        end
    end
    b.SetText=function(_,value) text=value or "";b.label:SetText(text);layout() end
    b.GetText=function() return text end
    b.SetIcon=function(_,name) iconName=name;UI.SetIconTexture(b.icon,name) end
    b.SetSelected=function(_,v) s.selected=v and true or false;paint() end
    b.SetError=function(_,v) s.error=v and true or false;paint() end
    b:HookScript("OnSizeChanged",function() layout();paint() end)
    UI.Interactive(b,s,paint)
    b:SetScript("OnClick",function(self,mouse)
        UI.CloseAllMenus()
        if opts.onClick then opts.onClick(self,mouse) end
    end)
    b:SetText(text)
    if opts.disabled then s.disabled=true;b:Disable() end
    UI.OnTheme(b,function()
        if iconName then UI.SetIconTexture(b.icon,iconName) end
        paint();layout()
    end)
    if opts.badge then b.badge=UI.WithBadge(b,opts.badge,opts.badgeVariant) end
    return b
end
UI._newButton=newButton

function UI.Button(parent,opts) return newButton(parent,opts or {}) end

function UI.CloseButton(parent,onClick)
    return newButton(parent,{style="close",width=28,height=28,onClick=onClick})
end

-- One row of equal parts; one of them is selected.
function UI.Segmented(parent,options,value,onChange,width)
    local frame=UI.Frame("Frame",nil,parent)
    local h=UI.CtrlH()
    width=width or 360
    frame:SetSize(width,h)
    local _,paint=UI.Widget(frame,"segmented")
    local selected,buttons=value,{}
    local gap,pad=3,4 -- 1px border + 3px padding
    local w=math.floor((width-pad*2-gap*math.max(0,#options-1))/math.max(1,#options))
    local function sync()
        for i,b in ipairs(buttons) do b:SetSelected(options[i][1]==selected) end
    end
    for i,item in ipairs(options) do
        local key=item[1]
        local b=newButton(frame,{style="segment",label=item[2],width=w,height=h-pad*2,onClick=function()
            if selected~=key then selected=key;sync();if onChange then onChange(key) end end
        end})
        b:SetPoint("LEFT",frame,"LEFT",pad+(i-1)*(w+gap),0)
        buttons[i]=b
    end
    frame.buttons=buttons
    frame.SetValue=function(_,v) selected=v;sync() end
    frame.GetValue=function() return selected end
    sync()
    UI.OnTheme(frame,paint)
    return frame
end

-- items: {{value,label,disabled}}. Tabs wrap onto a new line when they do not fit.
function UI.Tabs(parent,items,value,onChange,width)
    local frame=UI.Frame("Frame",nil,parent)
    width=width or 360
    local h,gap=UI.CtrlH(),4
    local _,paint=UI.Widget(frame,"tabbar")
    local selected,buttons=value or (items[1] and items[1].value),{}
    local function sync()
        for i,b in ipairs(buttons) do b:SetSelected(items[i].value==selected) end
    end
    local x,y=0,0
    for i,item in ipairs(items) do
        local key=item.value
        local b=newButton(frame,{style="tab",label=item.label,disabled=item.disabled,onClick=function()
            if selected~=key then selected=key;sync();if onChange then onChange(key) end end
        end})
        local w=math.min(width,math.max(60,b.label:GetStringWidth()+28))
        b:SetWidth(w)
        if x>0 and x+w>width then x,y=0,y+h+gap end
        b:SetPoint("TOPLEFT",frame,"TOPLEFT",x,-y)
        x=x+w+gap
        buttons[i]=b
    end
    frame:SetSize(width,y+h+1)
    frame.buttons=buttons
    frame.SetValue=function(_,v) selected=v;sync() end
    frame.GetValue=function() return selected end
    sync()
    UI.OnTheme(frame,paint)
    return frame
end

-- Key binding capture. The consumer checks conflicts and applies the binding.
local function T(...) return KikitaLocale.Shared(...) end
function UI.Keybind(parent,value,onChange,width,title)
    local current=value or ""
    local button,capture
    local function shown() return current~="" and (tostring(current):gsub("(%a)%-","%1 + ")) or T("ui.keyNone") end
    local function describe(key)
        button.hint:SetText(key)
        button:SetText(title==false and "" or title or T("ui.keyTitle"));button.Refresh()
    end
    local function stop()
        button.kui.capturing=false
        button:EnableKeyboard(false)
        button:UnregisterEvent("PLAYER_REGEN_DISABLED")
        button:SetScript("OnKeyDown",nil)
        describe(shown())
        if capture then capture:Hide() end
        if UI.cancelCapture==stop then UI.cancelCapture=nil end
    end
    local ignored={LSHIFT=1,RSHIFT=1,LCTRL=1,RCTRL=1,LALT=1,RALT=1,SHIFT=1,CTRL=1,ALT=1,UNKNOWN=1,ENTER=1,NUMPADENTER=1,PRINTSCREEN=1}
    local function captured(key)
        if key=="ESCAPE" then stop();return end
        if ignored[key] then return end
        local prefix=(IsAltKeyDown() and "ALT-" or "")..(IsControlKeyDown() and "CTRL-" or "")..(IsShiftKeyDown() and "SHIFT-" or "")
        current=prefix..key
        stop()
        if onChange then onChange(current) end
    end
    button=UI._newButton(parent,{style="key",label=title~=false and (title or T("ui.keyTitle")) or "",width=width or 240,onClick=function()
        if InCombatLockdown() then return end
        if UI.cancelCapture then UI.cancelCapture() end
        UI.cancelCapture=stop
        button.kui.capturing=true;button.kui.error=false
        describe(T("ui.pressKey"))
        button:EnableKeyboard(true)
        button:RegisterEvent("PLAYER_REGEN_DISABLED")
        button:SetScript("OnKeyDown",function(_,key) captured(key) end)
        capture:Show()
    end})
    -- Mouse buttons 3-5 are bindable; a left or right click elsewhere cancels.
    capture=UI.Frame("Button",nil,button)
    capture:SetAllPoints(UIParent)
    capture:SetFrameStrata("FULLSCREEN_DIALOG")
    capture:SetFrameLevel(button:GetFrameLevel()+30)
    capture:RegisterForClicks("AnyUp")
    capture:SetScript("OnClick",function(_,mouse)
        captured(({MiddleButton="BUTTON3",Button4="BUTTON4",Button5="BUTTON5"})[mouse] or "ESCAPE")
    end)
    capture:Hide()
    button.capture=capture
    describe(shown())
    button.SetValue=function(_,key) current=key or "";stop() end
    button.GetValue=function() return current end
    button.CancelCapture=stop
    button:SetScript("OnEvent",stop)
    button:HookScript("OnHide",stop)
    button:EnableKeyboard(false)
    return button
end

-- A sidebar item. opts: {label,icon,badge,active,width,onClick}
function UI.NavItem(parent,opts)
    local b=UI._newButton(parent,{style="nav",label=opts.label,iconTex=opts.icon and UI.hasMedia and UI.MEDIA..opts.icon or nil,
        width=opts.width or 200,onClick=opts.onClick,badge=opts.badge,disabled=opts.disabled})
    if b.badge then
        b.badge:ClearAllPoints();b.badge:SetPoint("RIGHT",b,"RIGHT",-10,0)
        b.label:SetWidth(math.max(1,(opts.width or 200)-(b.icon and 74 or 48)))
    end
    b.SetActive=b.SetSelected
    if opts.active then b:SetActive(true) end
    return b
end
