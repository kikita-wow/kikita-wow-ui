local UI=KikitaUI
local function T(...) return KikitaLocale.Shared(...) end

-- Dialogs share one Escape entry so only the front window is dismissed.
local dialogs=UI._dialogs or {}
UI._dialogs=dialogs
local escape=UI._escape
-- The front window Escape may close: one the player keeps open is passed over.
local function escapable()
    for i=#dialogs,1,-1 do if not dialogs[i].kuiKeepOpen then return dialogs[i] end end
end
local function updateEscape()
    if not escape then return end
    if escapable() then escape:Show()
    elseif escape:IsShown() then UI._internalHide=true;escape:Hide();UI._internalHide=false end
end
local function removeDialog(f)
    for i=#dialogs,1,-1 do if dialogs[i]==f then table.remove(dialogs,i) end end
end
-- The game has about 128 frame levels, and past the last one a window's shadow
-- lands on its own face. So windows are stacked tightly, each taking only the
-- levels its parts need. Returns the first level free above this window.
local function setDialogLevel(dialog,base)
    local frames={}
    local function collect(frame)
        frames[#frames+1]={frame,frame:GetFrameLevel()}
        for _,child in ipairs({frame:GetChildren()}) do collect(child) end
    end
    collect(dialog)
    local low,high=frames[1][2],frames[1][2]
    for _,item in ipairs(frames) do low,high=math.min(low,item[2]),math.max(high,item[2]) end
    local delta=base-low
    for _,item in ipairs(frames) do item[1]:SetFrameLevel(item[2]+delta) end
    return high+delta+1
end
function UI.FocusDialog(f)
    if not f or not f:IsShown() or dialogs[#dialogs]==f then return end
    removeDialog(f);dialogs[#dialogs+1]=f
    local base=1
    for _,d in ipairs(dialogs) do base=setDialogLevel(d,base) end
    updateEscape()
end
local function ensureEscape()
    if escape then return end
    local name="KikitaWoWEscapeFrame"
    if _G[name] then name=UI.NextName("Escape") end
    escape=UI.Frame("Frame",name,UIParent)
    UI._escape=escape
    escape:Hide()
    escape:SetScript("OnHide",function()
        if UI._internalHide then return end
        if UI.State.activePopover then UI.CloseAllMenus()
        elseif UI.cancelCapture then UI.cancelCapture()
        elseif escapable() then escapable():Hide() end
        updateEscape()
    end)
    table.insert(UISpecialFrames,name)
end

-- keep: Escape leaves this window alone; only its own close button and the
-- addon's commands close it.
function UI.KeepOpen(f,keep)
    f.kuiKeepOpen=keep and true or false
    updateEscape()
end
function UI.Dialog(name,title,width,height,subtitle)
    ensureEscape()
    local f=UI.Frame("Frame",name,UIParent)
    f._kuiDialog=true
    f:SetSize(width or 460,height or 500)
    f:SetPoint("CENTER")
    f:SetFrameStrata("DIALOG")
    f:SetMovable(true);f:SetClampedToScreen(true);f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart",function(self) UI.FocusDialog(self);self:StartMoving() end)
    f:SetScript("OnDragStop",function(self) self:StopMovingOrSizing() end)
    f:HookScript("OnMouseDown",function(self) UI.FocusDialog(self) end)
    f:HookScript("OnShow",function(self) UI.FocusDialog(self) end)
    f:HookScript("OnHide",function(self) removeDialog(self);UI.CloseAllMenus();updateEscape() end)
    local heading=UI.Label(f,title,16,nil,"GameFontNormalLarge")
    heading:SetPoint("LEFT",f,"TOPLEFT",17,-27)
    local sub=UI.Label(f,subtitle or "",12,"textMuted","GameFontHighlightSmall")
    sub:SetPoint("LEFT",f,"TOPLEFT",17,-47)
    local line=UI.Divider(f)
    local function layoutHeader()
        local y=sub:GetText() and sub:GetText()~="" and -66 or -55
        line:ClearAllPoints()
        line:SetPoint("TOPLEFT",16,y);line:SetPoint("TOPRIGHT",-16,y)
    end
    f.SetSubtitle=function(_,s) sub:SetText(s or "");layoutHeader() end
    f.SetTitle=function(_,s) heading:SetText(s or "") end
    local close=UI.CloseButton(f,function() f:Hide() end)
    close:SetPoint("TOPRIGHT",-17,-17)
    f.close=close
    local _,paint=UI.Widget(f,"dialog")
    UI.OnTheme(f,paint)
    layoutHeader()
    UI.Scaled(f,true)
    f:HookScript("OnShow",UI.ApplyScale)
    f:HookScript("OnShow",function() local appear=UI.Skin().appear;if appear then appear(f,6) end end)
    f:Hide()
    return f
end

if not UI._scaleEvents then
    local events=UI.Frame("Frame")
    UI._scaleEvents=events
    events:RegisterEvent("DISPLAY_SIZE_CHANGED")
    events:RegisterEvent("UI_SCALE_CHANGED")
    events:SetScript("OnEvent",function() UI.RefreshScale() end)
end

-- Edges and corners that stretch a window. Each lights the sides it moves.
local GRIPS={
    {"TOP",{"TOP"}},{"BOTTOM",{"BOTTOM"}},{"LEFT",{"LEFT"}},{"RIGHT",{"RIGHT"}},
    {"TOPLEFT",{"TOP","LEFT"}},{"BOTTOMRIGHT",{"BOTTOM","RIGHT"}},
    {"TOPRIGHT",{"TOP","RIGHT"}},{"BOTTOMLEFT",{"BOTTOM","LEFT"}},
}
local EDGE,CORNER,ROUND=6,12,10 -- ROUND: the radius of a dialog corner

-- opts: store() -> the addon's own table for width and height, onResize(w,h),
-- minWidth, minHeight (the size the window was built with by default),
-- horizontal (only the width stretches: the height follows the contents),
-- onStop() after the player releases a side.
function UI.Resizable(f,opts)
    opts=opts or {}
    local minW,minH=opts.minWidth or f:GetWidth(),opts.minHeight or f:GetHeight()
    local function screen(scale)
        return math.max(minW,math.floor(UIParent:GetWidth()/scale)-16),
            math.max(minH,math.floor(UIParent:GetHeight()/scale)-16)
    end
    local function clamp(v,low,high) return math.max(low,math.min(high,tonumber(v) or low)) end
    -- Takes the size from the store: at build and after an import. A size made
    -- on a bigger screen is cut to this one; the store keeps what it had.
    local function load()
        local store=opts.store and opts.store()
        local maxW,maxH=screen(UI.PixelScale())
        if opts.horizontal then f:SetWidth(clamp(store and store.width,minW,maxW))
        else f:SetSize(clamp(store and store.width,minW,maxW),clamp(store and store.height,minH,maxH)) end
        UI.ApplyScale(f)
    end
    load()
    f.LoadSize=load
    local lines={}
    for _,side in ipairs({"TOP","BOTTOM","LEFT","RIGHT"}) do
        local line=UI.Frame("Frame",nil,f)
        line:SetFrameLevel(f:GetFrameLevel()+14)
        if side=="TOP" or side=="BOTTOM" then
            line:SetHeight(2)
            line:SetPoint(side.."LEFT",f,side.."LEFT",ROUND,0);line:SetPoint(side.."RIGHT",f,side.."RIGHT",-ROUND,0)
        else
            line:SetWidth(2)
            line:SetPoint("TOP"..side,f,"TOP"..side,0,-ROUND);line:SetPoint("BOTTOM"..side,f,"BOTTOM"..side,0,ROUND)
        end
        local _,paint=UI.Widget(line,"grip")
        UI.OnTheme(line,paint)
        line:Hide()
        lines[side]=line
    end

    -- The bend that joins the two lit sides of a corner.
    local bends={}
    for _,at in ipairs({"TOPLEFT","TOPRIGHT","BOTTOMLEFT","BOTTOMRIGHT"}) do
        local bend=UI.Frame("Frame",nil,f)
        bend:SetFrameLevel(f:GetFrameLevel()+14)
        bend:SetSize(ROUND,ROUND);bend:SetPoint(at,f,at)
        local s,paint=UI.Widget(bend,"gripcorner")
        s.at=at
        UI.OnTheme(bend,paint)
        bend:Hide()
        bends[at]=bend
    end

    -- The client's own StartSizing jumps when it misses the release of the
    -- button (focus lost while dragging), so the size follows the cursor here.
    local grips,sizing={},nil
    -- A lit side includes the bends at both of its ends.
    local function light(grip,on)
        for _,side in ipairs(grip.sides) do if on then lines[side]:Show() else lines[side]:Hide() end end
        for at,bend in pairs(bends) do
            for _,side in ipairs(grip.sides) do
                if at:find(side) then if on then bend:Show() else bend:Hide() end end
            end
        end
    end
    local function cursor()
        local x,y=GetCursorPosition()
        local scale=f:GetEffectiveScale()
        return x/scale,y/scale
    end
    local function stop()
        local grip=sizing
        if not grip then return end
        sizing=nil
        grip:SetScript("OnUpdate",nil)
        local saved=opts.store and opts.store()
        if saved then saved.width,saved.height=math.floor(f:GetWidth()+.5),math.floor(f:GetHeight()+.5) end
        if not MouseIsOver(grip) then light(grip,false) end
        if opts.onStop then opts.onStop() end
    end
    local function start(grip,point)
        local left,top,w,h=f:GetLeft(),f:GetTop(),f:GetWidth(),f:GetHeight()
        if not left or not top then return end
        local x,y=cursor()
        local maxW,maxH=screen(f:GetScale() or 1)
        -- Anchored by the corner, the untouched sides stay where they are.
        f:ClearAllPoints();f:SetPoint("TOPLEFT",UIParent,"BOTTOMLEFT",left,top)
        local lastW,lastH=w,h
        sizing=grip;light(grip,true)
        grip:SetScript("OnUpdate",function()
            if not IsMouseButtonDown("LeftButton") then return stop() end
            local nowX,nowY=cursor()
            local dx,dy=nowX-x,nowY-y
            local width,height=w,h
            if point:find("RIGHT") then width=clamp(w+dx,minW,maxW) elseif point:find("LEFT") then width=clamp(w-dx,minW,maxW) end
            if point:find("TOP") then height=clamp(h+dy,minH,maxH) elseif point:find("BOTTOM") then height=clamp(h-dy,minH,maxH) end
            -- A grid window keeps to whole columns while it is dragged.
            if opts.snapWidth then width=opts.snapWidth(width) end
            if width==lastW and height==lastH then return end
            lastW,lastH=width,height
            f:ClearAllPoints()
            f:SetPoint("TOPLEFT",UIParent,"BOTTOMLEFT",
                point:find("LEFT") and left+w-width or left,point:find("TOP") and top+height-h or top)
            if opts.horizontal then f:SetWidth(width) else f:SetSize(width,height) end
        end)
    end
    for _,def in ipairs(GRIPS) do
        local point=def[1]
        if not opts.horizontal or point=="LEFT" or point=="RIGHT" then
        local grip=UI.Frame("Frame",nil,f)
        grip.sides=def[2]
        grip:SetFrameLevel(f:GetFrameLevel()+(#def[2]==2 and 16 or 15))
        if #def[2]==2 then
            grip:SetSize(CORNER,CORNER);grip:SetPoint(point,f,point)
        elseif point=="TOP" or point=="BOTTOM" then
            grip:SetHeight(EDGE)
            grip:SetPoint(point.."LEFT",f,point.."LEFT",CORNER,0);grip:SetPoint(point.."RIGHT",f,point.."RIGHT",-CORNER,0)
        else
            grip:SetWidth(EDGE)
            grip:SetPoint("TOP"..point,f,"TOP"..point,0,-CORNER);grip:SetPoint("BOTTOM"..point,f,"BOTTOM"..point,0,CORNER)
        end
        grip:EnableMouse(true)
        grip:SetScript("OnEnter",function(self) if not sizing then light(self,true) end end)
        grip:SetScript("OnLeave",function(self) if not sizing then light(self,false) end end)
        grip:SetScript("OnMouseDown",function(self,button)
            if button~="LeftButton" then return end
            UI.FocusDialog(f)
            start(self,point)
        end)
        grip:SetScript("OnMouseUp",stop)
        grips[point]=grip
        end
    end
    f:HookScript("OnHide",function()
        stop()
        for _,line in pairs(lines) do line:Hide() end
        for _,bend in pairs(bends) do bend:Hide() end
    end)
    f.grips,f.bends=grips,bends
    -- True while the player holds an edge. OnSizeChanged also comes, a frame
    -- late, after the addon's own SetSize.
    f.IsSizing=function() return sizing~=nil end
    if opts.onResize then
        f:HookScript("OnSizeChanged",function() opts.onResize(f:GetWidth(),f:GetHeight()) end)
        opts.onResize(f:GetWidth(),f:GetHeight())
    end
end

function UI.CaptureDialog(f)
    if not f or not f:IsShown() then return nil end
    local x,y=f:GetCenter()
    local px,py=UIParent:GetCenter()
    if not x or not y or not px or not py then return nil end
    local scale=f:GetEffectiveScale()/UIParent:GetEffectiveScale()
    local order=0
    for i,d in ipairs(dialogs) do if d==f then order=i;break end end
    return {x=x-px/scale,y=y-py/scale,order=order}
end
function UI.RestoreDialog(f,state)
    if not f or type(state)~="table" or type(state.x)~="number" or type(state.y)~="number" then return end
    f:ClearAllPoints();f:SetPoint("CENTER",UIParent,"CENTER",state.x,state.y)
end

-- The store belongs to the registering addon. View state is never exported.
local views=UI._views or {}
UI._views=views
-- A reload can start in many ways: the typed command, another addon, the server.
-- All of them raise PLAYER_LOGOUT and none says it is a reload, so the open
-- windows are saved whenever the player has not asked to leave the game.
local LEAVE,FRESH=30,60 -- seconds: the logout countdown is 20; a reload is quick
if not UI._sessionEvents then
    local events=UI.Frame("Frame")
    UI._sessionEvents=events
    local left
    local function leave() left=GetTime() end
    for _,name in ipairs({"Logout","Quit","ForceLogout","ForceQuit"}) do
        if _G[name] then hooksecurefunc(name,leave) end
    end
    events:RegisterEvent("PLAYER_ENTERING_WORLD")
    events:RegisterEvent("PLAYER_LOGOUT")
    events:RegisterEvent("LOGOUT_CANCEL")
    events:SetScript("OnEvent",function(_,event)
        if event=="LOGOUT_CANCEL" then left=nil;return end
        if event=="PLAYER_LOGOUT" and not (left and GetTime()-left<LEAVE) then UI.SaveViews();return end
        local stores,pending={},{}
        for _,view in pairs(views) do
            local store=view.store()
            if type(store)=="table" then
                if stores[store]==nil then
                    stores[store]=store.__kikitaView or false
                    store.__kikitaView=nil
                end
                local saved=stores[store]
                if event=="PLAYER_ENTERING_WORLD" and type(saved)=="table" and saved.version==1
                    and saved.at and time()-saved.at<FRESH and saved.states and saved.states[view.id] then
                    pending[#pending+1]={view=view,state=saved.states[view.id]}
                end
            end
        end
        table.sort(pending,function(a,b) return (a.state.order or 0)<(b.state.order or 0) end)
        for _,item in ipairs(pending) do item.view.restore(item.state) end
    end)
end
function UI.RegisterView(id,getStore,capture,restore)
    views[id]={id=id,store=getStore,capture=capture,restore=restore}
end
-- Remembers the open windows so that they come back after the reload.
function UI.SaveViews()
    local stores={}
    for _,view in pairs(views) do
        local store=view.store()
        if type(store)=="table" then
            stores[store]=stores[store] or {}
            local state=view.capture()
            if state then stores[store][view.id]=state end
        end
    end
    for store,states in pairs(stores) do
        store.__kikitaView=next(states) and {version=1,at=time(),states=states} or nil
    end
end
function UI.Reload()
    if InCombatLockdown() then return nil,T("ui.reloadCombat") end
    UI.SaveViews()
    ReloadUI()
    return true
end

-- Older names of the same components, kept for addons written against them.
for _,name in ipairs({"Button","CloseButton","Segmented","Pill","Alert","WithBadge","Dropdown","Input","TextArea","Check","Slider","RangeSlider"}) do
    UI["UI_"..name]=UI[name]
end
