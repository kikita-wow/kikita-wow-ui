local UI=KikitaUI
local themes={blizzard=true,dark=true,light=true}
local densities={compact=true,normal=true,large=true}
local locked=false
function UI.CanSavePreferences() return not locked end
local function validate(data)
    if type(data)~="table" or not themes[data.theme] or not densities[data.density] then
        return nil,"UI ожидает допустимые тему и плотность"
    end
    return {theme=data.theme,density=data.density}
end
function UI.ExportSettings()
    if locked then error("Сохранённая схема UI не поддерживается. Исходные данные сохранены.") end
    return {theme=UI.State.theme,density=UI.State.density}
end
local function apply(data)
    if locked then return nil,"Сохранённая схема UI не поддерживается." end
    UI.State.theme,UI.State.density=data.theme,data.density
    KikitaWoWUIDB={settingsVersion=1,appearanceVersion=2,theme=data.theme,density=data.density}
    UI.RefreshTheme()
    if UI.UpdateSettings then UI.UpdateSettings() end
    return true
end
function UI.SetTheme(theme)
    if not themes[theme] then return nil,"Неизвестная тема" end
    return apply({theme=theme,density=UI.State.density})
end
function UI.PrepareImport(data,schema)
    if locked then return nil,"Сохранённая схема UI не поддерживается." end
    if schema~=1 then return nil,"Неподдерживаемая схема UI" end
    local normalized,reason=validate(data)
    if not normalized then return nil,reason end
    local before=UI.ExportSettings()
    return {
        summary="UI — тема "..normalized.theme..", плотность "..normalized.density,
        apply=function()
            if InCombatLockdown() then return nil,"Импорт недоступен в бою" end
            local current=UI.ExportSettings()
            if current.theme~=before.theme or current.density~=before.density then
                return nil,"Настройки изменились. Проверьте импорт заново."
            end
            return apply(normalized)
        end,
        rollback=function() return apply(before) end,
    }
end
-- Compatibility entry point. Preferences now take effect immediately.
function UI.SavePreferences() return apply(UI.ExportSettings()) end
local events=UI.Frame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:SetScript("OnEvent",function(self,_,name)
    if name~="KikitaWoWUI" then return end
    self:UnregisterEvent("ADDON_LOADED")
    if KikitaWoWUIDB then
        local normalized=type(KikitaWoWUIDB)=="table" and KikitaWoWUIDB.settingsVersion==1 and validate(KikitaWoWUIDB)
        if normalized then
            -- Before appearanceVersion 2, Blizzard was the implicit default.
            if not KikitaWoWUIDB.appearanceVersion and normalized.theme=="blizzard" then
                normalized.theme="dark"
                KikitaWoWUIDB.theme="dark"
            end
            KikitaWoWUIDB.appearanceVersion=2
            UI.State.theme,UI.State.density=normalized.theme,normalized.density
            UI.RefreshTheme()
        else
            locked=true
            DEFAULT_CHAT_FRAME:AddMessage("Kikita WoW UI — настройки не распознаны. Исходные данные сохранены.")
        end
    end
end)
KikitaAddonsRegistry=KikitaAddonsRegistry or {}
KikitaAddonsRegistry.ui={
    addon="KikitaWoWUI",title="Kikita WoW UI",description="Тема и общие компоненты интерфейса",
    settingsVersion=1,open=function() UI.Open() end,
    exportSettings=UI.ExportSettings,prepareImport=UI.PrepareImport,
}
