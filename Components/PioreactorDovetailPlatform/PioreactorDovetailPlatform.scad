// =====================================================================
//  SPDX-FileCopyrightText: 2026 andeye Ltd (trading as AMYBO)
//  SPDX-FileCopyrightText: 2023 Pioreactor (original platform, CC BY 4.0)
//  SPDX-License-Identifier: CERN-OHL-S-2.0
//
//  This source describes Open Hardware and is licensed under the
//  CERN-OHL-S v2 (https://ohwr.org/cern_ohl_s_v2.txt). It is distributed
//  WITHOUT ANY EXPRESS OR IMPLIED WARRANTY, INCLUDING OF MERCHANTABILITY,
//  SATISFACTORY QUALITY AND FITNESS FOR A PARTICULAR PURPOSE. Please see
//  the CERN-OHL-S v2 for applicable conditions.
//
//  Based on "Pioreactor platform with dovetails for B models" by
//  Pioreactor, Printables model 679663, licensed CC BY 4.0
//  (https://www.printables.com/model/679663). The outline, the dovetails
//  and their positions are measured from that model and reproduced
//  unchanged; everything above and below the dovetails is new.
//
//  Source location:
//    https://github.com/amy-bo/electroPioreactor/tree/main/Components/PioreactorDovetailPlatform
// =====================================================================

// =====================================================================
//  Pioreactor dovetail platform, v2
//
//  The printed block the Raspberry Pi + Pioreactor HAT stands on, which
//  dovetails into the bench raft. Same outline and dovetails as the
//  Pioreactor model-B platform, but:
//
//   - the Pi (on the Pioreactor bottom faceplate, or on its four nuts)
//     stands on a flat deck, the M2.5 screw heads sunk in four sockets
//     that locate it; there are no walls, so nothing can block a port,
//     a plug or the HAT connectors;
//   - one layout suits the Pi 3B, 4B and 5 (all 85 x 56 mm, same holes);
//   - a finger well at the microSD end, so the card can go in and out
//     with the board in place;
//   - for each Ethernet jack position (3B/5 near the power edge, 4B near
//     the GPIO edge) a cable-tie loop: two slots through the deck either
//     side of the jack's front overhang, joined by a channel recessed
//     into the underside, so a tie goes over the jack's metal shell and
//     pulls the board down; the underside stays flat with ties fitted;
//   - a rail under the front overhang of the ports, which the tie pulls
//     the jack down onto, so the tie does not bend the board.
//
//  Self-contained: no libraries. Prints flat, top up, no supports (the
//  underside channels are 4-5 mm bridges).
//  Coordinates are those of the original STL: X 120 mm, Y 80 mm,
//  Z 30 mm, origin at the centre of the bottom face.
// =====================================================================

/* [What to build] */
// platform = the part to print; coupon = one male and one female dovetail
// block, to test the fit with your raft before printing the platform;
// section = the platform cut through a tie loop (inspection only).
part = "platform"; // [platform, coupon, section]

/* [Cable tie] */
// Width of the tie you will use, mm (2.5 mm "100/150 mm" ties fit best;
// 3.6 mm ties also fit).
tie_w = 2.5;
// Thickness of the tie strap, mm.
tie_t = 1.1;
// Extra room around the strap in each tie slot, mm (total, per direction).
tie_slot_clear = 0.6;
// Height of the underside channel the tie runs along, mm. Taller = shorter
// slots and a shorter tie.
tie_channel_h = 20;

/* [How the Pi is mounted] */
// What the Pi stands on. "faceplate": the Pioreactor bottom faceplate
// (Printables 1471620) lies flat on the deck, screw heads under it, a hex
// nut between it and the Pi, as in Pioreactor's 40 ml v1.5 guide and
// AEP step 3. "nut": no faceplate; the Pi stands on the four hex nuts,
// screw heads under them.
support = "faceplate"; // [faceplate, nut]
faceplate_t = 2.2;
// M2.5 hex nut under the Pi, mm.
nut_h = 2.0;
// Head of the M2.5 screws, mm (pan or cheese head, up to 5 mm across).
screw_head_d = 5.0;
screw_head_h = 1.75;
// Pi PCB thickness, mm (1.3 in the Pi 5 STEP). Only sets the port rail
// height; a thicker board just leaves a slightly bigger gap there.
pcb_t = 1.3;

/* [Optional features] */
sd_well = true;
latch_relief = true;
port_rail = true;
labels = true;

/* [Print] */
layer_h = 0.2;

/* [Hidden] */
$fn = 48;
eps = 0.01;

// ---------------------------------------------------------------------
//  Outline and dovetails (measured from Printables 679663; see README)
// ---------------------------------------------------------------------
H      = 30;          // block height
LX     = 120;         // body, without dovetails
LY     = 80;
R_body = 5;           // corner radius
fil    = 0.5;         // fillet on every dovetail corner

// male: neck half-width at the body face, 20 deg flanks to u_taper,
// then parallel to the tip (u_tip at mid-height; profiled in Z below)
m_neck  = 5.2;
m_ang   = 20;
m_taper = 3.8;
m_tip   = 5.494;
// female: mouth half-width at the face, bottom half-width, depth
f_mouth = 5.3285;
f_base  = 7.116;
f_depth = 5.0;

// Male tip profile: [z, how far the male reaches from the body face].
// R3 fillet at the bottom (and top) edge, then a slight barrel to the
// full 5.494 mm between z = 14 and 16. Sampled from the original STL.
tip_prof = [[0,1.80],[0.01,2.087],[0.02,2.187],
  [0.04,2.331],[0.06,2.44],[0.08,2.531],[0.1,2.611],[0.15,2.78],[0.2,2.921],
  [0.25,3.042],[0.3,3.151],[0.4,3.34],[0.5,3.501],[0.6,3.643],[0.7,3.769],
  [0.8,3.883],[0.9,3.986],[1,4.079],[1.2,4.243],[1.4,4.381],[1.6,4.497],
  [1.8,4.593],[2,4.672],[2.25,4.748],[2.5,4.801],[2.75,4.833],[3,4.858],
  [3.5,4.908],[4,4.958],[5,5.056],[6,5.138],[7,5.215],[8,5.282],[9,5.339],
  [10,5.387],[11,5.429],[12,5.458],[13,5.478],[14,5.494],[15,5.494]];

// Dovetail positions: [x, y, outward direction in degrees].
// Males point to -X and -Y; females are cut into the +X and +Y faces.
males   = [[-LX/2, -20, 180], [-LX/2, 20, 180], [0, -LY/2, 270], [40, -LY/2, 270]];
females = [[LX/2, -20, 0], [LX/2, 20, 0], [-40, LY/2, 90], [0, LY/2, 90], [40, LY/2, 90]];

module male2d() {          // local: u outward (+x), v across (y)
  polygon([[-1, -m_neck - 0.364], [0, -m_neck],
           [m_taper, -(m_neck + m_taper*tan(m_ang))], [m_tip + 1, -(m_neck + m_taper*tan(m_ang))],
           [m_tip + 1,  (m_neck + m_taper*tan(m_ang))], [m_taper,  (m_neck + m_taper*tan(m_ang))],
           [0, m_neck], [-1, m_neck + 0.364]]);
}
module female2d() {        // the void, local: u outward from the face
  polygon([[1, -f_mouth + 0.3575], [0, -f_mouth], [-f_depth, -f_base],
           [-f_depth, f_base], [0, f_mouth], [1, f_mouth - 0.3575]]);
}
module place(p) translate([p[0], p[1]]) rotate(p[2]) children();

module rounded_rect(sx, sy, r) offset(r) square([sx - 2*r, sy - 2*r], center = true);

// Plan of the block. The males are kept only to u_body here (their
// necks, with the fillets into the body); the profiled tips are added
// by male_tip() below.
u_body = 1.7;
module plan2d() {
  // opening rounds the convex corners, closing the concave ones
  offset(r = fil) offset(delta = -fil)
  offset(r = -fil) offset(delta = fil)
  difference() {
    union() {
      rounded_rect(LX, LY, R_body);
      for (m = males) place(m) intersection() {
        male2d(); translate([-1, -20]) square([1 + u_body, 40]);
      }
    }
    for (f = females) place(f) female2d();
  }
}

// The male beyond the body face, as one lofted polyhedron through the
// measured profile: at each height the plan is the male cut off at the
// measured reach e, with its two far corners rounded (fil).
m_wt = m_neck + m_taper*tan(m_ang);                    // tip half-width
function m_w(u) = u <= m_taper ? m_neck + u*tan(m_ang) : m_wt;
tip_k = 6;                                              // points per corner arc
function male_ring(e, z) = let(r = max(0.02, fil*min(1, min(z, H - z))), us = min(m_taper, e - r - 0.01), w = m_w(e - r))
  concat([[0, -m_neck, z], [us, -m_w(us), z]],
         [for (i = [0 : tip_k]) let(a = -90 + 90*i/tip_k) [e - r + r*cos(a), -(w - r) + r*sin(a), z]],
         [for (i = [0 : tip_k]) let(a = 90*i/tip_k) [e - r + r*cos(a), (w - r) + r*sin(a), z]],
         [[us, m_w(us), z], [0, m_neck, z]]);
module male_tip() {
  zs = concat([for (p = tip_prof) p], [for (i = [len(tip_prof)-1 : -1 : 0]) [H - tip_prof[i][0], tip_prof[i][1]]]);
  zz = [for (i = [0 : len(zs) - 1]) if (i == 0 || zs[i][0] > zs[i-1][0] + 0.005) zs[i]];
  n = 2*tip_k + 6; m = len(zz);
  pts = [for (q = zz) each male_ring(q[1], q[0])];
  faces = concat(
    [[for (i = [0 : n-1]) i]],                                          // bottom
    [for (j = [0 : m-2], i = [0 : n-1]) [(j+1)*n + i, (j+1)*n + (i+1)%n, j*n + (i+1)%n, j*n + i]],
    [[for (i = [n-1 : -1 : 0]) (m-1)*n + i]]);                          // top
  polyhedron(points = pts, faces = faces, convexity = 2);
}

module block() {
  linear_extrude(H) plan2d();
  for (m = males) translate([m[0], m[1], 0]) rotate(m[2]) male_tip();
}

// ---------------------------------------------------------------------
//  Raspberry Pi placement and features (board frame: x along the 85 mm
//  edge from the microSD end, y along the 56 mm edge from the power /
//  HDMI edge; same frame as the official mechanical drawings)
// ---------------------------------------------------------------------
board_x0 = -42;           // board corner (SD end, power edge) on the deck
board_y0 = -33.5;
holes = [[3.5, 3.5], [61.5, 3.5], [3.5, 52.5], [61.5, 52.5]];

// underside of the Pi PCB above the deck
pi_lift    = support == "faceplate" ? faceplate_t + nut_h : nut_h;
socket_d   = screw_head_d + 0.4;     // narrower than the nut (5.8 across corners)
socket_h   = screw_head_h + 0.4;
pcb_top    = pi_lift + pcb_t;                            // Pi top, above deck

// Ethernet jacks (y range of the metal shell, board frame), from the
// official drawings and the Pi 5 STEP: 3B and 5 near the power edge,
// 4B near the GPIO edge. Each tie loop has an outer and an inner slot.
jack_35 = [2.2, 18.2];    // Pi 3B (2.55-17.95) and Pi 5 (2.2-18.2)
jack_4  = [38.2, 53.8];   // Pi 4B (centre 45.75)
// Ports overhang the board end by 2.0 (3B) to 3.0 mm (5).
slot_x0 = 85.3;                               // just past the board end
slot_lx = tie_w + tie_slot_clear;             // along X
slot_ly = tie_t + tie_slot_clear + 0.3;       // along Y
loops = [[jack_35, "3B 5"], [jack_4, "4B"]];

rail_x  = [85.6, 87.4];   // under the port overhang, in front of the PCB
// rail segments: between the tie slots, under the ports of every model
rail_y  = [[jack_35[0] + 0.4, jack_35[1] - 0.4],
           [jack_35[1] + slot_ly + 0.6, jack_4[0] - slot_ly - 0.6],
           [jack_4[0] + 0.4, jack_4[1] - 0.4]];

module at_board() translate([board_x0, board_y0, H]) children();

module sockets() at_board()
  for (h = holes) translate([h[0], h[1], -socket_h]) cylinder(d = socket_d, h = socket_h + 1);

module rail() if (port_rail) at_board()
  for (s = rail_y) translate([rail_x[0], s[0], -eps])
    cube([rail_x[1] - rail_x[0], s[1] - s[0], pcb_top - 0.2 + eps]);

// One tie loop: two slots beside a jack, a channel under the deck.
module tie_loop(j) {
  ya = [j[0] - slot_ly, j[0]];          // slot beside the jack face at j[0]
  yb = [j[1], j[1] + slot_ly];          // slot beside the jack face at j[1]
  ch_w = slot_lx + 0.6;
  xc = slot_x0 + slot_lx/2;
  // slots, with a lead-in chamfer at the top
  for (y = [ya, yb]) {
    translate([slot_x0, y[0], -1]) cube([slot_lx, slot_ly, H + 2]);
    translate([xc, (y[0]+y[1])/2, H - 0.8])
      linear_extrude(0.8 + eps, scale = [(slot_lx + 1.6)/slot_lx, (slot_ly + 1.6)/slot_ly])
        square([slot_lx, slot_ly], center = true);
  }
  // channel open to the underside
  translate([xc - ch_w/2, ya[0] - 0.5, -1]) cube([ch_w, yb[1] - ya[0] + 1, tie_channel_h + 1]);
  // 45 deg chamfers where the strap turns under the bridge
  ch = 2;
  for (s = [[ya[1], 1], [yb[0], -1]])
    translate([xc - ch_w/2, s[0], tie_channel_h])
      rotate([90, 0, 90]) linear_extrude(ch_w)
        polygon([[0, -eps], [s[1]*ch, -eps], [0, ch]]);
}

module tie_loops() at_board() translate([0, 0, -H])
  for (l = loops) tie_loop(l[0]);

module sd_well() if (sd_well) at_board()
  hull() for (x = [-11, 1], y = [17, 39]) translate([x, y, -6]) {
    cylinder(r = 3, h = 10);
    translate([0, 0, 0]) sphere(r = 3);
  }

module latch_relief() if (latch_relief) at_board()
  for (l = loops) let(j = l[0]) {
    x0 = slot_x0 + slot_lx + 1.2;
    hull() for (x = [x0 + 2.5, max(x0 + 2.5, LX/2 - 7 - board_x0 - 2.5)],
                y = [j[0] + 3, j[1] - 3])
      translate([x, y, -6]) { cylinder(r = 2.5, h = 7); sphere(r = 2.5); }
  }

module labels() if (labels) at_board()
  for (l = loops) let(j = l[0])
    translate([slot_x0 - 2.5, (j[0] + j[1])/2, -0.6])
      rotate(90) linear_extrude(1)
        text(l[1], size = 3.2, halign = "center", valign = "top",
             font = "Liberation Sans:style=Bold");

module platform() {
  difference() {
    union() { block(); rail(); }
    tie_loops();
    sockets();
    sd_well();
    latch_relief();
    labels();
  }
}

// ---------------------------------------------------------------------
//  Test coupon: the -X male at y = +20 and the +X female at y = +20,
//  full height, printed side by side.
// ---------------------------------------------------------------------
module coupon() {
  translate([60, 0, 0]) intersection() { block(); translate([-LX/2 - 7, 8, -1]) cube([17, 24, H + 2]); }
  translate([-35, 0, 0]) intersection() { block(); translate([LX/2 - 12, 8, -1]) cube([13, 24, H + 2]); }
}

if (part == "platform") platform();
else if (part == "coupon") coupon();
else if (part == "section")
  difference() {
    platform();
    at_board() translate([slot_x0 + (tie_w + tie_slot_clear)/2, -50, -H - 1]) cube([100, 200, 100]);
  }
