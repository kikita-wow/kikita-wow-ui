-- A small WoW 3.3.5 frame model. Templates retain their identity and stock art.
unpack=unpack or table.unpack
combat=false
function InCombatLockdown() return combat end
function IsAddOnLoaded(name) return name=="KikitaWoWUI" end
function GetLocale() return "ruRU" end
function GetAddOnMetadata() return "0.2.1" end
function GetCursorPosition() return 0,0 end
function IsAltKeyDown() return false end
function IsControlKeyDown() return true end
function IsShiftKeyDown() return false end
function CloseDropDownMenus() end
function ReloadUI() reloaded=true end
function UIDropDownMenu_SetWidth(f,w) f.dropdownWidth=w;f:SetWidth(w+25) end
function UIDropDownMenu_SetText(f,t) f.dropdownText=t end
function UIDropDownMenu_Initialize(f,fn) f.initialize=fn end
function UIDropDownMenu_CreateInfo() return {} end
menuEntries={}
function UIDropDownMenu_AddButton(info,level) menuEntries[#menuEntries+1]={info=info,level=level} end
UISpecialFrames={}
SlashCmdList={}
-- The client's own ways out, as the session code sees them.
time=time or os.time
local clock=1000
GetTime=GetTime or function() return clock end
function Logout() end
function Quit() end
function hooksecurefunc(name,after)
    local old=_G[name]
    _G[name]=function(...) old(...);after(...) end
end
tinsert=table.insert
local methods={}
frameCount=0
allFrames={}
local meta={__index=function(_,k)
    if methods[k] then return methods[k] end
    if tostring(k):match("^[A-Z]") then error("Unsupported frame member: "..tostring(k)) end
end}
local templates={UIPanelButtonTemplate=true,UIPanelCloseButton=true,InputBoxTemplate=true,
    UIPanelScrollFrameTemplate=true,UICheckButtonTemplate=true,UIRadioButtonTemplate=true,
    UIDropDownMenuTemplate=true,OptionsSliderTemplate=true,UIPanelScrollBarTemplate=true}
function CreateFrame(kind,name,parent,template)
    assert(not template or templates[template],"Unknown template: "..tostring(template))
    frameCount=frameCount+1
    local f=setmetatable({kind=kind,name=name,parent=parent,template=template,scripts={},text="",shown=true,
        w=100,h=100,level=parent and (parent.level or 0)+1 or 1,scroll=0,range=0,enabled=true,alpha=1,points={}},meta)
    allFrames[#allFrames+1]=f
    if name then _G[name]=f end
    if template=="UIPanelButtonTemplate" then
        f.font=CreateFrame("FontString",nil,f)
        f.font.fontObject="GameFontNormal";f.font:SetPoint("CENTER",f,"CENTER",0,0)
        f.normal=CreateFrame("Texture",nil,f);f.normal:SetTexture("Interface\\Buttons\\UI-Panel-Button-Up")
    elseif template=="InputBoxTemplate" then
        f.fontObject="ChatFontNormal"
        for _,part in ipairs({"Left","Middle","Right"}) do
            local t=CreateFrame("Texture",name..part,f)
            t:SetTexture("Interface\\Common\\Common-Input-Border")
        end
    elseif template=="UIPanelScrollFrameTemplate" then
        local bar=CreateFrame("Slider",name.."ScrollBar",f,"UIPanelScrollBarTemplate")
        CreateFrame("Button",name.."ScrollBarScrollUpButton",bar)
        CreateFrame("Button",name.."ScrollBarScrollDownButton",bar)
    end
    return f
end
function methods:SetScript(k,v) self.scripts[k]=v end
function methods:HookScript(k,v)
    local old=self.scripts[k]
    self.scripts[k]=old and function(...) old(...);v(...) end or v
end
function methods:GetScript(k) return self.scripts[k] end
function methods:Fire(k,...) if self.scripts[k] then self.scripts[k](self,...) end end
function methods:Click(mouse) if self.enabled then self:Fire("OnClick",mouse or "LeftButton") end end
function methods:GetName() return self.name end
function methods:SetParent(p) self.parent=p end
function methods:SetDrawLayer(l) self.layer=l end
function methods:GetParent() return self.parent end
function methods:GetObjectType() return self.kind end
function methods:GetChildren()
    local children={}
    for _,f in ipairs(allFrames) do
        if f.parent==self and f.kind~="Texture" and f.kind~="FontString" then children[#children+1]=f end
    end
    return unpack(children)
end
function methods:SetSize(w,h)
    local changed=self.w~=w or self.h~=h
    self.w=w;self.h=h
    if changed then self:Fire("OnSizeChanged",w,h) end
end
function methods:SetWidth(w) self:SetSize(w,self.h) end
function methods:SetHeight(h) self:SetSize(self.w,h) end
function methods:GetWidth() return self.w end
function methods:GetHeight() return self.h end
function methods:SetPoint(...) self.points[#self.points+1]={...} end
function methods:ClearAllPoints() self.points={} end
function methods:SetAllPoints(f) self.points={{"ALL",f}} end
function methods:GetPoint(i) return unpack(self.points[i or 1] or {}) end
function methods:GetStringWidth()
    local _,continuations=(self.text or ""):gsub("[\128-\191]","")
    return (#(self.text or "")-continuations)*6
end
function methods:GetStringHeight() return 14 end
function methods:GetFont() return unpack(self.fontSpec or {"Font",12,""}) end
function methods:SetFont(...) self.fontSpec={...};return 1 end
function methods:SetFontObject(obj) self.fontObject=obj;self.textColor=nil;self.shadow=nil end
function methods:SetTextColor(...) self.textColor={...} end
function methods:GetTextColor() return unpack(self.textColor or {1,1,1,1}) end
function methods:SetShadowOffset(...) self.shadow={...} end
function methods:GetShadowOffset() return unpack(self.shadow or {1,-1}) end
function methods:SetText(v) self.text=v or "";if self.font then self.font.text=self.text end end
function methods:GetText() return self.text end
function methods:SetFontString(v) self.font=v end
function methods:GetFontString() return self.font end
function methods:CreateTexture(_,layer) local t=CreateFrame("Texture",nil,self);t.layer=layer;return t end
function methods:CreateFontString(_,layer,obj)
    local t=CreateFrame("FontString",nil,self);t.layer=layer;t.fontObject=obj;return t
end
function methods:SetTexture(t) self.texture=t end
function methods:SetVertexColor(...) self.vertex={...} end
function methods:SetTexCoord(...) self.texcoord={...} end
function methods:GetNormalTexture() return self.normal end
function methods:GetPushedTexture() return self.pushed end
function methods:GetHighlightTexture() return self.light end
function methods:SetBlendMode(v) self.blend=v end
function methods:SetBackdrop(b) self.backdrop=b end
function methods:SetBackdropColor(...) self.backdropColor={...} end
function methods:SetBackdropBorderColor(...) self.borderColor={...} end
function methods:SetChecked(v) self.checked=v and true or false end
function methods:GetChecked() return self.checked end
function methods:Hide() if self.shown then self.shown=false;self:Fire("OnHide") end end
function methods:Show() if not self.shown then self.shown=true;self:Fire("OnShow") end end
function methods:IsShown() return self.shown end
function methods:IsEnabled() return self.enabled end
function methods:Enable() if not self.enabled then self.enabled=true;self:Fire("OnEnable") end end
function methods:Disable() if self.enabled then self.enabled=false;self:Fire("OnDisable") end end
function methods:SetAlpha(v) self.alpha=v end
function methods:SetButtonState(v) self.buttonState=v end
function methods:LockHighlight() self.highlight=true end
function methods:UnlockHighlight() self.highlight=false end
function methods:GetFrameLevel() return self.level end
function methods:SetFrameLevel(n) self.level=n end
function methods:GetEffectiveScale() return 1 end
function methods:SetScale(v) self.scale=v end
function methods:GetScale() return self.scale or 1 end
function methods:SetSpacing(v) self.spacing=v end
function methods:IsVisible() local f=self;while f do if not f.shown then return false end f=f.parent end return true end
function methods:GetNumPoints() return #self.points end
function methods:GetCenter() return self.x or 500,self.y or 384 end
function methods:GetLeft() return 0 end
function methods:GetRight() return self.w end
function methods:GetTop() return self.h end
function methods:GetBottom() return 0 end
function methods:SetVerticalScroll(n) self.scroll=n;self:Fire("OnVerticalScroll",n) end
function methods:GetVerticalScroll() return self.scroll end
function methods:GetVerticalScrollRange() return self.range end
function methods:SetScrollChild(c) self.child=c end
function methods:SetMinMaxValues(a,b) self.min=a;self.max=b end
function methods:SetValue(v) self.value=v;self:Fire("OnValueChanged",v) end
function methods:GetValue() return self.value end
function methods:HasFocus() return self.focus or false end
function methods:SetFocus() if not self.focus then self.focus=true;self:Fire("OnEditFocusGained") end end
function methods:ClearFocus() if self.focus then self.focus=false;self:Fire("OnEditFocusLost") end end
function methods:EnableKeyboard(v) self.keyboard=v end
function methods:RegisterEvent(e) self.events=self.events or {};self.events[e]=true end
function methods:UnregisterEvent(e) if self.events then self.events[e]=nil end end
function FireEvent(event,...)
    for _,f in ipairs(allFrames) do if f.events and f.events[event] then f:Fire("OnEvent",event,...) end end
end
-- Explicitly supported methods that do not affect the tested geometry.
for _,name in ipairs({"EnableMouse","EnableMouseWheel","SetAutoFocus","SetClampedToScreen",
    "SetDesaturated","SetFrameStrata","SetHitRectInsets","SetJustifyH","SetJustifyV",
    "SetMaxLetters","SetMovable","SetMultiLine","SetNumeric","SetTextInsets","SetValueStep",
    "RegisterForClicks","RegisterForDrag","StartMoving","StopMovingOrSizing",
    "UpdateScrollChildRect","HighlightText","SetOwner","AddLine","AddMessage"}) do
    methods[name]=function() end
end
UIParent=CreateFrame("Frame","UIParent")
UIParent:SetSize(1000,768)
DEFAULT_CHAT_FRAME=CreateFrame("Frame")
function DEFAULT_CHAT_FRAME:AddMessage() end
GameTooltip=CreateFrame("GameTooltip")

-- Client API used by the new kit, on top of the copied 3.3.5 frame model.
math.atan2=math.atan2 or math.atan
CANCEL,ACCEPT,SEARCH="Cancel","Accept","Search"
Minimap=CreateFrame("Frame","Minimap");Minimap:SetSize(140,140)
function GetItemQualityColor() return 1,1,1 end
StaticPopupDialogs={}
function StaticPopup_Show(which) popupShown=which end
function EasyMenu(list,host,anchor) easyMenu={list=list,host=host,anchor=anchor} end
local probe=getmetatable(UIParent).__index
local methods
for i=1,10 do
    local name,value=debug.getupvalue(probe,i)
    if name=="methods" then methods=value end
end
function methods:SetBlendMode(v) self.blend=v end
function methods:GetCheckedTexture() return nil end
function methods:CreateAnimationGroup()
    local group={playing=false}
    function group:CreateAnimation() return {SetDegrees=function() end,SetDuration=function() end} end
    function group:SetLooping() end
    function group:Play() self.playing=true end
    function group:Stop() self.playing=false end
    return group
end
function methods:SetHyperlink(v) self.link=v end
function methods:GetStringHeight() return self.stringHeight or 14 end

function IsMouseButtonDown() return false end
function MouseIsOver() return false end

