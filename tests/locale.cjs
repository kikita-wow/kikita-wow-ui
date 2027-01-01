// Localisation, generated fallback and compatibility with release 0.2.1 (tests/fixtures).
const fs=require("fs"),path=require("path"),assert=require("assert");
const {lua,lauxlib,lualib,to_luastring}=require("fengari");
const sync=require("../tools/sync-shared.cjs");
const root=path.join(__dirname,"../KikitaWoWUI"),shared=path.join(__dirname,"../../.github/shared");
const old=path.join(__dirname,"fixtures/0.2.1");
const read=file=>fs.readFileSync(file,"utf8").replace(/\r/g,"");
const tocFiles=dir=>read(path.join(dir,"KikitaWoWUI.toc")).split("\n").filter(x=>x.endsWith(".lua")&&!x.startsWith("#")).map(x=>x.replace(/\\/g,"/"));
const files=tocFiles(root);

// Generated and copied files.
assert.strictEqual(read(path.join(shared,"UI.lua")),sync.bundle(),"shared/UI.lua differs from the generator; run tools/sync-shared.cjs");
assert.strictEqual(read(path.join(__dirname,"native-fallback.lua")),sync.bundle());
for(const name of [...sync.locales,"Json.lua","SettingsIO.lua","TransferUI.lua"])
    assert.strictEqual(read(path.join(root,name)),read(path.join(shared,name)),name);

// Cyrillic only in language files, comments and Notes-ruRU.
for(const file of files.filter(x=>!x.includes("ruRU")))assert(!/[а-яё]/i.test(read(path.join(root,file)).replace(/--[^\n]*/g,"")),"Cyrillic in "+file);
const toc=read(path.join(root,"KikitaWoWUI.toc"));
assert(!/[а-яё]/i.test(toc.replace(/^## Notes-ruRU:.*$/m,""))&&/^## Notes: .+$/m.test(toc)&&/^## Notes-ruRU: .+$/m.test(toc),"TOC notes");

function environment(locale){
    const L=lauxlib.luaL_newstate();lualib.luaL_openlibs(L);
    function run(source,name){
        const chunk=to_luastring(source);
        if(lauxlib.luaL_loadbuffer(L,chunk,chunk.length,to_luastring("@"+(name||"test")))!==lua.LUA_OK)throw Error(lua.lua_tojsstring(L,-1));
        lua.lua_pushstring(L,to_luastring("KikitaWoWUI"));lua.lua_getglobal(L,to_luastring("NS"));
        if(lua.lua_pcall(L,2,0,0)!==lua.LUA_OK)throw Error(locale+": "+lua.lua_tojsstring(L,-1));
    }
    run(read(path.join(__dirname,"mock.lua")));
    run("NS={};DEFAULT_CHAT_FRAME={AddMessage=function() end};GetLocale=function() return '"+locale+"' end");
    return {run,load:(dir,list)=>{for(const file of list)run(read(path.join(dir,file)),file);}};
}

const use="KikitaUI.Open();KikitaUI.OpenTransfer(false);KikitaUI.OpenTransfer(true);assert(KikitaWoWTransferWindow:IsShown());assert(KikitaSettingsIO.Export('ui'));"
    +"assert(KikitaSettingsIO.Prepare(KikitaSettingsIO.Export('ui')))";
const expected={ruRU:["Тема и общие компоненты интерфейса"],enUS:["Theme and shared interface components"],deDE:["Theme and shared interface components"]};
for(const [locale,[description]] of Object.entries(expected)){
    const game=environment(locale);
    game.load(root,files);game.run(use);
    game.run("assert(KikitaAddonsRegistry.ui.description=='"+description+"')");
    game.run(`
    local function holders(value)
        local result={};for item in value:gmatch('%%[%d%.]*%a') do result[#result+1]=item end
        return table.concat(result,' ')
    end
    for _,set in ipairs({KikitaLocale.Shared,NS.L}) do
        local en,ru=set.languages.enUS.strings,set.languages.ruRU.strings
        for key in pairs(ru) do assert(en[key]~=nil,'no English: '..key) end
        for key,value in pairs(en) do
            local other=assert(ru[key],'no Russian: '..key)
            assert(type(value)==type(other),'plural mismatch: '..key)
            local first=type(value)=='table' and value[1] or value
            for _,forms in ipairs({value,other}) do
                for _,form in ipairs(type(forms)=='table' and forms or {forms}) do assert(holders(form)==holders(first),'placeholders: '..key) end
            end
        end
    end`);
    for(const file of files){
        const code=read(path.join(root,file)).replace(/--[^\n]*/g,"");
        for(const [,prefix,key] of code.matchAll(/\b([LT])\("([\w.]+)"\s*[,)]/g))
            game.run("assert("+(prefix==="L"?"NS.L":"KikitaLocale.Shared")+".languages.enUS.strings['"+key+"'],'unknown key "+key+"')");
    }
}

const lib=["UI.lua","Json.lua","SettingsIO.lua","TransferUI.lua"];
const oldLib=(game)=>{game.load(path.join(old,"lib"),["UI.lua"]);game.load(path.join(old,"addon"),lib.slice(1));};
const revisions=ui=>"assert(KikitaUI.apiVersion==1 and KikitaUI.hasMedia and KikitaUI.revision=="+ui
    +" and KikitaSettingsJSON.revision==3 and KikitaSettingsIO.revision==5 and KikitaUI.transferRevision==6)";

// New KikitaWoWUI, then an addon released with the old shared files: nothing is replaced.
let game=environment("enUS");
game.load(root,files);
game.run("before={KikitaUI.Dialog,KikitaSettingsJSON.Encode,KikitaSettingsIO.Prepare,KikitaUI.OpenTransferWindow}");
oldLib(game);
game.run("assert(before[1]==KikitaUI.Dialog and before[2]==KikitaSettingsJSON.Encode and before[3]==KikitaSettingsIO.Prepare and before[4]==KikitaUI.OpenTransferWindow)");
game.run(revisions(5));game.run(use);

// Old KikitaWoWUI, then a new addon: the addon gets its own native copy, the old one stays as it is.
game=environment("enUS");
game.load(path.join(old,"addon"),tocFiles(path.join(old,"addon")));
game.run("oldDialog=KikitaUI.Dialog;api={};for k,v in pairs(KikitaUI) do api[k]=type(v) end");
game.load(shared,[...sync.locales,...lib]);
game.run("assert(oldDialog~=KikitaUI.Dialog and KikitaUI.revision==5 and not KikitaUI.hasMedia)");
game.run("assert(KikitaUI.Dialog(nil,'New',400,300));KikitaUI.OpenTransferWindow(false,'ui');assert(KikitaSettingsIO.Prepare(KikitaSettingsIO.Export('ui')))");
game.run("local ok,why=KikitaSettingsJSON.Decode('{');assert(not ok and not why:find('[\\208\\209]'),'English errors')");

// Public API only grows.
const api=environment("enUS");
api.load(path.join(old,"addon"),tocFiles(path.join(old,"addon")));
// Drawing internals of 0.2.1: no addon used them, the new kit has its own.
api.run("internal={};for k in ('BoxVisible CtrlSizeKey CurDensity DENSITY DrawRoundedBox DrawVPill MakeLabel NativeSurface SPACE SetBoxBorder SetBoxFill Sp UI_Alert UI_Button UI_Check UI_Dropdown UI_Input UI_Segmented'):gmatch('%S+') do internal[k]=true end");
api.run("old={};for k,v in pairs(KikitaUI) do if k:find('^%u') and not internal[k] then old[k]=type(v) end end;KikitaUI=nil");
api.load(root,files);
api.run("for k,v in pairs(old) do assert(type(KikitaUI[k])==v,'public API changed: '..k) end");
console.log("PASS: localisation (ruRU, enUS, deDE), generated shared files, old/new compatibility");
