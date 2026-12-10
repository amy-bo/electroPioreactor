#!/bin/bash
# SPDX-FileCopyrightText: 2026 andeye Ltd (trading as AMYBO)
# SPDX-License-Identifier: AGPL-3.0-or-later
# Rebuild the printable STLs and the review renders.
#   ./build.sh            STLs + renders of the platform, Pi 3B and Pi 4B
#   PI5_DIR=dir ./build.sh  also the Pi 5 + HAT renders; dir holds pi5.stl,
#     pi5.json, hat.stl, hat.json made by step_mesh.py (see README)
#   ORIGINAL_STL=file ./build.sh  also the dovetail overlay against the
#     original Printables 679663 STL
# Needs OpenSCAD 2025 or newer (Manifold backend), Node 18+, ImageMagick.
set -euo pipefail
cd "$(dirname "$0")"
OPENSCAD=${OPENSCAD:-openscad}
SCAD=../PioreactorDovetailPlatform.scad
B=build; O=renders; mkdir -p "$B" "$O"
os() { $OPENSCAD --backend=manifold "$@"; }

# Printables (binary STL), default parameters
os -o ../PioreactorDovetailPlatform.stl --export-format binstl "$SCAD"
os -o ../PioreactorDovetailPlatform_coupon.stl --export-format binstl -D 'part="coupon"' "$SCAD"

# Render-only meshes
os -o $B/platform.stl "$SCAD"
os -o $B/coupon.stl -D 'part="coupon"' "$SCAD"
os -o $B/section.stl -D 'part="section"' "$SCAD"
for w in heads tie35 tie4 cap; do os -o $B/$w.stl -D "what=\"$w\"" scene.scad; done
for m in pi3 pi4; do for l in pcb parts sd; do os -o $B/${m}_$l.stl -D "what=\"$m\"" -D "layer=\"$l\"" scene.scad; done; done

# Pi 5 + HAT, placed: board corner at (-42, -33.5); PCB underside at
# 34.2 = 30 deck + 2.2 faceplate + 2.0 nut (support = "faceplate")
if [ -n "${PI5_DIR:-}" ]; then
  node --max-old-space-size=8000 place-pi5.mjs "$PI5_DIR/pi5.stl" "$PI5_DIR/pi5.json" "$PI5_DIR/hat.stl" "$PI5_DIR/hat.json" -42 -33.5 34.2 $B/pi5
fi
node --max-old-space-size=8000 renders.mjs $B $O
F=${CAPTION_FONT:-DejaVu-Sans}
if [ -f $O/tie-section.png ]; then
  convert $O/tie-section.png -font $F -pointsize 22 -fill white -annotate +545+372 'rail under the ports' -annotate +300+700 'platform' \
    -fill black -annotate +505+760 'channel, open underneath' -annotate +505+790 '(the tie runs along its roof)' -annotate +330+398 'deck' \
    -fill '#b02a1a' -annotate +250+175 'cable tie,' -annotate +250+203 'head at side' -gravity north -background white -splice 0x80 -fill black \
    -annotate +0+12 'Section through the Pi 3B / Pi 5 tie loop at the slot centre, seen from the port end' \
    -annotate +0+44 '(Pi 5 + Pioreactor HAT on the bottom faceplate; scale bar 10 mm)' $O/tie-section.png
fi

if [ -n "${ORIGINAL_STL:-}" ]; then
  node overlay.mjs "$ORIGINAL_STL" $B/platform.stl $B
  convert $B/ov-plan.png -gravity north -splice 0x40 -font $F -pointsize 26 -annotate +0+6 'Plan at z = 15 mm: original Printables 679663 (red), v2 (blue)' $B/a1.png
  convert $B/ov-male.png -gravity north -splice 0x40 -font $F -pointsize 20 -annotate +0+8 'Male, z = 15 and z = 2' $B/a2.png
  convert $B/ov-female.png -gravity north -splice 0x40 -font $F -pointsize 20 -annotate +0+8 'Female, z = 15' $B/a3.png
  convert $B/ov-profile.png -gravity north -splice 0x40 -font $F -pointsize 20 -annotate +0+8 'Male tip, x-z section at y = 20' $B/a4.png
  montage $B/a2.png $B/a3.png $B/a4.png -tile 3x1 -geometry +10+0 $B/a234.png
  convert -size 1220x70 xc:white -font $F -pointsize 18 -gravity center -annotate +0+0 'Blue rectangles in the plan: the v2 tie channels (open underneath, below z = 20).\nRed lines inside the males: internal faces of the original mesh (overlapping shells), not outline.' $B/foot.png
  convert $B/a1.png $B/a234.png $B/foot.png -background white -gravity center -append -bordercolor white -border 10 $O/dovetail-overlay.png
fi
echo "done: ../PioreactorDovetailPlatform.stl, renders in $O/"
