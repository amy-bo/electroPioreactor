// Wall checks the 2D asserts in Vial Cap.scad cannot make. Each `check` must render EMPTY
// (OpenSCAD: "Current top level object is empty"); render/check-walls.sh runs them all.
//   vent_window : every silicone vent, thickened by min_wall, against the septum window (opening_fan): 3D
//   ports       : the port holes against a 2.2 mm probe at the rear centre (no phantom 5th port)
include <../Vial Cap.scad>
view  = "none";
check = "vent_window";
if (check == "vent_window") intersection() { pot_vent_cuts(min_wall); opening_fan(); }
if (check == "ports") intersection() {
  linear_extrude(cap_height + 1) port_holes2d();
  translate([0, -port_ring_radius, 0]) cylinder(d=port_diameter, h=cap_height + 1, $fn=24);
}
