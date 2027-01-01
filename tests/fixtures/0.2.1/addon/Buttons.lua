local UI=KikitaUI

local function tint(texture,c)
    texture:SetVertexColor(c[1],c[2],c[3],c[4] or 1)
end

-- The stock control owns all its textures, fonts and pressed/disabled states.
-- Its sibling renderer is shown only for Kikita themes.
local function panelButton(parent,opts,segment)
    local h=opts.height or UI.CtrlH(opts.size)
    local button=UI.Frame("Button",nil,parent)
    button:SetSize(opts.width or (opts.iconOnly and h or 120),h)
    local stock=UI.Frame("Button",nil,button,"UIPanelButtonTemplate")
    button._kuiNative=stock
    local inset=(segment or opts.iconOnly) and 0 or 3
    local minHeight=segment and 20 or 22
    local stockHeight=math.max(minHeight,h-inset*2)
    stock:SetPoint("CENTER",button,"CENTER",0,0)
    stock:SetWidth(button:GetWidth());stock:SetHeight(stockHeight)
    -- The wrapper owns mouse input so dragging and consumer hooks work in both skins.
    stock:EnableMouse(false)

    local label,icon
    label=button:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
    local font=label:GetFont()
    label:SetFont(font,opts.size=="sm" and 11 or 12,"")
    label:SetJustifyH("CENTER");label:SetJustifyV("MIDDLE")
    label:SetHeight(16)
    if opts.iconTex then
        icon=button:CreateTexture(nil,"ARTWORK")
        icon:SetTexture(opts.iconTex)
    end
    local stockIcon
    if opts.iconTex then
        stockIcon=stock:CreateTexture(nil,"ARTWORK")
        stockIcon:SetTexture(opts.iconTex)
    end
    local text=opts.label or ""
    local hover,down,active=false,false,false
    local function layout()
        local width=button:GetWidth() or 120
        stockHeight=math.max(minHeight,(button:GetHeight() or h)-inset*2)
        stock:SetSize(width,stockHeight)
        if stockIcon then
            local n=opts.iconOnly and math.max(12,math.floor(stockHeight*.52)) or 13
            stockIcon:SetSize(n,n);stockIcon:ClearAllPoints()
            local fs=stock:GetFontString()
            if opts.iconOnly or text=="" then
                stockIcon:SetPoint("CENTER",stock,"CENTER",0,0)
            else
                local tw=math.min(fs:GetStringWidth() or 0,math.max(1,width-n-20))
                fs:ClearAllPoints();fs:SetPoint("CENTER",stock,"CENTER",(n+6)/2,0)
                fs:SetWidth(tw)
                stockIcon:SetPoint("RIGHT",fs,"LEFT",-6,0)
            end
        elseif stock:GetFontString() then
            stock:GetFontString():SetWidth(math.max(1,width-12))
        end
        if label then
            label:ClearAllPoints()
            if icon and (opts.iconOnly or text=="") then
                label:Hide();icon:SetSize(14,14);icon:ClearAllPoints();icon:SetPoint("CENTER",button,"CENTER",0,0)
            elseif icon then
                local tw=math.min(label:GetStringWidth() or 0,math.max(1,width-34))
                label:SetWidth(tw);label:SetPoint("CENTER",button,"CENTER",10,0)
                icon:SetSize(13,13);icon:ClearAllPoints();icon:SetPoint("RIGHT",label,"LEFT",-6,0)
            else
                label:SetWidth(math.max(1,width-14));label:SetPoint("CENTER",button,"CENTER",0,0)
            end
        end
    end
    button.SetText=function(_,s)
        text=s or ""
        stock:SetText((opts.iconOnly and opts.iconTex) and "" or text)
        if label then label:SetText(text) end
        layout()
    end
    button.GetText=function() return text end
    local function paint()
        if UI.IsNative() then
            UI.BoxVisible(button,false)
            if label then label:Hide() end
            if icon then icon:Hide() end
            stock:Show()
            if button:IsEnabled() then stock:Enable() else stock:Disable() end
            if button:IsEnabled() then
                stock:SetButtonState(down and "PUSHED" or "NORMAL")
                if active or hover then stock:LockHighlight() else stock:UnlockHighlight() end
            end
            button:SetAlpha(1)
            return
        end
        stock:Hide()
        local p=UI.Pal()
        local fill,bd,fg=p.bgElevated,p.bdStrong,p.textMain
        if segment then
            fill,bd,fg=active and p.accentSoft or {0,0,0,0},active and p.accentBd or nil,active and p.textMain or p.textMuted
            if hover and not active then fill,fg=p.bgElevated,p.textMain end
            if down and not active then fill=p.accentSoft end
        else
            if opts.variant=="primary" then fill,bd,fg=p.accent,p.accent,{1,1,1}
            elseif opts.variant=="danger" then fill,bd=p.dangerSoft,p.danger
            elseif opts.variant=="ghost" then fill,bd,fg={0,0,0,0},nil,p.accentBd end
            if hover then
                if opts.variant=="ghost" then fill=p.bgElevated
                elseif opts.variant=="danger" then fill,bd=p.danger,p.danger
                elseif opts.variant=="primary" then bd={0.65,0.80,1,1}
                else fill,bd=p.bgPanel,p.accentBd end
            end
            if down then
                if opts.variant=="danger" then fill=p.danger
                elseif opts.variant~="primary" and opts.variant~="ghost" then fill=p.bgInput end
            end
        end
        UI.DrawRoundedBox(button,segment and 5 or 7,fill,bd,segment and 1 or nil)
        UI.BoxVisible(button,true)
        if not bd then
            local b=button._kuiBox
            for _,k in ipairs({"csTL","csTR","csBL","csBR","eTop","eBot","eL","eR"}) do b[k]:Hide() end
        end
        if label then
            label:SetTextColor(fg[1],fg[2],fg[3],fg[4] or 1)
            label:SetShadowOffset(0,0);label:Show()
            if icon and (opts.iconOnly or text=="") then label:Hide() end
            if icon then tint(icon,fg);icon:Show() end
            label:ClearAllPoints()
            if icon and not opts.iconOnly and text~="" then
                label:SetPoint("CENTER",button,"CENTER",9.5,segment and down and -1 or 0)
            else label:SetPoint("CENTER",button,"CENTER",0,segment and down and -1 or 0) end
        end
        button:SetAlpha(not button:IsEnabled() and 0.45 or down and (segment and 0.78 or 0.76) or hover and ((segment and active) and 0.92 or opts.variant=="primary" and 0.94 or 1) or 1)
    end
    button._kuiSelect=function(v) active=v and true or false;paint() end
    button.SetSelected=function(_,v) active=v and true or false;paint() end
    button:HookScript("OnSizeChanged",layout)
    button:HookScript("OnEnter",function() hover=true;paint() end)
    button:HookScript("OnLeave",function() hover=false;down=false;paint() end)
    button:HookScript("OnMouseDown",function() down=true;paint() end)
    button:HookScript("OnMouseUp",function() down=false;paint() end)
    button:HookScript("OnEnable",paint);button:HookScript("OnDisable",paint)
    button:SetScript("OnClick",function(self,mouse)
        UI.CloseAllMenus()
        if opts.onClick then opts.onClick(self,mouse) end
    end)
    button:SetText(text)
    if opts.disabled then button:Disable() end
    UI.OnTheme(button,paint)
    if opts.badge then UI.WithBadge(button,opts.badge,opts.badgeVariant) end
    return button
end

function UI.Button(parent,opts) return panelButton(parent,opts or {},false) end

function UI.CloseButton(parent,onClick)
    local button=UI.Frame("Button",nil,parent)
    button:SetSize(34,34)
    local stock=UI.Frame("Button",nil,button,"UIPanelCloseButton")
    button._kuiNative=stock
    stock:SetSize(32,32);stock:SetPoint("CENTER",button,"CENTER",0,0)
    stock:EnableMouse(false)
    local icon=button:CreateTexture(nil,"ARTWORK")
    icon:SetSize(12,12)
    icon:SetPoint("CENTER",button,"CENTER",0,0)
    local hover,down=false,false
    local function paint()
        if UI.IsNative() then
            UI.BoxVisible(button,false);if icon then icon:Hide() end
            stock:Show()
            stock:SetButtonState(down and "PUSHED" or "NORMAL")
            if hover then stock:LockHighlight() else stock:UnlockHighlight() end
        else
            stock:Hide()
            local p=UI.Pal()
            UI.DrawRoundedBox(button,7,down and p.bgInput or hover and p.bgPanel or p.bgElevated,hover and p.accentBd or p.bdStrong)
            UI.BoxVisible(button,true)
            if icon then icon:SetTexture(UI.MEDIA.."close_x");tint(icon,p.textMain);icon:Show();icon:ClearAllPoints()
                icon:SetPoint("CENTER",button,"CENTER",0,down and -1 or 0) end
        end
    end
    button:HookScript("OnEnter",function() hover=true;paint() end)
    button:HookScript("OnLeave",function() hover=false;down=false;paint() end)
    button:HookScript("OnMouseDown",function() down=true;paint() end)
    button:HookScript("OnMouseUp",function() down=false;paint() end)
    button:SetScript("OnClick",onClick)
    UI.OnTheme(button,paint)
    return button
end

function UI.Segmented(parent,options,value,onChange,width)
    local frame=UI.Frame("Frame",nil,parent)
    local h=UI.CtrlH()
    width=width or 360
    frame:SetSize(width,h)
    local selected=value
    local buttons={}
    local gap,pad=3,3
    local w=math.floor((width-pad*2-gap*math.max(0,#options-1))/math.max(1,#options))
    local function paint()
        if UI.IsNative() then UI.BoxVisible(frame,false)
        else
            local p=UI.Pal()
            UI.DrawRoundedBox(frame,7,p.bgInput,p.bdSubtle);UI.BoxVisible(frame,true)
        end
        for i,b in ipairs(buttons) do b._kuiSelect(options[i][1]==selected) end
    end
    for i,item in ipairs(options) do
        local key=item[1]
        local b=panelButton(frame,{label=item[2],width=w,height=h-pad*2,onClick=function()
            if selected~=key then selected=key;paint();if onChange then onChange(key) end end
        end},true)
        b:SetPoint("LEFT",frame,"LEFT",pad+(i-1)*(w+gap),0)
        buttons[i]=b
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
    f:SetSize(math.max(58,(label:GetStringWidth() or 0)+18),22)
    UI.OnTheme(f,function()
        local p=UI.Pal()
        UI.Surface(f,9,p[(variant or "accent").."Soft"] or p.accentSoft,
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
        UI.Surface(f,6,p[v.."Soft"] or p.warnSoft,p[v] or p.warn)
    end)
    return f
end

function UI.WithBadge(target,count,variant)
    local f=UI.Frame("Frame",nil,target)
    f:SetSize(18,18);f:SetPoint("TOPRIGHT",target,"TOPRIGHT",6,6)
    f:SetFrameLevel(target:GetFrameLevel()+5)
    local bg=f:CreateTexture(nil,"BACKGROUND")
    bg:SetAllPoints()
    local label=f:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
    label:SetPoint("CENTER")
    UI.OnTheme(f,function()
        if UI.IsNative() then bg:Hide();label:SetFontObject("GameFontHighlightSmall")
        else
            local p=UI.Pal()
            bg:SetTexture(UI.MEDIA.."circle");tint(bg,p[variant or "accent"] or p.accent);bg:Show()
            label:SetTextColor(1,1,1,1)
        end
    end)
    f.SetCount=function(self,n)
        label:SetText(tostring(n or 0))
        if n and n>0 then self:Show() else self:Hide() end
    end
    f:SetCount(count)
    return f
end

UI.UI_Button=UI.Button;UI.UI_CloseButton=UI.CloseButton
UI.UI_Segmented=UI.Segmented;UI.UI_Pill=UI.Pill
UI.UI_Alert=UI.Alert;UI.UI_WithBadge=UI.WithBadge
