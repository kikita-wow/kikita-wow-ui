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
-- =============================================================================
--  Универсальный декоратор бейджика (без тени, строго по центру)
-- =============================================================================
local function UI_WithBadge(target, count, variant)
    local badge = UI.Frame("Frame", nil, target)
    badge:SetSize(18, 18)
    badge:SetPoint("TOPRIGHT", target, "TOPRIGHT", 6, 6)
    badge:SetFrameLevel(target:GetFrameLevel() + 5)

    local bg = badge:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetTexture(IsNative() and "Interface\\Buttons\\WHITE8X8" or (MEDIA .. "circle"))

    local col
    if variant == "ok" then
        col = { 0.13, 0.72, 0.35, 1 }
    elseif variant == "warn" then
        col = { 0.96, 0.62, 0.04, 1 }
    elseif variant == "danger" then
        col = { 0.90, 0.24, 0.24, 1 }
    else
        col = IsNative() and { 0.85, 0.16, 0.16, 1 } or Pal().accent
    end
    bg:SetVertexColor(col[1], col[2], col[3], 1)

    local txt = badge:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    txt:SetShadowOffset(0, 0)
    txt:SetSize(18, 18)
    txt:SetJustifyH("CENTER")
    txt:SetJustifyV("MIDDLE")
    txt:SetPoint("CENTER", badge, "CENTER", 0, 0)
    txt:SetText(tostring(count))
    if variant == "warn" then
        txt:SetTextColor(0.08, 0.08, 0.08, 1)
    else
        txt:SetTextColor(1, 1, 1, 1)
    end
    badge.text=txt
    badge.SetCount=function(self,n)
        txt:SetText(tostring(n or 0))
        if n and n>0 then self:Show() else self:Hide() end
    end
    badge:SetCount(count)
    return badge
end

-- =============================================================================
--  Глобальные закрывашки выпадающих меню
-- =============================================================================
State.activePopover = nil
State.activeEditBox = nil

local function ClearAllFocus()
    if State.activeEditBox then
        local eb = State.activeEditBox
        State.activeEditBox = nil
        if eb.ClearFocus then eb:ClearFocus() end
    end
end

local function CloseAllMenus()
    if State.activePopover then
        State.activePopover:Hide()
        State.activePopover = nil
    end
    if CloseDropDownMenus then
        CloseDropDownMenus()
    end
    ClearAllFocus()
end

-- =============================================================================
--  Фабрика UI (Blizzard Native / Kikita Dark / Kikita Light)
-- =============================================================================
local Rebuild -- forward

local function UI_Divider(parent, width)
    local div = parent:CreateTexture(nil, "ARTWORK")
    div:SetSize(width, 1)
    SetSolid(div, IsNative() and { 0.32, 0.32, 0.32, 0.7 } or Pal().bdSubtle)
    return div
end

local function UI_Pill(parent, text, variant)
    local native = IsNative()
    local p = native and nil or Pal()
    local fill, bd, txtCol
    if variant == "ok" then
        fill = native and { 0.08, 0.35, 0.16, 0.9 } or p.okSoft
        bd   = native and { 0.15, 0.65, 0.30, 1 } or p.ok
        txtCol = native and { 0.85, 1, 0.85 } or p.textMain
    elseif variant == "warn" then
        fill = native and { 0.42, 0.28, 0.05, 0.9 } or p.warnSoft
        bd   = native and { 0.90, 0.62, 0.12, 1 } or p.warn
        txtCol = native and { 1, 0.92, 0.7 } or p.textMain
    elseif variant == "danger" then
        fill = native and { 0.42, 0.08, 0.08, 0.9 } or p.dangerSoft
        bd   = native and { 0.88, 0.25, 0.25, 1 } or p.danger
        txtCol = native and { 1, 0.82, 0.82 } or p.textMain
    else
        fill = native and { 0.10, 0.22, 0.42, 0.9 } or p.accentSoft
        bd   = native and { 0.32, 0.58, 0.95, 1 } or p.accentBd
        txtCol = native and { 0.85, 0.93, 1 } or p.textMain
    end

    local fs = MakeLabel(parent, text, 11, txtCol, "GameFontHighlightSmall")
    fs:SetShadowOffset(0, 0)
    local w = math.max(58, fs:GetStringWidth() + 18)
    fs:Hide()

    local pill = UI.Frame("Frame", nil, parent)
    pill:SetSize(w, 22)
    DrawRoundedBox(pill, 9, fill, bd)
    local lbl = MakeLabel(pill, text, 11, txtCol, "GameFontHighlightSmall")
    lbl:SetShadowOffset(0, 0)
    lbl:SetPoint("CENTER", 0, 0)
    return pill
end

local function UI_Alert(parent, width, text, variant)
    local native = IsNative()
    local p = native and nil or Pal()
    local box = UI.Frame("Frame", nil, parent)
    box:SetSize(width, 28)

    local fill, bd, txtCol
    if variant == "ok" then
        fill = native and { 0.08, 0.35, 0.16, 0.85 } or p.okSoft
        bd   = native and { 0.16, 0.65, 0.30, 0.95 } or p.ok
    elseif variant == "danger" then
        fill = native and { 0.40, 0.09, 0.09, 0.88 } or p.dangerSoft
        bd   = native and { 0.88, 0.26, 0.26, 0.95 } or p.danger
    else
        fill = native and { 0.40, 0.26, 0.05, 0.88 } or p.warnSoft
        bd   = native and { 0.92, 0.60, 0.10, 0.95 } or p.warn
    end
    txtCol = native and { 1, 1, 1 } or p.textMain

    if native then
        box:SetBackdrop({
            bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
            edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
            tile = true, tileSize = 16, edgeSize = 10,
            insets = { left = 2, right = 2, top = 2, bottom = 2 },
        })
        box:SetBackdropColor(fill[1], fill[2], fill[3], fill[4])
        box:SetBackdropBorderColor(bd[1], bd[2], bd[3], bd[4])
    else
        DrawRoundedBox(box, 6, fill, bd)
    end
    local at = MakeLabel(box, text, 11, txtCol, "GameFontHighlightSmall")
    at:SetShadowOffset(0, 0)
    at:SetPoint("LEFT", 10, 0)
    return box
end

local function UI_CloseButton(parent, onClick)
    if IsNative() then
        local cb = UI.Frame("Button", nil, parent, "UIPanelCloseButton")
        cb:SetSize(32, 32)
        if onClick then cb:SetScript("OnClick", onClick) end
        return cb
    else
        local p = Pal()
        local btn = UI.Frame("Button", nil, parent)
        btn:SetSize(CtrlH(), CtrlH())
        DrawRoundedBox(btn, 7, p.bgElevated, p.bdStrong)
        local ic = btn:CreateTexture(nil, "ARTWORK")
        ic:SetSize(12, 12)
        ic:SetPoint("CENTER", 0, 0)
        ic:SetTexture(MEDIA .. "close_x")
        ic:SetVertexColor(p.textMain[1], p.textMain[2], p.textMain[3], 1)
        btn:SetScript("OnEnter", function(self) SetBoxBorder(self, p.accentBd); SetBoxFill(self, p.bgPanel) end)
        btn:SetScript("OnLeave", function(self) SetBoxBorder(self, p.bdStrong); SetBoxFill(self, p.bgElevated); ic:SetPoint("CENTER", 0, 0) end)
        btn:SetScript("OnMouseDown", function(self) SetBoxFill(self, p.bgInput); ic:SetPoint("CENTER", 0, -1) end)
        btn:SetScript("OnMouseUp", function(self) SetBoxFill(self, p.bgPanel); ic:SetPoint("CENTER", 0, 0) end)
        if onClick then btn:SetScript("OnClick", onClick) end
        return btn
    end
end

local function UI_Button(parent, opts)
    local h = opts.height or CtrlH(opts.size)
    local w = opts.width or (opts.iconOnly and h or 120)
    local btn

    if IsNative() then
        btn = UI.Frame("Button", nil, parent, "UIPanelButtonTemplate")
        local bh = opts.iconOnly and math.max(22, h) or math.max(22, h - 6)
        btn:SetSize(w, bh)
        if opts.iconOnly and opts.iconTex then
            btn:SetText("")
            local ic = btn:CreateTexture(nil, "ARTWORK")
            ic:SetSize(math.max(12, math.floor(bh * 0.52)), math.max(12, math.floor(bh * 0.52)))
            ic:SetPoint("CENTER", 0, 0)
            ic:SetTexture(opts.iconTex)
        elseif opts.iconTex and opts.label and opts.label ~= "" then
            btn:SetText("")
            local icSize = 13
            local gap = 6
            local fs = btn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            fs:SetText(opts.label)
            local totalW = icSize + gap + (fs:GetStringWidth() or 0)
            local ic = btn:CreateTexture(nil, "ARTWORK")
            ic:SetSize(icSize, icSize)
            ic:SetPoint("CENTER", btn, "CENTER", -totalW / 2 + icSize / 2, 0)
            ic:SetTexture(opts.iconTex)
            ic:SetVertexColor(1, 0.82, 0, 1)
            fs:SetPoint("LEFT", ic, "RIGHT", gap, 0)
            btn:SetScript("OnEnter", function()
                fs:SetTextColor(1, 1, 1, 1)
                ic:SetVertexColor(1, 1, 1, 1)
            end)
            btn:SetScript("OnLeave", function()
                fs:SetTextColor(1, 0.82, 0, 1)
                ic:SetVertexColor(1, 0.82, 0, 1)
            end)
        else
            btn:SetText(opts.label or "")
        end
        if opts.disabled then btn:Disable() end
    else
        local p = Pal()
        btn = UI.Frame("Button", nil, parent)
        btn:SetSize(w, h)
        local fill, bd, txtCol = p.bgElevated, p.bdStrong, p.textMain
        if opts.variant == "primary" then
            fill, bd, txtCol = p.accent, p.accent, { 1, 1, 1 }
        elseif opts.variant == "danger" then
            fill, bd, txtCol = p.dangerSoft, p.danger, p.textMain
        elseif opts.variant == "ghost" then
            fill, bd, txtCol = { 0, 0, 0, 0 }, nil, p.accentBd
        end
        DrawRoundedBox(btn, 7, fill, bd)

        if opts.iconOnly and opts.iconTex then
            local ic = btn:CreateTexture(nil, "ARTWORK")
            ic:SetSize(14, 14)
            ic:SetPoint("CENTER", 0, 0)
            ic:SetTexture(opts.iconTex)
            ic:SetVertexColor(txtCol[1], txtCol[2], txtCol[3], 1)
        elseif opts.iconTex and opts.label and opts.label ~= "" then
            local icSize = 13
            local gap = 6
            local fs = MakeLabel(btn, opts.label, (opts.size == "sm") and 11 or 12, txtCol, "GameFontHighlightSmall")
            btn:SetFontString(fs)
            fs:SetShadowOffset(0, 0)
            local totalW = icSize + gap + (fs:GetStringWidth() or 0)
            local ic = btn:CreateTexture(nil, "ARTWORK")
            ic:SetSize(icSize, icSize)
            ic:SetPoint("CENTER", btn, "CENTER", -totalW / 2 + icSize / 2, 0)
            ic:SetTexture(opts.iconTex)
            ic:SetVertexColor(txtCol[1], txtCol[2], txtCol[3], 1)
            fs:SetPoint("LEFT", ic, "RIGHT", gap, 0)
        else
            local fs = MakeLabel(btn, opts.label or "", (opts.size == "sm") and 11 or 12, txtCol, "GameFontHighlightSmall")
            btn:SetFontString(fs)
            fs:SetShadowOffset(0, 0)
            fs:SetPoint("CENTER", 0, 0)
        end

        if opts.disabled then
            btn:Disable()
            btn:SetAlpha(0.45)
        else
            btn:SetScript("OnEnter", function(self)
                if opts.variant == "ghost" then
                    SetBoxFill(self, p.bgElevated)
                elseif opts.variant == "danger" then
                    SetBoxFill(self, p.danger)
                    SetBoxBorder(self, p.danger)
                elseif opts.variant == "primary" then
                    SetBoxBorder(self, { 0.65, 0.80, 1.0, 1.0 })
                    self:SetAlpha(0.94)
                else
                    SetBoxBorder(self, p.accentBd)
                    SetBoxFill(self, p.bgPanel)
                end
            end)
            btn:SetScript("OnLeave", function(self)
                self:SetAlpha(1.0)
                if opts.variant == "ghost" then
                    SetBoxFill(self, { 0, 0, 0, 0 })
                else
                    SetBoxFill(self, fill)
                    if bd then SetBoxBorder(self, bd) end
                end
            end)
            btn:SetScript("OnMouseDown", function(self)
                self:SetAlpha(0.76)
                if opts.variant == "danger" then
                    SetBoxFill(self, p.danger)
                elseif opts.variant ~= "primary" and opts.variant ~= "ghost" then
                    SetBoxFill(self, p.bgInput)
                end
            end)
            btn:SetScript("OnMouseUp", function(self)
                self:SetAlpha(0.94)
                if opts.variant == "danger" then
                    SetBoxFill(self, p.danger)
                elseif opts.variant ~= "primary" and opts.variant ~= "ghost" then
                    SetBoxFill(self, p.bgPanel)
                end
            end)
        end
    end

    btn:SetScript("OnClick", function(self, button)
        CloseAllMenus()
        if opts.onClick then opts.onClick(self, button) end
    end)
    if opts.badge and opts.badge > 0 then
        UI_WithBadge(btn, opts.badge, opts.badgeVariant)
    end
    return btn
end

function UI.Segmented(parent,options,value,onChange,width)
    local f=UI.Frame("Frame",nil,parent)
    local gap=4
    width=width or 360
    f:SetSize(width,UI.CtrlH())
    local buttons={}
    local selected=value
    local function sync()
        for i,item in ipairs(options) do
            local active=item[1]==selected
            if active then buttons[i]:LockHighlight() else buttons[i]:UnlockHighlight() end
            if not UI.IsNative() then
                local p=UI.Pal()
                UI.SetBoxFill(buttons[i],active and p.accentSoft or p.bgInput)
                UI.SetBoxBorder(buttons[i],active and p.accentBd or p.bdSubtle)
            end
        end
    end
    for i,item in ipairs(options) do
        local key=item[1]
        local b=UI.Button(f,{label=item[2],width=(width-gap*(#options-1))/#options,onClick=function()
            selected=key
            sync()
            if onChange then onChange(key) end
        end})
        b:SetPoint("LEFT",(i-1)*(width+gap)/#options,0)
        buttons[i]=b
        b:HookScript("OnLeave",sync)
        b:HookScript("OnMouseUp",sync)
    end
    f.SetValue=function(_,v) selected=v;sync() end
    f.GetValue=function() return selected end
    sync()
    return f
end
UI.UI_Segmented=UI.Segmented


UI.UI_WithBadge = UI_WithBadge
UI.ClearAllFocus = ClearAllFocus
UI.CloseAllMenus = CloseAllMenus
UI.UI_Divider = UI_Divider
UI.UI_Pill = UI_Pill
UI.UI_Alert = UI_Alert
UI.UI_CloseButton = UI_CloseButton
UI.UI_Button = UI_Button
UI.UI_Segmented = UI.Segmented
