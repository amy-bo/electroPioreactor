# Vial Cap + electrode holder

`Vial Cap.scad` is a parametric vial cap, septum and electrode top-stop in one OpenSCAD file. It supersedes the original O-ring cap and the separate ElectrodeTopStop, and can still reproduce the old O-ring cap via `seal = "oring"`.

`AEP2.0/Vessel Cap.stl` is the AEP0.2 cap as printed: a render of `Vial Cap.scad` with `electrode_mount = "clamp"` (the defaults before the V-stay change; that export is byte-identical). `V-stay/Vessel Cap V-stay.stl` is the current defaults, the proposed V-stay electrode mount, not yet printed or tested. `Vial Cap.stl` is the earlier July 2026 render (PR #25), from before the August 2026 revision of the `.scad`; it is kept for reference and is not the printed part.

## Requires

BOSL2 for the GPI 24-400 internal thread (same as the original cap): https://github.com/BelfrySCAD/BOSL2

For fast rendering: use the nightly OpenSCAD and set Preferences -> Advanced -> Backend to "Manifold (new/fast)".

## What it does

- Seals with a full-width silicone septum instead of O-rings. One sheet seals the vial mouth, around each electrode, every port, and self-heals sampling-needle tracks. That is `seal = "gasket"`, the default; set `seal = "oring"` to bring back the original cap O-ring groove and the electrode O-ring grooves instead.
- Holds the electrodes with no play. Two mounts (`electrode_mount`):
  - `"vstay"` (default, proposed): a central spine between the electrodes with a 90° V-groove on each side. Each electrode is pushed into its V by two M3 knurled thumb screws (M3 brass heat-set inserts) 20 mm apart, one as low on the column as the screw heads allow and one near the top, so it can only slide along (and turn about) its own axis, and only when the screws are loose. The separation is set by the spine (9.6 mm centres for 6 mm electrodes), not by the bore fit. The bores are relieved 0.45 mm and the V faces are relieved 0.3 mm except on two 8 mm pads at the screws, so each electrode sits on four short line contacts. A third M3 screw per electrode, between the two, is the electrical terminal: the fork terminal goes under its head. Electrode depth is set at assembly (loosen, slide, tighten); for the old flush-top setting, stand the cap top-down on a flat bench, let both electrodes drop onto it, and tighten. Parts per cap: 4 M3 x 10 knurled thumb screws (DIN 464-style), 2 M3 x 10 pan-head screws, 6 M3 heat-set inserts (4.0 mm hole, 5.7 mm long), 6 M3 washers, 2 M3 fork terminals.
  - `"clamp"`: the AEP0.2 cap as printed: a long journal bore plus one M3 bolt and captive nut per electrode, which also pinches the wire.
- Parametric insertion depth: enter the electrode length and the protrusion you want into the vial, and the column height follows.
- `seal = "potted"` (DRAFT, untested): the septum seal plus a 2.6 mm deep potting well round every electrode and needle, open onto the septum so bio-safe silicone bonds to it, each with its own fill port (low) and vent (high) out to the cap surface. The wells stop below the V-stay's lower pads. Potting fixes the electrode depth and the needles for good.
- Pioreactor-1.5 poka-yoke flange (rotatable via `flange_angle`), grip ribs (optional), GPI 24-400 thread.
- Prints support-free, either as a separate cap + top stop (`pieces = 2`) or as one piece (`pieces = 1`, top-stop down on the bed).
- Optional big septum openings (with an adjustable wall tilt) and optional per-port needle guides at the top-stop face.

## Options

All options are at the top of the file and commented inline. The main ones:

- Display / build: `view`, `part`, `pieces`
- Cap: `seal` (`"gasket"` = the full-width silicone septum, or `"oring"`), `port_style`, `ribs`, `flange_angle`
- Counts and sizes (as the original cap): `rods`, `rod_diameter`, `num_ports`, `port_diameter`
- Electrode mount: `electrode_mount`; for `"vstay"`: `electrode_diameter` (the real OD the V is sized for), `v_flat_clearance`, `rod_relief`, `v_pad_length`, `v_face_relief`, `insert_hole_diameter`, `insert_length`, `thumb_head_clearance`, `screw_spacing`, `top_skin`, `spot_face_diameter`
- Column height: `rod_length` and `insertion_depth` in `"clamp"` mode (these change the printed top stop; the printed AEP0.2 cap uses 60 and 23). In `"vstay"` mode the column is as tall as the screws need (42 mm overall) and these two are ignored
- Septum access: `openings`, `opening_tilt`
- Needle guides: `guides`, `guide_height`, `guide_wall_multiple`
- Print settings: `layer_height`, `min_wall`

In `oring` mode the seal sizes are `cap_oring_thickness`, `rod_oring_thickness` and `rod_port_relief`; the closed-top thickness grows automatically so there is enough material to seat the cap O-ring (the electrodes used 5 mm ID / 9 mm OD / 2 mm CS O-rings).
