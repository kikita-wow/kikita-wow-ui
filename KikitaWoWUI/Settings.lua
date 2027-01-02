local _,NS=...
local L=NS and NS.L or function(key) return key end
local UI=KikitaUI
local themes={blizzard=true,dark=true,light=true}
local densities={compact=true,normal=true,large=true}
local locked=false
function UI.CanSavePreferences() return not locked end
local function validate(data)
    if type(data)~="table" or not themes[data.theme] or not densities[data.density] then
        return nil,L("error.values")
    end
    return {theme=data.theme,density=data.density}
end
function UI.ExportSettings()
    if locked then error(L("error.locked")) end
    return {theme=UI.State.theme,density=UI.State.density}
end
local function apply(data)
    if locked then return nil,L("error.lockedShort") end
    UI.State.theme,UI.State.density=data.theme,data.density
    KikitaWoWUIDB={settingsVersion=1,appearanceVersion=2,theme=data.theme,density=data.density}
    UI.RefreshTheme()
    if UI.UpdateSettings then UI.UpdateSettings() end
    return true
end
function UI.SetTheme(theme)
    if not themes[theme] then return nil,L("error.theme") end
    return apply({theme=theme,density=UI.State.density})
end
function UI.SetDensity(density)
    if not densities[density] then return nil,L("error.values") end
    return apply({theme=UI.State.theme,density=density})
end
function UI.PrepareImport(data,schema)
    if locked then return nil,L("error.lockedShort") end
    if schema~=1 then return nil,L("error.schema") end
    local normalized,reason=validate(data)
    if not normalized then return nil,reason end
    local before=UI.ExportSettings()
    return {
        summary=L("import.summary",normalized.theme,normalized.density),
        apply=function()
            if InCombatLockdown() then return nil,L("error.combat") end
            local current=UI.ExportSettings()
            if current.theme~=before.theme or current.density~=before.density then
                return nil,L("error.changed")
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
            DEFAULT_CHAT_FRAME:AddMessage(L("error.unreadable"))
        end
    end
end)
KikitaAddonsRegistry=KikitaAddonsRegistry or {}
KikitaAddonsRegistry.ui={
    addon="KikitaWoWUI",title="Kikita WoW UI",description=L("addon.description"),
    settingsVersion=1,open=function() UI.Open() end,
    exportSettings=UI.ExportSettings,prepareImport=UI.PrepareImport,
}
