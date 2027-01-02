local UI=KikitaUI
assert(UI.IsNative() and UI.revision==6 and not UI.hasMedia)
local win=UI.Dialog(nil,"Native",600,500);win:Show()
UI.Button(win,{label="a",badge=1});UI.CloseButton(win)
UI.Segmented(win,{{1,"a"},{2,"b"}},1,nil,200);UI.Tabs(win,{{value=1,label="a"}})
UI.Check(win,"c",true);UI.Radio(win,"r");UI.Switch(win,"s")
UI.Slider(win,300,"s",0,10,1,5);UI.RangeSlider(win,300,"r",0,10,1,5)
UI.Input(win,200,"x");UI.Search(win,200);UI.TextArea(win,300,70,120,"t")
local d=UI.Dropdown(win,200,1,nil,{{value=1,label="a"}});d:Click();assert(easyMenu)
UI.List(win,200,100,{{value=1,label="a"}});UI.Table(win,300,100,{{key="a",title="A"}},{{id=1,a=1}})
UI.ItemSlot(win):SetItem({texture="t",quality=3});UI.Progress(win,100,.5,"p")
UI.Alert(win,200,"a");UI.Pill(win,"p");UI.Toast("t");UI.Empty(win,200,"t","b","a")
UI.MinimapButton("n",{});UI.Keybind(win,"K")
UI.NavItem(win,{label="n",icon="grid"});UI.Spinner(win);UI.Alert(win,200,"a","ok",{title="t",action={label="b"}});UI.Progress(win,100,0):SetValue(nil)
UI.Check(win,"p"):SetPartial(true);UI.Empty(win,200,"t","b",nil,nil,"folder")
UI.Confirm({text="t"});assert(popupShown=="KIKITA_CONFIRM")
-- The fallback must never point at addon media.
for _,f in ipairs(allFrames) do
    assert(not tostring(f.texture or ""):find("KikitaWoWUI",1,true),"media in fallback: "..tostring(f.texture))
end
