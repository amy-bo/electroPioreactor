// SPDX-FileCopyrightText: 2026 andeye Ltd (trading as AMYBO)
// SPDX-License-Identifier: AGPL-3.0-or-later
// Tiny PNG writer and line drawing.
import fs from "fs"; import zlib from "zlib";
export function makeImg(W,H,bg=[255,255,255]){const img=new Uint8Array(W*H*3);for(let i=0;i<W*H;i++){img.set(bg,i*3);}return {W,H,img,set(x,y,c){x=Math.round(x);y=Math.round(y);if(x<0||y<0||x>=W||y>=H)return;img.set(c,(y*W+x)*3);},
 line(x0,y0,x1,y1,c,t=1){const n=Math.ceil(Math.hypot(x1-x0,y1-y0))+1;for(let i=0;i<=n;i++){const x=x0+(x1-x0)*i/n,y=y0+(y1-y0)*i/n;for(let a=-(t>>1);a<=(t>>1);a++)for(let b=-(t>>1);b<=(t>>1);b++)this.set(x+a,y+b,c);}}};}
export function savePNG(o,p){const {W,H,img}=o;const raw=Buffer.alloc((W*3+1)*H);for(let y=0;y<H;y++){raw[y*(W*3+1)]=0;Buffer.from(img.buffer,y*W*3,W*3).copy(raw,y*(W*3+1)+1);}
const T=[];for(let n=0;n<256;n++){let c=n;for(let k=0;k<8;k++)c=c&1?0xedb88320^(c>>>1):c>>>1;T[n]=c>>>0;}const crc=b=>{let x=0xffffffff;for(const v of b)x=T[(x^v)&255]^(x>>>8);return (x^0xffffffff)>>>0;};
const ch=(t,d)=>{const l=Buffer.alloc(4);l.writeUInt32BE(d.length);const td=Buffer.concat([Buffer.from(t),d]);const c=Buffer.alloc(4);c.writeUInt32BE(crc(td));return Buffer.concat([l,td,c]);};
const ih=Buffer.alloc(13);ih.writeUInt32BE(W,0);ih.writeUInt32BE(H,4);ih[8]=8;ih[9]=2;fs.writeFileSync(p,Buffer.concat([Buffer.from([137,80,78,71,13,10,26,10]),ch("IHDR",ih),ch("IDAT",zlib.deflateSync(raw)),ch("IEND",Buffer.alloc(0))]));}
