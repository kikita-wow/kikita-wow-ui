local UI=KikitaUI
assert(UI.IsNative() and not UI.hasMedia)
local start=#allFrames
local button=UI.Button(UIParent,{label="Импорт",width=160,variant="primary"})
local segment=UI.Segmented(UIParent,{{"a","Все"},{"b","Нет"}},"a",nil,240)
local close=UI.CloseButton(UIParent,function() end)
local input=UI.Input(UIParent,220,"Текст")
local area=UI.TextArea(UIParent,300,100,180,"Текст")
local check=UI.Check(UIParent,"Включено",true,function() end)
local slider=UI.Slider(UIParent,200,"Ползунок",0,10,1,4)
local range=UI.RangeSlider(UIParent,200,"Диапазон",1,80,1,80)
local dropdown=UI.Dropdown(UIParent,220,"all",nil,{{value="all",label="Все"}})
local dialog=UI.Dialog(nil,"Окно",400,300,"Описание")
assert(button._kuiNative.template=="UIPanelButtonTemplate" and button._kuiNative:IsShown())
assert(button._kuiNative:GetHeight()==28 and not button._kuiNative:GetFontString().textColor)
assert(close._kuiNative.template=="UIPanelCloseButton" and close._kuiNative:GetWidth()==32)
assert(input.editBox.template=="InputBoxTemplate")
assert(area.scroll.scroll.template=="UIPanelScrollFrameTemplate")
assert(slider._kuiNative.template=="OptionsSliderTemplate")
assert(dropdown._kuiNative.template=="UIDropDownMenuTemplate")
assert(not button._kuiBox and not segment._kuiBox)
for i=start+1,#allFrames do
    local f=allFrames[i]
    assert(not (f.texture and f.texture:find("AddOns\\KikitaWoWUI\\Media",1,true)),
        "native control uses Kikita media")
end

