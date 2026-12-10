// SPDX-FileCopyrightText: 2026 andeye Ltd (trading as AMYBO)
// SPDX-License-Identifier: AGPL-3.0-or-later
// Place the Pi 5 and the Pioreactor HAT (meshed from their STEP files by
// step_mesh.py) on the platform, in platform coordinates, as render STLs.
// node place-pi5.mjs pi5.stl pi5.json hat.stl hat.json boardX boardY boardZ outprefix
//   boardX/boardY: the board corner (microSD end, power edge) on the deck
//   boardZ: height of the underside of the Pi PCB
import fs from "fs";
const [pi5stl, pi5json, hatstl, hatjson, bxs, bys, zbs, out] = process.argv.slice(2);
const [bx, by, zb] = [bxs, bys, zbs].map(Number);
function wr(p, tris) { const b = Buffer.alloc(84 + 50 * tris.length); b.writeUInt32LE(tris.length, 80); tris.forEach((t, i) => { for (let v = 0; v < 3; v++) for (let a = 0; a < 3; a++) b.writeFloatLE(t[v][a], 84 + i * 50 + 12 + v * 12 + a * 4); }); fs.writeFileSync(p, b); }
// step_mesh.py stores the solid index in each triangle's attribute field
function* tris(stl, xf) { const b = fs.readFileSync(stl); const n = b.readUInt32LE(80); for (let i = 0; i < n; i++) { const o = 84 + i * 50; const t = []; for (let v = 0; v < 3; v++) t.push(xf(b.readFloatLE(o + 12 + v * 12), b.readFloatLE(o + 16 + v * 12), b.readFloatLE(o + 20 + v * 12))); yield [b.readUInt16LE(o + 48), t]; } }
const span = (m, k) => m.bb[1][k] - m.bb[0][k];
// Pi 5 STEP: board frame already (x 0-85, y 0-56, PCB underside at z = 0)
const pi = JSON.parse(fs.readFileSync(pi5json));
const pcbId = pi.find(m => span(m, 0) > 84 && span(m, 1) > 55 && span(m, 2) < 2).i;
const pcbTop = pi[pcbId].bb[1][2];
const metal = new Set(pi.filter(m => m.bb[0][0] > 64 && m.bb[1][2] > 13).map(m => m.i));   // Ethernet and USB shells
const pcb = [], parts = [], shells = [];
for (const [s, t] of tris(pi5stl, (x, y, z) => [bx + x, by + y, zb + z])) (s === pcbId ? pcb : metal.has(s) ? shells : parts).push(t);
wr(out + "_pcb.stl", pcb); wr(out + "_parts.stl", parts); wr(out + "_metal.stl", shells);
// HAT STEP: turned 180 deg about Z onto the Pi (x = 70.5 - x, y = 61.5 - y),
// its PCB underside (z = -1.516 in the STEP) on 12 mm standoffs
const hat = JSON.parse(fs.readFileSync(hatjson));
const hatPcb = hat.find(m => span(m, 0) > 64 && span(m, 1) > 55).i;
const hz = zb + pcbTop + 12 + 1.516;
const hp = [], hr = [];
for (const [s, t] of tris(hatstl, (x, y, z) => [bx + 70.5 - x, by + 61.5 - y, hz + z])) (s === hatPcb ? hp : hr).push(t);
wr(out + "_hatpcb.stl", hp); wr(out + "_hat.stl", hr);
// 12 mm M2.5 standoffs between the boards
const st = [], N = 12;
for (const [hx, hy] of [[3.5, 3.5], [61.5, 3.5], [3.5, 52.5], [61.5, 52.5]]) {
  const z0 = zb + pcbTop, z1 = z0 + 12, c0 = [bx + hx, by + hy, z0], c1 = [bx + hx, by + hy, z1];
  const p = (a, z) => [bx + hx + 2.5 * Math.cos(a), by + hy + 2.5 * Math.sin(a), z];
  for (let j = 0; j < N; j++) { const a0 = j / N * 2 * Math.PI, a1 = (j + 1) / N * 2 * Math.PI; st.push([p(a0, z0), p(a1, z0), p(a1, z1)], [p(a0, z0), p(a1, z1), p(a0, z1)], [c0, p(a1, z0), p(a0, z0)], [c1, p(a0, z1), p(a1, z1)]); }
}
wr(out + "_standoffs.stl", st);
console.log("Pi 5 PCB top", pcbTop.toFixed(3), "triangles", pcb.length + parts.length + shells.length, "HAT", hp.length + hr.length);
