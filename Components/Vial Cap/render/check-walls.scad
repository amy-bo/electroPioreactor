// Wall checks the 2D asserts in Vial Cap.scad cannot make. Each `check` must render EMPTY
// (OpenSCAD: "Current top level object is empty"); render/check-walls.sh runs them all.
//   vent_outlet : the last 0.3 mm of each of the two vents, less the septum window (opening_fan): each vent must end in
//                 the window, i.e. open to the air where the silicone can be seen
//   ports       : the port holes against a 2.2 mm probe at the rear centre (no phantom 5th port)
include <../Vial Cap.scad>
view  = "none";
check = "vent_outlet";
if (check == "vent_outlet") difference() {
  for (v=pot_vents) let(e=vent_end(v)) translate([e[0], e[1], pot_vent_z]) rotate(v[2]) rotate([0,-90,0]) cylinder(d=pot_vent_d, h=0.3, $fn=24);
  opening_fan();
}
if (check == "ports") intersection() {
  linear_extrude(cap_height + 1) port_holes2d();
  translate([0, -port_ring_radius, 0]) cylinder(d=port_diameter, h=cap_height + 1, $fn=24);
}
