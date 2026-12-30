// Run from any working directory after changing UI components or shared helpers.
const fs=require('fs'),path=require('path');
const repos=path.resolve(__dirname,'../..');
const ui=path.join(repos,'kikita-wow-ui/KikitaWoWUI');
const shared=path.join(repos,'.github/shared');
const modules=['Core','Drawing','Buttons','Inputs','Selection','Dropdown','API'];
let bundled='-- Generated native fallback from kikita-wow-ui. Do not edit this copy.\nif KikitaUI and KikitaUI.apiVersion==1 then return end\n';
for(const name of modules){
 let code=fs.readFileSync(path.join(ui,name+'.lua'),'utf8');
 if(name==='Core')code=code.replace('local ADDON = "KikitaWoWUI"','local ADDON = (...) or "KikitaWoWUI"').replace('.. ADDON .. "\\\\Media\\\\"','.. ADDON .. "\\\\Lib\\\\"');
 bundled+='\ndo\n'+code+'\nend\n';
}
fs.writeFileSync(path.join(shared,'UI.lua'),bundled);
fs.writeFileSync(path.join(repos,'kikita-wow-ui/tests/native-fallback.lua'),bundled);
const consumers=[
 ['kikita-wow-addon-center','KikitaWoWAddonCenter'],
 ['kikita-wow-who-filter',''],
 ['kikita-wow-inventory','KikitaWoWInventory'],
 ['kikita-wow-voice-input','addon/KikitaWoWVoiceInput'],
];
for(const [repo,sub] of consumers){
 const base=path.join(repos,repo,sub),lib=path.join(base,'Lib');
 fs.mkdirSync(lib,{recursive:true});
 for(const name of ['UI','Json','SettingsIO','TransferUI']) fs.copyFileSync(path.join(shared,name+'.lua'),path.join(lib,name+'.lua'));
 fs.copyFileSync(path.join(ui,'Media/Kikita-logo.tga'),path.join(lib,'Kikita-logo.tga'));
 const toc=fs.readdirSync(base).find(n=>n.endsWith('.toc'));
 let text=fs.readFileSync(path.join(base,toc),'utf8').replace(/\r/g,'');
 text=text.replace(/^## Dependencies:.*\n/gm,'');
 if(/^## OptionalDeps:/m.test(text))text=text.replace(/^(## OptionalDeps:.*)$/m,'$1, KikitaWoWUI');
 else text=text.replace(/(## Interface:.*\n)/,'$1## OptionalDeps: KikitaWoWUI\n');
 text=text.replace(/, KikitaWoWUI, KikitaWoWUI/g,', KikitaWoWUI');
 text=text.replace(/^(?:Lib\/)?(?:UI|Json|SettingsIO|TransferUI)\.lua\n/gm,'');
 const lines=text.split('\n');
 let i=lines.findIndex(n=>n.trim()&&!n.startsWith('#'));
 lines.splice(i,0,'Lib/UI.lua','Lib/Json.lua','Lib/SettingsIO.lua','Lib/TransferUI.lua');
 fs.writeFileSync(path.join(base,toc),lines.join('\n'));
}
for(const name of ['Json','SettingsIO','TransferUI'])fs.copyFileSync(path.join(shared,name+'.lua'),path.join(ui,name+'.lua'));
const toc=path.join(ui,'KikitaWoWUI.toc');
let text=fs.readFileSync(toc,'utf8');
if(!text.includes('\nTransferUI.lua'))text=text.replace('API.lua','API.lua\nTransferUI.lua');
fs.writeFileSync(toc,text);
console.log('Native UI and shared transfer synchronized to four addons');
