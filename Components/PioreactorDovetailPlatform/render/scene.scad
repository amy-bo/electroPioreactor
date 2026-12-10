// Render-only parts for the Pioreactor dovetail platform: simple Pi 3B
// and 4B boards (port boxes from the official mechanical drawings),
// the M2.5 screw heads under the Pi, and a cable tie fitted round the
// Ethernet jack. Not for printing. Pick one with -D 'what="..."'.
// The Pi 5 itself is rendered from Raspberry Pi's STEP (see README).
//
// SPDX-FileCopyrightText: 2026 andeye Ltd (trading as AMYBO)
// SPDX-License-Identifier: CERN-OHL-S-2.0

include <../PioreactorDovetailPlatform.scad>
part = "none";                 // stop the included file building itself
what = "pi4";                  // [pi3, pi4, heads, tie35, tie4, cap]
layer = "all";                 // [all, pcb, parts, sd] for pi3 / pi4
$fn = 32;

// [x centre or y centre, ...] in the board frame of the drawings
module box(x0, x1, y0, y1, z0, z1) translate([x0, y0, z0]) cube([x1 - x0, y1 - y0, z1 - z0]);

pcb = 1.4;                      // Pi 3B / 4B
module board_outline()
  difference() {
    offset(3) offset(-3) square([85, 56]);
    for (h = holes) translate(h) circle(d = 2.75);
  }

module pi(model) {
  // PCB
  if (layer == "all" || layer == "pcb") color("green") linear_extrude(pcb) board_outline();
  if (layer == "all" || layer == "parts") translate([0, 0, pcb]) {
    // GPIO header
    box(7.1, 57.9, 50.0, 55.0, 0, 8.5);
    if (model == "3b") {
      // Ethernet 10.25, USB 29 / 47, overhang 2.0 (drawing)
      box(65.0, 87.0, 10.25 - 7.7, 10.25 + 7.7, 0, 13.5);
      for (y = [29, 47]) box(69.5, 87.1, y - 6.6, y + 6.6, 0, 16);
      box(10.6 - 4, 10.6 + 4, -1, 4.6, 0, 3);          // micro USB
      box(32 - 7.5, 32 + 7.5, -1.5, 10, 0, 6.5);         // HDMI
      translate([53.5, 0, 3]) rotate([90, 0, 0]) cylinder(d = 6, h = 2.5);   // audio
      box(53.5 - 3.5, 53.5 + 3.5, 0, 12, 0, 6);
    } else {
      // Ethernet 45.75, USB 27 / 9, overhang 2.8 (drawing)
      box(64.0, 87.8, 45.75 - 7.8, 45.75 + 7.8, 0, 13.5);
      for (y = [9, 27]) box(70.0, 87.8, y - 6.65, y + 6.65, 0, 16);
      box(11.2 - 4.5, 11.2 + 4.5, -1, 6.3, 0, 3.2);     // USB-C
      for (x = [26, 39.5]) box(x - 3.75, x + 3.75, -1, 5, 0, 3.0);   // micro HDMI
      translate([53.5, 0, 3]) rotate([90, 0, 0]) cylinder(d = 6, h = 2.5);
      box(53.5 - 3.5, 53.5 + 3.5, 0, 12, 0, 6);
    }
  }
  // microSD socket and card under the SD end
  if (layer == "all" || layer == "sd") mirror([0, 0, 1]) {
    box(1.0, 15.0, 22.0, 34.0, 0, 1.3);
    color("black") box(-2.5, 12.0, 22.5, 33.5, 0.1, 0.9);
  }
}

// What the Pi stands on: screw heads in the deck sockets, the faceplate
// (simplified: a 2.2 mm plate over the hole pattern), hex nuts.
module heads() at_board() {
  for (h = holes) translate([h[0], h[1], -screw_head_h]) cylinder(d = screw_head_d, h = screw_head_h);
  if (support == "faceplate") linear_extrude(faceplate_t) difference() {
    translate([0.15, 0]) offset(3) offset(-3) square([64.55, 56]);
    for (h = holes) translate(h) circle(d = 2.75);
  }
  for (h = holes) translate([h[0], h[1], pi_lift - nut_h]) cylinder(d = 5.77, h = nut_h, $fn = 6);
}

// The tie fitted round one jack: a closed strap loop through the two
// slots, along the channel ceiling, up the jack's sides and over its top.
module tie(j, jack_top, side) {
  x  = slot_x0 + tie_slot_clear/2;
  ya = j[0] - tie_t/2 - 0.05;    // strap centre lines, hugging the jack faces
  yb = j[1] + tie_t/2 + 0.05;
  zc = tie_channel_h - H - tie_t/2;           // channel ceiling (deck = 0)
  zt = jack_top + tie_t/2;
  pts = [[ya, zt], [ya, zc + 2], [ya + 2, zc], [yb - 2, zc], [yb, zc + 2], [yb, zt]];
  at_board() translate([x, 0, 0]) {
    for (i = [0 : len(pts) - 1]) let(p = pts[i], q = pts[(i + 1) % len(pts)])
      hull() for (r = [p, q]) translate([0, r[0] - tie_t/2, r[1] - tie_t/2]) cube([tie_w, tie_t, tie_t]);
    // lock head on the jack's outer side, clear of the HAT cables above
    translate([-1, (side < 0 ? ya - tie_t/2 - 3.5 : yb + tie_t/2), zt - 9]) cube([tie_w + 2, 3.5, 5]);
  }
}

if (what == "pi3") at_board() translate([0, 0, pi_lift]) pi("3b");
if (what == "pi4") at_board() translate([0, 0, pi_lift]) pi("4b");
if (what == "heads") heads();
// jack tops: Pi 5 STEP 14.64 above the PCB underside; 3B/4B drawings
// 13.5 above a 1.4 mm PCB
if (what == "tie35") tie(jack_35, pi_lift + 14.64, -1);
if (what == "tie4")  tie(jack_4,  pi_lift + 1.4 + 13.5, 1);

// The cut face of part = "section", as a thin slab, to colour it.
if (what == "cap") intersection() {
  platform();
  at_board() translate([slot_x0 + slot_lx/2 - 0.05, -100, -H - 1]) cube([0.1, 300, 100]);
}
