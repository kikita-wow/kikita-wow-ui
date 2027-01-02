-- Plain game look: stock 3.3.5a templates and textures only, no addon media.
-- Used when KikitaWoWUI is absent (bundled fallback) or the theme is "blizzard".
local UI=KikitaUI
local S={}
UI.Skins.native=S

S.thumbSize=32
S.nativeScrollbar=true

local TOOLTIP_BG="Interface\\Tooltips\\UI-Tooltip-Background"
local TOOLTIP_EDGE="Interface\\Tooltips\\UI-Tooltip-Border"

local function backdrop(frame,dialog,bg)
    frame:SetBackdrop({
        bgFile=bg or TOOLTIP_BG,
        edgeFile=dialog and "Interface\\DialogFrame\\UI-DialogBox-Border" or TOOLTIP_EDGE,
        tile=true,tileSize=dialog and 32 or 16,edgeSize=dialog and 32 or 12,
        insets=dialog and {left=8,right=8,top=8,bottom=8} or {left=3,right=3,top=3,bottom=3},
    })
    frame:SetBackdropColor(1,1,1,1)
    frame:SetBackdropBorderColor(1,1,1,1)
    frame.kuiBackdrop=true
end
local function dark(frame,alpha)
    backdrop(frame,false)
    frame:SetBackdropColor(0,0,0,alpha or .8)
end

local function texture(frame,key,layer,file)
    local t=UI.Part(frame,"native",key,function()
        local tex=frame:CreateTexture(nil,layer)
        if file then tex:SetTexture(file) end
        return tex
    end)
    t:Show()
    return t
end
-- A stock template child that never takes the mouse: our frame owns input.
local function stock(frame,kind,template,key)
    local child=UI.Part(frame,"native",key or "stock",function()
        local f=UI.Frame(kind,UI.NextName("Stock"),frame,template)
        f:EnableMouse(false)
        f:SetFrameLevel(frame:GetFrameLevel()+1)
        return f
    end)
    child:Show()
    return child
end

local function pressed(child,s)
    if s.disabled then child:Disable() else
        child:Enable()
        child:SetButtonState((s.down or s.selected) and "PUSHED" or "NORMAL")
    end
    if (s.hover or s.selected) and not s.disabled then child:LockHighlight() else child:UnlockHighlight() end
end

function S.text(fs)
    UI.StockFont(fs,fs.kuiObject)
    -- The game's faces at the kit's sizes: its own 10 px would be unreadably
    -- small at one unit per screen pixel.
    local face,_,flags=fs:GetFont()
    if face and fs.kuiSize then fs:SetFont(face,fs.kuiSize,flags) end
    local tone=fs.kuiTone
    if tone=="textMuted" then fs:SetTextColor(.7,.67,.6,1)
    elseif tone=="danger" then fs:SetTextColor(1,.3,.3,1)
    elseif tone=="ok" then fs:SetTextColor(.2,1,.2,1)
    elseif tone=="warn" then fs:SetTextColor(1,.5,.25,1)
    elseif tone=="gold" then fs:SetTextColor(1,.82,0,1) end
end

function S.surface(frame) dark(frame,.6) end
function S.divider(line)
    -- The stock divider art all but vanishes at one unit of height.
    line:SetTexture(UI.WHITE)
    line:SetVertexColor(.5,.5,.5,.5)
end
-- The stock dialog background is see-through; a dialog must be opaque, so keep only its border.
function S.dialog(f)
    backdrop(f,true,"Interface\\ChatFrame\\ChatFrameBackground")
    f:SetBackdropColor(.07,.06,.05,1)
end
function S.panel(f) dark(f,.6) end
function S.grip(f)
    local t=texture(f,"line","OVERLAY","Interface\\Buttons\\WHITE8X8")
    t:ClearAllPoints();t:SetAllPoints(f)
    t:SetVertexColor(1,.82,0,.9)
end
-- The stock border is only slightly rounded: a short bracket is enough.
function S.gripcorner(f,s)
    for _,part in ipairs({{"across",10,2},{"down",2,10}}) do
        local t=texture(f,part[1],"OVERLAY","Interface\\Buttons\\WHITE8X8")
        t:SetSize(part[2],part[3]);t:ClearAllPoints();t:SetPoint(s.at,f,s.at)
        t:SetVertexColor(1,.82,0,.9)
    end
end
function S.field(f,s)
    backdrop(f,false)
    f:SetBackdropColor(0,0,0,.75)
    if s.error then f:SetBackdropBorderColor(1,.2,.2,1) end
    f:SetAlpha(s.disabled and .5 or 1)
end

function S.button(b,s)
    b:SetAlpha(1)
    local label=b.label
    if b.textHost then b.textHost:ClearAllPoints();b.textHost:SetAllPoints(b) end
    UI.StockFont(label,s.disabled and "GameFontDisableSmall" or (s.hover or s.selected) and "GameFontHighlightSmall" or "GameFontNormalSmall")
    local face,_,flags=label:GetFont()
    if face then label:SetFont(face,12,flags) end
    if b.hint then UI.Text(b.hint,"textMuted",nil,"GameFontDisableSmall") end
    if s.style=="close" then
        local x=stock(b,"Button","UIPanelCloseButton")
        x:SetSize(32,32);x:ClearAllPoints();x:SetPoint("CENTER")
        pressed(x,s)
        return
    end
    local child=stock(b,"Button","UIPanelButtonTemplate")
    local inset=(s.style=="segment" or s.style=="tab" or s.iconOnly) and 0 or 3
    child:ClearAllPoints();child:SetPoint("CENTER")
    child:SetSize(b:GetWidth(),math.max(20,b:GetHeight()-inset*2))
    pressed(child,s)
    -- Inside a scroll frame the client draws a stock button over frames above
    -- it, so the caption has to belong to the stock button itself.
    UI.HostCaption(b,child)
    if b.icon then
        b.icon:SetVertexColor(1,1,1,s.disabled and .4 or 1)
    end
    if s.error then label:SetTextColor(1,.3,.3,1) end
end

function S.segmented() end
function S.tabbar(f)
    local line=texture(f,"line","BORDER")
    line:ClearAllPoints();line:SetPoint("BOTTOMLEFT",0,0);line:SetPoint("BOTTOMRIGHT",0,0);line:SetHeight(1)
    line:SetTexture(UI.WHITE);line:SetVertexColor(.5,.5,.5,1)
end

function S.check(f,s)
    local mark=f.mark
    local radio=s.type=="radio"
    mark:SetSize(24,24)
    local child=stock(mark,"CheckButton",radio and "UIRadioButtonTemplate" or "UICheckButtonTemplate")
    child:SetSize(radio and 16 or 24,radio and 16 or 24);child:ClearAllPoints();child:SetPoint("CENTER")
    child:SetChecked((s.checked or s.partial) and true or false)
    local tick=child:GetCheckedTexture()
    if tick then tick:SetDesaturated(s.partial and true or false) end
    if s.disabled then child:Disable() else child:Enable() end
    if s.hover and not s.disabled then child:LockHighlight() else child:UnlockHighlight() end
    UI.Text(f.label,s.disabled and "textMuted" or nil,nil,"GameFontHighlightSmall")
    f:SetAlpha(1)
end

local SLIDER={bgFile="Interface\\Buttons\\UI-SliderBar-Background",edgeFile="Interface\\Buttons\\UI-SliderBar-Border",
    tile=true,tileSize=8,edgeSize=8,insets={left=3,right=3,top=6,bottom=6}}
function S.slider(f,s)
    local track=UI.Part(f.bar,"native","track",function()
        local t=UI.Frame("Frame",nil,f.bar)
        t:SetPoint("LEFT",f.bar,"LEFT",0,0);t:SetPoint("RIGHT",f.bar,"RIGHT",0,0);t:SetHeight(17)
        t:SetFrameLevel(f.bar:GetFrameLevel())
        t:SetBackdrop(SLIDER)
        return t
    end)
    track:Show()
    f.value:ClearAllPoints();f.value:SetPoint("TOPRIGHT",f,"TOPRIGHT",0,0)
    for _,thumb in ipairs(f.thumbs) do
        local knob=texture(thumb,"knob","OVERLAY","Interface\\Buttons\\UI-SliderBar-Button-Horizontal")
        knob:SetAllPoints(thumb)
    end
    f:SetAlpha(s.disabled and .5 or 1)
end

function S.dropdown(f,s)
    local menu=stock(f,"Frame","UIDropDownMenuTemplate")
    UIDropDownMenu_SetWidth(menu,math.max(20,f:GetWidth()-32))
    menu:ClearAllPoints();menu:SetPoint("CENTER",f,"CENTER",0,-2)
    local arrow=_G[menu:GetName().."Button"]
    if arrow then arrow:EnableMouse(false) end
    UI.Text(f.label,s.disabled and "textMuted" or nil,nil,"GameFontHighlightSmall")
    f.label:ClearAllPoints();f.label:SetPoint("LEFT",f,"LEFT",18,0)
    f:SetAlpha(1)
end

function S.scroll() end

local function highlight(f,s)
    local glow=texture(f,"glow","BACKGROUND","Interface\\QuestFrame\\UI-QuestTitleHighlight")
    glow:SetAllPoints(f);glow:SetBlendMode("ADD")
    if s.selected then glow:SetVertexColor(1,.82,0,1)
    elseif s.hover and not s.disabled then glow:SetVertexColor(.5,.6,1,.8)
    else glow:Hide() end
end
function S.row(f,s)
    highlight(f,s)
    UI.Text(f.label,s.disabled and "textMuted" or s.gold and "gold" or s.danger and "danger" or nil,nil,"GameFontHighlightSmall")
    if f.hint then UI.Text(f.hint,"textMuted",nil,"GameFontHighlightSmall") end
    f:SetAlpha(1)
end

function S.spinner(f)
    local t=texture(f,"ring","ARTWORK","Interface\\Buttons\\UI-RotationRight-Button-Up")
    t:SetAllPoints(f)
end

function S.header(f,s)
    local bg=texture(f,"bg","BACKGROUND","Interface\\FriendsFrame\\WhoFrame-ColumnTabs")
    bg:SetAllPoints(f);bg:SetTexCoord(.078125,.90625,0,.75)
    UI.Text(f.label,nil,nil,s.hover and "GameFontNormalSmall" or "GameFontHighlightSmall")
    if s.sorted then f.label:SetText(f.title..(s.ascending and " ^" or " v")) else f.label:SetText(f.title) end
end

function S.itemslot(f,s)
    local bg=texture(f,"bg","BACKGROUND","Interface\\Buttons\\UI-Quickslot2")
    bg:ClearAllPoints();bg:SetPoint("CENTER");bg:SetSize(f:GetWidth()*1.7,f:GetHeight()*1.7)
    if s.error then bg:SetVertexColor(1,.2,.2,1) else bg:SetVertexColor(1,1,1,1) end
    local glow=texture(f,"glow","OVERLAY","Interface\\Buttons\\ButtonHilight-Square")
    glow:SetAllPoints(f);glow:SetBlendMode("ADD")
    if not s.hover and not s.selected then glow:Hide() end
    local edge=texture(f,"quality","OVERLAY","Interface\\Buttons\\UI-ActionButton-Border")
    edge:ClearAllPoints();edge:SetPoint("CENTER");edge:SetSize(f:GetWidth()*1.7,f:GetHeight()*1.7);edge:SetBlendMode("ADD")
    if s.quality and s.quality>1 then
        local r,g,b=GetItemQualityColor(s.quality)
        edge:SetVertexColor(r,g,b,1)
    else edge:Hide() end
    f:SetAlpha(s.locked and .45 or 1)
end

-- The game's own slot art stays; only quality and the pin are added.
function S.itemframe(f,s)
    for _,get in ipairs({"GetNormalTexture","GetPushedTexture","GetHighlightTexture"}) do
        local own=f[get](f)
        if own then own:SetAlpha(1) end
    end
    local icon=_G[(f:GetName() or "").."IconTexture"]
    if icon then icon:ClearAllPoints();icon:SetAllPoints(f) end
    local mark=UI.Part(f,"native","pin",function()
        local holder=UI.Frame("Frame",nil,f)
        holder:SetAllPoints(f);holder:SetFrameLevel(f:GetFrameLevel()+3)
        holder.edge=holder:CreateTexture(nil,"ARTWORK")
        holder.edge:SetTexture("Interface\\Buttons\\UI-ActionButton-Border");holder.edge:SetBlendMode("ADD")
        holder.edge:SetPoint("CENTER")
        holder.lock=holder:CreateTexture(nil,"OVERLAY")
        UI.SetIconTexture(holder.lock,"lock");holder.lock:SetSize(16,16);holder.lock:SetPoint("TOPLEFT",0,0)
        return holder
    end)
    mark:Show()
    mark.edge:SetSize(f:GetWidth()*1.7,f:GetHeight()*1.7)
    local r,g,b
    if s.selected then r,g,b=1,.82,0
    elseif s.quality and s.quality>1 then r,g,b=GetItemQualityColor(s.quality) end
    if r then mark.edge:SetVertexColor(r,g,b,1);mark.edge:Show() else mark.edge:Hide() end
    if s.pinned then mark.lock:Show() else mark.lock:Hide() end
end

function S.progress(f,s)
    f:SetHeight(18)
    f.label:ClearAllPoints();f.label:SetPoint("CENTER",f,"CENTER",0,0)
    backdrop(f,false)
    f:SetBackdropColor(0,0,0,.8)
    local fill=texture(f,"fill","ARTWORK","Interface\\TargetingFrame\\UI-StatusBar")
    local width,from=(f:GetWidth()-8)*s.value,0
    if s.unknown then
        local room=f:GetWidth()-8
        from=math.max(0,s.start*room)
        width=math.max(0,math.min(room,s.start*room+room*.4)-from)
    end
    fill:ClearAllPoints();fill:SetPoint("LEFT",4+from,0);fill:SetSize(math.max(1,width),f:GetHeight()-8)
    if s.variant=="ok" then fill:SetVertexColor(.1,.8,.1,1)
    elseif s.variant=="danger" then fill:SetVertexColor(.9,.15,.1,1)
    else fill:SetVertexColor(1,.7,0,1) end
    if width<1 then fill:Hide() end
    UI.Text(f.label,nil,nil,"GameFontHighlightSmall")
end

function S.alert(f,s)
    dark(f,.85)
    f.label:ClearAllPoints();f.label:SetPoint("LEFT",f,"LEFT",10,0);f.label:SetWidth(f:GetWidth()-20)
    local v=s.variant or "warn"
    if f.title then
        local room=f:GetWidth()-20-(f.action and f.action:GetWidth()+8 or 0)
        f.title:ClearAllPoints();f.title:SetPoint("TOPLEFT",f,"TOPLEFT",10,-8);f.title:SetWidth(room)
        UI.Text(f.title,"gold",nil,"GameFontNormalSmall")
        f.label:ClearAllPoints();f.label:SetPoint("TOPLEFT",f,"TOPLEFT",10,-26);f.label:SetWidth(room)
    end
    UI.Text(f.label,v=="accent" and "gold" or v,nil,"GameFontHighlightSmall")
end
function S.toast(f,s)
    S.alert(f,s)
    f.label:SetWidth(f:GetWidth()-40)
end
function S.showTooltip(target,title,text)
    local anchor=((target:GetRight() or 0)+220>UIParent:GetWidth()) and "ANCHOR_LEFT" or "ANCHOR_RIGHT"
    GameTooltip:SetOwner(target,anchor)
    GameTooltip:SetText(title,1,.82,0)
    if text then GameTooltip:AddLine(text,1,1,1,true) end
    GameTooltip:Show()
end
function S.hideTooltip() GameTooltip:Hide() end
function S.pill(f,s)
    dark(f,.85)
    UI.Text(f.label,s.variant=="accent" and "gold" or s.variant,nil,"GameFontHighlightSmall")
end
function S.badge(f) UI.Text(f.label,nil,nil,"GameFontHighlightSmall") end
function S.search() end

-- The layout of the game's own MiniMapTracking button (FrameXML/Minimap.xml).
function S.minimap(b,s)
    local back=texture(b,"back","BACKGROUND","Interface\\Minimap\\UI-Minimap-Background")
    back:SetSize(25,25);back:ClearAllPoints();back:SetPoint("TOPLEFT",2,-4);back:SetAlpha(.6)
    -- The icon sits on a child frame, so the ring is drawn there to stay above it.
    -- It is registered on the button, so that a change of skin hides it.
    local ring=UI.Part(b,"native","ring",function() return b.icon:GetParent():CreateTexture(nil,"OVERLAY") end)
    ring:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder");ring:Show()
    ring:SetSize(54,54);ring:ClearAllPoints();ring:SetPoint("TOPLEFT",b,"TOPLEFT",0,0)
    local glow=texture(b,"glow","HIGHLIGHT","Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
    glow:SetAllPoints(b);glow:SetBlendMode("ADD")
    b.icon:SetSize(20,20);b.icon:ClearAllPoints();b.icon:SetPoint("TOPLEFT",s.down and 8 or 6,s.down and -8 or -6)
    b:SetAlpha(s.disabled and .45 or 1)
end

-- Menus use the game's own dropdown lists.
local host
local function convert(items,spec)
    local list={}
    for _,item in ipairs(items) do
        local plain=spec.selected==nil
        local info={text=item.separator and " " or item.label,notCheckable=plain or nil}
        if item.separator or item.title then
            info.isTitle=true
        else
            info.disabled=item.disabled and true or nil
            if item.danger then info.colorCode="|cffff4040" end
            if item.children then
                info.hasArrow=true
                info.menuList=convert(item.children,spec)
            else
                if not plain then info.checked=item.value==spec.selected end
                info.func=function() CloseDropDownMenus();spec.onPick(item) end
            end
        end
        list[#list+1]=info
    end
    return list
end
-- The game's lists do not close on a click elsewhere: an invisible screen-wide
-- button under them does it (a second click on the dropdown included).
local catcher,hooked
local function dismissOnClick()
    local list=DropDownList1
    if not list then return end
    if not catcher then
        catcher=UI.Frame("Button",nil,UIParent)
        catcher:SetAllPoints(UIParent)
        catcher:SetFrameStrata("FULLSCREEN")
        catcher:RegisterForClicks("LeftButtonUp","RightButtonUp")
        catcher:SetScript("OnClick",function() S.closeMenus() end)
    end
    if not hooked then hooked=true;list:HookScript("OnHide",function() catcher:Hide() end) end
    for level=1,(UIDROPDOWNMENU_MAXLEVELS or 2) do
        local frame=_G["DropDownList"..level]
        if frame then frame:SetFrameStrata("FULLSCREEN_DIALOG") end
    end
    catcher:Show()
end
function S.openMenu(spec)
    if not host then host=UI.Frame("Frame",UI.NextName("Menu"),UIParent,"UIDropDownMenuTemplate") end
    local list=convert(spec.items,spec)
    if spec.title then table.insert(list,1,{text=spec.title,isTitle=true,notCheckable=true}) end
    EasyMenu(list,host,spec.cursor and "cursor" or spec.anchor,0,0,"MENU")
    dismissOnClick()
end
function S.closeMenus()
    if CloseDropDownMenus then CloseDropDownMenus() end
    if catcher then catcher:Hide() end
end

-- Confirmations use the game's StaticPopup.
function S.confirm(spec)
    StaticPopupDialogs.KIKITA_CONFIRM={
        text=spec.title and (spec.title.."\n\n"..spec.text) or spec.text,
        button1=spec.acceptLabel,button2=CANCEL,
        OnAccept=spec.onAccept,OnCancel=spec.onCancel,
        timeout=0,whileDead=1,hideOnEscape=1,
    }
    StaticPopup_Show("KIKITA_CONFIRM")
end
