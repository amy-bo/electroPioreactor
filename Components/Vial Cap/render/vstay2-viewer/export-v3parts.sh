#!/bin/bash
# Exports the V-stay 3 viewer parts (AEP0.2, V-stay 3 and potted V-stay 3) to <out> (default ./v3parts). Run from
# "Components/Vial Cap" on the vial-cap-potted branch (the pot_* parts need seal = "potted"). Set OPENSCAD to your binary.
# The potted cap's screw sits 2.1 mm higher (its bottom V pad starts above the potting dam), so it has its own stack parts.
OUT=${1:-./v3parts}; OS=${OPENSCAD:-openscad}
mkdir -p "$OUT"; rm -f "$OUT"/*.stl
ex() { name=$1; shift; "$OS" --backend=manifold -o "$OUT/$name.stl" --export-format=binstl "$@" "Vial Cap render.scad" > "$OUT/$name.log" 2>&1 || echo "FAIL $name"; }
for s in p n; do
  ex old_screw_$s -D component=\"screw_$s\" -D electrode_mount=\"clamp\" &
  ex old_nut_$s -D component=\"nut_$s\" -D electrode_mount=\"clamp\" &
done
ex old_cap -D component=\"cap\" -D electrode_mount=\"clamp\" &
wait
for c in screw nut flatw flatw2 springw spade sbarrel; do for s in p n; do
  ex v3_${c}_$s -D component=\"${c}_$s\" &
  ex pot_${c}_$s -D component=\"${c}_$s\" -D seal=\"potted\" &
done; wait; done
ex v3_cap -D component=\"cap\" &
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
