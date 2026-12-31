-- Rendering contract tests use a template-aware frame model, separate from
-- the session/behavior smoke tests.
local UI=KikitaUI
local function point(f,anchor,relative,x,y)
    local a,_,b,dx,dy=f:GetPoint()
    assert(a==anchor and b==relative and (dx or 0)==x and (dy or 0)==y,"incorrect anchor")
end
local function color(actual,expected)
    assert(actual and expected)
    for i=1,3 do assert(math.abs(actual[i]-expected[i])<0.001,"incorrect color") end
end
local function childrenOf(f,kind)
    local out={}
    for _,v in ipairs(allFrames) do if v.parent==f and v.kind==kind then out[#out+1]=v end end
    return out
end
local clickCount=0
local b=UI.Button(UIParent,{label="Длинная подпись кнопки",width=160,variant="primary",onClick=function() clickCount=clickCount+1 end})
local stock=b._kuiNative
assert(stock.template=="UIPanelButtonTemplate" and stock:GetHeight()==28)
assert(not stock:IsShown() and b._kuiBox.cfTL.texture==UI.MEDIA.."corner_fill")
local label=childrenOf(b,"FontString")[1]
assert(label:GetWidth()<=b:GetWidth()-14)
point(label,"CENTER","CENTER",0,0)
b:Fire("OnMouseDown");assert(b.alpha==0.76)
b:Fire("OnMouseUp");b:Click();assert(clickCount==1)
b:Fire("OnLeave")
local segment=UI.Segmented(UIParent,{{"a","Все"},{"b","Альянс"}},"a",nil,240)
local sb=childrenOf(segment,"Button")
assert(#sb==2 and sb[1]._kuiNative:GetHeight()==28)
local close=UI.CloseButton(UIParent,function() clickCount=clickCount+1 end)
local input=UI.Input(UIParent,220,"Текст")
local radioCalls=0
local radio=UI.Radio(UIParent,"Выбор",true,function() radioCalls=radioCalls+1 end)
local area=UI.TextArea(UIParent,300,100,180,"Первая строка")
area.editBox:SetFocus();area.scroll.scroll.range=100;area.scroll.scroll:SetVerticalScroll(30);area.scroll:SyncScroll()
local range=UI.RangeSlider(UIParent,200,"Уровень",1,10,5,5)
local bar=childrenOf(range,"Frame")[1]
local thumbs=childrenOf(bar,"Button")
assert(#thumbs==2)
local cursor=8+(5-1)/9*184
function GetCursorPosition() return cursor,0 end
thumbs[2]:Fire("OnMouseDown")
cursor=8+(3-1)/9*184;thumbs[2]:Fire("OnUpdate")
local lo,hi=range:GetValues();assert(lo==3 and hi==5,"overlap selects lower")
cursor=8+(2-1)/9*184;thumbs[2]:Fire("OnUpdate")
lo,hi=range:GetValues();assert(lo==2 and hi==5,"drag keeps its thumb")
cursor=8+(8-1)/9*184;thumbs[2]:Fire("OnUpdate")
lo,hi=range:GetValues();assert(lo==5 and hi==5,"lower thumb clamps")
thumbs[2]:Fire("OnMouseUp")
local sliderCalls=0
local slider=UI.Slider(UIParent,200,"Громкость",0,10,1,4,function() sliderCalls=sliderCalls+1 end)
local ddCalls=0
local dropdown=UI.Dropdown(UIParent,220,"all",function(v) assert(v=="zone");ddCalls=ddCalls+1 end,{
    {value="all",label="Все"},{label="Континент",children={{value="zone",label="Зона"}}}})
dropdown:Click()
local popup=UI.State.activePopover
assert(popup and popup:IsShown())
local before=frameCount
assert(UI.SetTheme("light"))
assert(not popup:IsShown() and not UI.State.activePopover)
assert(area.editBox:HasFocus() and area.editBox:GetText()=="Первая строка")
assert(area.scroll.scroll:GetVerticalScroll()==30)
assert(frameCount==before,"dark/light switch allocated frames")
assert(UI.SetTheme("blizzard"))
assert(stock:IsShown() and stock.template=="UIPanelButtonTemplate")
assert(stock.normal.texture=="Interface\\Buttons\\UI-Panel-Button-Up" and not stock.normal.vertex)
assert(not label:IsShown() and not b._kuiBox.cfTL:IsShown())
local nativeLabel=stock:GetFontString()
point(nativeLabel,"CENTER","CENTER",0,0)
assert(nativeLabel:GetWidth()<=b:GetWidth() and not nativeLabel.textColor)
b:Fire("OnMouseDown");assert(stock.buttonState=="PUSHED")
b:Fire("OnMouseUp");assert(stock.buttonState=="NORMAL")
b:Fire("OnEnter");assert(stock.highlight)
b:Fire("OnLeave");assert(not stock.highlight)
b:Disable();assert(not stock:IsEnabled() and b.alpha==1)
b:Enable();assert(stock:IsEnabled())
assert(sb[1]._kuiNative.highlight and not sb[2]._kuiNative.highlight)
assert(close._kuiNative.template=="UIPanelCloseButton" and close._kuiNative:GetWidth()==32)
assert(input.editBox.template=="InputBoxTemplate")
assert(area.editBox:HasFocus() and area.scroll.scroll:GetVerticalScroll()==30)
assert(area.editBox:GetWidth()==254,"native text area reserves stock scrollbar")
local rc=childrenOf(radio,"CheckButton")[1]
assert(rc.template=="UIRadioButtonTemplate" and rc:GetChecked())
rc:SetChecked(false);rc:Fire("OnClick");assert(rc:GetChecked() and radioCalls==0)
assert(slider._kuiNative.template=="OptionsSliderTemplate")
slider._kuiNative:SetValue(7)
assert(slider:GetValue()==7 and sliderCalls==1)
slider:SetValue(2);assert(sliderCalls==1)
assert(dropdown._kuiNative.template=="UIDropDownMenuTemplate")
menuEntries={}
dropdown._kuiNative.initialize(dropdown._kuiNative,1)
assert(#menuEntries==2 and menuEntries[2].info.hasArrow)
dropdown._kuiNative.initialize(dropdown._kuiNative,2,menuEntries[2].info.menuList)
assert(#menuEntries==3 and menuEntries[3].level==2)
menuEntries[3].info.func();assert(dropdown:GetValue()=="zone" and ddCalls==1)
local scroll=area.scroll
assert(scroll._kuiNative and scroll._kuiNative:IsShown() and not scroll.track:IsShown())
assert(scroll.scroll.template=="UIPanelScrollFrameTemplate")
local nativeBar
for _,f in ipairs(childrenOf(bar,"Frame")) do
    if f.backdrop and f.backdrop.bgFile=="Interface\\Buttons\\UI-SliderBar-Background" then nativeBar=f end
end
assert(nativeBar and nativeBar:IsShown(),"native range uses Blizzard track")
for _,f in ipairs(childrenOf(bar,"Texture")) do assert(not f:IsShown(),"custom range fill visible in native") end
assert(UI.SetTheme("dark"))
assert(area.editBox:HasFocus() and area.scroll.scroll:GetVerticalScroll()==30)
assert(area.editBox:GetWidth()==267,"custom text area restores its width")
assert(not stock:IsShown() and b._kuiBox.cfTL:IsShown())
assert(UI.SetTheme("light") and UI.SetTheme("dark"))

