-- Every component on one screen, to check looks in the real client: /kui gallery
local UI=KikitaUI
local _,NS=...
local L=NS and NS.L or function(key) return key end
local window

local function build()
    local f=UI.Dialog("KikitaWoWUIGallery",L("gallery.title"),760,600)
    local pages={}
    local function page(key)
        local p=UI.Frame("Frame",nil,f)
        p:SetPoint("TOPLEFT",f,"TOPLEFT",16,-108);p:SetSize(728,476)
        p:Hide()
        pages[key]=p
        return p
    end
    local function show(key)
        for name,p in pairs(pages) do if name==key then p:Show() else p:Hide() end end
    end
    local tabs=UI.Tabs(f,{{value="controls",label=L("gallery.controls")},{value="data",label=L("gallery.lists")},{value="feedback",label=L("gallery.messages")},{value="nav",label=L("gallery.nav")}},"controls",show,380)
    tabs:SetPoint("TOPLEFT",f,"TOPLEFT",16,-62)
    -- Looks can be compared in place: every existing control repaints itself.
    local look=UI.Segmented(f,{{"dark","Dark"},{"light","Light"},{"blizzard","WoW"}},UI.State.theme,function(v) UI.SetTheme(v) end,260)
    look:SetPoint("TOPRIGHT",f,"TOPRIGHT",-16,-62)

    local c=page("controls")
    local function at(frame,x,y) frame:SetPoint("TOPLEFT",c,"TOPLEFT",x,-y);return frame end
    local x=0
    for _,v in ipairs({{L("gallery.primary"),"primary"},{L("gallery.default")},{L("gallery.danger"),"danger"},{L("gallery.ghost"),"ghost"}}) do
        at(UI.Button(c,{label=v[1],variant=v[2],width=110}),x,0);x=x+118
    end
    at(UI.Button(c,{label=L("gallery.disabled"),disabled=true,width=110}),x,0)
    x=0
    for _,size in ipairs({"sm","md","lg"}) do at(UI.Button(c,{label=size,size=size,width=80,badge=2}),x,46+(40-UI.CtrlH(size))/2);x=x+90 end
    at(UI.Input(c,220,L("gallery.input")),0,96)
    at(UI.Search(c,220,L("gallery.search")),232,96)
    at(UI.Input(c,72,"80",nil,true),464,96)
    at(UI.TextArea(c,300,70,120,L("gallery.textarea")),0,140)
    at(UI.Check(c,L("gallery.check"),true),320,140)
    at(UI.Radio(c,L("gallery.radio"),true),320,168)
    at(UI.Switch(c,L("gallery.switch"),true),320,196)
    at(UI.Segmented(c,{{"a",L("gallery.all")},{"b",L("gallery.alliance")},{"c",L("gallery.horde")}},"a",nil,300),0,240)
    at(UI.Slider(c,300,L("gallery.slider"),0,100,5,40),0,284)
    at(UI.RangeSlider(c,300,L("gallery.range"),1,80,20,60),320,284)
    local items={{value="a",label=L("gallery.say")},{value="b",label=L("gallery.guild")},{label=L("gallery.northrend"),children={{value="c",label=L("gallery.dalaran")},{value="d",label=L("gallery.icecrown")}}}}
    at(UI.Dropdown(c,220,"b",nil,items),0,344)
    at(UI.Keybind(c,"ALT-CTRL-V",nil,220),232,344)
    at(UI.Button(c,{label=L("gallery.menu"),width=120,onClick=function(self)
        UI.Menu(self,L("gallery.menu"),{{label=L("gallery.open"),icon="folder"},{label=L("gallery.disabled"),icon="lock",disabled=true},{separator=true},{label=L("gallery.delete"),icon="trash",danger=true,func=function()
            UI.Confirm({title=L("gallery.deleteAsk"),text=L("gallery.deleteText"),acceptLabel=L("gallery.delete")})
        end}})
    end}),464,344)

    local d=page("data")
    local names={}
    for i=1,200 do names[i]={value=i,label=L("gallery.item",i),hint=i%7==0 and L("gallery.hint") or nil,disabled=i==3} end
    local list=UI.List(d,260,300,names)
    list:SetPoint("TOPLEFT",d,"TOPLEFT",0,0)
    local rows={}
    for i=1,100 do rows[i]={id=i,name=L("gallery.player",i),level=(i*7)%80+1,guild=i%3==0 and L("gallery.guildN",i) or ""} end
    local tbl=UI.Table(d,440,300,{{key="name",title=L("gallery.name"),width=150},{key="level",title=L("gallery.level"),width=60},{key="guild",title=L("gallery.guild")}},rows)
    tbl:SetPoint("TOPLEFT",d,"TOPLEFT",280,0)
    local icon="Interface\\Icons\\INV_Misc_Herb_19"
    local slots={false,{texture=icon,count=20,quality=1},{texture=icon,quality=2},{texture=icon,quality=3},{texture=icon,quality=4},{texture=icon,quality=5},{texture=icon,locked=true},{texture=icon,error=true}}
    for i,item in ipairs(slots) do
        local slot=UI.ItemSlot(d)
        slot:SetItem(item or nil)
        slot:SetPoint("TOPLEFT",d,"TOPLEFT",(i-1)*42,-320)
    end

    local m=page("feedback")
    local y=0
    for _,v in ipairs({{"accent",L("gallery.applied"),L("gallery.toneAccent")},{"ok",L("gallery.saved"),L("gallery.toneOk")},{"warn",L("gallery.notFound"),L("gallery.toneWarn")},{"danger",L("gallery.failed"),L("gallery.toneDanger")}}) do
        local alert=UI.Alert(m,420,v[2],v[1]);alert:SetPoint("TOPLEFT",m,"TOPLEFT",0,-y);y=y+44
        local pill=UI.Pill(m,v[3],v[1]);pill:SetPoint("TOPLEFT",m,"TOPLEFT",440,-y+38)
    end
    local progress=UI.Progress(m,420,.45,L("gallery.scanning"));progress:SetPoint("TOPLEFT",m,"TOPLEFT",0,-y-8)
    local toast=UI.Button(m,{label=L("gallery.toast"),width=120,onClick=function() UI.Toast(L("gallery.saved")) end})
    toast:SetPoint("TOPLEFT",m,"TOPLEFT",0,-y-42)
    UI.Tooltip(toast,L("gallery.tooltip"),L("gallery.tooltipText"))
    local empty=UI.Empty(m,420,L("gallery.emptyTitle"),L("gallery.emptyText"),L("gallery.reset"))
    empty:SetPoint("TOPLEFT",m,"TOPLEFT",0,-y-90)

    local n=page("nav")
    local names={{"grid",L("gallery.addons")},{"update",L("gallery.updates"),3},{"journal",L("gallery.journal")},{"gear",L("gallery.settings")}}
    local items={}
    for i,v in ipairs(names) do
        items[i]=UI.NavItem(n,{icon=v[1],label=v[2],badge=v[3],active=i==1,onClick=function(self)
            for _,item in ipairs(items) do item:SetActive(item==self) end
        end})
        items[i]:SetPoint("TOPLEFT",n,"TOPLEFT",0,-(i-1)*38)
    end
    local alert=UI.Alert(n,420,L("gallery.closeGame"),"warn",{title=L("gallery.running"),action={label=L("gallery.retry")}})
    alert:SetPoint("TOPLEFT",n,"TOPLEFT",220,0)
    local running=UI.Progress(n,420,0);running:SetValue(nil);running:SetPoint("TOPLEFT",n,"TOPLEFT",220,-76)
    local spinner=UI.Spinner(n,28);spinner:SetPoint("TOPLEFT",n,"TOPLEFT",220,-96)
    local partial=UI.Check(n,L("gallery.partial"));partial:SetPartial(true);partial:SetPoint("TOPLEFT",n,"TOPLEFT",270,-98)
    local nothing=UI.Empty(n,420,L("gallery.noFolder"),L("gallery.chooseFolder"),L("gallery.choose"),nil,"folder")
    nothing:SetPoint("TOPLEFT",n,"TOPLEFT",220,-140)

    show("controls")
    return f
end

function UI.OpenGallery()
    window=window or build()
    window:Show();UI.FocusDialog(window)
end
