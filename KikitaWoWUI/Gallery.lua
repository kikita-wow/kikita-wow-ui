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
local ZONE_TREE = {
    { value = "", label = "Все локации" },
    { value = "Даларан", label = "Текущая: Даларан" },
    {
        label = "Нордскол",
        children = {
            { value = "Даларан", label = "Даларан" },
            { value = "Цитадель Ледяной Короны", label = "Цитадель Ледяной Короны" },
            { value = "Ледяная Корона", label = "Ледяная Корона" },
            { value = "Борейская тундра", label = "Борейская тундра" },
        },
    },
    {
        label = "Восточные королевства",
        children = {
            { value = "Штормград", label = "Штормград" },
            { value = "Красногорье", label = "Красногорье" },
        },
    },
    {
        label = "Калимдор",
        children = {
            { value = "Оргриммар", label = "Оргриммар" },
            { value = "Танарис", label = "Танарис" },
        },
    },
}
for key,value in pairs({
    seg = "Alliance",
    check1 = true,
    check2 = false,
    text = "Поиск игрока",
    num = "80",
    textarea = '{\n  "kikita-ui": { "theme": "blizzard" }\n}',
    cols = 10,
    minLvl = 20,
    maxLvl = 80,
    zone = "",
    keybind = "ALT-CTRL-V",
    capturing = false,
}) do State[key]=value end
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
local UI_Check = UI.UI_Check
local UI_Slider = UI.UI_Slider
local UI_RangeSlider = UI.UI_RangeSlider
local UI_Dropdown = UI.UI_Dropdown
-- =============================================================================
--  Главное окно KikitaUIWorkspace + кастомный скроллбар для Kikita Dark / Light
-- =============================================================================
local Main = UI.Frame("Frame", "KikitaWoWUIGallery", UIParent)
Main:SetSize(460, 600)
Main:SetPoint("CENTER", 0, 0)
Main:SetFrameStrata("DIALOG")
Main:SetMovable(true)
Main:EnableMouse(true)
Main:SetClampedToScreen(true)
Main:RegisterForDrag("LeftButton")
Main:SetScript("OnDragStart", Main.StartMoving)
Main:SetScript("OnDragStop", Main.StopMovingOrSizing)
Main:SetScript("OnMouseDown", function() CloseAllMenus() end)
Main:SetScript("OnHide", function()
    CloseAllMenus()
    local saved=KikitaWoWUIDB or {theme="blizzard",density="normal"}
    if saved.settingsVersion==1 or not KikitaWoWUIDB then
        State.theme,State.density=saved.theme,saved.density
    end
end)
Main:Hide()
tinsert(UISpecialFrames, "KikitaWoWUIGallery")

local nativeBg = UI.Frame("Frame", nil, Main)
nativeBg:SetAllPoints()
nativeBg:SetBackdrop({
    bgFile   = "Interface\\DialogFrame\\UI-DialogBox-Background",
    edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
    tile = true, tileSize = 32, edgeSize = 32,
    insets = { left = 11, right = 12, top = 12, bottom = 11 },
})
nativeBg:Hide()

local modernBg = UI.Frame("Frame", nil, Main)
modernBg:SetAllPoints()
modernBg:Hide()

local MainScroll = UI.Frame("ScrollFrame", NextName("MainScroll"), Main, "UIPanelScrollFrameTemplate")
MainScroll:SetPoint("TOPLEFT", 12, -104)
MainScroll:SetPoint("BOTTOMRIGHT", -32, 18)

local nativeScrollBar = _G[MainScroll:GetName() .. "ScrollBar"]

-- Кастомный плоский скроллбар для тем Kikita Dark / Light
local CustomTrack = UI.Frame("Frame", nil, Main)
CustomTrack:SetWidth(8)
CustomTrack:SetPoint("TOPRIGHT", -14, -108)
CustomTrack:SetPoint("BOTTOMRIGHT", -14, 22)
local CustomThumb = UI.Frame("Frame", nil, CustomTrack)
CustomThumb:SetWidth(8)
CustomThumb:SetHeight(60)
CustomTrack:Hide()

local function SyncCustomScroll()
    if IsNative() or not CustomTrack:IsShown() then return end
    local maxScroll = MainScroll:GetVerticalScrollRange() or 0
    local trackH = CustomTrack:GetHeight() or 100
    local viewH = MainScroll:GetHeight() or 100
    local totalH = viewH + maxScroll
    if maxScroll <= 0 or totalH <= 0 then
        CustomThumb:Hide()
        return
    end
    CustomThumb:Show()
    local thumbH = math.max(28, math.floor(trackH * (viewH / totalH)))
    CustomThumb:SetHeight(thumbH)
    local cur = MainScroll:GetVerticalScroll() or 0
    local pct = math.max(0, math.min(1, cur / maxScroll))
    CustomThumb:ClearAllPoints()
    CustomThumb:SetPoint("TOP", CustomTrack, "TOP", 0, -math.floor((trackH - thumbH) * pct))
end

MainScroll:HookScript("OnVerticalScroll", function()
    CloseAllMenus()
    SyncCustomScroll()
end)
MainScroll:EnableMouseWheel(true)
MainScroll:SetScript("OnMouseWheel", function(self, delta)
    CloseAllMenus()
    local cur = self:GetVerticalScroll() or 0
    local maxS = self:GetVerticalScrollRange() or 0
    local nextS = math.max(0, math.min(maxS, cur - delta * 36))
    self:SetVerticalScroll(nextS)
    SyncCustomScroll()
end)

-- Перетаскивание кастомного скроллбара (не тянет всё окно!)
local function ScrollFromCursor()
    local maxS = MainScroll:GetVerticalScrollRange() or 0
    if maxS <= 0 then return end
    local trackTop = CustomTrack:GetTop()
    local trackH = CustomTrack:GetHeight()
    local thumbH = CustomThumb:GetHeight()
    if not trackTop or trackH <= thumbH then return end
    local _, cy = GetCursorPosition()
    cy = cy / CustomTrack:GetEffectiveScale()
    local pct = (trackTop - cy - thumbH / 2) / (trackH - thumbH)
    pct = math.max(0, math.min(1, pct))
    MainScroll:SetVerticalScroll(pct * maxS)
    SyncCustomScroll()
end

CustomTrack:EnableMouse(true)
CustomTrack:SetScript("OnMouseDown", function(_, button)
    if button == "LeftButton" then
        CloseAllMenus()
        ScrollFromCursor()
    end
end)

CustomThumb:EnableMouse(true)
CustomThumb:SetScript("OnMouseDown", function(self, button)
    if button == "LeftButton" then
        CloseAllMenus()
        local _, cy = GetCursorPosition()
        local startY = cy / CustomTrack:GetEffectiveScale()
        local startScroll = MainScroll:GetVerticalScroll() or 0
        self:SetScript("OnUpdate", function()
            local maxS = MainScroll:GetVerticalScrollRange() or 0
            local trackH = CustomTrack:GetHeight()
            local thumbH = CustomThumb:GetHeight()
            if maxS <= 0 or trackH <= thumbH then return end
            local _, nowY = GetCursorPosition()
            nowY = nowY / CustomTrack:GetEffectiveScale()
            local dy = startY - nowY
            local nextS = startScroll + (dy / (trackH - thumbH)) * maxS
            nextS = math.max(0, math.min(maxS, nextS))
            MainScroll:SetVerticalScroll(nextS)
            SyncCustomScroll()
        end)
    end
end)
CustomThumb:SetScript("OnMouseUp", function(self)
    self:SetScript("OnUpdate", nil)
end)

local viewCache = {}
local HeaderContainer
local ScrollContent

local function AddSectionTitle(parent, y, title, api)
    local p = IsNative() and nil or Pal()
    local t = MakeLabel(parent, title, 12, p and p.gold or { 1, 0.82, 0 }, "GameFontNormalSmall")
    t:SetPoint("TOPLEFT", 18, y)
    local a = MakeLabel(parent, api, 11, p and p.accentBd or { 0.65, 0.65, 0.65 }, "GameFontHighlightSmall")
    a:SetPoint("TOPRIGHT", -18, y)
    local div = UI_Divider(parent, 380)
    div:SetPoint("TOPLEFT", 18, y - 16)
    return y - (16 + Sp(8))
end

local Rebuild
Rebuild = function()
    CloseAllMenus()
    local savedScroll = MainScroll:GetVerticalScroll() or 0

    if HeaderContainer then
        HeaderContainer:Hide()

    end
    if ScrollContent then
        ScrollContent:Hide()

    end

    local native = IsNative()
    local p = native and nil or Pal()

    if native then
        modernBg:Hide()
        nativeBg:Show()
        CustomTrack:Hide()
        if nativeScrollBar then nativeScrollBar:Show() end
        MainScroll:SetPoint("BOTTOMRIGHT", -32, 18)
    else
        nativeBg:Hide()
        modernBg:Show()
        DrawRoundedBox(modernBg, 10, p.bgDialog, p.bdStrong)
        if nativeScrollBar then nativeScrollBar:Hide() end
        CustomTrack:Show()
        DrawVPill(CustomTrack, p.bgInput, "BORDER")
        DrawVPill(CustomThumb, p.bdStrong, "ARTWORK")
        MainScroll:SetPoint("BOTTOMRIGHT", -28, 18)
    end

    local cacheKey=State.theme..":"..State.density
    local cached=viewCache[cacheKey]
    if cached then
        HeaderContainer,ScrollContent=cached.header,cached.content
        HeaderContainer:Show()
        ScrollContent:Show()
        MainScroll:SetScrollChild(ScrollContent)
        MainScroll:ClearAllPoints()
        MainScroll:SetPoint("TOPLEFT",12,-HeaderContainer:GetHeight())
        MainScroll:SetPoint("BOTTOMRIGHT",native and -32 or -28,18)
        CustomTrack:ClearAllPoints()
        CustomTrack:SetPoint("TOPRIGHT",-14,-HeaderContainer:GetHeight()-4)
        CustomTrack:SetPoint("BOTTOMRIGHT",-14,22)
        MainScroll:UpdateScrollChildRect()
        SyncCustomScroll()
        return
    end
    local segH = CtrlH()
    local headerH = 62 + segH + 6 + segH + 10

    HeaderContainer = UI.Frame("Frame", nil, Main)
    HeaderContainer:SetPoint("TOPLEFT", 0, 0)
    HeaderContainer:SetPoint("TOPRIGHT", 0, 0)
    HeaderContainer:SetHeight(headerH)

    MainScroll:ClearAllPoints()
    MainScroll:SetPoint("TOPLEFT", 12, -headerH)
    MainScroll:SetPoint("BOTTOMRIGHT", native and -32 or -28, 18)
    CustomTrack:ClearAllPoints()
    CustomTrack:SetPoint("TOPRIGHT", -14, -headerH - 4)
    CustomTrack:SetPoint("BOTTOMRIGHT", -14, 22)

    local title = MakeLabel(HeaderContainer, "Kikita UI Workspace", 16, p and p.gold or { 1, 0.82, 0 }, "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 22, -18)
    local subText = string.format("Kikita UI Preview - 0.1.0  |  %s x%.2f", CtrlSizeKey(), CurDensity().mul)
    local sub = MakeLabel(HeaderContainer, subText, 11, p and p.textMuted or { 0.68, 0.68, 0.68 }, "GameFontHighlightSmall")
    sub:SetPoint("TOPLEFT", 22, -38)

    local closeBtn = UI_CloseButton(HeaderContainer, function() Main:Hide() end)
    closeBtn:SetPoint("TOPRIGHT", -16, -16)

    local themeSeg = UI_Segmented(
        HeaderContainer,
        { { "blizzard", "Blizzard" }, { "dark", "Kikita Dark" }, { "light", "Kikita Light" } },
        State.theme,
        function(val)
            State.theme = val
            Rebuild()
        end,
        416
    )
    themeSeg:SetPoint("TOPLEFT", 22, -60)

    local densitySeg = UI_Segmented(
        HeaderContainer,
        { { "compact", "Компактно (x0.75)" }, { "normal", "Обычно (x1.0)" }, { "large", "Крупно (x1.25)" } },
        State.density,
        function(val)
            State.density = val
            Rebuild()
        end,
        416
    )
    densitySeg:SetPoint("TOPLEFT", 22, -60 - segH - 6)

    ScrollContent = UI.Frame("Frame", nil, MainScroll)
    ScrollContent:SetSize(416, 1060)
    ScrollContent:EnableMouse(true)
    ScrollContent:SetScript("OnMouseDown", function() CloseAllMenus() end)
    MainScroll:SetScrollChild(ScrollContent)

    local W = 380
    local y = -6

    -- 1. Размеры контролов (sm / md / lg)
    y = AddSectionTitle(ScrollContent, y, "Размеры в ряд (sm / md / lg)", "UI.Size")
    for _, rowSpec in ipairs({
        { "sm", "sm 26" },
        { "md", "md 32" },
        { "lg", "lg 38" },
    }) do
        local sz, lbl = rowSpec[1], rowSpec[2]
        local tag = MakeLabel(ScrollContent, lbl, 11, p and p.accentBd or { 0.65, 0.75, 1 }, "GameFontHighlightSmall")
        tag:SetPoint("TOPLEFT", 18, y - 8)
        local inp = UI_Input(ScrollContent, 150, State.text, function(v) State.text = v end, false, sz)
        inp:SetPoint("LEFT", ScrollContent, "TOPLEFT", 72, y - SIZE[sz] / 2)
        local b = UI_Button(ScrollContent, { label = "Ок", variant = "primary", width = 68, size = sz })
        b:SetPoint("LEFT", inp, "RIGHT", 8, 0)
        local g = UI_Button(ScrollContent, {
            iconOnly = true,
            iconTex = native and "Interface\\Icons\\INV_Misc_Gear_01" or (MEDIA .. "gear"),
            size = sz,
            badge = (sz == "md") and 1 or 0,
            badgeVariant = "warn",
        })
        g:SetPoint("LEFT", b, "RIGHT", 8, 0)
        y = y - (SIZE[sz] + Sp(10))
    end
    y = y - 4

    -- 2. Кнопки и универсальные бейджи
    y = AddSectionTitle(ScrollContent, y, "Кнопки и бейджи", "UI.Button / UI.WithBadge")
    local b1 = UI_Button(ScrollContent, { label = "Primary", variant = "primary", width = 88 })
    b1:SetPoint("TOPLEFT", 18, y)
    local b2 = UI_Button(ScrollContent, { label = "Default", width = 88 })
    b2:SetPoint("LEFT", b1, "RIGHT", 8, 0)
    local b3 = UI_Button(ScrollContent, { label = "Danger", variant = "danger", width = 88 })
    b3:SetPoint("LEFT", b2, "RIGHT", 8, 0)
    local b4 = UI_Button(ScrollContent, { label = "Фильтры", width = 92, badge = 2 })
    b4:SetPoint("LEFT", b3, "RIGHT", 8, 0)
    y = y - (CtrlH() + Sp(14))

    -- 3. Segmented & Checkbox
    y = AddSectionTitle(ScrollContent, y, "Segmented и Checkbox", "UI.Segmented / UI.Check")
    local seg = UI_Segmented(ScrollContent, { { "ALL", "Все" }, { "Alliance", "Альянс" }, { "Horde", "Орда" } }, State.seg, function(v)
        State.seg = v
    end, W)
    seg:SetPoint("TOPLEFT", 18, y)
    y = y - (CtrlH() + Sp(8))
    local ck1 = UI_Check(ScrollContent, "Автоотправка сообщения", State.check1, function(v) State.check1 = v end)
    ck1:SetPoint("TOPLEFT", 18, y)
    y = y - 24
    local ck2 = UI_Check(ScrollContent, "Звуковые сигналы", State.check2, function(v) State.check2 = v end)
    ck2:SetPoint("TOPLEFT", 18, y)
    y = y - (24 + Sp(10))

    -- 4. Числовое поле и авто-расширяемый TextArea
    y = AddSectionTitle(ScrollContent, y, "NumberBox и TextArea (авто-рост)", "UI.Input / UI.TextArea")
    local nLbl = MakeLabel(ScrollContent, "NumberBox:", 12, p and p.textMuted or { 0.8, 0.8, 0.8 }, "GameFontHighlightSmall")
    nLbl:SetPoint("TOPLEFT", 18, y - 6)
    local nBox = UI_Input(ScrollContent, 76, State.num, function(v) State.num = v end, true)
    nBox:SetPoint("LEFT", nLbl, "RIGHT", 10, 0)
    y = y - (CtrlH() + Sp(8))

    local taBox = UI_TextArea(ScrollContent, W, 56, 120, State.textarea, function(v) State.textarea = v end)
    taBox:SetPoint("TOPLEFT", 18, y)
    y = y - (120 + Sp(12))

    -- 5. Slider & Dual RangeSlider (единая геометрия!)
    y = AddSectionTitle(ScrollContent, y, "Ползунок и диапазон", "UI.Slider / UI.RangeSlider")
    local sl = UI_Slider(ScrollContent, W, "Колонки", 8, 16, 1, State.cols, function(v) State.cols = v end)
    sl:SetPoint("TOPLEFT", 18, y)
    y = y - 54
    local rsl = UI_RangeSlider(ScrollContent, W, "Уровень (Who Filter)", 1, 80, State.minLvl, State.maxLvl, function(a, b)
        State.minLvl = a; State.maxLvl = b
    end)
    rsl:SetPoint("TOPLEFT", 18, y)
    y = y - 56

    -- 6. Селектор с подменю (автопереворот)
    y = AddSectionTitle(ScrollContent, y, "Селектор с подменю (авто-флип)", "UI.Dropdown")
    local dd = UI_Dropdown(ScrollContent, W, State.zone, function(v) State.zone = v end, ZONE_TREE)
    if native then dd:SetPoint("TOPLEFT", 2, y) else dd:SetPoint("TOPLEFT", 18, y) end
    y = y - 48

    -- 7. Захват клавиши и Tooltip
    y = AddSectionTitle(ScrollContent, y, "Клавиша и Tooltip", "UI.Keybind / UI.Tooltip")
    local kbBtn = UI.Keybind(ScrollContent, State.keybind, function(value) State.keybind=value end, 240)
    kbBtn:SetPoint("TOPLEFT", 18, y)
    local ttBtn = UI_Button(ScrollContent, { label = "Tooltip", width = 130 })
    ttBtn:SetPoint("LEFT", kbBtn, "RIGHT", 10, 0)
    ttBtn:SetScript("OnEnter", function(self)
        local right = self:GetRight() or 0
        local anchor = (right + 220 > UIParent:GetWidth()) and "ANCHOR_LEFT" or "ANCHOR_RIGHT"
        GameTooltip:SetOwner(self, anchor)
        GameTooltip:SetText("Фильтры игроков", 1, 0.82, 0)
        GameTooltip:AddLine("Активно: 2 из 4 - Запросов: 6", 0.4, 0.7, 1)
        GameTooltip:AddLine("Авто-сторона: " .. anchor, 0.8, 0.8, 0.8, true)
        GameTooltip:Show()
    end)
    ttBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)
    y = y - (CtrlH() + Sp(14))

    -- 8. Все цветные теги / пилюли
    y = AddSectionTitle(ScrollContent, y, "Статус-теги (пилюли)", "UI.Pill")
    local p1 = UI_Pill(ScrollContent, "Сбор: 4", "accent"); p1:SetPoint("TOPLEFT", 18, y)
    local p2 = UI_Pill(ScrollContent, "Готово", "ok"); p2:SetPoint("LEFT", p1, "RIGHT", 8, 0)
    local p3 = UI_Pill(ScrollContent, "Неполный", "warn"); p3:SetPoint("LEFT", p2, "RIGHT", 8, 0)
    local p4 = UI_Pill(ScrollContent, "Ошибка", "danger"); p4:SetPoint("LEFT", p3, "RIGHT", 8, 0)
    y = y - (22 + Sp(12))

    -- 9. Все цветные алерты
    y = AddSectionTitle(ScrollContent, y, "Алерты (все цвета)", "UI.Alert")
    local aWarn = UI_Alert(ScrollContent, W, "Клавиша уже занята и будет перезаписана.", "warn")
    aWarn:SetPoint("TOPLEFT", 18, y); y = y - (28 + Sp(6))
    local aOk = UI_Alert(ScrollContent, W, "Проверка импорта пройдена.", "ok")
    aOk:SetPoint("TOPLEFT", 18, y); y = y - (28 + Sp(6))
    local aErr = UI_Alert(ScrollContent, W, "Ошибка разбора JSON.", "danger")
    aErr:SetPoint("TOPLEFT", 18, y); y = y - (28 + Sp(14))

    -- 10. Галерея иконок
    y = AddSectionTitle(ScrollContent, y, "Набор иконок", "Media/*.tga / Icons")
    local iconList = {
        { MEDIA .. "close_x", "close" },
        { MEDIA .. "chevron_down", "chev" },
        { MEDIA .. "arrow_right", "arrow" },
        { MEDIA .. "gear", "gear" },
        { MEDIA .. "export", "export" },
        { MEDIA .. "import", "import" },
    }
    local ix = 18
    for _, icInfo in ipairs(iconList) do
        local tile = UI.Frame("Frame", nil, ScrollContent)
        tile:SetSize(58, 46)
        tile:SetPoint("TOPLEFT", ix, y)
        if not native then DrawRoundedBox(tile, 6, p.bgElevated, p.bdSubtle) end
        local tex = tile:CreateTexture(nil, "ARTWORK")
        tex:SetSize(18, 18)
        tex:SetPoint("TOP", 0, -6)
        tex:SetTexture(icInfo[1])
        if icInfo[2] ~= "wowGear" then
            local tc = native and { 1, 1, 1 } or p.textMain
            tex:SetVertexColor(tc[1], tc[2], tc[3], 1)
        end
        local il = MakeLabel(tile, icInfo[2], 10, p and p.textMuted or { 0.8, 0.8, 0.8 }, "GameFontHighlightSmall")
        il:SetPoint("BOTTOM", 0, 5)
        ix = ix + 64
    end
    y = y - 58

    -- 11. Футер Экспорт / Импорт
    y = AddSectionTitle(ScrollContent, y, "Футер настроек", "UI.TransferFooter")
    local exBtn = UI_Button(ScrollContent, { label = "Экспорт", iconTex = MEDIA .. "export", width = (W - 8) / 2 })
    exBtn:SetScript("OnClick", function() UI.OpenTransfer(false) end)
    exBtn:SetPoint("TOPLEFT", 18, y)
    local imBtn = UI_Button(ScrollContent, { label = "Импорт", iconTex = MEDIA .. "import", width = (W - 8) / 2 })
    imBtn:SetScript("OnClick", function() UI.OpenTransfer(true) end)
    imBtn:SetPoint("LEFT", exBtn, "RIGHT", 8, 0)
    y = y - (CtrlH() + Sp(14))

    local save=UI.Button(ScrollContent,{label="Сохранить и перезагрузить UI",width=W,onClick=UI.SavePreferences})
    save:SetPoint("TOPLEFT",18,y)
    y=y-CtrlH()-20
    viewCache[cacheKey]={header=HeaderContainer,content=ScrollContent}
    ScrollContent:SetHeight(math.abs(y) + 20)
    MainScroll:UpdateScrollChildRect()
    MainScroll:SetVerticalScroll(math.min(savedScroll, math.max(0, ScrollContent:GetHeight() - MainScroll:GetHeight())))
    SyncCustomScroll()
end

-- Слеш-команда /kui
SLASH_KIKITAUIWS1 = "/kui"
SlashCmdList["KIKITAUIWS"] = function()
    UI.Open()
end

function UI.Open()
    Rebuild()
    Main:Show()
    Main:Raise()
end
UI.Refresh = Rebuild
