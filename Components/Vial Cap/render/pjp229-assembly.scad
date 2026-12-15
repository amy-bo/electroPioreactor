// V-stay 3 with the Electro-PJP 229-4 sockets: the whole vial assembly for stills (hero, front, side, top, section,
// exploded). Open in OpenSCAD and preview (F5), or render a PNG, e.g.
//   openscad --preview -o hero.png --imgsize=1600,1600 --camera=... -D 'explode=1' -D 'seal="potted"' pjp229-assembly.scad
// The socket is drawn from its datasheet dimensions only; the 2 mm plugs and leads are generic look-alikes (see
// "Vial Cap render.scad"). The CO2 line and gas-outlet fittings are drawn only by the interactive viewer.
include <../Vial Cap render.scad>
component = "none";
explode = 0;          // 0 = assembled, 1 = taken apart in assembly order
section = "none";     // "none" | "xz": cut on the plane through both electrodes and sockets, front half removed
context = true;       // the vial, flea, heater board and optics round it
E = explode;
el_off  = top_face_z + 30 + 10 - electrode_tip_z;   // exploded: electrodes lifted clear of the exploded cap

module cut() if (section=="xz") difference() { children(); translate([-200,-200,-200]) cube([400,200,500]); } else children();
module P(c, off=[0,0,0]) color(c) translate(E*off) cut() children();
// per-side offsets: sockets, plugs and leads move out along their own axis; nuts out of the rear of their slots
module side(s, off) for (m=(s==0 ? [1,-1] : [s])) translate(E*[m*off[0], off[1], off[2]]) children();
P(c_cap, [0,0,30]) holder();
P(c_septum, [0,0,14]) gasket();
if (seal=="potted") P([0.95,0.55,0.20], [0,0,30]) scale([0.996,0.996,0.998]) potting_volume();   // shrunk 0.4 % so its faces do not flicker through the cap's in a preview
P(c_steel, [0,0,el_off]) electrode(-anode_x);
P([0.62,0.62,0.60], [0,0,el_off]) electrode(anode_x, anode_inner_diameter, anode_active_length, electrode_length-anode_active_length);
P(c_mmo, [0,0,el_off]) electrode(anode_x, anode_inner_diameter, 0, anode_active_length);
P(c_steel, [0,0,el_off+20]) for (n=needles) needle_path(n);
P(c_hub, [0,0,el_off+20]) for (n=needles) needle_hub(n);
color([0.72,0.73,0.76]) cut() translate(E*[0,-22,30]) nuts();
color(pjp_red)   cut() translate(E*[0,0,30]) for (m=[0,1]) if ((m==0 ? 1 : -1)==anode_side)  translate(E*[(m==0?1:-1)*22,0,0]) screws_at(m==0 ? 1 : -1) pjp_body();
color(pjp_black) cut() translate(E*[0,0,30]) for (m=[0,1]) if ((m==0 ? 1 : -1)==-anode_side) translate(E*[(m==0?1:-1)*22,0,0]) screws_at(m==0 ? 1 : -1) pjp_body();
color([0.80,0.68,0.40]) cut() translate(E*[0,0,30]) for (s=[1,-1]) translate(E*[s*22,0,0]) screws_at(s) pjp_stud();
for (s=[1,-1]) color(s==anode_side ? [0.78,0.08,0.08] : [0.10,0.10,0.11]) cut() translate(E*[s*48,0,30]) screws_at(s) plug2mm_body();
for (s=[1,-1]) color([0.80,0.80,0.82]) cut() translate(E*[s*48,0,30]) screws_at(s) plug2mm_pin();
for (s=[1,-1]) color(s==anode_side ? [0.70,0.06,0.06] : [0.08,0.08,0.09]) cut() translate(E*[s*48,0,30]) screws_at(s) plug2mm_lead();
if (context) {
  color(c_glass) cut() glass();
  color(c_flea) cut() flea();
  color(c_pad) cut() translate([0,0,base_z-thermal_pad_t]) cylinder(d=thermal_pad_d, h=thermal_pad_t, $fn=96);
  pcb();
  color(c_temp_mask) temp_module();
  color(c_led) led_body();
  color(c_pcb) pd_board();
  color(c_pd) pd_body();
}
