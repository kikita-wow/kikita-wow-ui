KikitaUI = { apiVersion = 1, revision = 1 }
local UI = KikitaUI
UI.hasMedia=true

function UI.Frame(kind, name, parent, template)
    return CreateFrame(kind or "Frame", name, parent, template)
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

local uid = 0
local function NextName(prefix)
    uid = uid + 1
    return "KUI_" .. prefix .. "_" .. uid
end

-- =============================================================================
--  Состояние и токены тем
-- =============================================================================
local State = { theme="blizzard", density="normal" }

local SIZE = {
    sm = 26,
    md = 32,
    lg = 38,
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
    return override or CurDensity().ctrl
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
        bgDialog   = { 0.114, 0.125, 0.157, 0.97 },
        bgPanel    = { 0.094, 0.106, 0.133, 1.00 },
        bgElevated = { 0.145, 0.161, 0.204, 1.00 },
        bgInput    = { 0.082, 0.094, 0.125, 1.00 },
        bdStrong   = { 0.263, 0.286, 0.353, 1.00 },
        bdSubtle   = { 0.173, 0.192, 0.247, 1.00 },
        textMain   = { 0.933, 0.945, 0.969 },
        textMuted  = { 0.604, 0.639, 0.710 },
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
