local wasFallback=KikitaUI and KikitaUI.hasMedia==false
KikitaUI = KikitaUI or {}
KikitaUI.apiVersion=1
KikitaUI.revision=3
local UI = KikitaUI
UI.hasMedia=true
UI.wasFallback=wasFallback

function UI.Frame(kind, name, parent, template)
    local frame=CreateFrame(kind or "Frame", name, parent, template)
    if kind=="Button" or kind=="CheckButton" or kind=="EditBox" or kind=="ScrollFrame" then
        frame:HookScript("OnMouseDown",function(self)
            local p=self
            while p do
                if p._kuiDialog then UI.FocusDialog(p);return end
                p=p:GetParent()
            end
        end)
    end
    return frame
end
-- =============================================================================
--  KikitaUIWorkspace (WoW 3.3.5a / Interface 30300)
--  Полная визуальная песочница всех компонентов UI Kit с живым переключением:
--    1. Blizzard (нативные шаблоны игры)
--    2. Kikita Dark (современная тёмная тема со скруглениями)
--    3. Kikita Light (светлая тема со скруглениями)
--  Команда в игре: /kui
-- =============================================================================

local ADDON = "KikitaWoWUI"
local MEDIA = "Interface\\AddOns\\" .. ADDON .. "\\Media\\"
local WHITE = "Interface\\Buttons\\WHITE8X8"

local function NextName(prefix)
    local name
    repeat
        UI._uid=(UI._uid or 0)+1
        name="KUI_"..prefix.."_"..UI._uid
    until not _G[name]
    return name
end

-- =============================================================================
--  Состояние и токены тем
-- =============================================================================
local State = UI.State or { theme="dark", density="normal" }
if UI.wasFallback then State.theme="dark";UI.wasFallback=nil end

local SIZE = {
    sm = 28,
    md = 34,
    lg = 40,
}

-- Токены плотности (как в Material / Ant Design):
--   compact: контролы sm (26), отступы x0.75
--   normal:  контролы md (32), отступы x1.00
--   large:   контролы lg (38), отступы x1.25
local DENSITY = {
    compact = { ctrl = "sm", mul = 0.75 },
    normal  = { ctrl = "md", mul = 1.00 },
    large   = { ctrl = "lg", mul = 1.25 },
}

local function CurDensity()
    return DENSITY[State.density] or DENSITY.normal
end

local function CtrlSizeKey(override)
    return override or "md"
end

local function CtrlH(override)
    return SIZE[CtrlSizeKey(override)] or SIZE.md
end

-- Округление до целого пикселя, чтобы линии и шрифты в WoW не мылились
local function Sp(px)
    return math.floor(px * CurDensity().mul + 0.5)
end

local SPACE = {
    xs = function() return Sp(4) end,
    sm = function() return Sp(8) end,
    md = function() return Sp(12) end,
    lg = function() return Sp(16) end,
    xl = function() return Sp(24) end,
}

local PALETTES = {
    dark = {
        bgDialog   = { 29/255, 32/255, 40/255, 1 },
        bgPanel    = { 24/255, 27/255, 34/255, 1 },
        bgElevated = { 37/255, 41/255, 52/255, 1 },
        bgInput    = { 21/255, 24/255, 32/255, 1 },
        bdStrong   = { 67/255, 73/255, 90/255, 1 },
        bdSubtle   = { 44/255, 49/255, 63/255, 1 },
        textMain   = { 238/255, 241/255, 247/255 },
        textMuted  = { 154/255, 163/255, 181/255 },
        gold       = { 0.941, 0.753, 0.353 },
        accent     = { 0.231, 0.510, 0.965, 1.00 },
        accentSoft = { 0.231, 0.510, 0.965, 0.18 },
        accentBd   = { 0.376, 0.647, 0.980, 1.00 },
        ok         = { 0.133, 0.773, 0.369, 1.00 },
        okSoft     = { 0.133, 0.773, 0.369, 0.16 },
        warn       = { 0.961, 0.620, 0.043, 1.00 },
        warnSoft   = { 0.961, 0.620, 0.043, 0.17 },
        danger     = { 0.937, 0.267, 0.267, 1.00 },
        dangerSoft = { 0.937, 0.267, 0.267, 0.17 },
    },
    light = {
        bgDialog   = { 1.000, 1.000, 1.000, 0.98 },
        bgPanel    = { 0.953, 0.957, 0.965, 1.00 },
        bgElevated = { 0.945, 0.953, 0.969, 1.00 },
        bgInput    = { 0.973, 0.976, 0.988, 1.00 },
        bdStrong   = { 0.612, 0.639, 0.686, 1.00 },
        bdSubtle   = { 0.886, 0.898, 0.925, 1.00 },
        textMain   = { 0.067, 0.094, 0.153 },
        textMuted  = { 0.373, 0.400, 0.459 },
        gold       = { 0.604, 0.404, 0.000 },
        accent     = { 0.145, 0.388, 0.922, 1.00 },
        accentSoft = { 0.145, 0.388, 0.922, 0.13 },
        accentBd   = { 0.231, 0.510, 0.965, 1.00 },
        ok         = { 0.082, 0.502, 0.239, 1.00 },
        okSoft     = { 0.082, 0.502, 0.239, 0.12 },
        warn       = { 0.706, 0.325, 0.035, 1.00 },
        warnSoft   = { 0.706, 0.325, 0.035, 0.12 },
        danger     = { 0.725, 0.110, 0.110, 1.00 },
        dangerSoft = { 0.725, 0.110, 0.110, 0.11 },
    },
}



local function IsNative()
    return State.theme == "blizzard"
end

local function Pal()
    return PALETTES[State.theme] or PALETTES.dark
end

UI.ADDON = ADDON
UI.MEDIA = MEDIA
UI.WHITE = WHITE
UI.NextName = NextName
UI.State = State
UI.SIZE = SIZE
UI.DENSITY = DENSITY
UI.CurDensity = CurDensity
UI.CtrlSizeKey = CtrlSizeKey
UI.CtrlH = CtrlH
UI.Sp = Sp
UI.SPACE = SPACE
UI.PALETTES = PALETTES
UI.IsNative = IsNative
UI.Pal = Pal

-- Repaint existing frames in place. No controls, edit boxes or scroll children
-- are replaced when preferences change.
local painters = UI._painters or setmetatable({}, {__mode="k"})
UI._painters=painters
function UI.OnTheme(frame, paint)
    painters[frame] = paint
    paint(frame)
end
function UI.RefreshTheme()
    if UI.CloseAllMenus then UI.CloseAllMenus() end
    for frame,paint in pairs(painters) do paint(frame) end
end
