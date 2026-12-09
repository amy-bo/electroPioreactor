# Vial Cap + electrode holder

`Vial Cap.scad` is a parametric vial cap, septum and electrode top-stop in one OpenSCAD file. It supersedes the original O-ring cap and the separate ElectrodeTopStop, and can still reproduce the old O-ring cap via `seal = "oring"`.

`AEP2.0/Vessel Cap.stl` is the AEP0.2 cap as printed: a render of `Vial Cap.scad` with `electrode_mount = "clamp"` (the defaults before the V-stay change; that export is byte-identical). `V-stay/Vessel Cap V-stay2.stl` is the current defaults, the proposed V-stay 2 electrode mount, not yet printed or tested (the first V-stay draft's STL and renders are in git history, commit 97331dd). `Vial Cap.stl` is the earlier July 2026 render (PR #25), from before the August 2026 revision of the `.scad`; it is kept for reference and is not the printed part.

## Requires

BOSL2 for the GPI 24-400 internal thread (same as the original cap): https://github.com/BelfrySCAD/BOSL2

For fast rendering: use the nightly OpenSCAD and set Preferences -> Advanced -> Backend to "Manifold (new/fast)".

## What it does

- Seals with a full-width silicone septum instead of O-rings. One sheet seals the vial mouth, around each electrode, every port, and self-heals sampling-needle tracks. That is `seal = "gasket"`, the default; set `seal = "oring"` to bring back the original cap O-ring groove and the electrode O-ring grooves instead.
- Holds the electrodes with no play. Three mounts (`electrode_mount`):
  - `"vstay2"` (default, proposed): the AEP0.2 shape (cap, tapered funnel, neck and 8 mm top band; top face 37 mm above the cap bottom) and one M3 knurled thumb screw per electrode, 4 mm below the top as before. The inner half of each journal bore is a flat 90° V that runs the full column height (25 mm, from the septum to the top face) on the central spine; the outer half is AEP0.2's bore, 0.33 mm clear of a seated 6 mm electrode. The thumb screw does not touch the electrode: it presses a pressure bar, a 3 × 20 mm stainless dowel pin (ISO 8734 or ISO 2338, A1/A4) that lies along the electrode in its own channel and pushes it into the V. The electrode then sits on three line contacts 20 mm long (two V faces and the bar), so it cannot tilt or splay whichever way it is pushed: tilting would have to swing the bar about the screw tip, which the V blocks at the other end. The separation is set by the spine (9.6 mm centres for 6 mm electrodes). The bar drops into its channel from the top face and rests on the channel floor; the channel meets the bore through a 2.0 mm waist, so the bar cannot fall into the bore with the electrode out. Each M3 square nut (DIN 562, 5.5 × 1.8 mm) slides into a horizontal slot open to the rear face and stops against its end; the screw pulls it against the 2.2 mm outer wall. The AEP0.2 wire slot stays: the wire (ferrule recommended) is pinched between the screw tip and the bar, which carries the current into the electrode. Electrode depth is set at assembly as before (loosen, slide, tighten; flush with the top face for the AEP0.2 depth). The top band is 31.9 mm wide (AEP0.2: 29.85) and the neck is rounded out over the two bar channels. Parts per cap: 2 M3 knurled thumb screws (DIN 464, M3 x 8), 2 M3 washers, 2 M3 square nuts (DIN 562), 2 dowel pins 3 × 20 mm.
  - `"vstay"` (first draft, superseded): a central spine between the electrodes with a 90° V-groove on each side. Each electrode is pushed into its V by two M3 knurled thumb screws (M3 brass heat-set inserts) 20 mm apart, one as low on the column as the screw heads allow and one near the top, so it can only slide along (and turn about) its own axis, and only when the screws are loose. The separation is set by the spine (9.6 mm centres for 6 mm electrodes), not by the bore fit. The bores are relieved 0.45 mm and the V faces are relieved 0.3 mm except on two 8 mm pads at the screws, so each electrode sits on four short line contacts. A third M3 screw per electrode, between the two, is the electrical terminal: the fork terminal goes under its head. Electrode depth is set at assembly (loosen, slide, tighten); for the old flush-top setting, stand the cap top-down on a flat bench, let both electrodes drop onto it, and tighten. Parts per cap: 4 M3 x 10 knurled thumb screws (DIN 464-style), 2 M3 x 10 pan-head screws, 6 M3 heat-set inserts (4.0 mm hole, 5.7 mm long), 6 M3 washers, 2 M3 fork terminals.
  - `"clamp"`: the AEP0.2 cap as printed: a long journal bore plus one M3 bolt and captive nut per electrode, which also pinches the wire.
- Parametric insertion depth: enter the electrode length and the protrusion you want into the vial, and the column height follows.
- Pioreactor-1.5 poka-yoke flange (rotatable via `flange_angle`), grip ribs (optional), GPI 24-400 thread.
- Prints support-free, either as a separate cap + top stop (`pieces = 2`) or as one piece (`pieces = 1`, top-stop down on the bed).
- Optional big septum openings (with an adjustable wall tilt) and optional per-port needle guides at the top-stop face.

## Options

All options are at the top of the file and commented inline. The main ones:

- Display / build: `view`, `part`, `pieces`
- Cap: `seal` (`"gasket"` = the full-width silicone septum, or `"oring"`), `port_style`, `ribs`, `flange_angle`
- Counts and sizes (as the original cap): `rods`, `rod_diameter`, `num_ports`, `port_diameter`
- Electrode mount: `electrode_mount`; for `"vstay2"`: `electrode_diameter`, `v_flat_clearance`, `bar_diameter`, `bar_length`, `bar_float`, `bar_rest_gap`, `bar_top_gap`, `lobe_wall`, `square_nut_af`, `square_nut_t`, `nut_slot_clearance`, `nut_inner_wall`, `nut_outer_wall`, `wire_slot_width`; for `"vstay"`: `electrode_diameter` (the real OD the V is sized for), `v_flat_clearance`, `rod_relief`, `v_pad_length`, `v_face_relief`, `insert_hole_diameter`, `insert_length`, `thumb_head_clearance`, `screw_spacing`, `top_skin`, `spot_face_diameter`
- Column height: `rod_length` and `insertion_depth` in `"clamp"` and `"vstay2"` mode (these change the printed top stop; the printed AEP0.2 cap uses 60 and 23). In `"vstay"` mode the column is as tall as the screws need (42 mm overall) and these two are ignored
- Septum access: `openings`, `opening_tilt`
- Needle guides: `guides`, `guide_height`, `guide_wall_multiple`
- Print settings: `layer_height`, `min_wall`

In `oring` mode the seal sizes are `cap_oring_thickness`, `rod_oring_thickness` and `rod_port_relief`; the closed-top thickness grows automatically so there is enough material to seat the cap O-ring (the electrodes used 5 mm ID / 9 mm OD / 2 mm CS O-rings).
