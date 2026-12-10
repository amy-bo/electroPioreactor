// SPDX-FileCopyrightText: 2026 andeye Ltd (trading as AMYBO)
// SPDX-License-Identifier: AGPL-3.0-or-later
// Review renders of the platform. node renders.mjs builddir outdir
// (the Pi 5 views need the placed meshes from place-pi5.mjs)
import { execFileSync } from "child_process"; import fs from "fs"; import path from "path";
const [B, O] = process.argv.slice(2).map(p => path.resolve(p));
const R = path.join(path.dirname(new URL(import.meta.url).pathname), "render.mjs");
const PLA = [110, 160, 220], GREEN = [40, 130, 60], PART = [75, 75, 75], METAL = [205, 205, 210], TIE = [250, 250, 245], HEAD = [150, 150, 150], SD = [20, 20, 20];
const f = n => path.join(B, n + ".stl");
const pi5 = (clip) => [["pi5_pcb", GREEN], ["pi5_parts", PART], ["pi5_metal", METAL], ["pi5_standoffs", [190, 170, 90]], ["pi5_hatpcb", [35, 35, 35]], ["pi5_hat", [95, 95, 95]]].map(([n, c]) => ({ stl: f(n), color: c, clip }));
const piB = (m, clip) => [[m + "_pcb", GREEN], [m + "_parts", METAL], [m + "_sd", SD]].map(([n, c]) => ({ stl: f(n), color: c, clip }));
function render(name, spec) { const s = { out: path.join(O, name + ".png"), w: 1400, h: 1000, ...spec }; const j = path.join(O, "_" + name + ".json"); fs.writeFileSync(j, JSON.stringify(s)); execFileSync("node", ["--max-old-space-size=8000", R, j], { stdio: "inherit" }); fs.unlinkSync(j); }
const plat = { stl: f("platform"), color: PLA };
render("platform-iso", { az: 55, el: 35, items: [plat] });
render("platform-top", { az: 0, el: 90, upY: 1, items: [plat], edge: 0.3 });
render("platform-underside", { az: 0, el: -90, upY: 1, items: [plat], edge: 0.3 });
render("platform-underside-iso", { az: 55, el: -40, items: [plat] });
const havePi5 = fs.existsSync(f("pi5_pcb"));
if (havePi5) {
render("pi5-in-platform", { az: 55, el: 30, items: [plat, ...pi5(), { stl: f("heads"), color: HEAD }, { stl: f("tie35"), color: TIE }] });
render("pi5-port-end", { az: 90, el: 12, items: [plat, ...pi5(), { stl: f("heads"), color: HEAD }, { stl: f("tie35"), color: TIE }] });
render("pi5-sd-end", { az: 250, el: 25, items: [plat, ...pi5(), { stl: f("heads"), color: HEAD }] });
}
render("pi4-in-platform", { az: 55, el: 30, items: [plat, ...piB("pi4"), { stl: f("heads"), color: HEAD }, { stl: f("tie4"), color: TIE }] });
render("pi3b-in-platform", { az: 55, el: 30, items: [plat, ...piB("pi3"), { stl: f("heads"), color: HEAD }, { stl: f("tie35"), color: TIE }] });
// section through the Pi 3B/5 tie loop (plane x = slot centre), looking from +X
const xc = Number(process.env.XC || 44.85);   // platform x of the tie slot centre
if (havePi5) render("tie-section", { az: 90, el: 0, w: 1300, h: 1000, edge: 0.15, items: [{ stl: f("cap"), color: [70, 95, 150] }, { stl: f("section"), color: [170, 205, 240] }, ...pi5([0, xc]), { stl: f("tie35"), color: [230, 60, 40] }], fitBox: [[xc, -40, 0], [xc, -8, 50]] });
render("coupon", { az: 40, el: 35, w: 1000, h: 700, items: [{ stl: f("coupon"), color: PLA }] });
