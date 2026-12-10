// SPDX-FileCopyrightText: 2026 andeye Ltd (trading as AMYBO)
// SPDX-License-Identifier: AGPL-3.0-or-later
// STL reading and plane slicing helpers.
import fs from "fs";
export function readSTL(p){
  const b=fs.readFileSync(p);
  const isAscii = b.slice(0,5).toString()==="solid" && b.toString("latin1",0,Math.min(b.length,2000)).includes("facet");
  let tris=[];
  if(isAscii){
    const nums=b.toString().match(/vertex\s+([-\d.eE+]+)\s+([-\d.eE+]+)\s+([-\d.eE+]+)/g);
    const v=nums.map(l=>l.trim().split(/\s+/).slice(1).map(Number));
    for(let i=0;i<v.length;i+=3) tris.push([v[i],v[i+1],v[i+2]]);
  } else {
    const n=b.readUInt32LE(80);
    for(let i=0;i<n;i++){const o=84+i*50+12;const t=[];for(let k=0;k<3;k++)t.push([b.readFloatLE(o+k*12),b.readFloatLE(o+k*12+4),b.readFloatLE(o+k*12+8)]);tris.push(t);}
  }
  return tris;
}
export function bbox(tris){const mn=[1e9,1e9,1e9],mx=[-1e9,-1e9,-1e9];for(const t of tris)for(const v of t)for(let k=0;k<3;k++){mn[k]=Math.min(mn[k],v[k]);mx[k]=Math.max(mx[k],v[k]);}return [mn,mx];}
// slice at z: returns segments [[x1,y1],[x2,y2]]
export function slice(tris,z){z+=1.234e-5;const segs=[];for(const t of tris){const pts=[];for(let i=0;i<3;i++){const a=t[i],b=t[(i+1)%3];if((a[2]-z)*(b[2]-z)<0){const s=(z-a[2])/(b[2]-a[2]);pts.push([a[0]+s*(b[0]-a[0]),a[1]+s*(b[1]-a[1])]);}}if(pts.length==2)segs.push(pts);}return segs;}
// chain segments into loops
export function loops(segs,eps=1e-4){const key=p=>p.map(v=>Math.round(v/eps)).join(",");const adj=new Map();segs.forEach((s,i)=>{for(const e of [0,1]){const k=key(s[e]);if(!adj.has(k))adj.set(k,[]);adj.get(k).push([i,e]);}});const used=new Set();const out=[];for(let i=0;i<segs.length;i++){if(used.has(i))continue;used.add(i);const loop=[segs[i][0],segs[i][1]];let cur=segs[i][1];for(;;){const c=(adj.get(key(cur))||[]).find(([j])=>!used.has(j));if(!c)break;used.add(c[0]);const nx=segs[c[0]][1-c[1]];loop.push(nx);cur=nx;}out.push(loop);}return out;}
export function area(l){let a=0;for(let i=0;i<l.length-1;i++)a+=l[i][0]*l[i+1][1]-l[i+1][0]*l[i][1];return a/2;}
