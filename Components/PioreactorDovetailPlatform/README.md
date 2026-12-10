# Pioreactor dovetail platform, v2

The printed block the Raspberry Pi and Pioreactor HAT stand on, which dovetails into the bench raft (the Pioreactor piece of the [pumping dovetail platform](../../docs/components/pumping-dovetail-platform.yaml)). It keeps the outline and the dovetails of the Pioreactor "model B" platform exactly, so it joins the existing raft, and replaces everything else:

- **No walls.** The original holds the Pi in an 11 mm deep pocket (floor at Z 19, top at Z 30), so its walls stand beside the lower part of the Ethernet and USB ports and the power and HDMI side, and plug bodies and cables bear on the wall edges, where they can lever the board up. v2 is a flat deck with nothing above it except a low rail under the port overhang, so every port, plug and HAT connector is clear.
- **Raspberry Pi 3B, 3B+, 4B and 5, with no compromise.** All four share the 85 × 56 mm board and the 58 × 49 mm M2.5 hole pattern, which is all the deck locates. The board sits clear of the deck, so the Pi 5's power button, PCIe FFC, RTC battery and fan connectors, and the HAT's connectors (PD1, PD2, the heater PCB and STEMMA QT among them), are untouched.
- **A cable-tie loop for each Ethernet jack position**, so the board can be tied down: the 3B, 3B+ and 5 have the jack at the power edge, the 4B at the GPIO edge (labelled `3B 5` and `4B` on the deck).
- **A microSD finger well**, so the card goes in and out with the Pi in place. The well also gives a finger room to reach the Pi 5's power button.

![The platform](render/renders/platform-iso.png)

## What to print

- [`PioreactorDovetailPlatform.stl`](PioreactorDovetailPlatform.stl): the platform, default settings (bottom faceplate under the Pi, 2.5 mm ties).
- [`PioreactorDovetailPlatform_coupon.stl`](PioreactorDovetailPlatform_coupon.stl): one male and one female dovetail, full height (two blocks, 16 cm³), to check the fit with your raft before printing the whole platform.

Print flat, top up, as modelled, in PLA or PETG at 0.2 mm layers and about 20% infill (as the original). No supports: the only overhangs are the roofs of the two tie channels, which are 3.7 mm bridges. The underside is flat apart from the channels, so the platform lies flat with ties fitted.

## How the Pi sits

The Pi stands on whatever is screwed under it, with the four M2.5 screw heads sunk in four sockets in the deck, which locate it:

- `support = "faceplate"` (default): the Pioreactor bottom faceplate (Printables 1471620) flat on the deck, screw heads under it, a hex nut between it and the Pi, as in Pioreactor's 40 ml v1.5 assembly guide and step 3 of the AEP guide. The Pi's underside is 4.2 mm above the deck.
- `support = "nut"`: no faceplate; the Pi stands on the four hex nuts, screw heads under them. The Pi's underside is 2.0 mm above the deck, which still clears its tallest underside part (1.45 mm, Pi 5 STEP).

Set `support` to match your unit: it sets the height of the rail under the ports.

## Fitting a cable tie

Use one tie per Pi, 2.5 mm wide and at least 150 mm long (a 100 mm tie is too short to pull). 3.6 mm ties also fit the slots.

1. Find your Pi's pair of slots on the deck: `3B 5` (Pi 3B, 3B+ and 5) or `4B` (Pi 4B). The two slots sit either side of where the Ethernet jack's front overhangs the board.
2. Push the tie's tip down one slot, turn the platform over, guide the tip along the channel underneath and push it up through the other slot. Pull it through until both ends stand up above the deck.
3. Stand the Pi (on its faceplate or nuts) on the deck, with the screw heads in the four sockets.
4. Bring the tip over the top of the Ethernet jack's metal shell, close to its front, and into the tie's head, with the head against the side of the jack facing the board's edge, not on top: the HAT's cables cross just above the jack.
5. Pull the tie snug, not hard: the rail under the ports takes the load, not the board. Trim the tail.

![Section through the tie loop](render/renders/tie-section.png)

The tie cannot go straight down beside the jack anywhere over the board, because the PCB lies under it. Every jack overhangs the board's port end (Pi 5: 3.0 mm, Pi 4B: about 2.8 mm, Pi 3B: about 2.0 mm), and beyond that end there is no PCB, so each tie loop runs over the jack's top across that overhang and down both sides of the jack beyond the board end: on one side between the jack and the board's long edge, on the other between the jack and the USB ports (3.5 mm gap on the Pi 5, about 4.5 mm on the Pi 4B). The two slots are joined by a channel recessed into the underside, 20 mm high, so the tie runs along its roof, well clear of the bench; its corners are chamfered so the tie bends smoothly. A rail under the ports' overhang, just in front of the board end, carries the jack, so tightening the tie presses the jack onto the rail instead of bending the board.

## The Pi in place

| Pi 5 with the Pioreactor HAT | Port end (Pi 5) | microSD end (Pi 5) |
|---|---|---|
| ![](render/renders/pi5-in-platform.png) | ![](render/renders/pi5-port-end.png) | ![](render/renders/pi5-sd-end.png) |
| **Pi 4B** | **Pi 3B** | **Underside** |
| ![](render/renders/pi4-in-platform.png) | ![](render/renders/pi3b-in-platform.png) | ![](render/renders/platform-underside-iso.png) |

Top and underside: [`platform-top.png`](render/renders/platform-top.png), [`platform-underside.png`](render/renders/platform-underside.png); test coupon: [`coupon.png`](render/renders/coupon.png).

## Options

All at the top of [`PioreactorDovetailPlatform.scad`](PioreactorDovetailPlatform.scad), commented inline. No libraries are needed.

- What to build: `part` = `platform`, `coupon` or `section` (a cut through a tie loop, for inspection only).
- Cable tie: `tie_w`, `tie_t` (default 2.5 × 1.1 mm; set 3.6 × 1.3 mm for the larger ties), `tie_slot_clear`, `tie_channel_h`.
- How the Pi is mounted: `support`, `faceplate_t`, `nut_h`, `screw_head_d`, `screw_head_h`, `pcb_t`.
- Features you can switch off: `sd_well`, `latch_relief` (a finger scoop in front of each Ethernet jack, for the plug's latch), `port_rail`, `labels`.

## Measurements and sources

**Outline and dovetails**, measured from the original STL (Printables 679663) and reproduced unchanged, in the original STL's coordinates: a 120 × 80 × 30 mm block with 5 mm corner radii; males on the −X face (at Y = ±20) and the −Y face (at X = 0 and 40); females in the +X face (at Y = ±20) and the +Y face (at X = −40, 0 and 40). Males: 5.2 mm half-width at the body face, 20° flanks out to 3.8 mm, then parallel at 6.583 mm half-width to the tip, 5.494 mm from the face. The tip is not flat: it reaches 5.494 mm only between Z = 14 and 16 mm, curving back to 1.8 mm at the top and bottom faces (a 3 mm round on each edge plus a slight barrel), which is sampled from the STL into `tip_prof`. Females: 5.33 mm half-width at the mouth, 7.12 mm at the bottom, 5 mm deep. All dovetail corners are rounded 0.5 mm. The overlay below shows the v2 outline (blue) on the original (red); apart from the original mesh's internal faces and one irregular spot in it (about 0.3 mm at Z 15.8 on the male tip), they agree within 0.03 mm at every height checked.

![Dovetail overlay](render/renders/dovetail-overlay.png)

**Raspberry Pi** positions are in the frame of the official mechanical drawings: X along the 85 mm edge from the microSD end, Y along the 56 mm edge from the power and HDMI edge. The board corner sits at (−42, −33.5) on the deck, the microSD end towards the male dovetails on −X, the port end towards the +X face.

- Pi 5, from Raspberry Pi's STEP model (`rpi-5b_no_graphics.step`, MIT) and the Pi 5 mechanical drawing: Ethernet shell Y 2.28–18.22, overhanging the board end by 3.05 mm, top 14.64 mm above the PCB underside, its underside at the PCB top over the overhang; USB shells from Y 21.73; PCB 1.3 mm; lowest underside part 1.45 mm; power button at the microSD end.
- Pi 4B, from the Pi 4 mechanical drawing: Ethernet centre Y 45.75 (shell taken as 15.6 mm wide, Y 38.2–53.8), USB centres Y 9 and 27.
- Pi 3B and 3B+, from their mechanical drawings: Ethernet centre Y 10.25 (shell Y 2.55–17.95), USB centres Y 29 and 47.
- Pioreactor HAT v1.2, from Pioreactor's STEP (Pioreactor/hardware, CC BY-SA 4.0), on 12 mm standoffs: only for the renders. Every HAT connector is above the Pi, well above the deck.

## Not confirmed

- The Pi 4B and Pi 3B jack widths and overhangs are scaled from the drawings, which do not dimension them; the slots are sized so ±0.3 mm does not matter, but they have not been tried on those boards.
- Nothing has been printed yet: print the coupon first to check the dovetail fit with your raft.
- The rail height assumes the screw heads (1.75 mm) sit fully in their sockets and the stack under the Pi is as `support` says. If your stack differs, the tie still holds the board down; set `faceplate_t`, `nut_h` or `screw_head_h` to match so the rail meets the jack.

## Rebuilding the STLs and renders

[`render/build.sh`](render/build.sh) re-exports both STLs and all the renders (OpenSCAD 2025 or newer, Node 18+, ImageMagick). The renders use a small software renderer in `render/` so that they can be made on any machine. The Pi 5 and HAT views need meshes from Raspberry Pi's and Pioreactor's STEP files: `step_mesh.py` makes them with OpenCASCADE (`pip install cadquery-ocp`), then run `PI5_DIR=<folder with pi5.stl, pi5.json, hat.stl, hat.json> ./build.sh`. Set `ORIGINAL_STL=<Printables 679663 STL>` to redraw the dovetail overlay. `render/scene.scad` holds the render-only parts: the Pi 3B and 4B boards (port boxes from the drawings), the faceplate, screw heads and nuts, and the ties.

## Licence and credit

Based on [Pioreactor platform with dovetails for B models](https://www.printables.com/model/679663) by Pioreactor, licensed [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/): the outline and the dovetails are measured from it. The new design is licensed CERN-OHL-S-2.0 (see the SPDX header in the `.scad` and [`LICENCE.md`](../../LICENCE.md)); the render scripts AGPL-3.0-or-later; the renders CC-BY-SA-4.0. The renders include the Raspberry Pi 5 3D model (© Raspberry Pi Ltd, MIT) and the Pioreactor HAT model (Pioreactor, CC BY-SA 4.0).
