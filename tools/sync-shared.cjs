// Run from any working directory after changing UI components or shared helpers.
const fs=require('fs'),path=require('path');
const repos=path.resolve(__dirname,'../..');
const ui=path.join(repos,'kikita-wow-ui/KikitaWoWUI');
const shared=path.join(repos,'.github/shared');
const modules=['Core','Drawing','Buttons','Inputs','Selection','Dropdown','API'];
let bundled='-- Generated native fallback from kikita-wow-ui. Do not edit this copy.\nif KikitaUI and KikitaUI.apiVersion==1 and (KikitaUI.hasMedia or (KikitaUI.revision or 1)>=3) then return end\n';
for(const name of modules){
 let code=fs.readFileSync(path.join(ui,name+'.lua'),'utf8');
 if(name==='Core')code=code.replace('UI.hasMedia=true','UI.hasMedia=false')
   .replace('local State = UI.State or { theme="dark", density="normal" }','local State = { theme="blizzard", density="normal" }')
   .replace('return State.theme == "blizzard"','return not UI.hasMedia or State.theme == "blizzard"');
 bundled+='\ndo\n'+code+'\nend\n';
}
fs.writeFileSync(path.join(shared,'UI.lua'),bundled);
fs.writeFileSync(path.join(repos,'kikita-wow-ui/tests/native-fallback.lua'),bundled);
const consumers=[
 ['kikita-wow-addon-center','KikitaWoWAddonCenter'],
 ['kikita-wow-who-filter',''],
 ['kikita-wow-inventory','KikitaWoWInventory'],
 ['kikita-wow-voice-input','addon/KikitaWoWVoiceInput'],
 ['kikita-wow-advanced-login','addon/KikitaWoWAdvancedLogin'],
];
for(const [repo,sub] of consumers){
 const base=path.join(repos,repo,sub),lib=path.join(base,'Lib');
 fs.mkdirSync(lib,{recursive:true});
 for(const name of ['UI','Json','SettingsIO','TransferUI']) fs.copyFileSync(path.join(shared,name+'.lua'),path.join(lib,name+'.lua'));
 fs.copyFileSync(path.join(ui,'Media/Kikita-logo.tga'),path.join(lib,'Kikita-logo.tga'));
 const toc=fs.readdirSync(base).find(n=>n.endsWith('.toc'));
 let text=fs.readFileSync(path.join(base,toc),'utf8').replace(/\r/g,'');
 if(/^## OptionalDeps:/m.test(text))text=text.replace(/^## OptionalDeps:(.*)$/m,(_,list)=>'## OptionalDeps: '+[...new Set([...list.split(',').map(n=>n.trim()).filter(Boolean),'KikitaWoWUI'])].join(', '));
 else text=text.replace(/(## Interface:.*\n)/,'$1## OptionalDeps: KikitaWoWUI\n');
 text=text.replace(/^(?:Lib[\\/])?(?:UI|Json|SettingsIO|TransferUI)\.lua\n/gm,'');
 const lines=text.split('\n');
 let i=lines.findIndex(n=>n.trim()&&!n.startsWith('#'));
 lines.splice(i,0,'Lib\\UI.lua','Lib\\Json.lua','Lib\\SettingsIO.lua','Lib\\TransferUI.lua');
 // Use the canonical WoW TOC path separator for every file entry.
 fs.writeFileSync(path.join(base,toc),lines.map(line=>line.startsWith('#')?line:line.replace(/\//g,'\\')).join('\n'));
}
for(const name of ['Json','SettingsIO','TransferUI'])fs.copyFileSync(path.join(shared,name+'.lua'),path.join(ui,name+'.lua'));
const toc=path.join(ui,'KikitaWoWUI.toc');
let text=fs.readFileSync(toc,'utf8');
if(!text.includes('\nTransferUI.lua'))text=text.replace('API.lua','API.lua\nTransferUI.lua');
fs.writeFileSync(toc,text);
console.log('Native UI and shared transfer synchronized to five addons');
