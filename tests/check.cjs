// Lua 5.1 syntax, component behavior in both skins and the bundled fallback.
// A frame model, not the game client: looks must still be checked in WoW.
const fs=require('fs'),path=require('path'),assert=require('assert');
const root=path.join(__dirname,'../KikitaWoWUI');
const parse=require('luaparse'),{lua,lauxlib,lualib,to_luastring}=require('fengari');
const {bundle}=require('../tools/sync-shared.cjs');
const read=file=>fs.readFileSync(file,'utf8');
const toc=read(path.join(root,'KikitaWoWUI.toc')).split(/\r?\n/).filter(x=>x.endsWith('.lua')).map(x=>x.replace(/\\/g,'/'));
for(const file of toc) parse.parse(read(path.join(root,file)),{luaVersion:'5.1'});
const native=bundle();parse.parse(native,{luaVersion:'5.1'});
function state(){
 const L=lauxlib.luaL_newstate();lualib.luaL_openlibs(L);
 const run=(code,name)=>{if(lauxlib.luaL_loadbuffer(L,to_luastring(code),null,to_luastring('@'+name))!==lua.LUA_OK||lua.lua_pcall(L,0,0,0)!==lua.LUA_OK)throw Error(lua.lua_tojsstring(L,-1))};
 run(read(path.join(__dirname,'mock.lua')),'mock.lua');
 return run;
}
let run=state();
for(const file of toc) run(read(path.join(root,file)),file);
run(read(path.join(__dirname,'behavior.lua')),'behavior.lua');
run('previous=KikitaUI','check');run(native,'dist/UI.lua');run('assert(KikitaUI==previous and KikitaUI.hasMedia)','check');
run=state();
run(read(path.join(root,'Locale.lua')),'Locale.lua');run(read(path.join(root,'Locale-enUS.lua')),'Locale-enUS.lua');run(read(path.join(root,'Locale-ruRU.lua')),'Locale-ruRU.lua');
run(native,'dist/UI.lua');run(read(path.join(__dirname,'native.lua')),'native.lua');
run=state();
run(read(path.join(root,'Locale.lua')),'Locale.lua');run(read(path.join(root,'Locale-enUS.lua')),'Locale-enUS.lua');run(read(path.join(root,'Locale-ruRU.lua')),'Locale-ruRU.lua');
run('old={apiVersion=1,revision=4,hasMedia=true};KikitaUI=old','check');run(native,'dist/UI.lua');
run('assert(KikitaUI~=old and KikitaUI.revision==6 and old.revision==4 and not old.Dialog)','check');
for(const file of toc) assert(fs.existsSync(path.join(root,file)),file);
for(const file of toc.filter(x=>x.startsWith('Widgets/'))) assert(!/IsNative\(\)/.test(read(path.join(root,file)))||file==='Widgets/Inputs.lua',file+' branches on the theme');
console.log(`PASS: ${toc.length} TOC files, components in both skins, theme switching, native fallback`);
