local UI = KikitaUI
local ADDON = UI.ADDON
local MEDIA = UI.MEDIA
local WHITE = UI.WHITE
local NextName = UI.NextName
local State = UI.State
local SIZE = UI.SIZE
local DENSITY = UI.DENSITY
local CurDensity = UI.CurDensity
local CtrlSizeKey = UI.CtrlSizeKey
local CtrlH = UI.CtrlH
local Sp = UI.Sp
local SPACE = UI.SPACE
local PALETTES = UI.PALETTES
local ZONE_TREE = UI.ZONE_TREE
local IsNative = UI.IsNative
local Pal = UI.Pal
local SetSolid = UI.SetSolid
local DrawRoundedBox = UI.DrawRoundedBox
local SetBoxBorder = UI.SetBoxBorder
local SetBoxFill = UI.SetBoxFill
local DrawVPill = UI.DrawVPill
local MakeLabel = UI.MakeLabel
local UI_WithBadge = UI.UI_WithBadge
local ClearAllFocus = UI.ClearAllFocus
local CloseAllMenus = UI.CloseAllMenus
local UI_Divider = UI.UI_Divider
local UI_Pill = UI.UI_Pill
local UI_Alert = UI.UI_Alert
local UI_CloseButton = UI.UI_CloseButton
local UI_Button = UI.UI_Button
local UI_Segmented = UI.UI_Segmented
local function UI_Input(parent, width, text, onTextChanged, isNum, size)
    local h = CtrlH(size)
    if IsNative() then
        local eb = UI.Frame("EditBox", NextName("Edit"), parent, "InputBoxTemplate")
        eb:SetSize(width, math.max(20, h - 8))
        eb:SetAutoFocus(false)
        eb:SetTextInsets(6, 6, 0, 0)
        if isNum then eb:SetNumeric(true); eb:SetJustifyH("CENTER") end
        eb:SetText(text or "")
        eb:SetScript("OnEditFocusGained", function(self) State.activeEditBox = self end)
        eb:SetScript("OnEditFocusLost", function(self) if State.activeEditBox == self then State.activeEditBox = nil end end)
        eb:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
        eb:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
        if onTextChanged then
            eb:SetScript("OnTextChanged", function(self, user)
                if user then onTextChanged(self:GetText()) end
            end)
        end
        eb.editBox=eb
        return eb
    else
        local p = Pal()
        local wrap = UI.Frame("Frame", nil, parent)
        wrap:SetSize(width, h)
        DrawRoundedBox(wrap, 7, p.bgInput, p.bdStrong)
        local eb = UI.Frame("EditBox", nil, wrap)
        eb:SetPoint("TOPLEFT", 9, -4)
        eb:SetPoint("BOTTOMRIGHT", -9, 4)
        eb:SetFontObject("GameFontHighlightSmall")
        eb:SetShadowOffset(0, 0)
        eb:SetTextColor(p.textMain[1], p.textMain[2], p.textMain[3], 1)
        eb:SetAutoFocus(false)
        if isNum then eb:SetNumeric(true); eb:SetJustifyH("CENTER") end
        eb:SetText(text or "")
        eb:SetScript("OnEditFocusGained", function(self) State.activeEditBox = self; SetBoxBorder(wrap, p.accentBd) end)
        eb:SetScript("OnEditFocusLost", function(self) if State.activeEditBox == self then State.activeEditBox = nil end; SetBoxBorder(wrap, p.bdStrong) end)
        eb:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
        eb:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
        if onTextChanged then
            eb:SetScript("OnTextChanged", function(self, user)
                if user then onTextChanged(self:GetText()) end
            end)
        end
        wrap.editBox=eb
        for _,method in ipairs({"SetText","GetText","ClearFocus","SetFocus","SetMaxLetters","SetNumeric","HighlightText"}) do
            local name=method
            wrap[name]=function(_,...) return eb[name](eb,...) end
        end
        wrap:HookScript("OnHide",function() eb:ClearFocus() end)
        return wrap
    end
end

-- Прокручиваемый TextArea с авто-расширением до maxHeight и авто-скрытием скроллбара
local function UI_TextArea(parent, width, minHeight, maxHeight, text, onTextChanged)
    local native = IsNative()
    local p = native and nil or Pal()
    local box = UI.Frame("Frame", nil, parent)
    box:SetSize(width, minHeight)
    if native then
        box:SetBackdrop({
            bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
            edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
            tile = true, tileSize = 16, edgeSize = 12,
            insets = { left = 3, right = 3, top = 3, bottom = 3 },
        })
        box:SetBackdropColor(0.05, 0.05, 0.05, 0.92)
    else
        DrawRoundedBox(box, 7, p.bgInput, p.bdStrong)
    end

    local sf = UI.Frame("ScrollFrame", NextName("TextScroll"), box, "UIPanelScrollFrameTemplate")
    sf:SetPoint("TOPLEFT", 8, -7)
    sf:SetPoint("BOTTOMRIGHT", -8, 7)

    local nativeSB = _G[sf:GetName() .. "ScrollBar"]
    local nativeUp = _G[sf:GetName() .. "ScrollBarScrollUpButton"]
    local nativeDn = _G[sf:GetName() .. "ScrollBarScrollDownButton"]
    if nativeSB then
        nativeSB:Hide()
        nativeSB:SetScript("OnValueChanged", function(self, value)
            sf:SetVerticalScroll(value or 0)
        end)
    end

    -- Кастомный плоский скроллбар для Kikita Dark / Light
    local taTrack = UI.Frame("Frame", nil, box)
    taTrack:SetWidth(6)
    taTrack:SetPoint("TOPRIGHT", -7, -7)
    taTrack:SetPoint("BOTTOMRIGHT", -7, 7)
    local taThumb = UI.Frame("Frame", nil, taTrack)
    taThumb:SetWidth(6)
    taThumb:SetHeight(24)
    if not native then
        DrawVPill(taTrack, p.bdSubtle, "BORDER")
        DrawVPill(taThumb, p.bdStrong, "ARTWORK")
    end
    taTrack:Hide()

    local eb = UI.Frame("EditBox", nil, sf)
    eb:SetMultiLine(true)
    eb:SetAutoFocus(false)
    eb:SetWidth(width - 20)
    eb:SetFontObject("GameFontHighlightSmall")
    if not native then
        eb:SetShadowOffset(0, 0)
        eb:SetTextColor(p.textMain[1], p.textMain[2], p.textMain[3], 1)
    end
    eb:SetText(text or "")

    local function updateNativeArrows(cur, maxS)
        if not nativeUp or not nativeDn then return end
        if cur <= 0.5 then nativeUp:Disable() else nativeUp:Enable() end
        if cur >= maxS - 0.5 then nativeDn:Disable() else nativeDn:Enable() end
    end

    local function syncScroll()
        local maxS = sf:GetVerticalScrollRange() or 0
        local cur = sf:GetVerticalScroll() or 0
        if cur > maxS then cur = maxS; sf:SetVerticalScroll(cur) end
        if maxS <= 1 then
            sf:EnableMouseWheel(false)
            if nativeSB then
                nativeSB:SetMinMaxValues(0, 0)
                nativeSB:SetValue(0)
                nativeSB:Hide()
            end
            taTrack:Hide()
            sf:SetPoint("BOTTOMRIGHT", -8, 7)
            eb:SetWidth(width - 20)
            sf:SetVerticalScroll(0)
        elseif native then
            sf:EnableMouseWheel(true)
            taTrack:Hide()
            sf:SetPoint("BOTTOMRIGHT", -28, 7)
            eb:SetWidth(width - 40)
            if nativeSB then
                nativeSB:SetMinMaxValues(0, maxS)
                nativeSB:SetValueStep(14)
                nativeSB:SetValue(cur)
                nativeSB:Show()
                updateNativeArrows(cur, maxS)
            end
        else
            sf:EnableMouseWheel(true)
            if nativeSB then nativeSB:Hide() end
            sf:SetPoint("BOTTOMRIGHT", -20, 7)
            eb:SetWidth(width - 32)
            taTrack:Show()
            local trackH = taTrack:GetHeight() or 40
            local viewH = sf:GetHeight() or 40
            local totalH = viewH + maxS
            local thumbH = math.max(18, math.floor(trackH * (viewH / totalH)))
            taThumb:SetHeight(thumbH)
            local pct = math.max(0, math.min(1, cur / maxS))
            taThumb:ClearAllPoints()
            taThumb:SetPoint("TOP", taTrack, "TOP", 0, -math.floor((trackH - thumbH) * pct))
        end
    end

    if nativeUp then
        nativeUp:SetScript("OnClick", function()
            local cur = sf:GetVerticalScroll() or 0
            local maxS = sf:GetVerticalScrollRange() or 0
            local nextS = math.max(0, cur - 14)
            sf:SetVerticalScroll(nextS)
            if nativeSB then nativeSB:SetValue(nextS) end
            updateNativeArrows(nextS, maxS)
        end)
    end
    if nativeDn then
        nativeDn:SetScript("OnClick", function()
            local cur = sf:GetVerticalScroll() or 0
            local maxS = sf:GetVerticalScrollRange() or 0
            local nextS = math.min(maxS, cur + 14)
            sf:SetVerticalScroll(nextS)
            if nativeSB then nativeSB:SetValue(nextS) end
            updateNativeArrows(nextS, maxS)
        end)
    end

    local syncTimer = UI.Frame("Frame", nil, box)
    local function scheduleSync()
        syncTimer:SetScript("OnUpdate", function(self)
            self:SetScript("OnUpdate", nil)
            sf:UpdateScrollChildRect()
            syncScroll()
        end)
    end

    local function syncHeight()
        local raw = eb:GetText() or ""
        local lines = 1
        for _ in raw:gmatch("\n") do lines = lines + 1 end
        local want = math.max(minHeight, math.min(maxHeight, lines * 14 + 18))
        box:SetHeight(want)
        sf:UpdateScrollChildRect()
        syncScroll()
        scheduleSync()
    end

    sf:SetScript("OnScrollRangeChanged", function(self, xrange, yrange)
        if ScrollFrame_OnScrollRangeChanged then
            ScrollFrame_OnScrollRangeChanged(self, xrange or 0, yrange or 0)
        end
        syncScroll()
    end)
    sf:HookScript("OnVerticalScroll", function(_, offset)
        if native and nativeSB then
            nativeSB:SetValue(offset or 0)
            updateNativeArrows(offset or 0, sf:GetVerticalScrollRange() or 0)
        end
        syncScroll()
    end)
    sf:EnableMouseWheel(true)
    sf:SetScript("OnMouseWheel", function(self, delta)
        local maxS = self:GetVerticalScrollRange() or 0
        if maxS <= 1 then return end
        local cur = self:GetVerticalScroll() or 0
        local nextS = math.max(0, math.min(maxS, cur - delta * 24))
        self:SetVerticalScroll(nextS)
        if native and nativeSB then
            nativeSB:SetValue(nextS)
            updateNativeArrows(nextS, maxS)
        end
        syncScroll()
    end)

    taTrack:EnableMouse(true)
    taTrack:SetScript("OnMouseDown", function(_, button)
        if button ~= "LeftButton" then return end
        local maxS = sf:GetVerticalScrollRange() or 0
        if maxS <= 1 then return end
        local trackTop = taTrack:GetTop()
        local trackH = taTrack:GetHeight()
        local thumbH = taThumb:GetHeight()
        if not trackTop or trackH <= thumbH then return end
        local _, cy = GetCursorPosition()
        cy = cy / taTrack:GetEffectiveScale()
        local pct = math.max(0, math.min(1, (trackTop - cy - thumbH / 2) / (trackH - thumbH)))
        sf:SetVerticalScroll(pct * maxS)
        syncScroll()
    end)

    taThumb:EnableMouse(true)
    taThumb:SetScript("OnMouseDown", function(self, button)
        if button ~= "LeftButton" then return end
        local _, cy = GetCursorPosition()
        local startY = cy / taTrack:GetEffectiveScale()
        local startScroll = sf:GetVerticalScroll() or 0
        self:SetScript("OnUpdate", function()
            local maxS = sf:GetVerticalScrollRange() or 0
            local trackH = taTrack:GetHeight()
            local thumbH = taThumb:GetHeight()
            if maxS <= 1 or trackH <= thumbH then return end
            local _, nowY = GetCursorPosition()
            nowY = nowY / taTrack:GetEffectiveScale()
            local dy = startY - nowY
            local nextS = math.max(0, math.min(maxS, startScroll + (dy / (trackH - thumbH)) * maxS))
            sf:SetVerticalScroll(nextS)
            syncScroll()
        end)
    end)
    taThumb:SetScript("OnMouseUp", function(self) self:SetScript("OnUpdate", nil) end)
    taThumb:HookScript("OnHide",function(self) self:SetScript("OnUpdate",nil) end)

    eb:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    eb:SetScript("OnCursorChanged", function(_, _, cy, _, ch)
        if not cy or not ch then return end
        local cur = sf:GetVerticalScroll() or 0
        local viewH = sf:GetHeight() or 0
        local cursorTop = -cy
        local cursorBot = -cy + ch
        if cursorTop < cur then
            sf:SetVerticalScroll(math.max(0, cursorTop))
        elseif cursorBot > cur + viewH then
            sf:SetVerticalScroll(math.max(0, cursorBot - viewH))
        end
        syncScroll()
    end)
    eb:SetScript("OnTextChanged", function(self, user)
        if user and onTextChanged then onTextChanged(self:GetText()) end
        syncHeight()
    end)
    sf:SetScrollChild(eb)
    box:SetScript("OnMouseDown", function() eb:SetFocus() end)
    syncHeight()
    box.editBox = eb
    box:HookScript("OnHide",function() eb:ClearFocus();syncTimer:SetScript("OnUpdate",nil) end)
    eb:SetMaxLetters(65536)
    return box
end

UI.UI_Input = UI_Input
UI.UI_TextArea = UI_TextArea
