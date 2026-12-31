local UI=KikitaUI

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
    local children={}
    local function collect(frame)
        children[#children+1]={frame,frame:GetFrameLevel()}
        for _,child in ipairs({frame:GetChildren()}) do collect(child) end
    end
    collect(dialog)
    local delta=level-children[1][2]
    for _,item in ipairs(children) do item[1]:SetFrameLevel(math.max(0,item[2]+delta)) end
end
function UI.FocusDialog(f)
    if not f or not f:IsShown() then return end
    if dialogs[#dialogs]==f then return end
    removeDialog(f);dialogs[#dialogs+1]=f
    for i,d in ipairs(dialogs) do setDialogLevel(d,20+(i-1)*40) end
    updateEscape()
end
local function ensureEscape()
    if escape then return end
    escape=UI.Frame("Frame","KikitaWoWEscapeFrame",UIParent)
    UI._escape=escape
    escape:Hide()
    escape:SetScript("OnHide",function()
        if UI._internalHide then return end
        if UI.State.activePopover then UI.CloseAllMenus()
        elseif UI.cancelCapture then UI.cancelCapture()
        elseif dialogs[#dialogs] then dialogs[#dialogs]:Hide() end
        updateEscape()
    end)
    table.insert(UISpecialFrames,"KikitaWoWEscapeFrame")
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
    f:HookScript("OnHide",function(self)
        removeDialog(self);UI.CloseAllMenus();updateEscape()
    end)
    local heading=UI.Label(f,title,16,nil,"GameFontNormalLarge")
    heading:SetPoint("TOPLEFT",16,-16)
    local sub=UI.Label(f,subtitle or "",12,nil,"GameFontHighlightSmall")
    sub:SetPoint("TOPLEFT",16,-38)
    local line=f:CreateTexture(nil,"ARTWORK")
    line:SetHeight(1)
    local function layoutHeader()
        local y=sub:GetText() and sub:GetText()~="" and -59 or -49
        line:ClearAllPoints()
        line:SetPoint("TOPLEFT",16,y);line:SetPoint("TOPRIGHT",-16,y)
    end
    f.SetSubtitle=function(_,s) sub:SetText(s or "");layoutHeader() end
    f.SetTitle=function(_,s) heading:SetText(s or "") end
    local close=UI.CloseButton(f,function() f:Hide() end)
    close:SetPoint("TOPRIGHT",-16,-14)
    UI.OnTheme(f,function()
        local p=UI.Pal()
        if UI.IsNative() then
            UI.BoxVisible(f,false)
            f:SetBackdrop({bgFile=UI.WHITE,
                edgeFile="Interface\\DialogFrame\\UI-DialogBox-Border",tile=true,tileSize=32,edgeSize=32,
                insets={left=11,right=12,top=12,bottom=11}})
            f:SetBackdropColor(0.06,0.06,0.06,1)
        else
            f:SetBackdrop(nil);UI.DrawRoundedBox(f,10,p.bgDialog,p.bdStrong);UI.BoxVisible(f,true)
        end
        UI.SetSolid(line,UI.IsNative() and {0.55,0.48,0.30,1} or p.bdSubtle)
    end)
    layoutHeader()
    f:Hide()
    return f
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
    local stores={}
    local pending={}
    for _,view in pairs(views) do
        local store=view.store()
        if type(store)=="table" then
            if stores[store]==nil then
                stores[store]=store.__kikitaView or false
                store.__kikitaView=nil
            end
            local saved=stores[store]
            if event=="PLAYER_ENTERING_WORLD" then
                if type(saved)=="table" and saved.version==1 and saved.states and saved.states[view.id] then
                    pending[#pending+1]={view=view,state=saved.states[view.id]}
                end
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
    if InCombatLockdown() then return nil,"Перезагрузка недоступна в бою" end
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

function UI.Keybind(parent, value, onChange, width)
    local current=value or ""
    local button,capture
    local function stop()
        button:EnableKeyboard(false)
        button:UnregisterEvent("PLAYER_REGEN_DISABLED")
        button:SetScript("OnKeyDown",nil)
        button:SetText("Клавиша "..current)
        if capture then capture:Hide() end
        if UI.cancelCapture==stop then UI.cancelCapture=nil end
    end
    local function captured(key)
        if key=="ESCAPE" then stop();return end
        if key=="LSHIFT" or key=="RSHIFT" or key=="LCTRL" or key=="RCTRL" or key=="LALT" or key=="RALT" or key=="SHIFT" or key=="CTRL" or key=="ALT" or key=="UNKNOWN" then return end
        if key=="ENTER" or key=="NUMPADENTER" or key=="PRINTSCREEN" then return end
        local prefix=(IsAltKeyDown() and "ALT-" or "")..(IsControlKeyDown() and "CTRL-" or "")..(IsShiftKeyDown() and "SHIFT-" or "")
        current=prefix..key
        stop()
        if onChange then onChange(current) end
    end
    button=UI.Button(parent,{label="Клавиша "..current,width=width or 240,onClick=function()
        if InCombatLockdown() then return end
        if UI.cancelCapture then UI.cancelCapture() end
        UI.cancelCapture=stop
        button:SetText("Нажмите клавишу")
        button:EnableKeyboard(true)
        button:RegisterEvent("PLAYER_REGEN_DISABLED")
        button:SetScript("OnKeyDown",function(_,key) captured(key) end)
        capture:Show()
    end})
    capture=UI.Frame("Button",nil,button)
    capture:SetAllPoints(UIParent)
    capture:SetFrameStrata("FULLSCREEN_DIALOG")
    capture:SetFrameLevel(button:GetFrameLevel()+30)
    capture:RegisterForClicks("AnyUp")
    capture:SetScript("OnClick",function(_,mouse)
        captured(({MiddleButton="BUTTON3",Button4="BUTTON4",Button5="BUTTON5"})[mouse] or "ESCAPE")
    end)
    capture:Hide()
    button.capture=capture
    button.SetValue=function(_,key) current=key or "";stop() end
    button.GetValue=function() return current end
    button.CancelCapture=stop
    button:SetScript("OnEvent",stop)
    button:HookScript("OnHide",stop)
    button:EnableKeyboard(false)
    return button
end
function UI.Tooltip(target,title,text)
    target:HookScript("OnEnter",function(self)
        local anchor=((self:GetRight() or 0)+220>UIParent:GetWidth()) and "ANCHOR_LEFT" or "ANCHOR_RIGHT"
        GameTooltip:SetOwner(self,anchor)
        GameTooltip:SetText(title,1,0.82,0)
        if text then GameTooltip:AddLine(text,1,1,1,true) end
        GameTooltip:Show()
    end)
    target:HookScript("OnLeave",function() GameTooltip:Hide() end)
    target:HookScript("OnHide",function() GameTooltip:Hide() end)
end
