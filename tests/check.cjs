const fs=require('fs'),path=require('path'),assert=require('assert');
const parse=require('luaparse');
const {lua,lauxlib,lualib,to_luastring}=require('fengari');
const root=path.join(__dirname,'../KikitaWoWUI');
const files=fs.readFileSync(path.join(root,'KikitaWoWUI.toc'),'utf8').split(/\r?\n/).filter(x=>x.endsWith('.lua'));
for(const file of files) parse.parse(fs.readFileSync(path.join(root,file),'utf8'),{luaVersion:'5.1'});
const L=lauxlib.luaL_newstate();lualib.luaL_openlibs(L);
function run(s){if(lauxlib.luaL_dostring(L,to_luastring(s))!==lua.LUA_OK)throw Error(lua.lua_tojsstring(L,-1));}
run(fs.readFileSync(path.join(__dirname,'mock.lua'),'utf8'));
for(const file of files.filter(x=>x!=='Gallery.lua'))run(fs.readFileSync(path.join(root,file),'utf8'));
run(`
assert(KikitaUI.apiVersion==1)
assert(KikitaAddonsRegistry.ui.addon=='KikitaWoWUI')
local UI=KikitaUI
local old=UI.ExportSettings()
local assigned
local key=UI.Keybind(UIParent,'ALT-V',function(v) assigned=v end)
key.scripts.OnClick(key)
assert(key.keyboard)
key.scripts.OnKeyDown(key,'K')
assert(assigned=='CTRL-K' and not key.keyboard)
key.scripts.OnClick(key)
key.scripts.OnKeyDown(key,'ESCAPE')
assert(not key.keyboard)
key.scripts.OnClick(key)
key.scripts.OnEvent(key,'PLAYER_REGEN_DISABLED')
assert(not key.keyboard)
key.scripts.OnClick(key)
key.scripts.OnHide(key)
assert(not key.keyboard)
local plan=assert(UI.PrepareImport({theme='dark',density='compact'},1))
assert(UI.State.theme==old.theme)
assert(plan.apply())
assert(UI.State.theme=='dark' and KikitaWoWUIDB.density=='compact')
assert(plan.rollback())
assert(UI.State.theme==old.theme)
assert(not UI.PrepareImport({theme='bad',density='normal'},1))
assert(not UI.PrepareImport({theme='dark',density='normal'},2))
local changed={theme='dark',density='compact'}
plan=assert(UI.PrepareImport(changed,1))
changed.theme='bad'
assert(plan.apply())
assert(UI.State.theme=='dark')
assert(plan.rollback())
plan=assert(UI.PrepareImport({theme='dark',density='compact'},1))
combat=true
assert(not plan.apply())
combat=false
local text=assert(KikitaSettingsIO.Export('ui'))
local batch=assert(KikitaSettingsIO.Prepare(text,'ui'))
assert(KikitaSettingsIO.Commit(batch))
assert(not KikitaSettingsIO.Prepare('{"format":"kikita-settings","formatVersion":99,"addons":{}}','ui'))
for _,theme in ipairs({'blizzard','dark','light'}) do
 UI.State.theme=theme
 assert(UI.Dialog('Test'..theme,'Test',400,400))
 assert(UI.Button(UIParent,{label='Button'}))
 local input=UI.Input(UIParent,200,'value')
 assert(input.editBox)
 input:SetText('updated')
 assert(input:GetText()=='updated')
 input.editBox.scripts.OnEditFocusGained(input.editBox)
 input.editBox.scripts.OnEditFocusLost(input.editBox)
 assert(UI.TextArea(UIParent,200,60,100,'sample').editBox)
 local check=UI.Check(UIParent,'Check',true)
 check:SetChecked(false)
 assert(not check:GetChecked())
 assert(UI.Slider(UIParent,200,'Slider',1,80,1,20))
 assert(UI.RangeSlider(UIParent,200,'Range',1,80,20,40))
end
`);
console.log('Lua 5.1 syntax, settings transactions, JSON transfer, constructors in three themes passed');
run(`
function UIDropDownMenu_Initialize(frame, callback) frame.initialize=callback end
function UIDropDownMenu_SetWidth() end
function UIDropDownMenu_SetText() end
function UIDropDownMenu_CreateInfo() return {} end
function UIDropDownMenu_AddButton() end
GameTooltip=CreateFrame('Frame')
`);
run(fs.readFileSync(path.join(root,'Gallery.lua'),'utf8'));
run(`
for _,theme in ipairs({'blizzard','dark','light'}) do
 for _,density in ipairs({'compact','normal','large'}) do
  KikitaUI.State.theme=theme
  KikitaUI.State.density=density
  KikitaUI.Refresh()
 end
end
local before=frameCount
KikitaUI.Open()
KikitaUI.Open()
KikitaUI.Refresh()
assert(frameCount==before,'reopening creates frames')
KikitaUI.OpenTransfer(false)
KikitaUI.OpenTransfer(true)
`);
console.log('Gallery in nine theme/density combinations, frame reuse, transfer windows passed');
// Run the same component API with only the vendored native fallback loaded.
run('KikitaUI=nil');
run(fs.readFileSync(path.join(__dirname,'native-fallback.lua'),'utf8'));
run(`
assert(KikitaUI.IsNative())
local input=KikitaUI.Input(UIParent,200,'native')
assert(input.editBox==input)
input.scripts.OnEditFocusGained(input)
input.scripts.OnEditFocusLost(input)
local segmented=KikitaUI.Segmented(UIParent,{{'a','A'},{'b','B'}},'a',nil,200)
segmented:SetValue('b');assert(segmented:GetValue()=='b')
local dropdown=KikitaUI.Dropdown(UIParent,200,'a',nil,{{value='a',label='A'}})
dropdown:SetItems({{value='b',label='B'}});dropdown:SetValue('b');assert(dropdown:GetValue()=='b')
local range=KikitaUI.RangeSlider(UIParent,200,'Level',1,80,1,80)
range:SetValues(20,40);local a,b=range:GetValues();assert(a==20 and b==40)
local badge=KikitaUI.WithBadge(UIParent,0)
assert(not badge:IsShown());badge:SetCount(2);assert(badge:IsShown())
local key=KikitaUI.Keybind(UIParent,'',function(value) assigned=value end)
key.scripts.OnClick(key);key.capture.scripts.OnClick(key.capture,'Button4')
assert(assigned=='CTRL-BUTTON4' and not key.keyboard)
`);
console.log('Native fallback, editable fields, setters and mouse capture passed');
for(const saved of ['{settingsVersion=999,theme="future"}','true']) {
 run('KikitaWoWUIDB='+saved);
 run(fs.readFileSync(path.join(root,'Settings.lua'),'utf8'));
 run(`
 local before=KikitaWoWUIDB
 lastFrame.scripts.OnEvent(lastFrame,'ADDON_LOADED','KikitaWoWUI')
 assert(not KikitaUI.PrepareImport({theme='dark',density='normal'},1))
 assert(not KikitaUI.SavePreferences())
 assert(KikitaWoWUIDB==before)
 assert(not pcall(KikitaUI.ExportSettings))
 `);
}
console.log('Unknown and damaged SavedVariables preserved');
for(const name of ['Json','SettingsIO','TransferUI']) {
 const shared=path.join(__dirname,'../../.github/shared',name+'.lua');
 if(fs.existsSync(shared))assert.strictEqual(fs.readFileSync(path.join(root,name+'.lua'),'utf8'),fs.readFileSync(shared,'utf8'));
}
