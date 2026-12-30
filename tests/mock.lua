combat=false
function InCombatLockdown() return combat end
function IsAddOnLoaded(name) return name=='KikitaWoWUI' end
function GetAddOnMetadata() return '0.1.0' end
function GetCursorPosition() return 0,0 end
function IsAltKeyDown() return false end
function IsControlKeyDown() return true end
function IsShiftKeyDown() return false end
function CloseDropDownMenus() end
function ScrollingEdit_OnTextChanged() end
function ScrollingEdit_OnCursorChanged() end
function ScrollingEdit_OnUpdate() end
UISpecialFrames={}
SlashCmdList={}
tinsert=table.insert
local methods={}
frameCount=0
local meta={__index=function(t,k)
 if methods[k] then return methods[k] end
 if k:sub(1,3)=='Get' then return function() return 100 end end
 if k:match('^[A-Z]') then return function() end end
 return nil
end}
function CreateFrame(kind,name,parent,template)
 frameCount=frameCount+1
 local f=setmetatable({name=name,parent=parent,scripts={},text='',shown=true},meta)
 lastFrame=f
 if name then
  _G[name]=f
  _G[name..'ScrollBar']=setmetatable({scripts={}},meta)
  _G[name..'ScrollBarScrollUpButton']=setmetatable({scripts={}},meta)
  _G[name..'ScrollBarScrollDownButton']=setmetatable({scripts={}},meta)
 end
 return f
end
function methods:SetScript(k,v) self.scripts[k]=v end
function methods:EnableKeyboard(value) self.keyboard=value end
function methods:HookScript(k,v) self.scripts[k]=v end
function methods:GetName() return self.name end
function methods:SetText(v) self.text=v end
function methods:GetText() return self.text end
function methods:SetChecked(value) self.checked=value and true or false end
function methods:GetChecked() return self.checked end
function methods:GetFont() return 'Font',12,'' end
function methods:CreateTexture() return CreateFrame('Texture') end
function methods:CreateFontString() return CreateFrame('FontString') end
function methods:GetFontString() return CreateFrame('FontString') end
function methods:GetNormalTexture() return CreateFrame('Texture') end
function methods:GetHighlightTexture() return CreateFrame('Texture') end
function methods:GetPushedTexture() return CreateFrame('Texture') end
function methods:GetDisabledTexture() return CreateFrame('Texture') end
function methods:Hide() self.shown=false end
function methods:Show() self.shown=true end
function methods:IsShown() return self.shown end
function methods:IsEnabled() return true end
function methods:GetMinMaxValues() return 1,80 end
function methods:GetPoint() return 'CENTER',UIParent,'CENTER',0,0 end
function methods:GetChildren() end
UIParent=CreateFrame('Frame','UIParent')
DEFAULT_CHAT_FRAME=CreateFrame('Frame')
