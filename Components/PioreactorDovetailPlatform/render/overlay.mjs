// SPDX-FileCopyrightText: 2026 andeye Ltd (trading as AMYBO)
// SPDX-License-Identifier: AGPL-3.0-or-later
// node overlay.mjs original.stl new.stl outdir
// dovetail overlay panels: original (red, thick) vs new (blue, thin)
import {readSTL,slice} from "./stl.mjs"; import {makeImg,savePNG} from "./png.mjs";
const [orig,neu,outdir]=process.argv.slice(2); const A=readSTL(orig),N=readSTL(neu);
function panel(out,x0,x1,y0,y1,ppm,segsA,segsN,grid){const W=Math.round((x1-x0)*ppm),H=Math.round((y1-y0)*ppm);const o=makeImg(W,H);const X=x=>(x-x0)*ppm,Y=y=>H-(y-y0)*ppm;
 for(let x=Math.ceil(x0/grid)*grid;x<=x1;x+=grid)o.line(X(x),0,X(x),H,[228,228,228]);for(let y=Math.ceil(y0/grid)*grid;y<=y1;y+=grid)o.line(0,Y(y),W,Y(y),[228,228,228]);
 for(const [a,b] of segsA)o.line(X(a[0]),Y(a[1]),X(b[0]),Y(b[1]),[230,40,40],5);
 for(const [a,b] of segsN)o.line(X(a[0]),Y(a[1]),X(b[0]),Y(b[1]),[20,60,220],1);
 savePNG(o,out);}
const sw=(t,ax)=>t.map(tr=>tr.map(v=>ax=="y"?[v[0],v[2],v[1]]:[v[1],v[2],v[0]]));
panel(outdir+"/ov-plan.png",-68,63,-48,43,8,slice(A,15),slice(N,15),10);
panel(outdir+"/ov-male.png",-67,-57,10,30,40,slice(A,15).concat(slice(A,2)),slice(N,15).concat(slice(N,2)),1);
panel(outdir+"/ov-female.png",52,61,10,30,40,slice(A,15),slice(N,15),1);
// male tip profile: vertical section through the -X male at y = 20 (x vs z)
panel(outdir+"/ov-profile.png",-71,-55,-1,31,25,slice(sw(A,"y"),20),slice(sw(N,"y"),20),1);
