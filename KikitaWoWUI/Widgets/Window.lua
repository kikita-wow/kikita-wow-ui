local UI=KikitaUI
local function T(...) return KikitaLocale.Shared(...) end

-- Dialogs share one Escape entry so only the front window is dismissed.
local dialogs=UI._dialogs or {}
UI._dialogs=dialogs
local escape=UI._escape
local function updateEscape()
    if not escape then return end
    if #dialogs>0 then escape:Show()
    elseif escape:IsShown() then UI._internalHide=true;escape:Hide();UI._internalHide=false end
end
local function removeDialog(f)
    for i=#dialogs,1,-1 do if dialogs[i]==f then table.remove(dialogs,i) end end
end
local function setDialogLevel(dialog,level)
    local frames={}
    local function collect(frame)
        frames[#frames+1]={frame,frame:GetFrameLevel()}
        for _,child in ipairs({frame:GetChildren()}) do collect(child) end
    end
    collect(dialog)
    local delta=level-frames[1][2]
    for _,item in ipairs(frames) do item[1]:SetFrameLevel(math.max(0,item[2]+delta)) end
end
function UI.FocusDialog(f)
    if not f or not f:IsShown() or dialogs[#dialogs]==f then return end
    removeDialog(f);dialogs[#dialogs+1]=f
    for i,d in ipairs(dialogs) do setDialogLevel(d,20+(i-1)*40) end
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
        elseif dialogs[#dialogs] then dialogs[#dialogs]:Hide() end
        updateEscape()
    end)
    table.insert(UISpecialFrames,name)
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
if not UI._sessionEvents then
    local events=UI.Frame("Frame")
    UI._sessionEvents=events
    events:RegisterEvent("PLAYER_ENTERING_WORLD")
    events:RegisterEvent("PLAYER_LOGOUT")
    events:SetScript("OnEvent",function(_,event)
        if event=="PLAYER_LOGOUT" and UI._reloading then return end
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
                    and saved.states and saved.states[view.id] then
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
function UI.Reload()
    if InCombatLockdown() then return nil,T("ui.reloadCombat") end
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
        store.__kikitaView=next(states) and {version=1,states=states} or nil
    end
    UI._reloading=true
    ReloadUI()
    return true
end

-- Older names of the same components, kept for addons written against them.
for _,name in ipairs({"Button","CloseButton","Segmented","Pill","Alert","WithBadge","Dropdown","Input","TextArea","Check","Slider","RangeSlider"}) do
    UI["UI_"..name]=UI[name]
end
