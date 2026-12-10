// SPDX-FileCopyrightText: 2026 andeye Ltd (trading as AMYBO)
// SPDX-License-Identifier: AGPL-3.0-or-later
// Minimal software renderer: orthographic, flat-shaded STL views to PNG.
// node render.mjs spec.json (see renders.mjs for the spec fields)
import fs from "fs"; import zlib from "zlib"; import {readSTL} from "./stl.mjs";
const spec=JSON.parse(fs.readFileSync(process.argv[2],"utf8"));
const W=spec.w||1200,H=spec.h||900;
const az=(spec.az??-35)*Math.PI/180, el=(spec.el??30)*Math.PI/180;
// camera basis: view dir from camera to target
const d=[Math.cos(el)*Math.sin(az)*-1, Math.cos(el)*Math.cos(az)*-1, -Math.sin(el)]; // camera at (sin az, cos az?) ... 
// camera position direction c = -d
let up=[0,0,1]; if(Math.abs(el)>89*Math.PI/180) up=[0,spec.upY??1,0];
const cr=(a,b)=>[a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0]];const nz=a=>{const l=Math.hypot(...a);return a.map(x=>x/l)};const dot=(a,b)=>a[0]*b[0]+a[1]*b[1]+a[2]*b[2];
const right=nz(cr(d,up)); const vup=cr(right,d);
const items=spec.items.map(it=>({...it,tris:it.tris||readSTL(it.stl)}));
let mn=[1e9,1e9],mx=[-1e9,-1e9];
const proj=v=>[dot(v,right),dot(v,vup),dot(v,d)];
const bbItems = spec.fitItems? items.filter((_,i)=>spec.fitItems.includes(i)) : items;
const fitTris = spec.fitBox ? (()=>{const [a,b]=spec.fitBox;const r=[];for(const x of [a[0],b[0]])for(const y of [a[1],b[1]])for(const z of [a[2],b[2]])r.push([x,y,z]);return r.map(p=>[p,p,p]);})() : null;
for(const tris of (fitTris?[fitTris]:bbItems.map(i=>i.tris)))for(const t of tris)for(const v of t){const p=proj(v);mn[0]=Math.min(mn[0],p[0]);mn[1]=Math.min(mn[1],p[1]);mx[0]=Math.max(mx[0],p[0]);mx[1]=Math.max(mx[1],p[1]);}
const pad=spec.pad??0.06; const sx=(mx[0]-mn[0]), sy=(mx[1]-mn[1]);
const scale=Math.min(W*(1-2*pad)/sx,H*(1-2*pad)/sy); const cx=(mn[0]+mx[0])/2, cy=(mn[1]+mx[1])/2;
const zb=new Float32Array(W*H).fill(1e9); const img=new Float32Array(W*H*3); const idb=new Int32Array(W*H).fill(-1);
const bg=spec.bg||[255,255,255]; for(let i=0;i<W*H;i++){img[i*3]=bg[0];img[i*3+1]=bg[1];img[i*3+2]=bg[2];}
const L1=nz([-d[0]+0.45*vup[0]-0.35*right[0],-d[1]+0.45*vup[1]-0.35*right[1],-d[2]+0.45*vup[2]-0.35*right[2]]), L2=nz([0.3,-0.2,1]);
items.forEach((it,ii)=>{const col=it.color||[180,180,180]; const a=it.alpha??1;
 for(const t of it.tris){const n0=cr([t[1][0]-t[0][0],t[1][1]-t[0][1],t[1][2]-t[0][2]],[t[2][0]-t[0][0],t[2][1]-t[0][1],t[2][2]-t[0][2]]);const ln=Math.hypot(...n0);if(ln<1e-12)continue;let n=n0.map(x=>x/ln);
  if(dot(n,d)>0) n=n.map(x=>-x); // two-sided
  const sh=0.35+0.5*Math.max(0,dot(n,L1))+0.2*Math.max(0,dot(n,L2));
  const P=t.map(v=>{const p=proj(v);return [ (p[0]-cx)*scale+W/2, H/2-(p[1]-cy)*scale, p[2]];});
  const clip=it.clip; // [axis, value]: hide where coord > value
  if(clip && t.every(v=>v[clip[0]]>clip[1])) continue;
  const x0=Math.max(0,Math.floor(Math.min(P[0][0],P[1][0],P[2][0]))),x1=Math.min(W-1,Math.ceil(Math.max(P[0][0],P[1][0],P[2][0])));
  const y0=Math.max(0,Math.floor(Math.min(P[0][1],P[1][1],P[2][1]))),y1=Math.min(H-1,Math.ceil(Math.max(P[0][1],P[1][1],P[2][1])));
  const ar=(P[1][0]-P[0][0])*(P[2][1]-P[0][1])-(P[2][0]-P[0][0])*(P[1][1]-P[0][1]); if(Math.abs(ar)<1e-9)continue;
  for(let y=y0;y<=y1;y++)for(let x=x0;x<=x1;x++){const px=x+0.5,py=y+0.5;
   const w0=((P[1][0]-px)*(P[2][1]-py)-(P[2][0]-px)*(P[1][1]-py))/ar, w1=((P[2][0]-px)*(P[0][1]-py)-(P[0][0]-px)*(P[2][1]-py))/ar, w2=1-w0-w1;
   if(w0<-1e-6||w1<-1e-6||w2<-1e-6)continue; const z=w0*P[0][2]+w1*P[1][2]+w2*P[2][2]; const k=y*W+x;
   if(clip){const c=w0*t[0][clip[0]]+w1*t[1][clip[0]]+w2*t[2][clip[0]]; if(c>clip[1]) continue;}
   if(a<1){ if(z<zb[k]){for(let c=0;c<3;c++)img[k*3+c]=img[k*3+c]*(1-a)+Math.min(255,col[c]*sh)*a;} continue;}
   if(z<zb[k]){zb[k]=z;idb[k]=ii;for(let c=0;c<3;c++)img[k*3+c]=Math.min(255,col[c]*sh);}
  }}
});
// edge lines from depth discontinuities
const th=(spec.edge??0.6); for(let y=1;y<H-1;y++)for(let x=1;x<W-1;x++){const k=y*W+x;const z=zb[k];const zr=zb[k+1],zd=zb[k+W];
 if(Math.abs(z-zr)*1>th*1 && (z<1e8||zr<1e8) || Math.abs(z-zd)>th && (z<1e8||zd<1e8) || idb[k]!=idb[k+1]||idb[k]!=idb[k+W]){for(let c=0;c<3;c++)img[k*3+c]*=0.35;}}
// grid/scale bar
const sb=spec.scalebar??10; {const len=sb*scale; const y=H-20; for(let x=20;x<20+len;x++)for(let t=0;t<4;t++){const k=(y+t)*W+x;img[k*3]=img[k*3+1]=img[k*3+2]=0;}}
// PNG
const raw=Buffer.alloc((W*3+1)*H);for(let y=0;y<H;y++){raw[y*(W*3+1)]=0;for(let x=0;x<W*3;x++)raw[y*(W*3+1)+1+x]=Math.round(img[y*W*3+x]);}
const crc=(buf)=>{let c,crcT=[];for(let n=0;n<256;n++){c=n;for(let k=0;k<8;k++)c=c&1?0xedb88320^(c>>>1):c>>>1;crcT[n]=c>>>0;}let x=0xffffffff;for(const b of buf)x=crcT[(x^b)&255]^(x>>>8);return (x^0xffffffff)>>>0;};
const chunk=(t,d)=>{const l=Buffer.alloc(4);l.writeUInt32BE(d.length);const td=Buffer.concat([Buffer.from(t),d]);const c=Buffer.alloc(4);c.writeUInt32BE(crc(td));return Buffer.concat([l,td,c]);};
const ih=Buffer.alloc(13);ih.writeUInt32BE(W,0);ih.writeUInt32BE(H,4);ih[8]=8;ih[9]=2;ih[10]=0;ih[11]=0;ih[12]=0;
fs.writeFileSync(spec.out,Buffer.concat([Buffer.from([137,80,78,71,13,10,26,10]),chunk("IHDR",ih),chunk("IDAT",zlib.deflateSync(raw)),chunk("IEND",Buffer.alloc(0))]));
console.log("wrote",spec.out,"scale px/mm",scale.toFixed(2));
