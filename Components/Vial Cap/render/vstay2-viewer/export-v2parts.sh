#!/bin/bash
# Exports the viewer parts to <out> (default ./v2parts). Run from "Components/Vial Cap" on the
# vial-cap-potted branch (the pot_* parts need seal = "potted"). Set OPENSCAD to your binary.
OUT=${1:-./v2parts}; OS=${OPENSCAD:-openscad}
mkdir -p "$OUT"; rm -f "$OUT"/*.stl
ex() { name=$1; shift; "$OS" --backend=manifold -o "$OUT/$name.stl" --export-format=binstl "$@" "Vial Cap render.scad" > "$OUT/$name.log" 2>&1 || echo "FAIL $name"; }
ex old_cap -D component=\"cap\" -D electrode_mount=\"clamp\" &
ex old_screw_p -D component=\"screw_p\" -D electrode_mount=\"clamp\" &
ex old_screw_n -D component=\"screw_n\" -D electrode_mount=\"clamp\" &
ex old_nut_p -D component=\"nut_p\" -D electrode_mount=\"clamp\" &
ex old_nut_n -D component=\"nut_n\" -D electrode_mount=\"clamp\" &
ex v2_cap -D component=\"cap\" &
ex v2_screw_p -D component=\"screw_p\" &
ex v2_screw_n -D component=\"screw_n\" &
ex v2_nut_p -D component=\"nut_p\" &
ex v2_nut_n -D component=\"nut_n\" &
wait
ex v2_bar_p -D component=\"bar_p\" &
ex v2_bar_n -D component=\"bar_n\" &
ex pot_cap -D component=\"cap\" -D seal=\"potted\" &
ex pot_silicone -D component=\"potting\" -D seal=\"potted\" &
ex septum -D component=\"septum\" &
ex cathode -D component=\"cathode\" &
ex anode -D component=\"anode\" &
ex anode_ti -D component=\"anode_ti\" &
ex needles -D component=\"needles\" &
ex hubs -D component=\"hubs\" &
ex glass -D component=\"glass\" &
wait
ls -la "$OUT"/*.stl | awk '{print $5, $9}'
