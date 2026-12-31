local UI=KikitaUI
local window,theme
function UI.UpdateSettings()
    if theme then theme:SetValue(UI.State.theme) end
end
function UI.Open()
    if not window then
        window=UI.Dialog("KikitaWoWUISettings","Kikita UI",392,236,"Kikita WoW UI — 0.2.0")
        local title=UI.Label(window,"Тема оформления",13,nil,"GameFontHighlightSmall")
        title:SetPoint("TOPLEFT",16,-66)
        theme=UI.Segmented(window,{{"dark","Тёмная"},{"light","Светлая"}},UI.State.theme,function(v) UI.SetTheme(v) end,360)
        theme:SetPoint("TOPLEFT",16,-86)
        local hint=UI.Label(window,"Тема применяется сразу ко всем аддонам Kikita.",12,nil,"GameFontHighlightSmall")
        hint:SetPoint("TOPLEFT",16,-128)
        local divider=window:CreateTexture(nil,"ARTWORK")
        divider:SetHeight(1);divider:SetPoint("TOPLEFT",16,-158);divider:SetPoint("TOPRIGHT",-16,-158)
        UI.OnTheme(divider,function()
            local c=UI.Pal().bdSubtle
            UI.SetSolid(divider,c)
        end)
        local ex=UI.Button(window,{label="Экспорт",width=176,onClick=function() UI.OpenTransfer(false) end})
        ex:SetPoint("TOPLEFT",16,-174)
        local im=UI.Button(window,{label="Импорт",width=176,onClick=function() UI.OpenTransfer(true) end})
        im:SetPoint("LEFT",ex,"RIGHT",8,0)
    end
    window:Show();UI.FocusDialog(window)
end
UI.RegisterView("ui",function()
    if not UI.CanSavePreferences() then return nil end
    KikitaWoWUIDB=KikitaWoWUIDB or {settingsVersion=1,appearanceVersion=2,theme=UI.State.theme,density=UI.State.density}
    return KikitaWoWUIDB
end,function() return UI.CaptureDialog(window) end,function(state)
    UI.Open();UI.RestoreDialog(window,state)
end)
UI.Refresh=UI.RefreshTheme
SLASH_KIKITAUIWS1="/kui"
SlashCmdList.KIKITAUIWS=function() UI.Open() end
