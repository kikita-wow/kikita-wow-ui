// Draws the icons of the reference kit (components.js, 24 grid, stroke 1.75) into Media as white 32x32 TGA.
const fs=require('fs'),path=require('path');
const out=path.join(__dirname,'../KikitaWoWUI/Media');
const ref=fs.readFileSync(path.join(__dirname,'../../../experiments/kikita-wow-manager-lab/kit/components.js'),'utf8');
const from=ref.indexOf('var P = {'),to=ref.indexOf('\n  };',from);
if(from<0||to<0)throw Error('icon table not found in components.js');
const P=new Function(ref.slice(from,to)+'\n};return P')();
// Components the program does not have (table sort, filters): same grid and stroke.
P.filter=P.filter||'<path d="M4 5h16l-6 7.5V19l-4-2v-4.5z"/>';
P.sort=P.sort||'<path d="M4 7h16M4 12h11M4 17h6"/>';
P.clip=P.clip||'<path d="M21 11l-9.2 9.2a6 6 0 0 1-8.5-8.5l9.2-9.2a4 4 0 0 1 5.7 5.7l-9.2 9.2a2 2 0 0 1-2.8-2.8l8.4-8.5"/>';

function arc(x1,y1,rx,ry,phi,large,sweep,x2,y2){
  const c=Math.cos(phi*Math.PI/180),s=Math.sin(phi*Math.PI/180),dx=(x1-x2)/2,dy=(y1-y2)/2;
  const x=c*dx+s*dy,y=-s*dx+c*dy;rx=Math.abs(rx);ry=Math.abs(ry);
  const k=x*x/(rx*rx)+y*y/(ry*ry);if(k>1){rx*=Math.sqrt(k);ry*=Math.sqrt(k)}
  const f=(large===sweep?-1:1)*Math.sqrt(Math.max(0,(rx*rx*ry*ry-rx*rx*y*y-ry*ry*x*x)/(rx*rx*y*y+ry*ry*x*x)));
  const cx1=f*rx*y/ry,cy1=-f*ry*x/rx,cx=c*cx1-s*cy1+(x1+x2)/2,cy=s*cx1+c*cy1+(y1+y2)/2;
  const a=Math.atan2((y-cy1)/ry,(x-cx1)/rx);let d=Math.atan2((-y-cy1)/ry,(-x-cx1)/rx)-a;
  if(sweep&&d<0)d+=2*Math.PI;if(!sweep&&d>0)d-=2*Math.PI;
  const pts=[];for(let i=1;i<=24;i++){const t=a+d*i/24;pts.push([cx+rx*c*Math.cos(t)-ry*s*Math.sin(t),cy+rx*s*Math.cos(t)+ry*c*Math.sin(t)])}
  return pts;
}
function pathLines(d){
  const tok=d.match(/[a-zA-Z]|-?(?:\d*\.\d+|\d+)/g);let i=0,x=0,y=0,cmd,start,line,ctrl;const lines=[];
  const num=()=>Number(tok[i++]);
  const go=(nx,ny)=>{x=nx;y=ny;line.push([x,y])};
  const curve=(p1,p2,p3)=>{const p0=[x,y];for(let n=1;n<=20;n++){const t=n/20,u=1-t;line.push([0,1].map(k=>u*u*u*p0[k]+3*u*u*t*p1[k]+3*u*t*t*p2[k]+t*t*t*p3[k]))}x=p3[0];y=p3[1]};
  while(i<tok.length){
    if(/[a-zA-Z]/.test(tok[i]))cmd=tok[i++];
    const C=cmd.toUpperCase(),rel=cmd!==C,bx=rel?x:0,by=rel?y:0;
    if(C==='Z'){line.push(start);x=start[0];y=start[1];continue}
    if(C==='M'){x=bx+num();y=by+num();start=[x,y];line=[start];lines.push(line);cmd=rel?'l':'L';continue}
    if(C==='L')go(bx+num(),by+num());
    else if(C==='H')go(bx+num(),y);
    else if(C==='V')go(x,by+num());
    else if(C==='A'){const rx=num(),ry=num(),phi=num(),la=num(),sw=num(),nx=bx+num(),ny=by+num();line.push(...arc(x,y,rx,ry,phi,la,sw,nx,ny));x=nx;y=ny}
    else if(C==='C'){const p1=[bx+num(),by+num()],p2=[bx+num(),by+num()],p3=[bx+num(),by+num()];curve(p1,p2,p3);ctrl=p2}
    else if(C==='S'){const p1=[2*x-ctrl[0],2*y-ctrl[1]],p2=[bx+num(),by+num()],p3=[bx+num(),by+num()];curve(p1,p2,p3);ctrl=p2}
    else throw Error('path command '+cmd+' in '+d);
  }
  return lines;
}
function shapes(svg){
  const list=[];
  for(const [,tag,attrs] of svg.matchAll(/<(path|circle|rect)\b([^>]*?)\/?>/g)){
    const a={};for(const [,k,v] of attrs.matchAll(/([\w-]+)="([^"]*)"/g))a[k]=v;
    let lines;
    if(tag==='path')lines=pathLines(a.d);
    else if(tag==='circle'){const cx=+a.cx,cy=+a.cy,r=+a.r;lines=pathLines(`M${cx-r} ${cy}a${r} ${r} 0 1 1 ${2*r} 0a${r} ${r} 0 1 1 ${-2*r} 0`)}
    else{const x=+a.x,y=+a.y,w=+a.width,h=+a.height,r=+(a.rx||0.01);lines=pathLines(`M${x+r} ${y}h${w-2*r}a${r} ${r} 0 0 1 ${r} ${r}v${h-2*r}a${r} ${r} 0 0 1 ${-r} ${r}h${2*r-w}a${r} ${r} 0 0 1 ${-r} ${-r}v${2*r-h}a${r} ${r} 0 0 1 ${r} ${-r}z`)}
    list.push({lines,half:+(a['stroke-width']||1.75)/2});
  }
  return list;
}
function distance(px,py,[ax,ay],[bx,by]){const dx=bx-ax,dy=by-ay,l=dx*dx+dy*dy;const t=l?Math.max(0,Math.min(1,((px-ax)*dx+(py-ay)*dy)/l)):0;return Math.hypot(px-ax-t*dx,py-ay-t*dy)}
function write(name,list){
  const head=Buffer.alloc(18);head[2]=2;head.writeUInt16LE(32,12);head.writeUInt16LE(32,14);head[16]=32;head[17]=0x28;
  const data=Buffer.alloc(32*32*4,255);
  for(let y=0;y<32;y++)for(let x=0;x<32;x++){
    let cover=0;
    for(const {lines,half} of list){
      let d=1e9;for(const line of lines)for(let i=1;i<line.length;i++)d=Math.min(d,distance((x+.5)*.75,(y+.5)*.75,line[i-1],line[i]));
      cover=Math.max(cover,(half-d)/.75+.5);
    }
    data[(y*32+x)*4+3]=Math.round(255*Math.max(0,Math.min(1,cover)));
  }
  fs.writeFileSync(path.join(out,name+'.tga'),Buffer.concat([head,data]));
}
// File names the kit already uses, drawn from the reference icon of the same meaning.
const alias={close_x:'x',chevron_down:'chevron-down',arrow_right:'chevron-right',export:'upload',import:'download',reset:'restore',
  warn:'alert',ok_circle:'check-circle',x_circle:'x-circle'};
let count=0;
for(const name of Object.keys(P)){write(name.replace(/-/g,'_'),shapes(P[name]));count++}
for(const [file,name] of Object.entries(alias)){if(!P[name])throw Error('no reference icon '+name);write(file,shapes(P[name]));count++}
console.log(count+' icons');

// Rounded corners, one pair per radius, drawn pixel for pixel: a single texture
// stretched to every radius made the 1px border thinner in the corners.
// The top-left r x r of a 16x16 image; the rest repeats the straight edges.
const clamp=v=>Math.max(0,Math.min(1,v));
for(let r=2;r<=16;r++)for(const kind of ['fill','stroke']){
  const head=Buffer.alloc(18);head[2]=2;head.writeUInt16LE(16,12);head.writeUInt16LE(16,14);head[16]=32;head[17]=0x28;
  const data=Buffer.alloc(16*16*4,255);
  for(let y=0;y<16;y++)for(let x=0;x<16;x++){
    const d=Math.hypot(Math.max(0,r-x-.5),Math.max(0,r-y-.5));
    const outer=clamp(r-d+.5);
    data[(y*16+x)*4+3]=Math.round(255*(kind==='fill'?outer:outer-clamp(r-1-d+.5)));
  }
  fs.writeFileSync(path.join(out,'corner_'+kind+'_'+r+'.tga'),Buffer.concat([head,data]));
}
console.log('corners 2-16');

// The reference spinner: 18px ring, 2px wide, the right quarter open.
{
  const head=Buffer.alloc(18);head[2]=2;head.writeUInt16LE(32,12);head.writeUInt16LE(32,14);head[16]=32;head[17]=0x28;
  const data=Buffer.alloc(32*32*4,255);
  for(let y=0;y<32;y++)for(let x=0;x<32;x++){
    const dx=x+.5-9,dy=y+.5-9,d=Math.hypot(dx,dy);
    const ring=clamp(9-d+.5)-clamp(7-d+.5);
    data[(y*32+x)*4+3]=Math.round(255*(dx>Math.abs(dy)?0:ring));
  }
  fs.writeFileSync(path.join(out,'spinner.tga'),Buffer.concat([head,data]));
}

// Soft shadow for windows and popups, cut into nine pieces by the skin: a box of
// radius 10 inside a 40px margin, blurred (sigma 18, the reference's 36-40px blur).
{
  const n=128,margin=40,radius=10,sigma=18;
  const head=Buffer.alloc(18);head[2]=2;head.writeUInt16LE(n,12);head.writeUInt16LE(n,14);head[16]=32;head[17]=0x28;
  const data=Buffer.alloc(n*n*4,255);
  const erf=v=>{const t=1/(1+.3275911*Math.abs(v)),y=1-((((1.061405429*t-1.453152027)*t+1.421413741)*t-.284496736)*t+.254829592)*t*Math.exp(-v*v);return v<0?-y:y};
  const half=n/2-margin;
  for(let y=0;y<n;y++)for(let x=0;x<n;x++){
    const qx=Math.abs(x+.5-n/2)-half+radius,qy=Math.abs(y+.5-n/2)-half+radius;
    const d=Math.hypot(Math.max(qx,0),Math.max(qy,0))+Math.min(Math.max(qx,qy),0)-radius;
    const edge=x===0||y===0||x===n-1||y===n-1;
    data[(y*n+x)*4+3]=edge?0:Math.round(255*.5*(1-erf(d/(sigma*Math.SQRT2))));
  }
  fs.writeFileSync(path.join(out,'shadow.tga'),Buffer.concat([head,data]));
}
