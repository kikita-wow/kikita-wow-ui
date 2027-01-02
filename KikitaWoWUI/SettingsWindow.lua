local _,NS=...
local L=NS and NS.L or function(key) return key end
local UI=KikitaUI
local window,theme,size
function UI.UpdateSettings()
    if theme then theme:SetValue(UI.State.theme);size:SetValue(UI.State.density) end
end
function UI.Open()
    if not window then
        window=UI.Dialog("KikitaWoWUISettings","Kikita UI",392,310,"Kikita WoW UI — "..(GetAddOnMetadata("KikitaWoWUI","Version") or ""))
        local title=UI.Label(window,L("window.theme"),13,nil,"GameFontHighlightSmall")
        title:SetPoint("TOPLEFT",16,-78)
        theme=UI.Segmented(window,{{"dark",L("theme.dark")},{"light",L("theme.light")}},UI.State.theme,function(v) UI.SetTheme(v) end,360)
        theme:SetPoint("TOPLEFT",16,-98)
        local sizeTitle=UI.Label(window,L("window.size"),13,nil,"GameFontHighlightSmall")
        sizeTitle:SetPoint("TOPLEFT",16,-142)
        size=UI.Segmented(window,{{"compact","S"},{"normal","M"},{"large","L"}},UI.State.density,function(v) UI.SetDensity(v) end,360)
        size:SetPoint("TOPLEFT",16,-162)
        local hint=UI.Label(window,L("window.hint"),12,nil,"GameFontHighlightSmall")
        hint:SetPoint("TOPLEFT",16,-204)
        local divider=window:CreateTexture(nil,"ARTWORK")
        divider:SetHeight(1);divider:SetPoint("TOPLEFT",16,-232);divider:SetPoint("TOPRIGHT",-16,-232)
        UI.OnTheme(divider,UI.DividerPaint)
        local ex=UI.Button(window,{label=L("button.export"),width=176,onClick=function() UI.OpenTransfer(false) end})
        ex:SetPoint("TOPLEFT",16,-248)
        local im=UI.Button(window,{label=L("button.import"),width=176,onClick=function() UI.OpenTransfer(true) end})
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
SlashCmdList.KIKITAUIWS=function(message) if message=="gallery" then UI.OpenGallery() else UI.Open() end end
