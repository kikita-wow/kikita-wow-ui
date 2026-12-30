local UI = KikitaUI
UI.Button = UI.UI_Button
UI.CloseButton = UI.UI_CloseButton
UI.Input = UI.UI_Input
UI.TextArea = UI.UI_TextArea
UI.Check = UI.UI_Check
UI.Segmented = UI.UI_Segmented
UI.Slider = UI.UI_Slider
UI.RangeSlider = UI.UI_RangeSlider
UI.Dropdown = UI.UI_Dropdown
UI.WithBadge = UI.UI_WithBadge
UI.Pill = UI.UI_Pill
UI.Alert = UI.UI_Alert
UI.Label = UI.MakeLabel
function UI.Keybind(parent, value, onChange, width)
    local current=value or ""
    local button,capture
    local function stop()
        button:EnableKeyboard(false)
        button:UnregisterEvent("PLAYER_REGEN_DISABLED")
        button:SetScript("OnKeyDown",nil)
        button:SetText("Клавиша "..current)
        if capture then capture:Hide() end
        if UI.cancelCapture==stop then UI.cancelCapture=nil end
    end
    local function captured(key)
        if key=="ESCAPE" then stop();return end
        if key=="LSHIFT" or key=="RSHIFT" or key=="LCTRL" or key=="RCTRL" or key=="LALT" or key=="RALT" or key=="SHIFT" or key=="CTRL" or key=="ALT" or key=="UNKNOWN" then return end
        if key=="ENTER" or key=="NUMPADENTER" or key=="PRINTSCREEN" then return end
        local prefix=(IsAltKeyDown() and "ALT-" or "")..(IsControlKeyDown() and "CTRL-" or "")..(IsShiftKeyDown() and "SHIFT-" or "")
        current=prefix..key
        stop()
        if onChange then onChange(current) end
    end
    button=UI.Button(parent,{label="Клавиша "..current,width=width or 240,onClick=function()
        if InCombatLockdown() then return end
        if UI.cancelCapture then UI.cancelCapture() end
        UI.cancelCapture=stop
        button:SetText("Нажмите клавишу")
        button:EnableKeyboard(true)
        button:RegisterEvent("PLAYER_REGEN_DISABLED")
        button:SetScript("OnKeyDown",function(_,key) captured(key) end)
        capture:Show()
    end})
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
    button.SetValue=function(_,key) current=key or "";stop() end
    button.GetValue=function() return current end
    button.CancelCapture=stop
    button:SetScript("OnEvent",stop)
    button:HookScript("OnHide",stop)
    button:EnableKeyboard(false)
    return button
end
function UI.Tooltip(target,title,text)
    target:HookScript("OnEnter",function(self)
        local anchor=((self:GetRight() or 0)+220>UIParent:GetWidth()) and "ANCHOR_LEFT" or "ANCHOR_RIGHT"
        GameTooltip:SetOwner(self,anchor)
        GameTooltip:SetText(title,1,0.82,0)
        if text then GameTooltip:AddLine(text,1,1,1,true) end
        GameTooltip:Show()
    end)
    target:HookScript("OnLeave",function() GameTooltip:Hide() end)
    target:HookScript("OnHide",function() GameTooltip:Hide() end)
end
function UI.Dialog(name, title, width, height)
    local f = UI.Frame("Frame", name, UIParent)
    f:SetSize(width or 460, height or 500)
    f:SetPoint("CENTER")
    f:SetFrameStrata("DIALOG")
    f:SetMovable(true)
    f:SetClampedToScreen(true)
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)
    f:SetScript("OnHide", UI.CloseAllMenus)
    if UI.IsNative() then
        f:SetBackdrop({bgFile="Interface\\DialogFrame\\UI-DialogBox-Background", edgeFile="Interface\\DialogFrame\\UI-DialogBox-Border", tile=true,tileSize=32,edgeSize=32,insets={left=11,right=12,top=12,bottom=11}})
    else
        local p=UI.Pal()
        UI.DrawRoundedBox(f,10,p.bgDialog,p.bdStrong)
    end
    local label=UI.Label(f,title,16,nil,"GameFontNormalLarge")
    label:SetPoint("TOPLEFT",60,-20)
    if UI.hasMedia then
        local logo=f:CreateTexture(nil,"ARTWORK")
        logo:SetSize(28,28)
        logo:SetPoint("TOPLEFT",22,-14)
        logo:SetTexture(UI.MEDIA.."Kikita-logo")
    end
    local close=UI.CloseButton(f,function() f:Hide() end)
    close:SetPoint("TOPRIGHT",-8,-8)
    if name then table.insert(UISpecialFrames,name) end
    f:Hide()
    return f
end
