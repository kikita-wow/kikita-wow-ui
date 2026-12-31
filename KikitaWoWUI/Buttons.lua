local UI=KikitaUI

local function color(texture,c)
    texture:SetVertexColor(c[1],c[2],c[3],c[4] or 1)
end

function UI.Button(parent,opts)
    opts=opts or {}
    local h=opts.height or UI.CtrlH(opts.size)
    local btn=UI.Frame("Button",nil,parent)
    btn:SetSize(opts.width or (opts.iconOnly and h or 120),h)
    local nativeTextures={}
    for i=1,3 do nativeTextures[i]=btn:CreateTexture(nil,"BACKGROUND") end
    nativeTextures[1]:SetPoint("TOPLEFT");nativeTextures[1]:SetPoint("BOTTOMLEFT");nativeTextures[1]:SetWidth(12)
    nativeTextures[2]:SetPoint("TOPLEFT",nativeTextures[1],"TOPRIGHT");nativeTextures[2]:SetPoint("BOTTOMRIGHT",nativeTextures[3],"BOTTOMLEFT")
    nativeTextures[3]:SetPoint("TOPRIGHT");nativeTextures[3]:SetPoint("BOTTOMRIGHT");nativeTextures[3]:SetWidth(12)
    nativeTextures[1]:SetTexCoord(0,0.25,0,1)
    nativeTextures[2]:SetTexCoord(0.25,0.75,0,1)
    nativeTextures[3]:SetTexCoord(0.75,1,0,1)
    local label=btn:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
    label:SetPoint("CENTER");btn:SetFontString(label)
    btn:SetText(opts.label or "")
    local icon
    if opts.iconTex then
        icon=btn:CreateTexture(nil,"OVERLAY")
        icon:SetTexture(opts.iconTex)
        icon:SetSize(14,14)
        icon:SetPoint("CENTER",opts.iconOnly and 0 or -((label:GetStringWidth() or 0)/2+10),0)
    end
    local hover,pressed=false,false
    local function paint()
        local p=UI.Pal()
        for _,t in ipairs(nativeTextures) do
            if UI.IsNative() then
                local state=not btn:IsEnabled() and "Disabled" or pressed and "Down" or "Up"
                t:SetTexture("Interface\\Buttons\\UI-Panel-Button-"..state);t:Show()
            else t:Hide() end
        end
        if UI.IsNative() then
            UI.BoxVisible(btn,false)
            label:SetTextColor(1,0.82,0,1)
            label:SetShadowOffset(1,-1)
        else
            local fill,bd,fg=p.bgElevated,p.bdStrong,p.textMain
            if opts.variant=="primary" then fill,bd,fg=p.accent,p.accent,{1,1,1}
            elseif opts.variant=="danger" then fill,bd=p.dangerSoft,p.danger
            elseif opts.variant=="ghost" then fill,bd={0,0,0,0},nil end
            if hover then bd=p.accentBd;if opts.variant~="primary" then fill=p.bgPanel end end
            if pressed then fill=p.bgInput end
            UI.DrawRoundedBox(btn,7,fill,bd)
            UI.BoxVisible(btn,true)
            if not bd then
                local b=btn._kuiBox
                for _,k in ipairs({"csTL","csTR","csBL","csBR","eTop","eBot","eL","eR"}) do b[k]:Hide() end
            end
            label:SetTextColor(fg[1],fg[2],fg[3],1)
            label:SetShadowOffset(0,0)
        end
        if icon then color(icon,UI.IsNative() and {1,0.82,0} or p.textMain) end
    end
    UI.OnTheme(btn,paint)
    btn:HookScript("OnEnter",function() hover=true;paint() end)
    btn:HookScript("OnLeave",function() hover=false;pressed=false;paint() end)
    btn:HookScript("OnMouseDown",function() pressed=true;paint() end)
    btn:HookScript("OnMouseUp",function() pressed=false;paint() end)
    btn:HookScript("OnEnable",paint)
    btn:HookScript("OnDisable",paint)
    btn:SetScript("OnClick",function(self,mouse)
        UI.CloseAllMenus()
        if opts.onClick then opts.onClick(self,mouse) end
    end)
    if opts.disabled then btn:Disable();btn:SetAlpha(0.45) end
    if opts.badge then UI.WithBadge(btn,opts.badge,opts.badgeVariant) end
    return btn
end

function UI.CloseButton(parent,onClick)
    local btn=UI.Frame("Button",nil,parent)
    btn:SetSize(28,28)
    local icon=btn:CreateTexture(nil,"OVERLAY")
    icon:SetSize(12,12);icon:SetPoint("CENTER")
    icon:SetTexture(UI.MEDIA.."close_x")
    local hover=false
    local function paint()
        local p=UI.Pal()
        UI.Surface(btn,7,hover and p.bgPanel or p.bgElevated,hover and p.accentBd or p.bdStrong)
        icon:SetTexture(UI.IsNative() and "Interface\\Buttons\\UI-Panel-MinimizeButton-Up" or UI.MEDIA.."close_x")
        color(icon,UI.IsNative() and {1,0.82,0} or p.textMain)
    end
    UI.OnTheme(btn,paint)
    btn:SetScript("OnEnter",function() hover=true;paint() end)
    btn:SetScript("OnLeave",function() hover=false;paint() end)
    btn:SetScript("OnClick",onClick)
    return btn
end

function UI.Segmented(parent,options,value,onChange,width)
    local frame=UI.Frame("Frame",nil,parent)
    local h=UI.CtrlH()
    width=width or 360
    frame:SetSize(width,h)
    local selected=value
    local buttons={}
    local gap,pad=3,3
    local w=(width-pad*2-gap*(#options-1))/#options
    local function paint()
        local p=UI.Pal()
        UI.Surface(frame,7,p.bgInput,p.bdSubtle)
        for i,b in ipairs(buttons) do
            local active=options[i][1]==selected
            UI.Surface(b,5,active and p.accentSoft or {0,0,0,0},active and p.accentBd or nil)
            local c=active and p.textMain or p.textMuted
            if UI.IsNative() then c=active and {1,0.82,0} or {1,1,1} end
            b.label:SetTextColor(c[1],c[2],c[3],1)
        end
    end
    for i,item in ipairs(options) do
        local key=item[1]
        local b=UI.Frame("Button",nil,frame)
        b:SetSize(w,h-pad*2)
        b:SetPoint("TOPLEFT",pad+(i-1)*(w+gap),-pad)
        b.label=b:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
        b.label:SetPoint("CENTER");b.label:SetText(item[2])
        buttons[i]=b
        b:SetScript("OnClick",function()
            UI.CloseAllMenus()
            if selected~=key then selected=key;paint();if onChange then onChange(key) end end
        end)
    end
    frame.SetValue=function(_,v) selected=v;paint() end
    frame.GetValue=function() return selected end
    UI.OnTheme(frame,paint)
    return frame
end

function UI.Pill(parent,text,variant)
    local f=UI.Frame("Frame",nil,parent)
    local label=UI.Label(f,text,11,nil,"GameFontHighlightSmall")
    label:SetPoint("CENTER")
    f:SetSize(math.max(42,(label:GetStringWidth() or 0)+18),22)
    UI.OnTheme(f,function()
        local p=UI.Pal()
        UI.Surface(f,10,p[(variant or "accent").."Soft"] or p.accentSoft,
            p[(variant or "accent").."Bd"] or p[variant or "accent"] or p.bdSubtle)
    end)
    return f
end

function UI.Alert(parent,width,text,variant)
    local f=UI.Frame("Frame",nil,parent)
    f:SetSize(width,28)
    local label=UI.Label(f,text,11,nil,"GameFontHighlightSmall")
    label:SetPoint("LEFT",10,0)
    UI.OnTheme(f,function()
        local p=UI.Pal()
        local v=variant or "warn"
        UI.Surface(f,7,p[v.."Soft"] or p.warnSoft,p[v] or p.warn)
    end)
    return f
end

function UI.WithBadge(target,count,variant)
    local f=UI.Frame("Frame",nil,target)
    f:SetSize(18,18);f:SetPoint("TOPRIGHT",target,"TOPRIGHT",6,6)
    f:SetFrameLevel(target:GetFrameLevel()+5)
    local bg=f:CreateTexture(nil,"BACKGROUND")
    bg:SetAllPoints();bg:SetTexture(UI.IsNative() and UI.WHITE or UI.MEDIA.."circle")
    local label=f:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
    label:SetPoint("CENTER");label:SetTextColor(1,1,1,1)
    UI.OnTheme(f,function()
        local p=UI.Pal()
        bg:SetTexture(UI.IsNative() and UI.WHITE or UI.MEDIA.."circle")
        color(bg,p[variant or "accent"] or p.accent)
    end)
    f.SetCount=function(self,n)
        label:SetText(tostring(n or 0))
        if n and n>0 then self:Show() else self:Hide() end
    end
    f:SetCount(count)
    return f
end

UI.UI_Button=UI.Button
UI.UI_CloseButton=UI.CloseButton
UI.UI_Segmented=UI.Segmented
UI.UI_Pill=UI.Pill
UI.UI_Alert=UI.Alert
UI.UI_WithBadge=UI.WithBadge
