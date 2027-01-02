// Run from any working directory after changing UI components or shared helpers.
// node tools/sync-shared.cjs [consumer-repo ...|none]   (no arguments: every consumer)
// Json, SettingsIO, TransferUI and Locale*.lua are edited in .github/shared.
const fs=require('fs'),path=require('path');
const repos=path.resolve(__dirname,'../..');
const ui=path.join(repos,'kikita-wow-ui/KikitaWoWUI');
const shared=path.join(repos,'.github/shared');
const modules=['Core','Skins/Native','Widgets/Buttons','Widgets/Inputs','Widgets/Selection','Widgets/Menu','Widgets/Scroll','Widgets/Data','Widgets/Feedback','Widgets/Window'];
const read=file=>fs.readFileSync(file,'utf8').replace(/\r/g,'');
// Locale.lua defines the global that the other locale files fill, so it goes first.
const locales=['Locale.lua',...fs.readdirSync(shared).filter(n=>/^Locale-\w+\.lua$/.test(n)).sort()];
const libFiles=[...locales,'UI.lua','Json.lua','SettingsIO.lua','TransferUI.lua'];
function swap(code,from,to){if(!code.includes(from))throw Error('Missing in Core: '+from);return code.replace(from,to)}
// The native fallback: the same widgets with the plain game skin and no addon media.
// It has no size setting and uses L: the game's thin font is hard to read at M.
function bundle(){
 // The copy replaces an older kit: the guard follows the revision in Core.
 const revision=read(path.join(ui,'Core.lua')).match(/UI\.revision=(\d+)/)[1];
 let out='-- Generated native fallback from kikita-wow-ui. Do not edit this copy.\n'+
  'if KikitaUI and KikitaUI.apiVersion==1 and (KikitaUI.revision or 1)>='+revision+' then return end\n'+
  '-- An older standalone addon stays as it is; this copy gets its own table.\n'+
  'if KikitaUI and KikitaUI.hasMedia then KikitaUI=nil end\n';
 for(const name of modules){
  let code=read(path.join(ui,name+'.lua'));
  if(name==='Core'){
   code=swap(code,'UI.hasMedia=true','UI.hasMedia=false');
   code=swap(code,'UI.State=UI.State or {theme="dark",density="normal"}','UI.State={theme="blizzard",density="large"}');
  }
  out+='\ndo\n'+code+'\nend\n';
 }
 return out;
}
const consumers=[
 ['kikita-wow-addon-center','KikitaWoWAddonCenter'],
 ['kikita-wow-who-filter',''],
 ['kikita-wow-inventory','KikitaWoWInventory'],
 ['kikita-wow-voice-input','addon/KikitaWoWVoiceInput'],
 ['kikita-wow-advanced-login','addon/KikitaWoWAdvancedLogin'],
];
function writeText(file,text){
 const old=fs.existsSync(file)?fs.readFileSync(file,'utf8'):null;
 if(old!==null&&old.replace(/\r/g,'')===text)return;
 fs.writeFileSync(file,old!==null&&old.includes('\r\n')?text.replace(/\n/g,'\r\n'):text);
}
// Arguments are consumer repository names; "none" updates only this addon and .github/shared.
function main(args){
 const unknown=args.filter(a=>a!=='none'&&!consumers.some(([repo])=>repo===a));
 if(unknown.length)throw Error('Unknown consumer: '+unknown.join(', '));
 const selected=args.length?consumers.filter(([repo])=>args.includes(repo)):consumers;
 const bundled=bundle();
 writeText(path.join(shared,'UI.lua'),bundled);
 writeText(path.join(repos,'kikita-wow-ui/tests/native-fallback.lua'),bundled);
 for(const name of [...locales,'Json.lua','SettingsIO.lua','TransferUI.lua'])fs.copyFileSync(path.join(shared,name),path.join(ui,name));
 for(const [repo,sub] of selected){
  const base=path.join(repos,repo,sub),lib=path.join(base,'Lib');
  fs.mkdirSync(lib,{recursive:true});
  for(const name of libFiles) fs.copyFileSync(path.join(shared,name),path.join(lib,name));
  fs.copyFileSync(path.join(ui,'Media/Kikita-logo.tga'),path.join(lib,'Kikita-logo.tga'));
  const toc=path.join(base,fs.readdirSync(base).find(n=>n.endsWith('.toc')));
  const lines=read(toc).split('\n').filter(line=>!/^(?:Lib[\\/])?(?:Locale(?:-\w+)?|UI|Json|SettingsIO|TransferUI)\.lua$/.test(line));
  const i=lines.findIndex(n=>n.trim()&&!n.startsWith('#'));
  lines.splice(i,0,...libFiles.map(name=>'Lib\\'+name));
  // Use the canonical WoW TOC path separator for every file entry.
  writeText(toc,lines.map(line=>line.startsWith('#')?line:line.replace(/\//g,'\\')).join('\n'));
 }
 console.log('Shared files synchronized; consumers: '+(selected.map(([repo])=>repo).join(', ')||'none'));
}
module.exports={bundle,locales};
if(require.main===module)main(process.argv.slice(2));
