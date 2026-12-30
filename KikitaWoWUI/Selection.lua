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
local UI_Input = UI.UI_Input
local UI_TextArea = UI.UI_TextArea
local function UI_Check(parent, label, checked, onChange)
    local native = IsNative()
    local row = UI.Frame("Frame", nil, parent)
    row:SetSize(300, 24)
    if native then
        local cb = UI.Frame("CheckButton", nil, row, "UICheckButtonTemplate")
        cb:SetSize(24, 24)
        cb:SetPoint("LEFT", 0, 0)
        cb:SetChecked(checked)
        row.SetChecked=function(_,value) cb:SetChecked(value and true or false) end
        row.GetChecked=function() return cb:GetChecked() and true or false end
        cb:SetScript("OnClick", function(self)
            CloseAllMenus()
            if onChange then onChange(self:GetChecked() and true or false) end
        end)
        local fs = MakeLabel(row, label, 12, { 1, 1, 1 }, "GameFontHighlightSmall")
        fs:SetPoint("LEFT", cb, "RIGHT", 6, 0)
        cb:SetHitRectInsets(0, -math.max(120, fs:GetStringWidth() + 14), 0, 0)
    else
        local p = Pal()
        local isChecked = checked and true or false
        local btn = UI.Frame("Button", nil, row)
        btn:SetSize(18, 18)
        btn:SetPoint("LEFT", 2, 0)

        local checkTex = btn:CreateTexture(nil, "OVERLAY")
        checkTex:SetSize(16, 16)
        checkTex:SetPoint("CENTER", 0, 0)
        checkTex:SetTexture("Interface\\Buttons\\UI-CheckBox-Check")
        checkTex:SetDesaturated(true)
        checkTex:SetVertexColor(1, 1, 1, 1)

        local function syncCheck()
            if isChecked then
                DrawRoundedBox(btn, 5, p.accent, p.accent)
                checkTex:Show()
            else
                DrawRoundedBox(btn, 5, p.bgInput, p.bdStrong)
                checkTex:Hide()
            end
        end
        syncCheck()

        row.SetChecked=function(_,value) isChecked=value and true or false;syncCheck() end
        row.GetChecked=function() return isChecked end

        local fs = MakeLabel(row, label, 12, p.textMain, "GameFontHighlightSmall")
        fs:SetShadowOffset(0, 0)
        fs:SetPoint("LEFT", btn, "RIGHT", 8, 0)
        btn:SetHitRectInsets(0, -math.max(120, fs:GetStringWidth() + 16), -3, -3)

        btn:SetScript("OnEnter", function(self)
            if isChecked then
                self:SetAlpha(0.90)
                SetBoxBorder(self, p.accentBd)
            else
                SetBoxBorder(self, p.accentBd)
                SetBoxFill(self, p.bgElevated)
            end
        end)
        btn:SetScript("OnLeave", function(self)
            self:SetAlpha(1.0)
            syncCheck()
        end)
        btn:SetScript("OnMouseDown", function(self)
            self:SetAlpha(0.76)
        end)
        btn:SetScript("OnMouseUp", function(self)
            self:SetAlpha(0.92)
        end)
        btn:SetScript("OnClick", function()
            CloseAllMenus()
            isChecked = not isChecked
            syncCheck()
            if onChange then onChange(isChecked) end
        end)
    end
    return row
end

-- Единая геометрия для ОБЫЧНОГО ползунка (теперь отлично хватается и с заливкой слева!)
local function UI_Slider(parent, width, label, minV, maxV, step, value, onChange)
    local wrap = UI.Frame("Frame", nil, parent)
    wrap:SetSize(width, 46)
    local native = IsNative()
    local p = native and nil or Pal()

    local lbl = MakeLabel(wrap, label, 12, native and { 1, 0.82, 0 } or p.textMain, "GameFontHighlightSmall")
    lbl:SetPoint("TOPLEFT", 0, 0)
    local valText = MakeLabel(wrap, tostring(value), 12, native and { 1, 1, 1 } or p.textMain, "GameFontHighlightSmall")
    valText:SetPoint("TOPRIGHT", 0, 0)

    local bar = UI.Frame("Frame", nil, wrap)
    bar:SetSize(width, 24)
    bar:SetPoint("BOTTOMLEFT", 0, 0)

    local fill = bar:CreateTexture(nil, "BORDER")
    if native then
        bar:SetBackdrop({
            bgFile = "Interface\\Buttons\\UI-SliderBar-Background",
            edgeFile = "Interface\\Buttons\\UI-SliderBar-Border",
            tile = true, tileSize = 8, edgeSize = 8,
            insets = { left = 3, right = 3, top = 7, bottom = 7 },
        })
        fill:SetHeight(4)
        SetSolid(fill, { 0.85, 0.68, 0.12, 0.9 })
    else
        local track = bar:CreateTexture(nil, "BACKGROUND")
        track:SetHeight(5)
        track:SetPoint("LEFT", 0, 0)
        track:SetPoint("RIGHT", 0, 0)
        SetSolid(track, p.bdSubtle)
        fill:SetHeight(5)
        SetSolid(fill, p.accent)
    end

    local thumbSize = native and 24 or 16
    local thumb = UI.Frame("Button", nil, bar)
    thumb:SetSize(thumbSize, thumbSize)
    local tTex = thumb:CreateTexture(nil, "OVERLAY")
    tTex:SetAllPoints()
    if native then
        tTex:SetTexture("Interface\\Buttons\\UI-SliderBar-Button-Horizontal")
    else
        tTex:SetTexture(MEDIA .. "circle")
        tTex:SetVertexColor(p.accent[1], p.accent[2], p.accent[3], 1)
    end

    local cur = value
    local function sync()
        local usable = width - thumbSize
        local x = ((cur - minV) / (maxV - minV)) * usable
        thumb:ClearAllPoints()
        thumb:SetPoint("LEFT", bar, "LEFT", x, 0)
        fill:ClearAllPoints()
        fill:SetPoint("LEFT", bar, "LEFT", 4, 0)
        fill:SetWidth(math.max(1, x + thumbSize / 2 - 4))
        valText:SetText(tostring(cur))
    end

    local function updateFromCursor()
        local cx = GetCursorPosition() / bar:GetEffectiveScale()
        local left = bar:GetLeft()
        local pct = math.max(0, math.min(1, (cx - left - thumbSize / 2) / (width - thumbSize)))
        local v = math.floor((minV + pct * (maxV - minV)) / step + 0.5) * step
        v = math.max(minV, math.min(maxV, v))
        if v ~= cur then
            cur = v
            sync()
            if onChange then onChange(cur) end
        end
    end

    thumb:SetScript("OnMouseDown", function(self) self:SetScript("OnUpdate", updateFromCursor) end)
    thumb:SetScript("OnMouseUp", function(self) self:SetScript("OnUpdate", nil) end)
    thumb:HookScript("OnHide",function(self) self:SetScript("OnUpdate",nil) end)
    bar:EnableMouse(true)
    bar:SetScript("OnMouseDown", function() updateFromCursor() end)
    sync()
    wrap.SetValue=function(_,v) cur=math.max(minV,math.min(maxV,v));sync() end
    wrap.GetValue=function() return cur end
    return wrap
end

-- Двойной RangeSlider — идентичная геометрия и размер бегунков с UI_Slider!
local function UI_RangeSlider(parent, width, label, minV, maxV, lo, hi, onChange)
    local wrap = UI.Frame("Frame", nil, parent)
    wrap:SetSize(width, 46)
    local native = IsNative()
    local p = native and nil or Pal()

    local lbl = MakeLabel(wrap, label, 12, native and { 1, 0.82, 0 } or p.textMain, "GameFontHighlightSmall")
    lbl:SetPoint("TOPLEFT", 0, 0)
    local valText = MakeLabel(wrap, tostring(lo) .. "-" .. tostring(hi), 12, native and { 1, 1, 1 } or p.textMain, "GameFontHighlightSmall")
    valText:SetPoint("TOPRIGHT", 0, 0)

    local bar = UI.Frame("Frame", nil, wrap)
    bar:SetSize(width, 24)
    bar:SetPoint("BOTTOMLEFT", 0, 0)

    local fill = bar:CreateTexture(nil, "BORDER")
    if native then
        bar:SetBackdrop({
            bgFile = "Interface\\Buttons\\UI-SliderBar-Background",
            edgeFile = "Interface\\Buttons\\UI-SliderBar-Border",
            tile = true, tileSize = 8, edgeSize = 8,
            insets = { left = 3, right = 3, top = 7, bottom = 7 },
        })
        fill:SetHeight(4)
        SetSolid(fill, { 0.85, 0.68, 0.12, 0.9 })
    else
        local track = bar:CreateTexture(nil, "BACKGROUND")
        track:SetHeight(5)
        track:SetPoint("LEFT", 0, 0)
        track:SetPoint("RIGHT", 0, 0)
        SetSolid(track, p.bdSubtle)
        fill:SetHeight(5)
        SetSolid(fill, p.accent)
    end

    local thumbSize = native and 24 or 16
    local function makeThumb()
        local t = UI.Frame("Button", nil, bar)
        t:SetSize(thumbSize, thumbSize)
        local tex = t:CreateTexture(nil, "OVERLAY")
        tex:SetAllPoints()
        if native then
            tex:SetTexture("Interface\\Buttons\\UI-SliderBar-Button-Horizontal")
        else
            tex:SetTexture(MEDIA .. "circle")
            tex:SetVertexColor(p.accent[1], p.accent[2], p.accent[3], 1)
        end
        return t
    end

    local thumbLo = makeThumb()
    local thumbHi = makeThumb()
    local curLo, curHi = lo, hi

    local function sync()
        local usable = width - thumbSize
        local x1 = ((curLo - minV) / (maxV - minV)) * usable
        local x2 = ((curHi - minV) / (maxV - minV)) * usable
        thumbLo:ClearAllPoints(); thumbLo:SetPoint("LEFT", bar, "LEFT", x1, 0)
        thumbHi:ClearAllPoints(); thumbHi:SetPoint("LEFT", bar, "LEFT", x2, 0)
        fill:ClearAllPoints()
        fill:SetPoint("LEFT", bar, "LEFT", x1 + thumbSize / 2, 0)
        fill:SetWidth(math.max(1, x2 - x1))
        valText:SetText(tostring(curLo) .. "-" .. tostring(curHi))
    end

    local function bindDrag(thumb, isLo)
        thumb:SetScript("OnMouseDown", function(self)
            self:SetScript("OnUpdate", function()
                local cx = GetCursorPosition() / bar:GetEffectiveScale()
                local left = bar:GetLeft()
                local pct = math.max(0, math.min(1, (cx - left - thumbSize / 2) / (width - thumbSize)))
                local v = math.floor(minV + pct * (maxV - minV) + 0.5)
                if isLo then curLo = math.min(v, curHi) else curHi = math.max(v, curLo) end
                sync()
                if onChange then onChange(curLo, curHi) end
            end)
        end)
        thumb:SetScript("OnMouseUp", function(self) self:SetScript("OnUpdate", nil) end)
        thumb:HookScript("OnHide",function(self) self:SetScript("OnUpdate",nil) end)
    end
    bindDrag(thumbLo, true)
    bindDrag(thumbHi, false)
    sync()
    wrap.SetValues=function(_,a,b)
        curLo=math.max(minV,math.min(maxV,a))
        curHi=math.max(curLo,math.min(maxV,b))
        sync()
    end
    wrap.GetValues=function() return curLo,curHi end
    return wrap
end

-- Селектор с каскадным подменю и автопереворотом
UI.UI_Check = UI_Check
UI.UI_Slider = UI_Slider
UI.UI_RangeSlider = UI_RangeSlider
