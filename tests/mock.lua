combat=false
function InCombatLockdown() return combat end
function IsAddOnLoaded(name) return name=="KikitaWoWUI" end
function GetAddOnMetadata() return "0.2.0" end
function GetCursorPosition() return 0,0 end
function IsAltKeyDown() return false end
function IsControlKeyDown() return true end
function IsShiftKeyDown() return false end
function CloseDropDownMenus() end
function ReloadUI() reloaded=true end
UISpecialFrames={}
SlashCmdList={}
tinsert=table.insert
local methods={}
frameCount=0
allFrames={}
local meta={__index=function(t,k)
    if methods[k] then return methods[k] end
    if k:match("^[A-Z]") then return function() end end
end}
function CreateFrame(kind,name,parent,template)
    frameCount=frameCount+1
    local f=setmetatable({kind=kind,name=name,parent=parent,scripts={},text="",shown=true,w=100,h=100,level=1,scroll=0,range=0},meta)
    allFrames[#allFrames+1]=f
    if name then _G[name]=f end
    return f
end
function methods:SetScript(k,v) self.scripts[k]=v end
function methods:HookScript(k,v)
    local old=self.scripts[k]
    self.scripts[k]=old and function(...) old(...);v(...) end or v
end
function methods:GetScript(k) return self.scripts[k] end
function methods:GetName() return self.name end
function methods:GetParent() return self.parent end
function methods:GetObjectType() return self.kind end
function methods:GetRegions() end
function methods:SetSize(w,h) self.w=w;self.h=h end
function methods:SetWidth(w) self.w=w end
function methods:SetHeight(h) self.h=h end
function methods:GetWidth() return self.w end
function methods:GetHeight() return self.h end
function methods:GetStringWidth() return #(self.text or "")*6 end
function methods:GetStringHeight() return 14 end
function methods:GetFont() return "Font",12,"" end
function methods:SetText(v) self.text=v or "";if self.font then self.font.text=self.text end end
function methods:GetText() return self.text end
function methods:SetFontString(v) self.font=v end
function methods:GetFontString() return self.font end
function methods:CreateTexture(_,_,_,_) return CreateFrame("Texture",nil,self) end
function methods:CreateFontString(_,_,_) return CreateFrame("FontString",nil,self) end
function methods:SetChecked(v) self.checked=v and true or false end
function methods:GetChecked() return self.checked end
function methods:Hide() if self.shown then self.shown=false;if self.scripts.OnHide then self.scripts.OnHide(self) end end end
function methods:Show() if not self.shown then self.shown=true;if self.scripts.OnShow then self.scripts.OnShow(self) end end end
function methods:IsShown() return self.shown end
function methods:IsEnabled() return true end
function methods:GetFrameLevel() return self.level end
function methods:SetFrameLevel(n) self.level=n end
function methods:GetEffectiveScale() return 1 end
function methods:GetCenter() return self.x or 500,self.y or 384 end
function methods:GetPoint() return "CENTER",UIParent,"CENTER",0,0 end
function methods:SetVerticalScroll(n) self.scroll=n end
function methods:GetVerticalScroll() return self.scroll end
function methods:GetVerticalScrollRange() return self.range end
function methods:SetScrollChild(c) self.child=c end
function methods:HasFocus() return self.focus or false end
function methods:SetFocus() self.focus=true;if self.scripts.OnEditFocusGained then self.scripts.OnEditFocusGained(self) end end
function methods:ClearFocus() if self.focus then self.focus=false;if self.scripts.OnEditFocusLost then self.scripts.OnEditFocusLost(self) end end end
function methods:EnableKeyboard(v) self.keyboard=v end
function methods:RegisterEvent(e) self.events=self.events or {};self.events[e]=true end
function methods:UnregisterEvent(e) if self.events then self.events[e]=nil end end
function FireEvent(event,...)
    for _,f in ipairs(allFrames) do
        if f.events and f.events[event] and f.scripts.OnEvent then f.scripts.OnEvent(f,event,...) end
    end
end
UIParent=CreateFrame("Frame","UIParent")
UIParent:SetSize(1000,768)
DEFAULT_CHAT_FRAME=CreateFrame("Frame")
function DEFAULT_CHAT_FRAME:AddMessage() end
GameTooltip=CreateFrame("GameTooltip")
