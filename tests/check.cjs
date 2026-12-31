const fs=require("fs"),path=require("path"),assert=require("assert");
const parse=require("luaparse");
const {lua,lauxlib,lualib,to_luastring}=require("fengari");
const root=path.join(__dirname,"../KikitaWoWUI");
const files=fs.readFileSync(path.join(root,"KikitaWoWUI.toc"),"utf8").split(/\r?\n/).filter(x=>x.endsWith(".lua"));
for(const file of files) parse.parse(fs.readFileSync(path.join(root,file),"utf8"),{luaVersion:"5.1"});
const L=lauxlib.luaL_newstate();lualib.luaL_openlibs(L);
function run(s){if(lauxlib.luaL_dostring(L,to_luastring(s))!==lua.LUA_OK)throw Error(lua.lua_tojsstring(L,-1));}
run(fs.readFileSync(path.join(__dirname,"mock.lua"),"utf8"));
for(const file of files) run(fs.readFileSync(path.join(root,file),"utf8"));
run(fs.readFileSync(path.join(__dirname,"rendering.lua"),"utf8"));
run(fs.readFileSync(path.join(__dirname,"behavior.lua"),"utf8"));
run("previousUI=KikitaUI");
run(fs.readFileSync(path.join(__dirname,"native-fallback.lua"),"utf8"));
run("assert(KikitaUI==previousUI and KikitaUI.hasMedia, 'fallback must preserve standalone UI')");
run("KikitaUI=nil");
run(fs.readFileSync(path.join(__dirname,"native-fallback.lua"),"utf8"));
run("assert(KikitaUI.IsNative()); assert(KikitaUI.revision==3); assert(KikitaUI.Dialog(nil,'Native',392,300)); assert(KikitaUI.Input(UIParent,200,'native').editBox)");
run(fs.readFileSync(path.join(__dirname,"native-rendering.lua"),"utf8"));
for(const name of ["Json","SettingsIO","TransferUI"]){
    const shared=path.join(__dirname,"../../.github/shared",name+".lua");
    assert.strictEqual(fs.readFileSync(path.join(root,name+".lua"),"utf8"),fs.readFileSync(shared,"utf8"));
}
console.log("PASS: Lua 5.1 syntax, UI behavior, live themes, session, transfer, native fallback and shared copies");
