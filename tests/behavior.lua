local UI=KikitaUI
assert(UI.apiVersion==1 and UI.revision==6 and UI.SkinName()=="kikita")
local win=UI.Dialog("Kit","Title",700,600,"Sub")
win:Show()
local log={}
local function note(...) log[#log+1]={...} end
local function last() return log[#log] or {} end

-- Buttons
local b=UI.Button(win,{label="Go",onClick=function() note("go") end,badge=2})
b:Click();assert(last()[1]=="go")
b:SetEnabled(false);local n=#log;b:Click();assert(#log==n and b.alpha<1);b:SetEnabled(true)
assert(b.badge:IsShown());b.badge:SetCount(0);assert(not b.badge:IsShown())
local seg=UI.Segmented(win,{{"a","A"},{"b","B"}},"a",function(v) note("seg",v) end,200)
seg.buttons[2]:Click();assert(seg:GetValue()=="b" and last()[2]=="b")
n=#log;seg.buttons[2]:Click();seg:SetValue("a");assert(#log==n and seg:GetValue()=="a")
local tabs=UI.Tabs(win,{{value=1,label="One"},{value=2,label="Two",disabled=true},{value=3,label="Three"}},1,function(v) note("tab",v) end,300)
n=#log;tabs.buttons[2]:Click();assert(#log==n);tabs.buttons[3]:Click();assert(tabs:GetValue()==3)

-- Toggles
local check=UI.Check(win,"c",false,function(v) note("check",v) end)
check:Click();assert(check:GetChecked() and last()[2]==true)
check:Click();assert(not check:GetChecked())
local radio=UI.Radio(win,"r",true,function() note("radio") end)
n=#log;radio:Click();assert(radio:GetChecked() and #log==n)
local switch=UI.Switch(win,"s",false);switch:Click();assert(switch:GetChecked())

-- Sliders
local slider=UI.Slider(win,300,"s",0,100,5,43,function(v) note("slide",v) end)
assert(slider:GetValue()==45)
slider.bar:Fire("OnMouseWheel",1);assert(slider:GetValue()==50 and last()[2]==50)
slider:SetValue(999);assert(slider:GetValue()==100)
local range=UI.RangeSlider(win,300,"r",1,80,60,20)
local lo,hi=range:GetValues();assert(lo==60 and hi==60)
range:SetValues(10,30);lo,hi=range:GetValues();assert(lo==10 and hi==30)

-- Inputs
local input=UI.Input(win,200,"x",function(v) note("typed",v) end)
assert(input:GetText()=="x")
local search=UI.Search(win,200,"find",function(v) note("search",v) end)
assert(search.hint:IsShown() and not search.clear:IsShown())
search:SetText("ab");search.editBox:Fire("OnTextChanged",false)
assert(search.clear:IsShown() and not search.hint:IsShown())
search.clear:Click();search.editBox:Fire("OnTextChanged",false)
assert(search:GetText()=="" and last()[2]=="" and search.hint:IsShown())
local area=UI.TextArea(win,300,70,120,"a\nb")
assert(area.editBox:GetText()=="a\nb")

-- Menus and dropdown share popups
local items={{value="a",label="A"},{label="Sub",children={{value="c",label="C"}}}}
local drop=UI.Dropdown(win,200,"a",function(v) note("drop",v) end,items)
drop:Click();local menu=assert(UI.State.activePopover);assert(menu:IsShown())
drop:Click();assert(not UI.State.activePopover and not menu:IsShown(),"second click closes")
drop:Click();assert(UI.State.activePopover==menu,"popup is reused")
local catcher=assert(UI.Skins.kikita and UI.Skins.kikita.menuCatcher or UI.Skin().menuCatcher,"click catcher")
assert(catcher:IsShown(),"catcher under an open menu")
catcher:Click();assert(not UI.State.activePopover and not menu:IsShown() and not catcher:IsShown(),"click outside closes")
drop:Click()
menu.rows[2]:Fire("OnEnter")
UI.CloseAllMenus()
drop:SetValue("c");assert(drop:GetValue()=="c" and drop.label:GetText()=="C")
drop:Click();menu=UI.State.activePopover;menu.rows[1]:Click();assert(drop:GetValue()=="a" and last()[2]=="a" and not menu:IsShown())
UI.Menu(b,"M",{{label="x",func=function() note("menu") end},{separator=true},{label="no",disabled=true}})
menu=UI.State.activePopover
n=#log;menu.rows[4]:Click();assert(#log==n and menu:IsShown())
menu.rows[2]:Click();assert(last()[1]=="menu" and not menu:IsShown())

-- Lists keep a bounded number of rows
local data={};for i=1,500 do data[i]={value=i,label="Item "..i,disabled=i==2} end
local list=UI.List(win,260,280,data,function(v) note("list",v) end,{onMenu=function(item) note("listmenu",item.value) end})
assert(#list.rows==11,#list.rows)
list.rows[3]:Click();assert(list:GetValue()==3 and last()[2]==3)
n=#log;list.rows[2]:Click();assert(#log==n)
list.rows[4]:Click("RightButton");assert(last()[1]=="listmenu")
list.scroll.range=10000;list.scroll:SetVerticalScroll(2800)
assert(list.rows[1].item.value==101 and #list.rows==11)
list.scroll.range=0;list:SetItems({});assert(not list.rows[1]:IsShown())
local tbl=UI.Table(win,440,300,{{key="name",title="N",width=150},{key="level",title="L"}},
    {{id=1,name="b",level=10},{id=2,name="a",level=80},{id=3,name="c"}},function(row) note("row",row.id) end,{sortKey="name"})
assert(tbl.body.rows[1].item.id==2)
tbl.headers[1]:Click();assert(tbl.body.rows[1].item.id==3)
tbl.headers[2]:Click();assert(tbl.body.rows[1].item,"mixed values sort without errors")
tbl.body.rows[1]:Click();assert(tbl:GetSelected()==tbl.body.rows[1].item.id)

-- Item slot, progress, messages
local slot=UI.ItemSlot(win,function(item) note("item",item.count) end)
slot:SetItem({texture="t",count=5,quality=4,link="item:1"});assert(slot.count:GetText()=="5")
slot:Click();assert(last()[2]==5);slot:Fire("OnEnter");slot:Fire("OnLeave");slot:SetItem(nil)
local progress=UI.Progress(win,200,2,"p");assert(progress:GetValue()==1);progress:SetValue(-1);assert(progress:GetValue()==0)
local alert=UI.Alert(win,300,"text","danger");alert:Set("other","ok")
local pill=UI.Pill(win,"pill");pill:Set("longer pill")
local toast=UI.Toast("one");local second=UI.Toast("two","warn",1);assert(second~=toast and toast:IsShown())
UI.Toast("three");local count=frameCount;UI.Toast("four");assert(frameCount==count,"toasts are capped")
second:Fire("OnUpdate",9);assert(not second:IsShown())
toast.close:Click();assert(not toast:IsShown())
local empty=UI.Empty(win,300,"t","body","Act",function() note("empty") end);empty.action:Click();assert(last()[1]=="empty")
UI.Tooltip(b,"tip","text");b:Fire("OnEnter");b:Fire("OnLeave")

-- Minimap button: one per id
local mm=UI.MinimapButton("test",{angle=90,title="t",onClick=function(m) note("mm",m) end,onMove=function(a) note("move",a) end})
assert(UI.MinimapButton("test",{})==mm)
mm:Click("RightButton");assert(last()[2]=="RightButton")
mm:Fire("OnDragStart");mm:Fire("OnUpdate",0);mm:Fire("OnDragStop");assert(last()[1]=="move")

-- Navigation, partial check, running progress, spinner, titled alert
local nav=UI.NavItem(win,{label="N",icon="grid",badge=3,onClick=function() note("nav") end})
nav:SetActive(true);nav:Click();assert(last()[1]=="nav" and nav.kui.selected)
check:SetPartial(true);check:Click();assert(check:GetChecked() and not check.kui.partial);check:SetChecked(false)
progress:SetValue(nil);progress:Fire("OnUpdate",.5);assert(progress.kui.unknown);progress:SetValue(.5);assert(not progress.kui.unknown)
local spinner=UI.Spinner(win);assert(spinner.spin.playing);spinner:Hide();assert(not spinner.spin.playing)
local titled=UI.Alert(win,300,"body","warn",{title="Head",action={label="Again",onClick=function() note("again") end}})
titled.action:Click();assert(last()[1]=="again")

-- Keybind
local key=UI.Keybind(win,"",function(v) note("key",v) end)
key:Click();key:Fire("OnKeyDown","LSHIFT");key:Fire("OnKeyDown","K");assert(key:GetValue()=="CTRL-K" and last()[2]=="CTRL-K")
key:Click();KikitaWoWEscapeFrame:Hide();assert(not key.kui.capturing and win:IsShown())

-- Confirm: accept once, cancel once
UI.Confirm({title="?",text="t",onAccept=function() note("yes") end,onCancel=function() note("no") end})
local confirm=KikitaUI._dialogs[#KikitaUI._dialogs]
assert(confirm~=win);n=#log;confirm.accept:Click();assert(#log==n+1 and last()[1]=="yes")
UI.Confirm({text="t",onAccept=function() note("yes") end,onCancel=function() note("no") end})
n=#log;KikitaWoWEscapeFrame:Hide();assert(#log==n+1 and last()[1]=="no" and win:IsShown())

-- Themes repaint in place
input:SetFocus()
local function cycle()
    for _,theme in ipairs({"light","blizzard","dark"}) do
        assert(UI.SetTheme(theme))
        drop:Click();UI.CloseAllMenus()
        assert(check:GetChecked()==false and seg:GetValue()=="a" and slider:GetValue()==100)
    end
end
cycle()
local frames=frameCount
cycle();cycle()
assert(frameCount==frames,"theme change allocated frames: "..(frameCount-frames))
assert(input.editBox:HasFocus() and input:GetText()=="x")

-- Native skin behaviour
UI.SetTheme("blizzard")
assert(UI.SkinName()=="native")
drop:Click();assert(easyMenu and easyMenu.anchor==drop)
easyMenu.list[1].func();assert(drop:GetValue()=="a")
assert(easyMenu.list[2].hasArrow and easyMenu.list[2].menuList[1].text=="C")
UI.Menu(nil,"T",{{label="x"}});assert(easyMenu.anchor=="cursor" and easyMenu.list[1].isTitle)
popupShown=nil;UI.Confirm({text="t",onAccept=function() end});assert(popupShown=="KIKITA_CONFIRM")
key:Click();key:Fire("OnKeyDown","J");assert(key:GetValue()=="CTRL-J")
UI.SetTheme("dark")

-- One unit is one pixel; taller screens grow, the native skin stays as the game draws it.
GetCVar=function() return "2560x1440" end
assert(math.abs(UI.PixelScale()-768/1440)<1e-6)
GetCVar=function() return "3840x2160" end
assert(math.abs(UI.PixelScale()-1.5*768/2160)<1e-6)
local kit=UI.PixelScale();UI.SetTheme("blizzard");assert(UI.PixelScale()==kit,"same size in the game look");UI.SetTheme("dark")
-- The size from /kui scales every window: S is sm/md, L is lg/md of the controls.
local plain=UI.PixelScale()
assert(UI.SetDensity("large"));assert(math.abs(UI.PixelScale()-plain*40/34)<1e-6 and UI.ExportSettings().density=="large")
assert(UI.SetDensity("compact"));assert(math.abs(UI.PixelScale()-plain*28/34)<1e-6)
assert(not UI.SetDensity("huge"));assert(UI.SetDensity("normal"))
GetCVar=nil;assert(UI.PixelScale()==1)

-- Gallery, settings, transfer, session
SlashCmdList.KIKITAUIWS("gallery");assert(KikitaWoWUIGallery:IsShown())
SlashCmdList.KIKITAUIWS("");assert(KikitaWoWUISettings:IsShown())
for _,theme in ipairs({"light","blizzard","dark"}) do UI.SetTheme(theme) end
UI.OpenTransferWindow(false,"ui");UI.OpenTransferWindow(true,"ui")
local front=KikitaUI._dialogs[#KikitaUI._dialogs]
assert(front==KikitaWoWTransferWindow);KikitaWoWEscapeFrame:Hide();assert(not front:IsShown() and win:IsShown())
local plan=assert(UI.PrepareImport({theme="light",density="compact"},1))
assert(plan.apply() and UI.State.theme=="light" and plan.rollback() and UI.State.theme=="dark")
combat=true;assert(not UI.Reload());combat=false;assert(UI.Reload() and reloaded)

-- Any reload remembers the open windows; leaving the game does not.
local session=UI._sessionEvents
KikitaWoWUIDB.__kikitaView=nil;UI.Open()
session:Fire("OnEvent","PLAYER_LOGOUT")
assert(KikitaWoWUIDB.__kikitaView.states.ui,"saved on a reload nobody announced")
KikitaWoWUISettings:Hide();session:Fire("OnEvent","PLAYER_ENTERING_WORLD")
assert(KikitaWoWUISettings:IsShown() and not KikitaWoWUIDB.__kikitaView,"window comes back once")
session:Fire("OnEvent","PLAYER_LOGOUT");KikitaWoWUIDB.__kikitaView.at=time()-600
KikitaWoWUISettings:Hide();session:Fire("OnEvent","PLAYER_ENTERING_WORLD")
assert(not KikitaWoWUISettings:IsShown(),"an old save does not open windows at login")
UI.Open();Logout();session:Fire("OnEvent","PLAYER_LOGOUT")
assert(not KikitaWoWUIDB.__kikitaView,"logout does not remember windows")
session:Fire("OnEvent","LOGOUT_CANCEL");session:Fire("OnEvent","PLAYER_LOGOUT")
assert(KikitaWoWUIDB.__kikitaView,"a cancelled logout is forgotten")
KikitaWoWUIDB.__kikitaView=nil

-- Motion: appearing and colour changes run to the end and then stop.
local function advance() for _,f in ipairs(allFrames) do if f.scripts.OnUpdate and f:IsVisible() then f:Fire("OnUpdate",1) end end end
UI.SetTheme("dark");advance()
local moving=UI.Dialog("KikitaMotionTest","Motion",300,200);moving:Show()
assert(moving.alpha==0);advance();assert(moving.alpha==1)
local hover=UI.Button(moving,{label="Hover"})
hover:Fire("OnEnter");advance();hover:Fire("OnLeave");advance()
local toggled=UI.Switch(moving,"Switch",false);toggled:Click();advance()
assert(toggled.mark.thumbX==19)
UI.Toast("Motion");advance()
moving:Hide()

-- A press outside a focused edit box returns the keyboard to the game.
do
    local down,over=false,false
    IsMouseButtonDown=function() return down end
    MouseIsOver=function() return over end
    for _,make in ipairs({function() return UI.Input(UIParent,200) end,function() return UI.TextArea(UIParent,200,60,120) end}) do
        local eb=make().editBox
        local function frame() eb.scripts.OnUpdate(eb,0.1) end
        eb:SetFocus();down=true;frame();assert(eb:HasFocus(),"the click that focused stays")
        down=false;frame();over=true;down=true;frame();assert(eb:HasFocus(),"click inside")
        down=false;frame();over=false;down=true;frame();assert(not eb:HasFocus(),"click outside releases")
        down=false
    end
end

-- Stretching: limits, the saved size, the lit edge and the table that follows.
do
    local saved={}
    local dialog=UI.Dialog("KitResize","Resize",600,400)
    local tbl=UI.Table(dialog,400,200,{{key="a",title="A",width=100,grow=1},{key="b",title="B",width=40},{key="c",title="C"}},
        {{id=1,a="x",b="y",c="z"}})
    local width
    UI.Resizable(dialog,{store=function() return saved end,onResize=function(w,h) width=w;tbl:Resize(400+w-600,200+h-400) end})
    dialog:Show()
    assert(width==600)
    local down,x,y=false,0,0
    IsMouseButtonDown=function() return down end
    GetCursorPosition=function() return x,y end
    local scale=dialog:GetEffectiveScale()
    local function drag(grip,dx,dy)
        x,y,down=500,500,true
        grip.scripts.OnMouseDown(grip,"LeftButton")
        grip.scripts.OnUpdate(grip,.1)
        x,y=500+dx*scale,500+dy*scale
        grip.scripts.OnUpdate(grip,.1)
    end
    local corner=dialog.grips.BOTTOMRIGHT
    corner.scripts.OnEnter(corner)
    local function lit() local n={};for at,bend in pairs(dialog.bends) do if bend:IsShown() then n[#n+1]=at end end;table.sort(n);return table.concat(n," ") end
    assert(lit()=="BOTTOMLEFT BOTTOMRIGHT TOPRIGHT","both lit sides of a corner with their bends")
    corner.scripts.OnLeave(corner);assert(lit()=="")
    local right=dialog.grips.RIGHT
    right.scripts.OnEnter(right);assert(lit()=="BOTTOMRIGHT TOPRIGHT","a side with both its bends")
    right.scripts.OnLeave(right);corner.scripts.OnEnter(corner)
    x,y,down=500,500,true
    corner.scripts.OnMouseDown(corner,"LeftButton");corner.scripts.OnUpdate(corner,.1)
    assert(dialog:GetWidth()==600 and dialog:GetHeight()==400,"a press alone changes nothing")
    corner.scripts.OnMouseUp(corner)
    drag(corner,200,-100)
    assert(dialog:GetWidth()==800 and dialog:GetHeight()==500,"follows the cursor")
    -- The release never arrives (focus lost): the button state ends the drag.
    down=false;corner.scripts.OnUpdate(corner,.1)
    assert(not corner.scripts.OnUpdate,"drag ended without OnMouseUp")
    assert(saved.width==800 and saved.height==500 and width==800,"size is kept")
    local left=dialog.grips.LEFT
    drag(left,50,0);assert(dialog:GetWidth()==750,"left edge");down=false;left.scripts.OnUpdate(left,.1)
    drag(left,-50,0);assert(dialog:GetWidth()==800);left.scripts.OnMouseUp(left)
    GetCursorPosition=function() return 0,0 end
    IsMouseButtonDown=function() return false end
    assert(tbl:GetWidth()==600 and tbl.headers[1]:GetWidth()==200 and tbl.headers[2]:GetWidth()==40,"columns grow by share")
    local again=UI.Dialog("KitResizeAgain","Resize",600,400)
    saved.width=100
    UI.Resizable(again,{store=function() return saved end})
    assert(again:GetWidth()==600 and again:GetHeight()==500,"never below the built size")
    saved.width,saved.height=5000,5000
    again.LoadSize()
    assert(again:GetWidth()<=UIParent:GetWidth() and again:GetHeight()<=UIParent:GetHeight(),"cut to the screen")
    assert(saved.width==5000,"the stored size is not lost")
    saved.width,saved.height=nil,nil
    again.LoadSize();assert(again:GetWidth()==600 and again:GetHeight()==400,"no size means the built one")
    dialog:Hide()
end
