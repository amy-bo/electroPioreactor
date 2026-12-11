// =====================================================================
// Vessel cap + rod holder (single source file)
// Iterations are tracked in git, not as v2/v3 files.
//
// Parts:  CAP (seals + ports + GPI thread)  •  GASKET (silicone, seals only)
//         COLUMN / top stop (holds rods, sets depth, clamps the wires)
//
// PRINT ORIENTATIONS (both support-free - see view="print"):
//   CAP    : closed-top on the bed, mouth up.  Build dir = up toward mouth.
//   COLUMN : flush face on the bed, pegs up.    Build dir = up toward pegs.
// In the COLUMN model, "up" (+Z) is the bed side, so the clamp sits at the
// top face (lands ON the bed) and its nut pocket opens downward-in-use
// (= upward-in-print -> no bridge, no supports).
//
// Requires BOSL2.
//
// SMOOTH OUTSIDE (V-stay 3, smooth_outside = true): from the cap rim to the top face the outside is one loft of convex
// sections joined by hull()s, each section itself a hull of convex outlines (cap, band, neck, the port lid, the lead
// guides), with rounded profiles where they meet. So it has no inside corners of its own: no grooves, steps or
// re-entrant angles to shelter spores or hold condensate. Only the functional cuts (septum window, bores, V, nut
// slots, socket / screw holes, silicone ports) leave edges. F5 and F6 both show it; it opens in seconds.
// =====================================================================
include <BOSL2/std.scad>
include <BOSL2/threading.scad>

// ---- options (choices listed inline) --------------------------------
view       = "print";      // "exploded" | "assembled" | "section" | "print" | "none" (draw nothing - for files that include this one, e.g. Vial Cap render.scad)
part       = "all";        // "all" | "cap" | "column" | "gasket"
port_style = "ports";      // "ports" | "open"
connector  = "supported-fork";   // how each electrode's lead is connected (vstay3), all turned by hand:
                           //   "banana": Electro-PJP 229-4 2 mm socket; its M3 stud is the thumb screw, the lead plugs in.
                           //              The PJP is nickel-plated brass: autoclave-test it before use
                           //   "supported-fork" (CURRENT, 11 Dec): DIN 464 M3 thumb screw clamping an insulated fork terminal, sized for the
                           //              Toolstation 93054 (PLFK1537R, red, 1.5 x 3.7 mm), dropped in from the top through the lead
                           //              guide (a sleeve each side that steers it onto the screw)
                           //   "fork"   : the same thumb screw and fork terminal, without the lead guide (slipped on by hand)
                           //   "ring"   : AEP0.2 as originally built: DIN 464 thumb screw through an M3 ring terminal (no lead guide)
silicone_channels = true;  // true: silicone potting channels (injection port, feeds, wells, round vents); false: septum gasket only
show_bought_parts = true;  // true: draw the parts that are not printed (septum, PJP / thumb screws + terminals, square nuts,
                           // electrodes, needles) as simple shapes in the "assembled", "exploded" and "section" views
seal       = silicone_channels ? "potted" : "gasket";   // "gasket" | "oring" | "potted" (set directly to override) - oring reproduces the original O-ring grooves;
                           // potted (DRAFT) = gasket + silicone potting round every electrode and needle above the septum,
                           // filled from ONE injection port at the rear through a gallery that runs through every well
electrode_mount = "vstay3"; // "vstay3" | "vstay2" | "vstay" | "clamp" - how the column holds the electrodes:
                           //   vstay3 (CURRENT DESIGN, default; 10 Dec 2026): five contacts per electrode, no pin. The inner half of
                           //          each bore is a flat 90deg V with two 8 mm V pads, one at the bottom and one at the top of the
                           //          electrode's run, and the V faces stepped back 0.3 mm between them (4 line contacts). One
                           //          flat-tipped M3 thumb screw per electrode presses the electrode itself, at mid-height between
                           //          the pads (the 5th contact; its force splits evenly between the pads). So the 8 mm screw band
                           //          moves down to mid-column (a pad has to sit above the screw), AEP0.2's width, with a 45deg
                           //          shoulder above it so it prints top-down without supports. M3 square nut in a slot open to the
                           //          REAR: 3.8 mm of wall outside it (takes the load), 1.8 mm inside. Wire: an insulated M3 spade
                           //          (fork) terminal under the thumb-screw head, so the wire comes off without removing the screw.
                           //          Stack, outside in: head, spade tongue, spring washer, flat washer (pressed into a pocket in
                           //          the band face), band wall, square nut, inner wall, electrode (flat tip). No wire slot.
                           //          v3_lead_guide: a sleeve above each screw that the spade is dropped down through.
                           //          v3_fastener = "pjp229" (CURRENT, default; 11 Dec 2026): an Electro-PJP 229-4 2 mm banana socket
                           //          replaces the thumb screw AND the wire terminal. Its M3 stud goes through a plain hole into the
                           //          square nut and presses the electrode; the lead plugs straight into the socket. No washers, no
                           //          spade, no lead guide: the band is just the hole and the nut slot. "thumbscrew" = the 10 Dec stack.
                           //   vstay2 (superseded 10 Dec): the AEP0.2 rocket shape and 37 mm column, one M3 thumb screw
                           //          per electrode as before, but the inner half of each journal bore is a flat 90deg V
                           //          running the full column height, and the screw presses a 3 x 20 mm stainless dowel pin
                           //          (the pressure bar) that pushes the electrode into the V: three line contacts over
                           //          20+ mm, so the electrode cannot tilt or splay. M3 square nut in a slot open to the REAR.
                           //   vstay (first draft, superseded): a central spine with a 90deg V-groove each side; each electrode is pushed into its V by
                           //          TWO M3 thumb screws (brass heat-set inserts) 20 mm apart, plus a separate M3 terminal
                           //          screw for the fork terminal. Separation is set by the spine, not by the bores.
                           //   clamp: the AEP0.2 cap as printed (AEP2.0/Vessel Cap.stl): round journal bores, one M3 bolt +
                           //          captive nut per electrode that also pinches the wire
pieces     = 1;            // 2 = separate cap + top stop | 1 = one printed piece
ribs       = "no";         // "yes" | "no"  (grip ribs / knurling - "no" = smooth cap)
openings   = 1;            // 0 | 1 (front) | 2 (front+rear) - big gasket openings replacing the centre ports
wedge      = "sides";      // opening entrance, per opening: "max" (45deg V-wedge across the cap + the side-relief prow - as much material removed as printably possible) | "front" (front prow V only, vertical side walls) | "sides" (RECOMMENDED - prow V with side relief: front + left/right needle access) | "no" (vertical access only)
min_wall   = 0.84;         // mm wall kept between an opening and any port (2 strands @ 0.42 line width, 0.4 nozzle - PC-CF min)
opening_style = "fan";     // "fan" | "tilt" - fan: single graceful window in the ceiling (bounded by the vial throat + septum allowance), extruded straight up + a 45deg tunnel out the front; tilt: straight bore sheared by opening_tilt
opening_tilt = 62;         // deg - tilt of the opening wall above the cap (90 = vertical); pivots about the opening's front line on the cap top; "tilt" style only
layer_height    = 0.16;         // mm - PC-CF print layer height, as sliced (0.2 reproduces the AEP0.2 export)
guides     = [1,2,3,4];    // ports to add a tube guide on (1-based port indices; [0] = none; e.g. [1] or [1,2,3])
guide_height    = 3;            // mm - height of the guide section (above the cap for part="cap"; below the top-stop face otherwise)
guide_wall_multiple = 2;        // guide clearance beyond a port hole, as a multiple of min_wall
smooth_outside  = true;         // V-stay 3: true = the outside is one smooth loft with no inside corners (see the top);
                                //   false = the plain sharp geometry (funnel, band with 45deg tapers, domed port bosses)
smooth_r        = 1.5;          // mm - least radius of every rounded join on the smooth outside (more where it fits)

$fn = 72;
epsilon = 0.05;               // small epsilon (mm): tiny overlap so coincident faces leave no zero-thickness slivers in CSG booleans

// ---- rods & ports (the original cap's key counts + sizes) -----
rods      = 2;       // number of rods (0 or 2; the top-stop column is built for 2)
v3_electrode_range = [5.8, 6.2];   // mm - the electrode OD range every fit is checked over (bores: rod_diameter = the top)
rod_diameter            = v3_electrode_range[1];   // 6.2: the bores (cap friction bore, column bore) are sized for the
                             // LARGEST electrode; electrode_diameter (6.0) is the nominal one the V is built round
num_ports         = 4;       // number of tube ports (auto-placed clear of the rods). 4 since 11 Dec: the spare 5th,
                             // rear-centre port is gone from every seal; 5 brings it back on the gasket/O-ring caps
n_ports = (seal=="potted") ? min(num_ports, 4) : num_ports;   // potted: never a 5th (the injection port is there)
port_diameter          = 2.2;     // port diameter (OD of the 75mm tubes)
neck_inner_diameter         = 17;      // measured INTERNAL diameter of the glass vessel neck
neck_clearance      = 0.6;     // radial clearance kept between the glass and anything through the neck
rod_length          = 60;      // rod length (L)
rod_offset          = 4.8;     // offset from axis to each rod
insertion_depth = 23;      // g: protrusion below the cap bottom into the vessel
// rod_length and insertion_depth are NOT preview-only: column_height = rod_length - insertion_depth
// - cap_height sets the printed top-stop height (24.7 mm; top face 37 mm above the cap bottom), and the
// septum-opening cuts use top_face_z. The AEP0.2 cap as printed (AEP2.0/Vessel Cap.stl) was made with
// these 60 / 23 values. AEP0.2's electrodes are 100 mm, so one flush with the top-stop face reaches
// 63 mm below the cap bottom. Changing either value changes the printed STL: leave both until the
// standard insertion depth is measured (AsepticElectroPioreactor/.../BoM.md, "Still to specify" 2.3).

// ---- V-stay electrode mount (electrode_mount == "vstay") ------------
electrode_diameter   = 6.0;   // mm - NOMINAL electrode OD (316 rod / MMO-Ti tube). The V seats this size at rod_offset;
                              // every 0.1 mm of extra OD moves that electrode out by 0.07 mm (0.141 mm on the separation)
v_angle_check        = 90;    // deg - the V-groove included angle (the geometry below is written for 90)
v_flat_clearance     = 0.6;   // mm - the spine's flat (truncated V bottom) stays this far from the rod: the rod only
                              // ever touches the two V faces. Spine waist = 2*(rod_offset - electrode_diameter/2 - this)
rod_relief           = 0.45;  // mm - radial clearance round the rest of the electrode: the V locates it, never the bore
v_pad_length         = 8;     // mm - length of each V contact pad (centred on its locating screw); between and outside
v_face_relief        = 0.3;   //      the pads the V faces step back by v_face_relief, so each electrode sits on exactly
                              //      two short V pads (4 line contacts) = 0 DOF except sliding/turning on its axis
insert_hole_diameter = 4.0;   // mm - hole for an M3 brass heat-set insert (CNC Kitchen / Ruthex M3 x 5.7: 4.0 mm)
insert_length        = 5.7;   // mm - insert length (hole is 0.5 deeper)
thumb_head_clearance = 12;    // mm - knurled M3 thumb-screw head diameter (DIN 464 M3: 12) - sets how low the
                              //      lower screws can go and stay above the cap top
screw_spacing        = 20;    // mm - lower to upper locating screw (spec: >= 20)
top_skin             = 1.5;   // mm - material left above the upper insert hole
spot_face_diameter   = 8;     // mm - washer seat cut into the funnel round each screw where it is proud of the face

// ---- silicone channels (silicone_channels = true, i.e. seal == "potted") ---------------------------------
// A well round every needle and electrode, open through the cap top onto the septum so the silicone bonds to it, filled IN
// SERIES, one chain per side, each from its OWN injection port at the rear: inlet -> rear needle well -> electrode well ->
// front needle well -> vent. Every link leaves its well diametrically opposite (180 deg across) the point where it
// entered, so each well fills from one side and pushes its air out of the far side into the next link. One vent per chain,
// from the top of the front needle well, opposite that well's entry, the short way out into the septum window (open air,
// in view while filling): a small teardrop (pot_vent_d), apex down in use = up in print. Fill each side on its own until
// silicone shows at its vent; the two chains never meet, so nothing has to be stopped or pinned.
// Air also leaves up each needle's tube channel and past each electrode's dam.
pot_electrode_gap = 0.7;    // mm - radial silicone thickness round a 6 mm electrode
pot_needle_well   = 2.6;    // mm - needle well diameter (16 G needle 1.65 mm: 0.48 mm of silicone); keeps min_wall
                            //      between the three rear wells (3.5 mm apart) - the draft's 3.0 left 0.52 mm
pot_height        = 2.0;    // mm - well height above the cap top (plus the 0.6 mm slab: 2.6 mm of silicone)
pot_gallery_d     = 1.4;    // mm - links between the wells (teardrop, apex down-in-use = up-in-print)
pot_inlet_d       = 1.7;    // mm - injection port: a snug push fit on a 16 G (1.65 mm) blunt dispensing needle...
pot_inlet_seat    = 4.0;    //      ...for this far in from the outside, then it steps down to pot_gallery_d, so the needle
                            //      (12.7 mm blunt 16 G) stops on that shoulder, short of the rear needle well
pot_inlet_lead_d  = 2.3;    // mm - each inlet mouth: a 45deg lead-in to this, then this wide out through the cap rim (the
                            //      two inlets converge outward: 3.2 mm apart at the rim)
pot_vent_d        = 0.8;    // mm - the two vents: small teardrops, as the first potted draft's
pot_vent_len      = 3.0;    // mm - from the front well's centre: long enough to end inside the septum window (open air,
                            //      in view while filling; render/check-walls.sh vent_outlet)
pot_dam_clearance = 0.15;   // mm - electrode dam, above each electrode well: this far clear of the LARGEST seated electrode
pot_dam_height    = 1.0;    //      vstay/vstay2: a round bore this tall. vstay3: the V itself plus an outer half-bore sized for the
pot_dam_height_v3 = 3.0;    //      largest electrode where the V seats it, pot_dam_height_v3 tall (the bottom V pad's first 3 mm),
pot_dam_gap_max   = 0.65;   //      so the silicone stays out of the V (air still escapes through it). Gap asserted over the range:
                            //      0.15 on a 6.2 mm electrode, 0.63 on a 5.8 (the V moves it 0.14 in, the bore is 0.14 out)

// ---- V-stay 2 (electrode_mount == "vstay2") ---------------------------
// Uses electrode_diameter, v_flat_clearance (the V) and column_bore (the outer half of each bore, unchanged from
// AEP0.2: 0.33 mm clear of a seated 6 mm electrode, so only the V faces and the bar touch it).
bar_diameter   = 3.0;    // mm - pressure bar: stainless dowel pin ISO 8734 (or ISO 2338) 3 x bar_length, A1/A4
bar_length     = 20;     // mm - the bar spans z = 16..36: the screw (z = 33) presses it, the electrode bears on all of it
bar_float      = 0.25;   // mm - channel radius beyond the bar: it floats to sit flat on the electrode (6.0 +/- 0.2 mm)
bar_rest_gap   = 0.1;    // mm - bar to a seated electrode with the screw backed off: the electrode slides in freely
bar_top_gap    = 1.0;    // mm - bar top below the top face
lobe_wall      = 1.2;    // mm - column wall round the bar channel where it passes the neck
square_nut_af  = 5.5;    // mm - M3 square nut DIN 562 (thin): 5.5 across flats...
square_nut_t   = 1.8;    //      ...1.8 thick
nut_slot_clearance = 0.2;   // mm - slot = nut + this, each way
nut_inner_wall = 0.6;    // mm - bar channel to nut slot (carries nothing: the nut is pulled OUTWARD when the screw bites)
nut_outer_wall = 2.2;    // mm - nut slot to the side face (carries the clamp load, as AEP0.2's 2.2 mm)
wire_slot_width = 1.8;   // mm - vstay2 only: a wire slot from the top face down to the screw (the wire under the screw tip).
                         //      AEP0.2 itself clamps a ring terminal under the thumb-screw head (BoM 3.5, step 07); vstay3 uses an insulated spade.

// ---- V-stay 3: five contacts (electrode_mount == "vstay3") -------------
// Uses electrode_diameter, v_flat_clearance, v_pad_length (8) and v_face_relief (0.3) from V-stay, the square nut from V-stay 2.
v3_fastener = (connector == "banana") ? "pjp229" : "thumbscrew";   // set by connector: "pjp229" (banana) | "thumbscrew" (the others)
assert(connector=="banana" || connector=="supported-fork" || connector=="fork" || connector=="ring", str("unknown connector ", connector));
v3_pjp = (v3_fastener == "pjp229");
// The square nut sits where it always has (9.925..11.925: 1.8 mm inner wall, as AEP0.2), so the wall outside it, which the
// clamp load bears on, is v3_nut_outer_wall = band face - 11.925 (derived below): 3.8 mm with the thumb screw, 3.075 with
// the PJP 229-4 (2.2 in V-stay 2 and AEP0.2).
// PJP 229-4 (Electro-PJP datasheet 229-4.pdf, electro-pjp.com): 2 mm safety banana socket, M3 threaded stud terminal,
// press-fit body. Dimensioned on the datasheet: 10 mm head, 2 mm head height, 8.5 mm body, 20 mm from the head top to the
// base of the body, 8.3 mm M3 stud below that, 2 mm socket. Nothing else is dimensioned, so the render draws the body as an
// 8.5 mm cylinder the full 20 mm. Supplied with two M3 hex nuts, not used here. Here the stud goes through the band into the
// square nut and its end presses the electrode, so the socket is the thumb screw: turned by its 10 mm head and 8.5 mm body.
// With the stud end on the electrode, the base of the body is 8.3 mm from the electrode surface whatever the band does, so
// the band face is placed to leave pjp_min_gap between the band face and the base of the body on the SMALLEST electrode
// (where the face is furthest from it): pjp_gap(d) = 1.0 / 1.1 / 1.2 mm on a 5.8 / 6.0 / 6.2 mm electrode. The base of the
// body never touches the band, so all the clamp force goes into the electrode, and the stud passes right through the nut
// (tip 2.0 mm past it). The spring washer of the thumb-screw stack only ever kept the spade lug tight under the head (it
// was on the wrong side of the nut to keep pressure on the electrode); with the lead plugged into the socket there is
// nothing to clamp, so it, the flat washer and the lead guide all go.
pjp_stud_len  = 8.3;      // mm - datasheet: M3 stud below the body
pjp_len       = 20;       // mm - datasheet: head top to the base of the body
pjp_body_d    = 8.5;      // mm - datasheet
pjp_head_d    = 10;       // mm - datasheet
pjp_head_h    = 2;        // mm - datasheet
pjp_socket_d  = 2;        // mm - datasheet (2 mm plug)
pjp_min_gap   = 1.0;      // mm - band face to the base of the body on the smallest electrode (stud tolerance not published)
// Screw and stack: DIN 464 M3 x 10 knurled thumb screw, flat tip. Stack under the head, outside in: spade tongue, spring
// washer, ONE flat washer (ISO 7089 / DIN 125-A M3: 3.2 ID, 7.0 OD, 0.5 thick) pressed into a pocket in the band face, so it
// cannot fall out or go on the wrong side of the spade (and, as on AEP0.2, stops the spring washer digging into the PC-CF).
// The pocket is v3_pocket_depth deep, so the washer stands v3_n_flat*v3_flat_t - v3_pocket_depth = 0.2 mm proud.
// The band face sits 0.8 mm further out than AEP0.2's (the second washer's 0.5 plus the 0.3 pocket), with the nut where it
// was, so the gap under the head at tip contact is v3_gap(d) = d/2 - 0.925: 1.975 / 2.075 / 2.175 mm on a 5.8 / 6.0 / 6.2 mm
// electrode, against a stack above the face of 1.8 mm with the spring washer flat and about 2.6 free: the spring washer is
// part-compressed (0.43-0.63 of its 0.8 mm travel) over the whole range, exactly as with two loose washers, so the electrode
// is pressed AND the spade clamped. The nut (9.925..11.925) is fully engaged: the tip is 2.1 mm past it.
// The spring washer stays on the shank between the band and the head once the screw is in: after first assembly the only
// loose part is the spade, dropped in under the head.
v3_screw_len   = 10;      // mm - DIN 464 M3 x 10, length under the head
v3_flat_t      = 0.5;     // mm - M3 flat washer (ISO 7089 / DIN 125-A M3: 0.5)
v3_n_flat      = 1;       // flat washers per screw
v3_washer_od   = 7.0;     // mm - its nominal OD (ISO 7089 M3: 7.0, tolerance h14, so a real one is 6.64-7.00)
v3_pocket_d    = 6.9;     // mm - washer pocket in the band face: a light press on a 7.0 washer (PC-CF is stiff and brittle, so
                          //      0.1 mm, not more; horizontal holes also print a little small). Washers are sold as small as
                          //      6.64, so measure the batch and set this 0.1 under the measured OD.
v3_band_h      = v3_pjp ? 8 : 8.6;   // mm - band height: AEP0.2's 8 for the PJP 229-4 (no pocket). Thumb screw: 8.6, so the 6.9 mm
                          //      washer pocket keeps 0.85 mm (2 strands) above and below; no taller, or the potted cap's
                          //      shoulder (its screw is 2.1 mm higher) runs past the top face
v3_pocket_depth = 0.3;    // mm - pocket depth: the washer stands 0.2 mm proud so the spring washer bears on steel, not plastic
v3_face_out    = (2 - v3_n_flat)*v3_flat_t + v3_pocket_depth;   // 0.8: how far the band face moved out from AEP0.2's
v3_spring_t    = 0.8;     // mm - M3 spring washer (DIN 127 B M3: 0.8 section)
v3_spring_free = 1.6;     // mm - its free height (about 2 x the section)
// Terminal under the thumb-screw head (connector = "supported-fork", "fork" or "ring"). Why not a fork under the PJP 229-4: its slot (3.7) goes
// over the M3 stud, but with the stud end on the electrode the base of the PJP body stands pjp_gap() = 1.0-1.2 mm off the
// band face, more than the tongue is thick, so nothing would clamp the fork; under the thumb screw the spring washer does.
// Fork: Toolstation 93054 (PLFK1537R), red, 1.5 x 3.7 mm: 3.7 mm slot (an M3.5 / #6 stud size, so 0.35 mm slack each side
// on M3), 21.2 mm long overall, for up to 1.5 mm2 cable (Toolstation listing). Its tongue width and thickness are not
// published: v3_spade_w and v3_spade_t are an RS PRO SV fork for the same 3.7 mm stud (RS 125-1957: 5.7 wide, 0.75
// thick). MEASURE one and set them; the lead guide and the stack follow.
// Ring: AEP0.2's generic insulated M3 ring terminal (docs/components/ring-terminal.yaml: "Generic; M3"), drawn 0.8 thick,
// 6.0 OD, 3.2 hole; no lead guide (the screw has to come out to fit it, as on AEP0.2).
v3_spade_t     = (connector == "ring") ? 0.8 : 0.75;   // mm - terminal tongue thickness (see above)
v3_spade_w     = (connector == "ring") ? 6.0 : 5.7;    // mm - tongue width (fork) / ring OD
v3_spade_slot  = (connector == "ring") ? 3.2 : 3.7;    // mm - fork slot / ring hole
v3_spade_len   = 21.2;    // mm - fork: overall length (Toolstation 93054)
// Lead guide (v3_lead_guide, fork only): a sleeve on each band side, from the top face down to just above the thumb-screw
// head, that the fork is dropped down through, slot first, with the head backed off a turn. One plain section the full
// height (no step): a v3_guide_slot tongue slot, the tongue's width plus 0.8 long, biased OUTBOARD (its inner wall at the
// tongue's inner face, so the tongue lands between the head and the spring washer), crossed by a channel for the insulated
// barrel either way round. The fork comes to rest with the end of its slot on the shank: hole on the screw axis (asserted).
// Sizes: tongue from v3_spade_w / v3_spade_t; barrel insulation 4.6 OD, 1.3 off the tongue plane; hole centre to barrel
// v3_hole_to_barrel = 6.5, typical of the 3.7 mm red fork class: MEASURE A REAL TOOLSTATION 93054 and set these.
v3_lead_guide   = (connector == "supported-fork");   // supported-fork only (a ring has to go on with the screw out)
v3_guide_slot   = 1.2;    // mm - tongue slot, across the tongue (0.75), biased outboard
v3_guide_width  = v3_spade_w + 0.8;    // mm - along the tongue's width
v3_barrel_od    = 4.6;    // mm - insulated barrel OD
v3_barrel_off   = 1.3;    // mm - barrel axis to tongue mid-plane
v3_hole_to_barrel = 6.5;  // mm - tongue hole centre to the start of the barrel: MEASURE A REAL TOOLSTATION 93054
v3_guide_wall   = 1.2;    // mm
v3_head_d       = 12;     // mm - DIN 464 M3 head (the guide stays v3_head_gap above it)
v3_head_gap     = 1.0;    // mm
// PRINT AND TEST NOTES (vstay3): screw the first print's thumb screws to failure with a torque screwdriver, once dry and once
// after one autoclave cycle, and record the torque. Back the thumb screws off to light finger contact before every autoclave
// cycle and re-tighten when cool: 121 C is above printable PC's heat-deflection temperature, so the nut wall creeps under load.

// ---- fits (point 8) -------------------------------------------------
cap_rod_clearance      = 0.15;       // friction fit in the CAP (snug - holds rod by friction)
insert_clearance = 0.30;       // EXTRA clearance in the COLUMN for easy insertion (bolts do the holding)
cap_bore = rod_diameter + cap_rod_clearance;                 // friction bore (also the lower bearing)
column_bore = rod_diameter + cap_rod_clearance + insert_clearance;  // easy-insert bore; total tracks cap_rod_clearance

// ---- cap ------------------------------------------------------------
cap_outer_diameter = 27; cap_height = 12.3; wall_thickness = 2;
// V-stay screw heights (need cap_height)
vstay_low_z  = cap_height + thumb_head_clearance/2 + 0.2;   // lower locating screws: head clears the cap top
vstay_high_z = vstay_low_z + screw_spacing;           // upper locating screws
vstay_term_z = (vstay_low_z + vstay_high_z)/2;        // terminal screws (fork terminal under a pan head), between them
vstay_top_z  = vstay_high_z + insert_hole_diameter/2 + top_skin;   // top face (42 mm with the defaults; clamp: 37)
rib_count = 84; rib_diameter = 0.856;   // number of grip ribs (when ribs=="yes")
// GPI 24-400 thread
thread_nominal_diameter = 24.30; thread_diameter_clearance = 0.50; pitch = 25.4/8; thread_starts = 1; lead_in_length = 0.6*pitch;
thread_major_diameter = thread_nominal_diameter + thread_diameter_clearance; thread_depth_radial = 0.3*pitch; thread_minor_diameter = thread_major_diameter - 2*thread_depth_radial;
// gasket + retaining ridge (point 9)
gasket_thickness = 2.0; gasket_diameter = 23.9; gasket_seat_diameter = 24.2;
septum_hole_d = electrode_diameter - 0.9;   // mm - 5.1: electrode holes cut in the septum, stretched tight round a 5.8-6.2 mm electrode
ridge_inner_diameter = 22.5; ridge_height = 1.6;            // inward lip that keeps the gasket from dropping out
// O-ring seal (only used when seal=="oring"; reproduces the original)
cap_oring_thickness       = 1.7;   // mm - cap O-ring cross-section (dovetail groove in the bore wall)
rod_oring_thickness = 2.5;   // mm - rod O-ring cross-section
rod_port_relief    = 1.0;   // mm - rod port relief; also sets the rod O-ring id
rod_oring_diameter = rod_diameter - rod_port_relief/2 + rod_oring_thickness/2;
// closed-top thickness depends on the seal: 3 PC-CF layers is plenty to hold the GASKET
// down, but the O-RING needs a solid top to seat against, so in oring mode make the top
// at least the cap O-ring cross-section + 2 layers (~2.5mm with defaults).
septum_seal = (seal=="gasket" || seal=="potted");   // both seal on the full-width silicone septum
top_thickness = (seal=="oring") ? max(cap_oring_thickness + 0.8, 0.6) : max(0.6, 3*layer_height);   // mm, not layers: 0.6 at
                                                                     // any layer height up to 0.2 (AEP0.2's 3 x 0.2)
// ports
cap_oring_diameter = 18.7706;
// ports on the largest circle whose TUBES still clear the glass neck bore
port_ring_radius = neck_inner_diameter/2 - port_diameter/2 - neck_clearance;
assert(2*(port_ring_radius + port_diameter/2) <= neck_inner_diameter - 2*neck_clearance + epsilon, "tube envelope too big for the vessel neck");
assert(2*(rod_offset + rod_diameter/2) <= neck_inner_diameter - 2*neck_clearance + epsilon, "rod envelope too big for the vessel neck");
// open gasket field
divider_half_width = 4.65; open_window_radius = cap_outer_diameter/2 - wall_thickness - 1.0; window_corner_radius = 2.0;
// poka-yoke FLANGE (pushed-out chord section):
// a chord-section of the cap is pushed straight out, so the outer edge keeps the cap
// curvature, the sides are straight, and the grip ribs continue along it.
flange_arc   = 93;      // deg - angular width of the pushed-out section
flange_push  = 3.5;     // mm - radial push
flange_angle = 180;       // deg - ROTATE the poka-yoke around the cap (0 = +X side; 90 = front; -90 = rear; etc.)
tab_fillet_radius    = 2.5;     // fillet at the flange/cap junction

// ---- registration pegs ---------------------------------------------
peg_diameter = 3; peg_offset = 2; peg_clearance = 0.3; peg_height = top_thickness;   // flush with the cap inside ceiling

// ---- column + clamp -------------------------------------------------
// journal wall around each rod, capped so the racetrack sides clear the ring-port tubes
rod_column_radius = min(rod_diameter/2 + 1.8, port_ring_radius*sin(60) - port_diameter/2 - 0.15);
m3bolt_clearance = 3.4;        // M3 bolt clearance-hole diameter
nut_across_flats      = 5.9;        // M3 nut width across flats (spanner size)
nut_thickness         = 2.8;
nut_across_corners    = nut_across_flats/cos(30);  // nut point-to-point diameter
clamp_inner_wall  = 1.8; clamp_outer_wall = 2.2;          // robust PC-CF walls
// 1-piece build

// clamp: sets the insertion depth (electrode tops flush with the top face). vstay: the column is as tall as
// the two locating screws need; the electrodes slide, so the depth is set when they are tightened.
column_height  = (electrode_mount=="vstay") ? vstay_top_z - cap_height : rod_length - insertion_depth - cap_height;   // vstay2: as clamp (37 mm)
top_face_z  = cap_height + column_height;                     // rod flush face
bore_edge_x     = rod_offset + column_bore/2;               // bore outer edge
nut_pocket_x0 = bore_edge_x + clamp_inner_wall; nut_pocket_x1 = nut_pocket_x0 + nut_thickness; clamp_outer_x = nut_pocket_x1 + clamp_outer_wall;
// the top stop's top face is ONE rounded rectangle (long faces flush with the racetrack)
clamp_height = 8; clamp_width = 2*rod_column_radius; clamp_corner_radius = 3;
bolt_axis_z     = top_face_z - 4;                         // bolt axis, near the top face
gasket_z = cap_height - top_thickness - gasket_thickness;
bore_ceiling_z = cap_height - top_thickness - (septum_seal ? gasket_thickness : 0);   // bore ceiling: leave the gasket slab only for the gasket seal

// V-stay 2 derived
bar_x          = rod_offset + electrode_diameter/2 + bar_diameter/2 + bar_rest_gap;   // bar axis (9.4)
bar_channel_r  = bar_diameter/2 + bar_float;                                          // 1.75
bar_floor_z    = top_face_z - bar_top_gap - bar_length;                               // 16
v2_nut_x0      = bar_x + bar_channel_r + nut_inner_wall;                              // 11.75
v2_nut_x1      = v2_nut_x0 + square_nut_t + nut_slot_clearance;                       // 13.75
v2_face_x      = v2_nut_x1 + nut_outer_wall;                                          // 15.95 (AEP0.2: 14.925)
v2_nut_w       = square_nut_af + nut_slot_clearance;                                  // 5.7
v2_lobe_r      = bar_channel_r + lobe_wall;                                           // 2.95

color_cap=[0.78,0.87,0.97]; color_gasket=[0.74,0.62,0.92]; color_column=[1,0.83,0.58];
color_steel=[0.72,0.74,0.78]; color_vessel=[0.55,0.88,0.78,0.32];

// ---- helpers --------------------------------------------------------
module racetrack(h,r) hull() for(s=[-1,1]) translate([s*rod_offset,0,0]) cylinder(r=r,h=h);

// poka-yoke flange outline: a chord-section of the cap hull'd with itself pushed out
module flange2d() {
  R = cap_outer_diameter/2; cd = R*cos(flange_arc/2);
  rotate(flange_angle) hull() for (dx=[0, flange_push])
    translate([dx,0]) intersection() {
      circle(r=R, $fn=180);
      translate([cd+R,0]) square([2*R, 4*R], center=true);
    }
}
module body2d() offset(r=tab_fillet_radius) offset(r=-tab_fillet_radius) union() {   // cap outline + flange
  circle(d=cap_outer_diameter, $fn=160);
  flange2d();
}
// grip ribs continued along the pushed flange edge (arc + the two straight sides)
module flange_ribs() {
  R = cap_outer_diameter/2; ha = flange_arc/2;
  px = flange_push*cos(flange_angle); py = flange_push*sin(flange_angle);
  rib_step = 360/rib_count;
  n_arc = max(1, floor(flange_arc/rib_step));
  for (k=[0:n_arc]) {
    th = flange_angle - ha + k*flange_arc/n_arc;
    translate([R*cos(th)+px, R*sin(th)+py, 0]) cylinder(d=rib_diameter, h=cap_height);
  }
  n_side = max(1, round(flange_push/(rib_step*PI/180*R)));
  for (s=[-1,1]) for (m=[0:n_side]) {
    th = flange_angle + s*ha; t = m/n_side;
    translate([R*cos(th)+t*px, R*sin(th)+t*py, 0]) cylinder(d=rib_diameter, h=cap_height);
  }
}

// tube port positions (2D), num_ports placed clear of the rods - the
// original Vessel Cap.scad placement logic
module port_holes2d() {
  R = port_ring_radius;
  if (n_ports > 0) {
    if (rods == 0 || rod_offset == 0)
      for (i=[0:max(n_ports,1)-1]) rotate(i*360/n_ports) translate([R,0]) circle(d=port_diameter,$fn=24);
    else if (n_ports < 3)
      for (j=[0:n_ports-1]) rotate(90+j*360/n_ports) translate([R,0]) circle(d=port_diameter,$fn=24);
    else {
      ring_ports = (n_ports < 4) ? n_ports : 4;
      for (k=[0:2+ring_ports-1]) rotate(k*360/6) translate([R,0]) if (k==0||k==3) {} else circle(d=port_diameter,$fn=24);
    }
  }
  n_centre = (n_ports > 4) ? min(n_ports-4, 2-openings) : 0;          // centre ports that still fit beside the opening(s)
  if (n_centre > 0) for (k=[0:n_centre-1]) rotate(90+(openings+k)*180) translate([R,0]) circle(d=port_diameter,$fn=24);  // placed opposite the opening(s)
}

// big gasket openings that replace the centre port(s): expand to fill the open-window
// region on that side, but stop min_wall short of every remaining port.
// ---- ceiling window (the "fan") -------------------------------------
// The CEILING is the slab underside that clamps the septum onto the glass rim
// (ceiling_z). The window's outer arc there = vessel throat + septum thickness + one
// layer, so a syringe sliding down the 45deg entrance wall crosses the septum top at
// the arc and passes the glass edge with exactly the one-layer allowance.
ceiling_z  = cap_height - top_thickness;                 // slab underside = septum top
ceiling_window_radius  = neck_inner_diameter/2 + gasket_thickness + layer_height;   // window arc radius AT the ceiling
tower_radius = port_diameter/2 + min_wall;            // tube-channel keep-out around each flanking port
tower_front_y = port_ring_radius*sin(60) + tower_radius;  // the keep-outs' front line

// the ceiling window, built for the FRONT and mirrored for the rear: one graceful
// shape, never wider than the tower centrelines. Rear = an arc tangent to both tower
// clearances, kissing the spine line (behind the tower centres it stays inside their
// closest points and closes in that arc). Middle = the strip between the centrelines,
// hugging the tower keep-outs. Front = the graze arc. A morphological OPENING
// (erode-dilate) removes every cusp so all joins are tangent - the tower clearances
// are keep-out zones, not visible cylinders.
module opening_front2d() {
  px = port_ring_radius*cos(60); py = port_ring_radius*sin(60);               // flanking port centres at (+-px, py)
  t  = min(window_corner_radius, port_ring_radius*sin(30) - tower_radius - 0.05);   // smoothing radius, under the tower-gap half-waist
  K  = (tower_radius - 0.05) - divider_half_width;                       // 0.05 INTO the keep-outs: exact tangency is a
  c  = (port_ring_radius*port_ring_radius - K*K) / (2*(py + K));              // non-manifold touch-point; the bites re-cut the
                                                          // overlap and the opening rounds the join
  offset(r=t) offset(r=-t)
  difference() {
    union() {
      translate([0,c]) circle(r=c-divider_half_width, $fn=90);      // rear closing arc
      intersection() {                                    // centreline strip out to the graze arc
        circle(r=ceiling_window_radius, $fn=140);
        translate([-px, py]) square([2*px, 2*cap_outer_diameter]);
      }
    }
    for (s=[-1,1]) translate([s*px, py]) circle(r=tower_radius, $fn=48);  // tower keep-outs
  }
}
module opening_one2d(sy) {
  if (sy>0) opening_front2d();
  else mirror([0,1]) opening_front2d();
}
module openings2d() {
  if (openings > 0) for (sy = (openings>=2) ? [1,-1] : [1]) opening_one2d(sy);
}
// the openings bored UP through the funnel, each tilted by opening_tilt: a shear in the
// opening's radial direction, pivoting about z=cap_height (the cap top) - so at the cap face the
// footprint is unchanged (the front line stays) and the wall leans above it. 90 = vertical.
module opening_bore_tilted() {
  k = cos(opening_tilt) / sin(opening_tilt);              // horizontal run per unit rise (0 at 90deg)
  if (openings > 0) for (sy = (openings>=2) ? [1,-1] : [1])
    multmatrix([[1,0,0,0],[0,1,sy*k,-sy*k*cap_height],[0,0,1,0],[0,0,0,1]])   // shear Y by sy*k*(z-cap_height)
      translate([0,0,cap_height-epsilon]) linear_extrude(top_face_z-cap_height+5) opening_one2d(sy);
}
// the openings swept for needle access from vertical (parallel with the column) down
// to 45deg tilted away from it: rear and side walls stay vertical, the front wall is a
// smooth 45deg shear. Built as (footprint swept forward, vertical prism) INTERSECT
// (footprint swept rearward, prism sheared 45deg forward): the cross-section at height
// h is the footprint stretched forward by h - no steps, every face vertical or 45deg,
// both native to the flipped print. The flanking tube channels keep their min_wall
// towers full-height (they fuse with the column face, so they print anchored).
// the opening cut (front side; mirrored for the rear):
//  - SHAFT: the window extruded straight up. The cavity IS the window shape at every
//    height, so the tower keep-outs read as the window's own waist arcs.
//  - TUNNEL: a 45deg-rising slot from the window's front arc out through the funnel
//    face, giving the 45deg syringe path. Its floor carries a shallow V across the
//    width (prow_floor_slope): the crest where it daylights through the sloping funnel skin
//    then RISES at >=45deg from the centre to the swath walls - anchored at both
//    ends, printable - instead of hanging as a horizontal ridge. The funnel toe
//    under the floor stays, keeping the cap rim's print support; the slot's side
//    walls are vertical planes at the tower centrelines, whose skin crossings are
//    steep by construction.
prow_floor_slope = 1.9;   // prow floor slope across the width; >=1.64 keeps the daylight crest at >=45deg.
                // The prow faces themselves rise at atan(prow_floor_slope) ~ 62deg sideways, so they ARE
                // the side relief once nothing truncates them.
side_wall_slope = 3.4;   // outer side-wall steepness (rise/run, ~74deg): shallower and the wall's own
                // daylight crest through the funnel skin dips below 45deg near the rear corner
module tunnel_front() {
  B = 6*cap_outer_diameter; px = port_ring_radius*cos(60);
  if (wedge=="front") {
    // front-only prow slot: crowned, vertical side walls, no side relief
    tw = (ceiling_window_radius - divider_half_width - 0.7)/prow_floor_slope;   // end at a ~0.7mm side wall, before the
    intersection() {                         // floor meets the crown (no feather pinch)
      multmatrix([[1,0,0,0],[0,1,0,0],[ prow_floor_slope,1,1, ceiling_z-ceiling_window_radius],[0,0,0,1]])
        translate([-B/2,-B/2,0]) cube(B);
      multmatrix([[1,0,0,0],[0,1,0,0],[-prow_floor_slope,1,1, ceiling_z-ceiling_window_radius],[0,0,0,1]])
        translate([-B/2,-B/2,0]) cube(B);
      multmatrix([[1,0,0,0],[0,1,0,0],[0,1,1, ceiling_z-divider_half_width],[0,0,0,1]])   // crown: z <= ceiling_z + (y-divider_half_width)
        translate([-B/2,-B/2,-B]) cube(B);
      translate([-tw, ceiling_window_radius-1, ceiling_z-0.2]) cube([2*tw, B/2, B/2]);
      translate([0,0,ceiling_z-0.2]) cylinder(r1=ceiling_window_radius-0.3, r2=ceiling_window_radius-0.3+B, h=B, $fn=140);
    }
  } else if (so_on) {                        // smooth outside: the same convex slot with every inside corner rounded
    // (smooth_r): each bounding plane pulled in by smooth_r, then grown back by a ball - the faces land where they were,
    // the edges between them come out as smooth_r rounds. Its rear plane now stops just short of the tower keep-outs
    // (the bite into them was the only non-convex part); the shaft's waist arcs still meet them.
    r = smooth_r; k = side_wall_slope; sp = prow_floor_slope; z0 = ceiling_z - 3.2;
    minkowski() {
      intersection() {
        multmatrix([[1,0,0,0],[0,1,0,0],[ sp,1,1, ceiling_z-ceiling_window_radius + r*sqrt(sp*sp+2)],[0,0,0,1]])
          translate([-B/2,-B/2,0]) cube(B);
        multmatrix([[1,0,0,0],[0,1,0,0],[-sp,1,1, ceiling_z-ceiling_window_radius + r*sqrt(sp*sp+2)],[0,0,0,1]])
          translate([-B/2,-B/2,0]) cube(B);
        for (m=[0,1]) mirror([m,0,0]) multmatrix([[1,0,1/k, px - r*sqrt(1+1/(k*k)) - ceiling_z/k],[0,1,0,0],[0,0,1,0],[0,0,0,1]])
          translate([-B,-B/2,-B/2]) cube(B);
        translate([-B/2, tower_front_y + 0.05 + r, z0 + r]) cube(B);
        translate([0,0,z0 + r]) cylinder(r1=ceiling_window_radius - 3.3 + r - r*sqrt(2), r2=ceiling_window_radius - 3.3 + B + r - r*sqrt(2), h=B, $fn=140);
      }
      sphere(r=r, $fn=24);
    }
  } else intersection() {                    // "sides" / "max": prow V with side relief
    // prow floor: z >= ceiling_z + (y-ceiling_window_radius) + prow_floor_slope*|x|  (one half-space per side of the V)
    multmatrix([[1,0,0,0],[0,1,0,0],[ prow_floor_slope,1,1, ceiling_z-ceiling_window_radius],[0,0,0,1]])
      translate([-B/2,-B/2,0]) cube(B);
    multmatrix([[1,0,0,0],[0,1,0,0],[-prow_floor_slope,1,1, ceiling_z-ceiling_window_radius],[0,0,0,1]])
      translate([-B/2,-B/2,0]) cube(B);
    // leaning outer side walls: |x| <= px + (z - ceiling_z)/side_wall_slope
    multmatrix([[1,0,1/side_wall_slope, px - ceiling_z/side_wall_slope],[0,1,0,0],[0,0,1,0],[0,0,0,1]])
      translate([-B,-B/2,-B/2]) cube(B);
    mirror([1,0,0]) multmatrix([[1,0,1/side_wall_slope, px - ceiling_z/side_wall_slope],[0,1,0,0],[0,0,1,0],[0,0,0,1]])
      translate([-B,-B/2,-B/2]) cube(B);
    // rear bound: vertical plane at the keep-outs' front line, pushed 0.2 into them
    // (an exactly tangent plane is a non-manifold touch-line; the keep-outs re-cut it)
    translate([-B/2, tower_front_y-0.2, ceiling_z-0.5]) cube(B);
    // radial 45deg bound from the window arc (started 0.1 inside it, so it crosses the
    // shaft wall instead of kissing it): tapers the slab's window edge and never
    // pierces the ceiling beyond it - no flat ledge anywhere on the ring
    translate([0,0,ceiling_z-0.2]) cylinder(r1=ceiling_window_radius-0.3, r2=ceiling_window_radius-0.3+B, h=B, $fn=140);
  }
}
module opening_cut_front() {
  H = top_face_z - ceiling_z;
  difference() {
    union() {
      translate([0,0,ceiling_z-0.3]) linear_extrude(H+0.3) opening_front2d();
      if (wedge!="no") tunnel_front();                    // "no" = the vertical shaft only
    }
    for (s=[-1,1]) translate([s*port_ring_radius*cos(60), port_ring_radius*sin(60), ceiling_z-0.4])
      cylinder(r=tower_radius-0.02, h=H+1, $fn=48);            // tube-channel keep-outs (a hair under
                                                          // the window bites, so the shaft's bite
                                                          // walls are never re-cut coincidentally)
  }
}
module opening_fan() {
  if (openings > 0) for (sy = (openings>=2) ? [1,-1] : [1]) {
    if (sy>0) opening_cut_front();
    else mirror([0,1,0]) opening_cut_front();
  }
}

// teardrop hole, axis +X, apex toward -Z (= up in print -> self-supporting)
module teardrop_x(d,len){ r=d/2; hull(){ rotate([0,90,0]) cylinder(r=r,h=len);
  translate([0,0,-(r+0.8)]) rotate([0,90,0]) cylinder(r=0.01,h=len,$fn=6);} }

// ---- V-stay electrode mount ------------------------------------------
// Horizontal section (XY) of each electrode cavity: a relieved bore whose inner side is a 90deg
// V cut into the central spine. Right electrode at +X; the left one is its mirror image.
assert(electrode_mount!="vstay" || v_angle_check==90, "the V-stay geometry is written for a 90deg V");
v_apex_x     = rod_offset - electrode_diameter/2*sqrt(2);          // where the two V faces would meet (0.56 mm)
v_flat_x     = rod_offset - electrode_diameter/2 - v_flat_clearance; // the spine's flat: |x| <= this (1.2 mm)
rod_cavity_r = electrode_diameter/2 + rod_relief;                   // relieved bore radius round the rest of the rod
face_x       = clamp_outer_x;                                       // the flat outer face the screws go into
vstay_screw_z = [vstay_low_z, vstay_high_z, vstay_term_z];          // locating (low, high) + terminal
assert(electrode_mount!="vstay" || v_flat_x > v_apex_x, "spine flat must sit inside the V apex");
assert(electrode_mount!="vstay" || face_x - insert_length - 0.5 > rod_offset + rod_cavity_r + 0.4, "insert hole runs into the electrode cavity");
assert(electrode_mount!="vstay" || vstay_low_z - spot_face_diameter/2*sqrt(2) > cap_height, "spot face cuts into the cap top");
// spine: |x| <= max(v_flat_x, apex + |y|), apex stepped back by `relief` (normal to the faces)
module spine2d(relief=0) {
  a = v_apex_x - relief*sqrt(2); Y = 2*cap_outer_diameter;
  square([2*v_flat_x, 2*Y], center=true);
  polygon([[a,0],[a+Y,Y],[-a-Y,Y],[-a,0],[-a-Y,-Y],[a+Y,-Y]]);
}
module cavity2d(relief=0) difference() {
  for (s=[-1,1]) union() {
    translate([s*rod_offset,0]) circle(r=rod_cavity_r, $fn=72);
    translate([s>0 ? v_flat_x-0.5 : -rod_offset, -rod_cavity_r]) square([rod_offset-v_flat_x+0.5, 2*rod_cavity_r]);
  }
  spine2d(relief);
}
// the cavities from z0 to above the top face: V pads (relief 0) centred on the two locating
// screws, the V faces stepped back by v_face_relief everywhere else
module vstay_cavities(z0) {
  zt = top_face_z + 1; h = v_pad_length/2;
  zr = vstay_low_z+h;   // pad -> relief going UP the column is an overhang when printed top-down: step it at 45deg
  n = ceil(v_face_relief/0.1); dz = v_face_relief/n;
  segs = concat([[z0, vstay_low_z-h, v_face_relief], [vstay_low_z-h, zr, 0]],
          n > 1 ? [for (k=[1:n-1]) [zr+(k-1)*dz, zr+k*dz, k*dz]] : [],
          [[zr+(n-1)*dz, vstay_high_z-h, v_face_relief], [vstay_high_z-h, zt, 0]]);
  for (g=segs) if (g[1] > g[0]) translate([0,0,g[0]-0.01]) linear_extrude(g[1]-g[0]+0.02) cavity2d(g[2]);
}
// insert holes, screw clearance into the cavity, and washer spot faces (only bite where the
// funnel stands proud of the face, low on the poka-yoke side). Teardrops: apex toward -Z = up in print.
// true 45deg teardrop (apex at r*sqrt2): teardrop_x's fixed 0.8 mm apex is only 45deg for the 3.4 mm bolt hole
module teardrop45_x(d,len){ r=d/2; hull(){ rotate([0,90,0]) cylinder(r=r,h=len);
  translate([0,0,-r*sqrt(2)]) rotate([0,90,0]) cylinder(r=0.01,h=len,$fn=6);} }
module vstay_holes() for (m=[0,1]) mirror([m,0,0]) for (z=vstay_screw_z) {
  translate([face_x-insert_length-0.5, 0, z]) teardrop45_x(insert_hole_diameter, insert_length+0.5+1);
  translate([rod_offset, 0, z]) teardrop45_x(m3bolt_clearance, face_x-rod_offset);
  translate([face_x, 0, z]) teardrop45_x(spot_face_diameter, 20);
}
module vstay_cuts(z0) { vstay_cavities(z0); vstay_holes(); }

// ---- V-stay 2 electrode mount ------------------------------------------
// Section (XY) of each electrode cavity: AEP0.2's journal bore (column_bore) on the outer side, a flat 90deg V
// (spine2d, relief 0) on the inner side running the full height, and the pressure-bar channel beside the bore on
// the screw side. The bar channel and the bore overlap in a 2.0 mm waist, narrower than the bar: the bar cannot
// fall into the bore when the electrode is out, and the electrode bears on it through the waist.
assert(electrode_mount!="vstay2" || v_flat_x > v_apex_x, "spine flat must sit inside the V apex");
module cavity2d_v2() difference() {
  for (s=[-1,1]) union() {
    translate([s*rod_offset,0]) circle(d=column_bore, $fn=96);
    translate([s>0 ? v_flat_x-0.5 : -rod_offset, -column_bore/2]) square([rod_offset-v_flat_x+0.5, column_bore]);
  }
  spine2d(0);
}
module bar_channels2d() for (s=[-1,1]) translate([s*bar_x,0]) circle(r=bar_channel_r, $fn=48);
module vstay2_cuts(z0) {
  translate([0,0,z0]) linear_extrude(top_face_z - z0 + 1) cavity2d_v2();                // flat V faces, one prism: no steps
  translate([0,0,bar_floor_z]) linear_extrude(top_face_z - bar_floor_z + 1) bar_channels2d();   // bar drops in from the top
  for (m=[0,1]) mirror([m,0,0]) {
    // screw: teardrop from the side face in to the bar (apex toward -Z = up in print)
    translate([bar_x, 0, bolt_axis_z]) teardrop45_x(m3bolt_clearance, v2_face_x - bar_x + 1);
    // square nut slot: horizontal, open to the REAR face (-Y), closed 0.15 past the nut's front flat
    translate([v2_nut_x0, -rod_column_radius - 1, bolt_axis_z - v2_nut_w/2])
      cube([v2_nut_x1 - v2_nut_x0, rod_column_radius + 1 + v2_nut_w/2, v2_nut_w]);
    // wire slot: top face down to the screw (AEP0.2 wiring: bare or ferruled wire under the screw tip)
    translate([bar_x + bar_diameter/2 - 0.3, -wire_slot_width/2, bolt_axis_z]) cube([v2_nut_x0 - (bar_x + bar_diameter/2 - 0.3) + 0.01, wire_slot_width, top_face_z - bolt_axis_z + 1]);
  }
}
// band (top-stop rounded rectangle), as AEP0.2 but out to v2_face_x
module clampband2d_v2() offset(r=clamp_corner_radius) square([2*v2_face_x-2*clamp_corner_radius, clamp_width-2*clamp_corner_radius], center=true);

// ---- potting (seal == "potted") ----------------------------------------
funnel_height = 14;                                        // > cap_outer_diameter/2 - rod_column_radius (8.7) => steeper than 45deg
pot_top_z     = cap_height + pot_height;                                     // well top (14.3)
pot_gallery_z = cap_height + pot_gallery_d/2*sqrt(2) + 0.15;                // gallery axis: its apex stays 0.15 above the slab
pot_inlet_z   = cap_height + pot_inlet_d/2*sqrt(2) + 0.1;
pot_vent_z    = pot_top_z - pot_vent_d/2 - 0.05;                             // the two vents at the top of the front wells
pot_electrode_r = electrode_diameter/2 + pot_electrode_gap;
pot_dam_r     = electrode_diameter/2 + pot_dam_clearance;                    // vstay / vstay2 round dam
pot_dam_shift = sqrt(2)/2*(v3_electrode_range[1] - electrode_diameter);       // 0.141: the largest electrode's centre, out from rod_offset
pot_dam_r3    = v3_electrode_range[1]/2 + pot_dam_clearance;                  // vstay3 dam: outer half-bore radius (3.25)
pot_dam_z0    = pot_top_z + (pot_electrode_r - pot_dam_r);                     // 45deg roof from the well, then the dam
pot_dam_top_z = pot_dam_z0 + ((electrode_mount=="vstay3") ? pot_dam_height_v3 : pot_dam_height);
// vstay3 dam gap: the outer half-bore to a seated electrode of OD d (in the V its centre sits 0.707 (d - 6.0) out)
function pot_dam_gap(d) = (rod_offset + pot_dam_shift + pot_dam_r3) - (rod_offset + sqrt(2)/2*(d - electrode_diameter) + d/2);
assert(seal!="potted" || electrode_mount!="vstay3" || (pot_dam_gap(v3_electrode_range[1]) > 0.05 && pot_dam_gap(v3_electrode_range[0]) <= pot_dam_gap_max),
  str("electrode dam: gap ", pot_dam_gap(v3_electrode_range[1]), "..", pot_dam_gap(v3_electrode_range[0]), " over the electrode range"));
module dam2d_v3() difference() {
  for (s=[-1,1]) union() {
    translate([s*(rod_offset + pot_dam_shift),0]) circle(r=pot_dam_r3, $fn=96);
    translate([s>0 ? v_flat_x-0.5 : -(rod_offset + pot_dam_shift), -pot_dam_r3]) square([rod_offset + pot_dam_shift - v_flat_x + 0.5, 2*pot_dam_r3]);
  }
  spine2d(0);
}
assert(seal!="potted" || electrode_mount!="vstay" || pot_top_z < vstay_low_z - v_pad_length/2, "potting wells reach the lower V pads");
assert(seal!="potted" || electrode_mount!="vstay2" || pot_dam_top_z < bar_floor_z, "potting dam reaches the bar channel");
assert(seal!="potted" || pot_gallery_z + pot_gallery_d/2 < pot_top_z, "gallery taller than the wells");
v2_cavity_z0 = (seal=="potted") ? ((electrode_mount=="vstay3") ? pot_dam_z0 : pot_dam_top_z - epsilon) : ceiling_z - epsilon;
                // V from the septum up; potted: vstay3 from the dam's foot (the dam is the bottom pad's first 3 mm), others above it
v3_cut_z0    = (seal=="potted") ? pot_dam_top_z - epsilon : v2_cavity_z0;   // vstay3: the full cavity cut starts above the dam
// Chain layout (2D). Wells: 0,1 = electrodes (+x, -x); 2.. = needle wells (guide_pts order). Per side s (+1 / -1), its own
// chain: inlet (mouth M on the funnel face, needle shoulder S) -> rear well R -> electrode E (in on the R-E line, out at
// the opposite point X) -> front well F -> vent (out of F opposite its entry, into the window)
pot_wells = concat([for (s=[1,-1]) [[s*rod_offset, 0], pot_electrode_r]],
                   [for (p=guide_pts()) [p, pot_needle_well/2]]);
function body_r(a) = cap_outer_diameter/2 + ((abs(((a - flange_angle + 540) % 360) - 180) <= flange_arc/2) ? flange_push : 0);
function pot_unit(v) = v / norm(v);
function funnel_slope() = (cap_outer_diameter/2 - rod_column_radius) / funnel_height;   // funnel: inward per mm up (rear and front)
// how far the funnel's face stands in from the cap rim at the inlet height (plain funnel, or the smooth one: functions,
// as the smooth outside's numbers come later in the file)
function pot_funnel_inset(ang) = (electrode_mount=="vstay3" && smooth_outside && pieces==1)
  ? (pot_inlet_z - cap_height) * (body_r(ang) - clamp_width/2)/(body_r(90) - clamp_width/2)   // the smooth funnel's straight run
                                                                                    // is at ~45deg (so_sf, 0.98-1.0)
  : (pot_inlet_z - cap_height)*funnel_slope();
function pot_well_idx(p) = [for (i=[0:len(guide_pts())-1]) if (norm(guide_pts()[i] - p) < 1e-6) i][0];
function pot_side(s) = let(
  R = [for (p=guide_pts()) if (p[1] < 0 && sign(p[0]) == s) p][0],
  F = [for (p=guide_pts()) if (p[1] > 0 && sign(p[0]) == s) p][0],
  E = [s*rod_offset, 0],
  u = pot_unit(E - R),                                                         // R -> E direction
  X = E + pot_electrode_r*u,                                                   // out of E opposite where it came in
  w = pot_unit(F - X),                                                         // X -> F: F's entry direction
  V = F + (pot_needle_well/2)*w,                                               // F's exit point, opposite its entry
  // inlet: from outside straight in to R along u (so it enters opposite where the link to E leaves). t along -u from R:
  // where it meets the cap's outside at the cap rim (t_rim) and the funnel face at the inlet height (t_out)
  b  = R*u, ang = atan2((R - 8*u)[1], (R - 8*u)[0]),
  t_rim = b + sqrt(b*b - R*R + pow(body_r(ang), 2)),
  t_out = b + sqrt(b*b - R*R + pow(body_r(ang) - pot_funnel_inset(ang), 2)),
  S  = R - (t_out - pot_inlet_seat)*u,                                         // the needle's shoulder
  M  = R - t_out*u                                                             // the mouth, on the funnel face
) [R, F, E, S, X, w, V, M, u, t_rim];
// links: [well it leaves (-1 = its inlet), well it enters, a, b]; per side: inlet (shoulder to R), R->E, E->F
pot_links = [for (s=[1,-1]) let(q=pot_side(s), r=2+pot_well_idx(q[0]), f=2+pot_well_idx(q[1]), e=(s>0) ? 0 : 1)
  each [[-1, r, q[3], q[0]], [r, e, q[0], q[2]], [e, f, q[4], q[1]]]];
// vents: [well, start, heading deg, length]: from F's centre along w, so out of F opposite where it came in
pot_vents = [for (s=[1,-1]) let(q=pot_side(s)) [2+pot_well_idx(q[1]), q[1], atan2(q[5][1], q[5][0]), pot_vent_len]];
// 2D distances: point to segment, segment to segment (segments that cross are 0)
function pseg(p, a, b) = let(ab=b-a, t=max(0, min(1, ((p-a)*ab)/max(1e-9, ab*ab)))) norm(p - (a + t*ab));
function crs(o, a, b) = (a[0]-o[0])*(b[1]-o[1]) - (a[1]-o[1])*(b[0]-o[0]);
function sseg(a, b, c, d) = (crs(a,b,c)*crs(a,b,d) < 0 && crs(c,d,a)*crs(c,d,b) < 0) ? 0
  : min(pseg(a,c,d), pseg(b,c,d), pseg(c,a,b), pseg(d,a,b));
function vent_end(v) = v[1] + v[3]*[cos(v[2]), sin(v[2])];
// walls: each link to every well it neither leaves nor enters; links of the two sides to each other (past the fork); each
// vent to every well but its own and to every link not into its own well
pot_link_well_gap = min([for (l=pot_links, w=[0:len(pot_wells)-1]) if (w != l[0] && w != l[1])
  pseg(pot_wells[w][0], l[2], l[3]) - pot_wells[w][1] - pot_gallery_d/2]);
pot_link_link_gap = min([for (i=[0:2], j=[3:5]) sseg(pot_links[i][2], pot_links[i][3], pot_links[j][2], pot_links[j][3]) - pot_gallery_d]);   // the two chains
// the two inlets' needle seats (to the mouth) and lead-ins, to each other: they converge outward, so closest at the mouths
pot_inlet_gap = let(a=pot_side(1), c=pot_side(-1)) min(sseg(a[3], a[7], c[3], c[7]) - pot_inlet_d,
  sseg(a[7], a[0] - a[9]*a[8], c[7], c[0] - c[9]*c[8]) - pot_inlet_lead_d);
pot_vent_well_gap = min([for (v=pot_vents, w=[0:len(pot_wells)-1]) if (w != v[0])
  pseg(pot_wells[w][0], v[1], vent_end(v)) - pot_wells[w][1] - pot_vent_d/2]);
pot_vent_link_gap = min([for (v=pot_vents, l=pot_links) if (l[1] != v[0])
  sseg(v[1], vent_end(v), l[2], l[3]) - pot_vent_d/2 - pot_gallery_d/2]);
assert(seal!="potted" || pot_link_well_gap >= min_wall, str("a link passes ", pot_link_well_gap, " mm from a well it does not join (min_wall ", min_wall, ")"));
assert(seal!="potted" || pot_link_link_gap >= min_wall, str("the two chains come ", pot_link_link_gap, " mm apart (min_wall ", min_wall, ")"));
assert(seal!="potted" || pot_inlet_gap >= min_wall, str("the two inlets come ", pot_inlet_gap, " mm apart (min_wall ", min_wall, ")"));
assert(seal!="potted" || pot_vent_well_gap >= min_wall, str("a vent passes ", pot_vent_well_gap, " mm from another well (min_wall ", min_wall, ")"));
assert(seal!="potted" || pot_vent_link_gap >= min_wall, str("a vent passes ", pot_vent_link_gap, " mm from a link (min_wall ", min_wall, ")"));
assert(seal!="potted" || norm(pot_side(1)[3] - pot_side(1)[0]) >= pot_needle_well/2 + 1.0, "inlet: the needle seat reaches the rear needle well");
if (seal=="potted") echo(str("silicone channels (series): ", len(pot_links), " links in two separate chains, ", len(pot_vents), " teardrop vents (", pot_vent_d,
  " mm); min wall link-well ", pot_link_well_gap, ", chain-chain ", pot_link_link_gap, ", inlet-inlet ", pot_inlet_gap, ", vent-well ", pot_vent_well_gap, ", vent-link ", pot_vent_link_gap));
module pot_needle_wells2d() for (p=guide_pts()) difference() {
  translate(p) circle(d=pot_needle_well, $fn=40);
  offset(r=min_wall) openings2d();                     // front wells: min_wall from the septum window
}
// horizontal teardrop of diameter d from point c (xy) at height z, heading a (deg), length L
module pot_run(c, z, a, d, L) translate([c[0],c[1],z]) rotate(a) teardrop45_x(d, L);
module pot_seg(a, b, z, d) let(v=b-a) pot_run(a, z, atan2(v[1], v[0]), d, norm(v));
module potting_cuts() if (seal=="potted") {
  // wells, open through the cap top onto the septum
  for (s=[-1,1]) translate([s*rod_offset,0,ceiling_z-epsilon]) {
    cylinder(r=pot_electrode_r, h=pot_top_z-ceiling_z+epsilon, $fn=72);
    translate([0,0,pot_top_z-ceiling_z]) cylinder(r1=pot_electrode_r, r2=pot_dam_r, h=pot_electrode_r-pot_dam_r+epsilon, $fn=72);   // 45deg roof
    if (electrode_mount!="vstay3") cylinder(r=pot_dam_r, h=pot_dam_top_z-ceiling_z+epsilon, $fn=72);                      // round dam
  }
  if (electrode_mount=="vstay3") translate([0,0,pot_dam_z0-epsilon]) linear_extrude(pot_dam_top_z-pot_dam_z0+epsilon) dam2d_v3();   // V dam
  translate([0,0,ceiling_z-epsilon]) linear_extrude(pot_top_z-ceiling_z+epsilon) pot_needle_wells2d();
  for (p=guide_pts()) translate([p[0],p[1],pot_top_z-epsilon]) cylinder(r1=pot_needle_well/2, r2=port_diameter/2, h=(pot_needle_well-port_diameter)/2+epsilon, $fn=40);
  // the two inlets: the needle seat from outside to the shoulder, with a 45deg lead-in for the needle at the mouth
  for (s=[1,-1]) let(q=pot_side(s), u=q[8], M=q[7], a=atan2(-u[1], -u[0]), L=(pot_inlet_lead_d-pot_inlet_d)/2) {
    pot_seg(q[3], M, pot_inlet_z, pot_inlet_d);
    translate([M[0], M[1], pot_inlet_z]) rotate(a) rotate([0,90,0]) translate([0,0,-L]) cylinder(d1=pot_inlet_d, d2=pot_inlet_lead_d, h=L+epsilon, $fn=32);
    pot_seg(M, q[0] - (q[9] + 1)*u, pot_inlet_z, pot_inlet_lead_d);
  }
  // the two series chains
  for (l=pot_links) pot_seg(l[2], l[3], pot_gallery_z, pot_gallery_d);
  pot_vent_cuts();
}
// the two small teardrop vents, apex down in use = up in print (grow > 0 thickens them)
module pot_vent_cuts(grow=0) for (v=pot_vents) pot_run(v[1], pot_vent_z, v[2], pot_vent_d + 2*grow, v[3]);
// the silicone, for renders: the potting cavities less the electrodes and needles in them
module potting_volume() if (seal=="potted") difference() {
  intersection() {
    potting_cuts();
    union() {                                         // the holder's outside: cap top + funnel (vents and inlet stop at the surface)
      translate([0,0,ceiling_z-1]) linear_extrude(cap_height-ceiling_z+1) body2d();
      translate([0,0,-0.01]) holder_funnel();
    }
  }
  for (s=[-1,1]) translate([s*rod_offset,0,0]) cylinder(d=electrode_diameter, h=top_face_z+5, $fn=72);
  for (p=guide_pts()) translate([p[0],p[1],0]) cylinder(d=1.65, h=top_face_z+5, $fn=24);   // 16 G needles (or blanking pins)
  translate([-50,-50,pot_dam_z0]) cube([100,100,50]);                                        // the dams stay (mostly) dry
}


// ---- V-stay 3 electrode mount (five contacts) ----------------------------
// Section (XY) of each cavity: AEP0.2's journal bore (column_bore) on the outer side, a flat 90deg V (spine2d) on the
// inner side. V pads (relief 0) at the bottom and top of the electrode's run; between them the V faces stand back by
// v_face_relief. The screw (clearance hole straight into the bore) is at the mid-height between the two pad centres.
v3_pad_lo     = [v2_cavity_z0, v2_cavity_z0 + v_pad_length];          // bottom pad (from the septum up)
v3_pad_hi     = [top_face_z - v_pad_length, top_face_z];               // top pad (to the top face)
v3_screw_z    = (v3_pad_lo[0] + v3_pad_lo[1] + v3_pad_hi[0] + v3_pad_hi[1]) / 4;   // mid-height between the pad centres
v3_band_z0    = v3_screw_z - v3_band_h/2;                           // 8.6 mm band centred on the screw
v3_face_x     = v3_pjp ? rod_offset + v3_electrode_range[0]/2 + pjp_stud_len - pjp_min_gap   // 15.0: PJP 229-4 (see above)
                       : clamp_outer_x + v3_face_out;                  // 15.725: thumb screw, 0.8 out from AEP0.2's 14.925, so the
                                                                       // M3 x 10 reaches the electrode with the head on its stack
v3_nut_x1     = clamp_outer_x - 3.0;                                   // 11.925, as in every V-stay 3
v3_nut_outer_wall = v3_face_x - v3_nut_x1;                             // 3.075 (PJP) / 3.8 (thumb screw)
function pjp_gap(d) = pjp_stud_len - (v3_face_x - (rod_offset + d/2));   // band face to the base of the socket body
v3_nut_x0     = v3_nut_x1 - square_nut_t - nut_slot_clearance;         // 9.925
v3_inner_wall = v3_nut_x0 - bore_edge_x;                               // 1.8, as AEP0.2 (carries no load: the nut is pulled outward)
v3_shoulder_z = v3_band_z0 + v3_band_h + (v3_face_x - (rod_offset + rod_column_radius));   // 45deg back to the neck
// the face the screw heads sit on, per mount (here, after every mount's numbers)
screw_face_x   = (electrode_mount=="vstay2") ? v2_face_x : (electrode_mount=="vstay3") ? v3_face_x : clamp_outer_x;
assert(electrode_mount!="vstay3" || v_flat_x > v_apex_x, "spine flat must sit inside the V apex");
assert(electrode_mount!="vstay3" || v3_pad_hi[0] > v3_pad_lo[1] + v_face_relief + 2, "the two V pads overlap: the column is too short");
assert(electrode_mount!="vstay3" || v3_inner_wall >= min_wall, "nut slot too close to the bore");
assert(electrode_mount!="vstay3" || v3_nut_outer_wall >= min_wall, "wall behind the nut too thin");
assert(electrode_mount!="vstay3" || v3_shoulder_z <= top_face_z, "the band shoulder runs past the top face");
assert(electrode_mount!="vstay3" || abs(v3_screw_z - (v3_band_z0 + v3_band_h/2)) < 1e-6, "screw not centred in its band");
assert(electrode_mount!="vstay3" || rod_column_radius - column_bore/2 >= min_wall, "neck wall round the bore under min_wall");
// the screw stack: tip on the electrode with the spring washer between flat and free, over the whole electrode range
v3_proud      = v3_n_flat*v3_flat_t - v3_pocket_depth;                   // 0.2: washer above the band face
v3_stack_flat = v3_proud + v3_spring_t + v3_spade_t;                      // 1.8 above the band face
v3_stack_free = v3_stack_flat - v3_spring_t + v3_spring_free;             // 2.6
assert(electrode_mount!="vstay3" || v3_pjp || v3_proud > 0, "the flat washer must stand proud of its pocket");
assert(electrode_mount!="vstay3" || v3_pjp || v3_pocket_d < v3_washer_od && v3_pocket_d + 2*min_wall < v3_band_h, "washer pocket: no press fit, or no wall above and below it");
assert(electrode_mount!="vstay3" || !v3_pjp || pjp_gap(v3_electrode_range[0]) >= pjp_min_gap - 1e-6, "PJP 229-4: its body bottoms on the band before the stud reaches the smallest electrode");
function v3_gap(d) = v3_screw_len - (v3_face_x - (rod_offset + d/2));    // under-head gap with the tip on the electrode
assert(electrode_mount!="vstay3" || v3_pjp || v3_gap(v3_electrode_range[0]) >= v3_stack_flat, "smallest electrode: the head bottoms on the stack before the tip reaches the electrode");
assert(electrode_mount!="vstay3" || v3_pjp || v3_gap(v3_electrode_range[1]) <= v3_stack_free, "largest electrode: the tip reaches it before the head clamps the spade");
assert(electrode_mount!="vstay3" || rod_offset + v3_electrode_range[0]/2 < v3_nut_x0, "screw tip does not pass the nut");
// lead guide geometry (per side, in the +X frame)
v3_tongue_x   = v3_face_x + v3_gap(electrode_diameter) - v3_spade_t/2;   // the tongue's mid-plane when clamped (6.0 electrode)
v3_guide_wide = 2*(v3_barrel_off + v3_barrel_od/2 + 0.3);               // 7.8: barrel channel, across, for the barrel either way round
v3_guide_z0   = v3_screw_z + v3_head_d/2 + v3_head_gap;                  // bottom of the sleeve, clear of the head
v3_slot_x0    = v3_tongue_x - v3_spade_t/2 - 0.05;                       // tongue slot: inner wall just inside the tongue's inner face
// where the fork comes to rest: the end of its slot on the shank, unless the barrel meets the sleeve first (it cannot: the
// section is the same the full height and open below)
v3_fork_seat_z = v3_screw_z;
assert(electrode_mount!="vstay3" || !v3_lead_guide || abs(v3_fork_seat_z - v3_screw_z) <= 1, "lead guide: the fork hole does not seat on the screw");
assert(electrode_mount!="vstay3" || !v3_lead_guide || v3_hole_to_barrel > v3_head_d/2, "lead guide: the fork barrel would sit on the thumb-screw head");
assert(electrode_mount!="vstay3" || !v3_lead_guide || v3_guide_z0 + 2 < top_face_z, "lead guide: no room between the head and the top face");
module guide_rr2d(wx, wy) offset(r=0.5, $fn=24) square([max(wx-1,0.01), wy-1], center=true);
module v3_guide_solid() translate([0,0,v3_guide_z0]) linear_extrude(top_face_z - v3_guide_z0) hull() {
  translate([v3_tongue_x,0]) guide_rr2d(v3_guide_wide + 2*v3_guide_wall, v3_guide_width + 2*v3_guide_wall);
  translate([rod_offset,0]) guide_rr2d(0.1, v3_guide_width + 2*v3_guide_wall);      // web back into the column
}
module v3_guide_bore() translate([0,0,v3_guide_z0-1]) linear_extrude(top_face_z - v3_guide_z0 + 2) {
  translate([v3_slot_x0, -v3_guide_width/2]) square([v3_guide_slot, v3_guide_width]);                 // tongue slot
  translate([v3_tongue_x,0]) guide_rr2d(v3_guide_wide, v3_barrel_od + 0.6);                           // barrel channel
}
// smooth outside: the same guide with no sharp inside corners and nothing to pool in. Barrel channel: its vertical
// corners rounded so_gb_rv, its edges into the floor so_gb_rf (a ball grown back out of the channel pulled in by that much);
// the floor, the only part of it inside the band (the rest is open below the sleeve), falls outward at 45deg so it drains
// out past the band face (and prints top face down as a 45deg ceiling). Tongue slot: through, open below (it lies outside
// the band), its four corners r 0.5: more would clip the edge of the 5.7 mm tongue, which runs 0.4 inside each end.
so_gb_rv = 2;                                                     // the 4.6 barrel still clears with any r up to 2.3
so_gb_rs = 0.5;
so_gb_rf = 1;
so_gb_x0 = v3_tongue_x - v3_guide_wide/2;                         // the channel's inner end
so_gb_z0 = v3_guide_z0 - 0.3;                                     // its floor there; 45deg down and out from it
module so_guide_bore() {
  B = 200; r = so_gb_rf; w = v3_barrel_od + 0.6;
  minkowski() {
    intersection() {
      translate([v3_tongue_x, 0, v3_guide_z0 - 8 + r]) linear_extrude(top_face_z - v3_guide_z0 + 9 - 2*r)
        offset(r=so_gb_rv - r, $fn=32) square([v3_guide_wide - 2*so_gb_rv, w - 2*so_gb_rv], center=true);
      multmatrix([[1,0,0,0],[0,1,0,0],[-1,0,1, so_gb_z0 + so_gb_x0 + r*sqrt(2)],[0,0,0,1]]) translate([-B/2,-B/2,0]) cube(B);
    }
    sphere(r=r, $fn=16);
  }
  translate([0,0,v3_guide_z0-1]) linear_extrude(top_face_z - v3_guide_z0 + 2)
    offset(r=so_gb_rs, $fn=24) offset(delta=-so_gb_rs)
      translate([v3_slot_x0, -v3_guide_width/2]) square([v3_guide_slot, v3_guide_width]);
}
module clampband2d_v3() offset(r=clamp_corner_radius) square([2*v3_face_x-2*clamp_corner_radius, clamp_width-2*clamp_corner_radius], center=true);
if (electrode_mount=="vstay3") echo(str("vstay3: pads z ", v3_pad_lo, " and ", v3_pad_hi, ", screw z ", v3_screw_z, ", band z ", v3_band_z0, "..", v3_band_z0+v3_band_h,
  ", shoulder to z ", v3_shoulder_z, ", face x ", v3_face_x, ", nut slot x ", v3_nut_x0, "..", v3_nut_x1, ", inner wall ", v3_inner_wall, ", nut wall ", v3_nut_outer_wall, ", fastener ", v3_fastener, v3_pjp ? str(", PJP body gap at 5.8/6.0/6.2 ", [for (d=[5.8,6.0,6.2]) pjp_gap(d)]) : str(", gap at 5.8/6.0/6.2 ", [for (d=[5.8,6.0,6.2]) v3_gap(d)]), v3_pjp ? "" : str(", stack ", v3_stack_flat, "..", v3_stack_free,
  ", guide z ", v3_guide_z0, "..", top_face_z, ", tongue x ", v3_tongue_x)));
module cavity2d_v3(relief=0) difference() {
  for (s=[-1,1]) union() {
    translate([s*rod_offset,0]) circle(d=column_bore, $fn=96);
    translate([s>0 ? v_flat_x-0.5 : -rod_offset, -column_bore/2]) square([rod_offset-v_flat_x+0.5, column_bore]);
  }
  spine2d(relief);
}
module vstay3_cavities(z0) {
  zt = top_face_z + 1; zr = v3_pad_lo[1];
  // pad -> relief going UP the column is an overhang when printed top-down: step it at 45deg (0.1 mm steps)
  n = ceil(v_face_relief/0.1); dz = v_face_relief/n;
  segs = concat([[z0, zr, 0]],   // potted: z0 is the dam top (the dam below is the V pad's first 3 mm, cut by potting_cuts)
          n > 1 ? [for (k=[1:n-1]) [zr+(k-1)*dz, zr+k*dz, k*dz]] : [],
          [[zr+(n-1)*dz, v3_pad_hi[0], v_face_relief], [v3_pad_hi[0], zt, 0]]);
  for (g=segs) if (g[1] > g[0]) translate([0,0,g[0]-0.01]) linear_extrude(g[1]-g[0]+0.02) cavity2d_v3(g[2]);
}
module vstay3_cuts(z0) {
  vstay3_cavities(z0);
  for (m=[0,1]) mirror([m,0,0]) {
    // screw: teardrop from the side face straight into the bore (apex toward -Z = up in print)
    translate([rod_offset, 0, v3_screw_z]) teardrop45_x(m3bolt_clearance, v3_face_x - rod_offset + 1);
    // flat-washer pocket in the band face (0.3 deep: its roof is a negligible overhang printed top-down)
    if (!v3_pjp) translate([v3_face_x - v3_pocket_depth, 0, v3_screw_z]) rotate([0,90,0]) cylinder(d=v3_pocket_d, h=v3_pocket_depth + 1, $fn=96);
    // square nut slot: horizontal, open through the REAR (out through the funnel), closed 0.15 past the nut's front flat
    translate([v3_nut_x0, -cap_outer_diameter, v3_screw_z - v2_nut_w/2])
      cube([v3_nut_x1 - v3_nut_x0, cap_outer_diameter + v2_nut_w/2, v2_nut_w]);
    if (v3_lead_guide) { if (so_on) so_guide_bore(); else v3_guide_bore(); }
  }
}

// gasket retaining ridge: triangular barb (both faces <=45deg from vertical)
module gasket_ridge() rotate_extrude($fn=140)
  polygon([[gasket_seat_diameter/2, gasket_z+0.05],
           [ridge_inner_diameter/2,    gasket_z-ridge_height/2],
           [gasket_seat_diameter/2, gasket_z-ridge_height]]);

// O-ring dovetail profile - retains the O-ring in its groove
module dovetail(top) {
  bottom = top + 0.3; thickness = 1;
  polygon(points=[[0,0],[bottom,0],[top+0.15,thickness],[0.15,thickness]]);
}

// the whole top-stop top face = one rounded rectangle
module clampband2d() offset(r=clamp_corner_radius) square([2*clamp_outer_x-2*clamp_corner_radius, clamp_width-2*clamp_corner_radius], center=true);

// ---- tube guides --------------------------------------------------
function lsum(v,i=0) = i >= len(v) ? 0 : v[i] + lsum(v,i+1);
// the tube port centres, in the same order port_holes2d() places them (1-based
// in `guides`). Assumes the standard layout (num_ports>=3, rods at 0/180).
function guide_pts() = let(
  R  = port_ring_radius,
  rp = (n_ports < 4) ? n_ports : 4,
  ring = [for (k=[0:2+rp-1]) if (k!=0 && k!=3) [R*cos(k*60), R*sin(k*60)]],
  nc = (n_ports > 4) ? min(n_ports-4, 2-openings) : 0,
  cen = (nc>0) ? [for (k=[0:nc-1]) [R*cos(90+(openings+k)*180), R*sin(90+(openings+k)*180)]] : []
) concat(ring, cen);
// guide section on the cap top: hemispherical-topped tower per individual port, OR one
// semicircle (centred on the ports' layout centre) when the selected ports all sit on one
// side. Either way it stands guide_height tall and clears the ports by min_wall. Port holes are
// bored through it by cap()'s extended port cut.
selected_guides = [for (g=guides) if (g>=1 && g<=len(guide_pts())) g];
module guides_solid() {
  pts = [for (g=selected_guides) guide_pts()[g-1]];
  rg  = port_diameter/2 + min_wall;
  if (len(pts) > 0) {
    bis  = atan2(lsum([for(p=pts) p[1]]), lsum([for(p=pts) p[0]]));     // mean direction of the picks
    span = (len(pts)<2) ? 0 : max([for(p=pts) abs(((atan2(p[1],p[0]) - bis + 540) % 360) - 180)]);
    if (len(pts) > 1 && span <= 90)                                     // full set on one side -> semicircle
      translate([0,0,cap_height]) linear_extrude(guide_height)
        rotate(bis) intersection() {
          circle(r = port_ring_radius + port_diameter/2 + min_wall, $fn=140);
          translate([0,-cap_outer_diameter]) square([cap_outer_diameter, 2*cap_outer_diameter]);            // keep the bisector half (x>=0)
        }
    else                                                                // individual ports -> domed towers
      for (p=pts) translate([p[0],p[1],cap_height]) {
        cylinder(r=rg, h=max(epsilon, guide_height-rg), $fn=48);
        translate([0,0,max(0, guide_height-rg)]) sphere(r=rg, $fn=48);
      }
  }
}

// guides at the TOP-STOP top face (z=top_face_z), extending guide_height DOWN (= up from the bed when
// printed top-stop-down). Ports near an opening -> a semicircle each (flat toward centre);
// the rest (the uninterrupted back) -> ONE semicircle (half-disc from the centre, so it
// merges with the top stop - no gap). Both clear the holes by guide_wall_multiple*min_wall; the
// port channels are bored through by holder1().
function near_open(p) = let(og = concat(openings>=1 ? [90] : [], openings>=2 ? [270] : []))
  len(og)>0 && min([for(o=og) abs(((atan2(p[1],p[0])-o+540)%360)-180)]) <= 45;
module guides_topstop() if (electrode_mount=="vstay3") { if (!so_on) guides_domes(); } else {
  pts = [for (g=selected_guides) guide_pts()[g-1]];
  if (len(pts) > 0) {
    gxw = guide_wall_multiple * min_wall;
    front = [for (p=pts) if (near_open(p)) p];
    back  = [for (p=pts) if (!near_open(p)) p];
    translate([0,0,top_face_z-guide_height]) linear_extrude(guide_height) {
      if (len(back) > 0) {                                            // back: one semicircle, clipped to BEYOND the
        bis = atan2(lsum([for(p=back) p[1]]), lsum([for(p=back) p[0]]));   // top-stop long edge (so it doesn't block
        rotate(bis) intersection() {                                      // the rods/clamp, and seats on the edge)
          circle(r = port_ring_radius + port_diameter/2 + gxw, $fn=140);
          translate([clamp_width/2, -cap_outer_diameter]) square([cap_outer_diameter, 2*cap_outer_diameter]);  // keep local x > clamp_width/2 (past the edge)
        }
      }
      for (p=front) {                                                // front: a semicircle per port, seated on the
        sy = (p[1] >= 0) ? 1 : -1;                                    // near long edge (flush, no longer floating)
        ey = sy * clamp_width/2;
        Rf = abs(p[1] - ey) + port_diameter/2 + gxw;
        translate([p[0], ey]) intersection() {
          circle(r=Rf, $fn=64);
          translate([-Rf, sy>0 ? 0 : -Rf]) square([2*Rf, Rf]);       // the half bulging out toward the port
        }
      }
    }
  }
}

// ---- parts ----------------------------------------------------------
module cap() color(color_cap) difference() {
  union() {
    difference() {                                   // body (with knurl) minus the core bore
      union() {
        linear_extrude(cap_height) body2d();
        if (ribs=="yes" && rib_count>0) {
          for (i=[0:rib_count-1]) {                             // body ribs, skipped in the flange sector
            a = i*360/rib_count; da = abs(((a-flange_angle+540)%360)-180);
            if (da >= flange_arc/2) rotate([0,0,a]) translate([cap_outer_diameter/2,0,0]) cylinder(d=rib_diameter,h=cap_height);
          }
          flange_ribs();                                        // ribs continued along the flange
        }
      }
      translate([0,0,-epsilon]) cylinder(d=thread_nominal_diameter, h=bore_ceiling_z+epsilon);
    }
    // internal GPI thread (added back inside the bore)
    translate([0,0,pitch/2])
      thread_helix(d=thread_minor_diameter, pitch=pitch, turns=(bore_ceiling_z-pitch)/pitch,
                   thread_depth=thread_depth_radial, flank_angle=30, starts=thread_starts,
                   anchor=BOTTOM, lead_in=lead_in_length, internal=true);
    if (septum_seal) gasket_ridge();              // lip that retains the gasket
    if (part=="cap") color(color_cap) guides_solid();    // cap-top guides only when viewing the cap alone
  }
  // smooth gasket seat under the closed top (gasket seal only)
  if (septum_seal) translate([0,0,gasket_z]) cylinder(d=gasket_seat_diameter, h=gasket_thickness+epsilon);
  // cap O-ring groove in the bore wall, near the closed top (oring seal only)
  if (seal=="oring")
    translate([0,0,bore_ceiling_z]) mirror([0,0,1]) rotate_extrude($fn=100)
      translate([(cap_oring_diameter+cap_oring_thickness)/2, 0, 0]) dovetail(cap_oring_thickness);
  // rod bores (friction bore for gasket; looser port + O-ring groove for oring)
  if (rods>0) for (i=[0:rods-1]) rotate([0,0,i*360/rods]) translate([rod_offset,0,0]) {
    translate([0,0,-epsilon]) cylinder(d = (seal=="oring") ? rod_diameter+cap_rod_clearance+rod_port_relief : cap_bore, h=cap_height+2*epsilon);
    if (seal=="oring")
      translate([0,0,bore_ceiling_z-rod_oring_thickness]) rotate_extrude($fn=100)
        translate([rod_oring_diameter/2, 0, 0]) circle(d=rod_oring_thickness, $fn=64);
  }
  // peg holes (through the closed top only) - 2-piece only; the 1-piece is fused, no pegs
  if (pieces==2) for (s=[-1,1]) translate([0,s*peg_offset,cap_height-top_thickness-epsilon]) cylinder(d=peg_diameter+peg_clearance, h=top_thickness+2*epsilon);
  // ports OR an open gasket field (full-width spine, rounded window corners)
  if (port_style=="ports") {
    translate([0,0,-epsilon])
      linear_extrude(cap_height + (len(selected_guides)>0 ? guide_height : 0) + 2*epsilon) port_holes2d();  // ports bored through any guide too
    if (opening_style=="fan") opening_fan();              // same tapered cut as the holder - windows always match
    else translate([0,0,-epsilon]) linear_extrude(cap_height+2*epsilon) openings2d();
  }
  else
    translate([0,0,cap_height-top_thickness-epsilon]) linear_extrude(top_thickness+2*epsilon)
      offset(r=window_corner_radius) offset(r=-window_corner_radius) difference() {   // OPENING -> rounds the window's convex corners
        circle(r=open_window_radius, $fn=140);
        square([2*cap_outer_diameter, 2*divider_half_width], center=true);   // spine spans the full width
      }
}

module gasket() color(color_gasket) translate([0,0,gasket_z]) difference() {
  cylinder(d=gasket_diameter, h=gasket_thickness, $fn=96);
  for (s=[-1,1]) translate([s*rod_offset,0,-epsilon]) cylinder(d=septum_hole_d, h=gasket_thickness+2*epsilon);
}

module column() if (electrode_mount=="vstay") column_vstay(); else if (electrode_mount=="vstay2") column_vstay2(); else if (electrode_mount=="vstay3") column_vstay3(); else column_clamp();
// V-stay 3 column: AEP0.2's neck (racetrack) the full 37 mm, the band at mid-column (PJP 229-4: 8 mm tall, face x 15.0;
// thumb screw: 8.6 mm, face x 15.725), a 45deg shoulder above the band so that, printed top face down, every layer sits on
// the one before, and (thumb screw only) the lead guides
module column_vstay3() color(color_column) difference() {
  union() {
    if (so_on) { so_column(); if (so_guide) so_sleeves(); } else column_vstay3_outer();
    if (pieces==2) for (s=[-1,1]) translate([0,s*peg_offset,cap_height]) rotate([180,0,0]) cylinder(d=peg_diameter, h=peg_height);
  }
  vstay3_cuts(cap_height-epsilon);
}
// its outside, uncut: neck, band, a 45deg shoulder above the band and (11 Dec) its mirror image below, so the band recedes
// into the body both ways (printed top face down the lower one shrinks as it rises: no overhang), and the lead guides
v3_under_z = v3_band_z0 - (v3_shoulder_z - (v3_band_z0 + v3_band_h));
module column_vstay3_outer() {
  translate([0,0,cap_height]) racetrack(column_height, rod_column_radius);
  translate([0,0,v3_band_z0]) linear_extrude(v3_band_h) clampband2d_v3();
  hull() {
    translate([0,0,v3_band_z0+v3_band_h-0.01]) linear_extrude(0.01) clampband2d_v3();
    translate([0,0,v3_shoulder_z]) linear_extrude(0.01) rt_outline2d();
  }
  hull() {
    translate([0,0,v3_band_z0]) linear_extrude(0.01) clampband2d_v3();
    translate([0,0,v3_under_z]) linear_extrude(0.01) rt_outline2d();
  }
  if (v3_lead_guide) for (m=[0,1]) mirror([m,0,0]) v3_guide_solid();
}
// V-stay 3 port bosses on the top face: one per needle port, front and rear alike, each a dome hanging from the top
// face: half an ellipsoid, guide radius (port + 2 x min_wall) at the face and guide_height deep, closing onto the port
// (no ledge). Printed top face down each layer is no bigger than the one below.
boss_r = port_diameter/2 + guide_wall_multiple*min_wall;
function boss_rad(h) = boss_r*sqrt(max(0, 1 - pow(h/guide_height, 2)));
module boss_dome() rotate_extrude($fn=48) polygon(concat([[0,0]],
  [for (i=[0:24]) let(h=guide_height*i/24) [boss_rad(h), -h]]));
module guides_domes() for (g=selected_guides) let(p=guide_pts()[g-1]) translate([p[0],p[1],top_face_z]) boss_dome();
// convex blend: the section of the hull of two parallel convex outlines A (t=0) and B (t=1) is (1-t)A + tB
module of_blend(t) if (t <= 0.001) children(0); else if (t >= 0.999) children(1);
  else minkowski() { scale(1-t) children(0); scale(t) children(1); }

// ---- smooth outside (vstay3, smooth_outside) ----------------------------------------------------------------------
// plain-polygon twins of the 2D outlines the loft repeats at every knot (BOSL2 wraps circle()/square() in attachment
// groups: ~10x the nodes over ~50 sections). Same vertices as the built-in circle()/square().
function so_cpts(r, n=48) = [for (i=[0:n-1]) r*[cos(360*i/n), sin(360*i/n)]];
module so_circ(r, n=48) polygon(so_cpts(r, n));
module so_rect(wx, wy) polygon([[-wx/2,-wy/2],[wx/2,-wy/2],[wx/2,wy/2],[-wx/2,wy/2]]);
module so_rt2d() hull() for (s=[-1,1]) translate([s*rod_offset,0]) so_circ(rod_column_radius);
module so_band2d() offset(r=clamp_corner_radius) so_rect(2*v3_face_x-2*clamp_corner_radius, clamp_width-2*clamp_corner_radius);
// Every section is convex and every join between profiles is tangent, so the loft has no inside corners.
// Profile helpers: excess e over the narrower outline at distance d from a vertical tangent point, rising first along a
// circular arc of radius r (to 45deg) and then straight at slope sl (<= 1: printable top face down)
function so_arc(d, r) = r - sqrt(max(0, r*r - d*d));
function so_prof(d, E, r, sl) = d <= 0.7071*r ? so_arc(d, r) : min(E, 0.2929*r + sl*(d - 0.7071*r));
// FUNNEL: cap rim (hull of the cap outline) to the band, reached with a vertical tangent at the band's foot. Largest
// radius that keeps every part of it at 45deg or steeper: E_f in V_f (asserted)
so_Ef = body_r(90) - clamp_width/2;                              // y: cap rim to band face (8.86)
so_zf = max(v3_band_z0, cap_height + so_Ef + 0.4142*smooth_r/0.98 + 0.01);   // the funnel's top: the band's foot, or a little up the band
so_Vf = so_zf - cap_height;                                      // the band where a short funnel would be steeper than 45deg
so_Rf = min(2.5, max(0, (so_Vf - so_Ef)/(0.7071 - 0.2929)) * 0.98);
so_sf = (so_Ef - 0.2929*so_Rf) / (so_Vf - 0.7071*so_Rf);
function so_tf(z) = 1 - so_prof(so_zf - z, so_Ef, so_Rf, so_sf)/so_Ef;   // 0 at the cap rim, 1 at the band
// SHOULDER (no lead guide): band top to the neck, 45deg, joining the neck along an arc of smooth_r (it may run past the
// top face on the taller thumb-screw band: then the top face is simply wider and there is no join)
so_Es = v3_face_x - (rod_offset + rod_column_radius);
so_band_top = v3_band_z0 + v3_band_h;
so_ds = so_Es - 0.2929*smooth_r + 0.7071*smooth_r;               // band top to where the shoulder meets the neck
function so_ts(z) = let(d=z - so_band_top) d <= 0 ? 0 : d >= so_ds ? 1
  : 1 - (d <= so_ds - 0.7071*smooth_r ? (so_Es - d) : so_arc(so_ds - d, smooth_r))/so_Es;
// PORT LID: one convex lid round all the needle ports (no separate bosses, so no grooves between them), the hull of the
// neck and a guide_wall_multiple x min_wall collar round each port at the top face, easing into the neck over so_Dl
// (smoothstep: convex at the top face, concave into the neck with a radius of so_Dl^2/(6E) >= smooth_r, asserted)
module so_lid0() hull() { so_rt2d(); for (g=selected_guides) translate(guide_pts()[g-1]) so_circ(boss_r); }
so_El = max([for (g=selected_guides) norm(guide_pts()[g-1]) + boss_r]) - rod_column_radius;   // largest lid overhang
so_Dl = max(guide_height, sqrt(6*so_El*smooth_r) + 0.2);
// LEAD GUIDE (supported-fork): the band runs straight up to the top face (its corners tightening from clamp_corner_radius
// to so_cr_top above the band, so the sleeves sit flush on its faces) with the port lid reaching full size at the guide's
// foot; each guide sleeve is its own block on the band's face (so_sleeves below), not merged with the lid
so_guide = v3_lead_guide;
so_cr_top = 0.2;
so_lid_top = so_guide ? v3_guide_z0 : top_face_z;      // where the port lid reaches full size (then straight up)
function so_tl(z) = let(u=max(0, min(1, (so_lid_top - z)/so_Dl))) u*u*(3 - 2*u);   // 0 at so_lid_top, 1 at so_Dl below
so_tc_h = 1.5;                                                                     // over this height, finished below the fillets
function so_tc(z) = let(u=max(0, min(1, (z - so_band_top)/so_tc_h))) u*u*(3 - 2*u);   // band corners tightening (lead guide)
// the section at height z for the funnel (convex)
module so_section(z) hull() {
  if (z <= so_zf) of_blend(so_tf(z)) { hull() body2d(); so_band2d(); }
  if (z >= v3_band_z0) { so_band2d(); so_rt2d(); }
}
// the section above the funnel as ONE polygon, from its support function: every part of it is the hull of a set of
// circles [x, y, r] or a blend of two such hulls, so the outline point in direction d is the farthest part's own
// farthest point. Every section has the same 144 points, point k on each with the same outward normal, so the knots
// are skinned point to point (one polyhedron, no hull triangulation fans).
function so_cs_rt() = [for (s=[-1,1]) [s*rod_offset, 0, rod_column_radius]];
function so_cs_band(cr=clamp_corner_radius) = [for (sx=[-1,1], sy=[-1,1]) [sx*(v3_face_x - cr), sy*(clamp_width/2 - cr), cr]];
function so_cs_lid() = concat(so_cs_rt(), [for (g=selected_guides) let(q=guide_pts()[g-1]) [q[0], q[1], boss_r]]);
function so_h(S, d) = max([for (c=S) c[0]*d[0] + c[1]*d[1] + c[2]]);
function so_p(S, d) = let(v=[for (c=S) c[0]*d[0] + c[1]*d[1] + c[2]], m=max(v), i=[for (j=[0:len(v)-1]) if (v[j] == m) j][0])
  [S[i][0] + S[i][2]*d[0], S[i][1] + S[i][2]*d[1]];
// parts: [A, B, t] = the blend (1-t)A + tB of two circle-set hulls
// (the neck is inside the band and the shoulder, so it needs no part of its own; the lid grows out of a 0.7 x neck, from
// inside it)
function so_cs_sc(S, f) = [for (c=S) f*c];
function so_parts(z) = [
  if (so_guide) [so_cs_band(), so_cs_band(so_cr_top), so_tc(z)],
  if (!so_guide && z < so_band_top) [so_cs_band(), so_cs_band(), 0],
  if (!so_guide && z >= so_band_top) [so_cs_band(), so_cs_rt(), so_ts(z)],
  if (z >= so_lid_top - so_Dl) [so_cs_lid(), so_cs_sc(so_cs_rt(), 0.7), so_tl(z)]
];
// the parts are joined by a smooth maximum of their support functions, h = (sum h_i^p)^(1/p): still the support
// function of a convex outline (so every section stays convex), and where one part stops leading and another takes
// over, in plan and up the column alike, the join is rounded instead of a crease. The point in direction d is the
// gradient, sum (h_i/h)^(p-1) x_i.
so_n = 144; so_pw = 12;
function so_pts(z) = let(P=so_parts(z)) [for (k=[0:so_n-1]) let(d=[cos(360*k/so_n), sin(360*k/so_n)],
  v=[for (q=P) (1-q[2])*so_h(q[0], d) + q[2]*so_h(q[1], d)], h=pow(so_sum_v(v, so_pw), 1/so_pw))
  so_sum_p([for (i=[0:len(P)-1]) let(q=P[i]) pow(v[i]/h, so_pw - 1)*((1-q[2])*so_p(q[0], d) + q[2]*so_p(q[1], d))])];
function so_sum_v(v, p) = len(v) == 0 ? 0 : [for (x=v) 1]*[for (x=v) pow(x, p)];
function so_sum_p(L) = [for (i=[0:1]) [for (q=L) q[i]]*[for (q=L) 1]];
// knots: straight runs need only their ends (a ruled skin between two knots is exact where the blend is linear in z)
function so_seq(a, b, n) = [for (i=[0:n]) a + (b - a)*i/n];
so_knots_f = concat([cap_height], so_seq(so_zf - 0.7071*so_Rf, so_zf, 6));
so_knots_u = so_guide
  ? concat([so_zf], so_seq(so_band_top, so_band_top + so_tc_h, 8), [top_face_z])
  : concat([so_zf, so_band_top, min(top_face_z, so_band_top + so_ds - 0.7071*smooth_r)],
           so_seq(min(top_face_z, so_band_top + so_ds - 0.7071*smooth_r), min(top_face_z, so_band_top + so_ds), 8), [top_face_z]);
function so_sort(v) = len(v) <= 1 ? v : let(p=v[0]) concat(so_sort([for (x=v) if (x < p) x]), [p], so_sort([for (x=v) if (x > p) x]));
function so_uniq(v) = [for (i=[0:len(v)-1]) if (i == 0 || v[i] - v[i-1] > 0.0005) v[i]];
so_knots_l = so_seq(so_lid_top - so_Dl, so_lid_top, 20);
so_kn_up = so_uniq(so_sort(concat([for (k=so_knots_u) if (k >= so_zf && k <= top_face_z) k], [for (k=so_knots_l) if (k > so_zf) k])));
// a hull between two funnel sections
module so_seg(z0, z1) hull() {
  translate([0,0,z0]) linear_extrude(0.001) so_section(z0);
  translate([0,0,z1-0.001]) linear_extrude(0.001) so_section(z1);
}
// the funnel (cap rim to the band's foot), clipped to the cap's own outline on the flange side, as the plain funnel is
module so_funnel() intersection() {
  union() for (i=[0:len(so_knots_f)-2]) so_seg(so_knots_f[i], so_knots_f[i+1]);
  translate([0,0,cap_height-1]) linear_extrude(so_zf - cap_height + 2) union() { body2d(); translate([0,-50]) square(100); }
}
// the column above the funnel: band, shoulder, neck and port lid, skinned knot to knot
module so_column() let(K=so_kn_up, R=[for (z=K) [for (p=so_pts(z)) [p[0], p[1], z]]], n=so_n, m=len(K))
  polyhedron(points=[for (r=R) each r],
    faces=concat([[for (k=[0:n-1]) k]], [[for (k=[n-1:-1:0]) (m-1)*n + k]],
      [for (i=[0:m-2], k=[0:n-1]) let(a=i*n+k, b=i*n+(k+1)%n, c=(i+1)*n+(k+1)%n, e=(i+1)*n+k) each [[a, e, c], [a, c, b]]]));
// SLEEVES (supported-fork): each its own block on the band face, as wide as the band (its sides run on flush), from the
// guide's foot to the top face, outer corners rounded smooth_r. Underneath it starts as the guide bore's own footprint
// (no flat) and widens at 45deg to full width; where that 45deg underside meets the band face, a smooth_r fillet.
// Above the full width, the corner between the sleeve's side and the port lid is rounded smooth_r in plan.
so_sl_in  = v3_face_x - 3;                                         // inner end (inside the band)
so_sl_out = v3_tongue_x + v3_guide_wide/2 + v3_guide_wall;         // outer face
so_sl_bx  = v3_tongue_x + v3_guide_wide/2;                         // the bore footprint's outer end
so_sl_by  = (v3_barrel_od + 0.6)/2;                                // ... and half-width (the barrel channel)
so_sl_c   = clamp_width/2 - so_sl_by;                              // height of the 45deg underside
module so_sl2d() hull() {
  translate([so_sl_in, -clamp_width/2]) square([0.01, clamp_width]);
  for (sy=[-1,1]) translate([so_sl_out - smooth_r, sy*(clamp_width/2 - smooth_r)]) so_circ(smooth_r);
}
module so_sl_fillet() let(r=smooth_r, L=4*clamp_width)            // along the line where the band face meets the underside
  intersection() {
    multmatrix([[1,0,0, v3_face_x], [0,0.7071,0.7071, so_sl_by], [0,-0.7071,0.7071, v3_guide_z0], [0,0,0,1]])
      translate([0,0,-L/2]) linear_extrude(L) difference() { translate([-0.01,-0.01]) square(r + 0.01); translate([r,r]) so_circ(r); }
    translate([v3_face_x - 1, so_sl_by, v3_guide_z0 - 2*r]) cube([r + 2, clamp_width/2 - so_cr_top - so_sl_by, top_face_z]);   // bore edge to the face's corner
  }
module so_sleeves() {
  for (m=[0,1]) mirror([m,0,0]) {
    hull() {
      translate([so_sl_in, -so_sl_by, v3_guide_z0]) cube([so_sl_bx - so_sl_in, 2*so_sl_by, 0.001]);
      translate([0,0,v3_guide_z0 + so_sl_c]) linear_extrude(top_face_z - v3_guide_z0 - so_sl_c) so_sl2d();
    }
    for (n=[0,1]) mirror([0,n,0]) so_sl_fillet();
  }
  translate([0,0,v3_guide_z0 + so_sl_c]) linear_extrude(top_face_z - v3_guide_z0 - so_sl_c)
    offset(r=-smooth_r) offset(delta=smooth_r) union() { polygon(so_pts(top_face_z)); for (m=[0,1]) mirror([m,0]) so_sl2d(); }
}
so_on = (electrode_mount=="vstay3" && smooth_outside && pieces==1);
assert(!so_on || so_sf <= 1.0001, str("smooth funnel steeper than 45deg needs more height: slope ", so_sf));
assert(!so_on || so_Dl*so_Dl/(6*so_El) >= smooth_r - 1e-6, "port lid: its join into the neck is tighter than smooth_r");
if (so_on) echo(str("smooth outside: funnel join radius ", so_Rf, " (slope ", so_sf, "), shoulder join ", so_guide ? "none (lead guide)" : smooth_r,
  ", lid ", so_Dl, " mm deep (join radius ", so_Dl*so_Dl/(6*so_El), "), ", len(so_knots_f) - 1 + len(so_kn_up) - 1, " loft segments"));
// V-stay column: the top-stop rounded rectangle runs the FULL column height (vertical walls only),
// giving a flat face each side for the three screws and a stiff spine between the electrodes
module column_vstay() color(color_column) difference() {
  union() {
    translate([0,0,cap_height]) racetrack(column_height, rod_column_radius);
    translate([0,0,cap_height]) linear_extrude(column_height) clampband2d();
    if (pieces==2) for (s=[-1,1]) translate([0,s*peg_offset,cap_height]) rotate([180,0,0]) cylinder(d=peg_diameter, h=peg_height);
  }
  vstay_cuts(cap_height-epsilon);
}
// V-stay 2 column: AEP0.2's neck (racetrack, now rounded out over the bar channels) and 8 mm top band
module column_vstay2() color(color_column) difference() {
  union() {
    translate([0,0,cap_height]) linear_extrude(column_height) rt_outline2d();
    translate([0,0,top_face_z-clamp_height]) linear_extrude(clamp_height) clampband2d_v2();
    if (pieces==2) for (s=[-1,1]) translate([0,s*peg_offset,cap_height]) rotate([180,0,0]) cylinder(d=peg_diameter, h=peg_height);
  }
  vstay2_cuts(cap_height-epsilon);
}
module column_clamp() color(color_column) difference() {
  union() {
    translate([0,0,cap_height]) racetrack(column_height, rod_column_radius);
    translate([0,0,top_face_z-clamp_height]) linear_extrude(clamp_height) clampband2d();   // single rounded-rect top
    if (pieces==2) for (s=[-1,1]) translate([0,s*peg_offset,cap_height]) rotate([180,0,0]) cylinder(d=peg_diameter, h=peg_height);  // pegs (2-piece only)
  }
  for (s=[-1,1]) translate([s*rod_offset,0,cap_height-epsilon]) cylinder(d=column_bore, h=column_height+2*epsilon);  // journal bores
  for (m=[0,1]) mirror([m,0,0]) {
    // bolt clearance: teardrop from the outer face in to pinch the wire on the rod
    translate([rod_offset+rod_diameter/2-0.4, 0, bolt_axis_z]) teardrop_x(m3bolt_clearance, clamp_outer_x-(rod_offset+rod_diameter/2)+0.9);
    // captive nut: pocket opens at the band BOTTOM (down-in-use = up-in-print, no bridge);
    // width = across-flats so it can't rotate; inner+outer walls trap it along the bolt
    translate([nut_pocket_x0, -nut_across_flats/2, top_face_z-clamp_height-epsilon]) cube([nut_thickness, nut_across_flats, (bolt_axis_z+nut_across_corners/2)-(top_face_z-clamp_height)+epsilon]);
    // wire guide slot, top face down to the bolt
    translate([rod_offset+rod_diameter/2-0.4, -0.9, bolt_axis_z]) cube([1.5,1.8, top_face_z-bolt_axis_z+epsilon]);
  }
}

module vessel() color(color_vessel) translate([0,0,-38]) difference() {   // neck bore modelled so
  cylinder(d=cap_outer_diameter-2*wall_thickness-1.2, h=38+gasket_z+epsilon);                    // section view shows the
  translate([0,0,2]) cylinder(d=neck_inner_diameter, h=38+gasket_z);                 // through-neck clearance
}
module rods() color(color_steel) for(s=[-1,1]) translate([s*rod_offset,0,top_face_z-rod_length]) cylinder(d=electrode_diameter,h=rod_length);

// ===== 1-piece construction =====
// Uses the REAL cap (set port_style="open") so the thread, gasket seat and
// gasket-holding structure stay.
// The connector is now a SOLID funnel covering the FULL circumference: it runs
// from the cap outline (incl. the poka-yoke) all the way down to the racetrack.
// Every layer is a ring no bigger than the one below it (<=45deg overhang), so
// NOTHING starts in mid-air - both sides and front/rear all land on the
// racetrack. funnel_height is taller than the cap overhang so the slope is steeper
// than 45deg everywhere (i.e. the connection starts lower down the print).
// funnel_height (above, with the potting numbers that use it)
join_z   = cap_height + funnel_height;
module rt_outline2d() hull() {
  for(s=[-1,1]) translate([s*rod_offset,0]) circle(r=rod_column_radius, $fn=48);
  if (electrode_mount=="vstay2") for(s=[-1,1]) translate([s*bar_x,0]) circle(r=v2_lobe_r, $fn=48);   // round the bar channels
}

// the cap's port openings (matches cap()'s port_style) - used to bore straight up
module ports2d() {
  if (port_style=="ports")
    { port_holes2d(); openings2d(); }
  else
    offset(r=window_corner_radius) offset(r=-window_corner_radius) difference() {
      circle(r=open_window_radius, $fn=140);
      square([2*cap_outer_diameter, 2*divider_half_width], center=true);
    }
}

// the funnel: smooth (vstay3, smooth_outside) or the plain hull, cap rim (+poka-yoke) -> racetrack, clipped to the
// cap/poka-yoke footprint extruded straight up, so the hull can't bulge out past the flange join
module holder_funnel() if (so_on) so_funnel(); else intersection() {
  hull() {
    translate([0,0,cap_height-0.05]) linear_extrude(0.1) body2d();
    translate([0,0,join_z])     linear_extrude(0.1) rt_outline2d();
  }
  translate([0,0,cap_height]) linear_extrude(join_z-cap_height+1) body2d();
}
// (2) of holder1: the gasket-access openings
module holder_window_cuts() {
  if (port_style=="ports") {
    if (opening_style=="fan") opening_fan();
    else opening_bore_tilted();
  } else translate([0,0,cap_height-top_thickness-epsilon]) linear_extrude(top_face_z-(cap_height-top_thickness)+5) ports2d();
}
module holder1() {
  difference() {
    union() {
      difference() {
        union() {
          cap();                                      // real cap (thread + open spine + gasket)
          // solid funnel: cap rim (+poka-yoke) -> racetrack, then clipped to the cap/poka-yoke
          // footprint extruded straight up, so the hull can't bulge out past the flange join
          // (removes the overhang above where the poka-yoke meets the round cap).
          color(color_column) holder_funnel();
        }
        // (1) the big 45deg V-wedge across the cap (wedge=="max" only), on top of the
        // prow cuts: apex line on the CAP SURFACE (x=0, z=cap_height), faces rising
        // up-and-out at 45deg, 5mm central spine left uncut.
        // openings=1 -> front only; openings=2 -> front+rear.
        if (wedge=="max" && openings > 0)
          difference() {
            rotate([90,0,0]) linear_extrude(height=cap_outer_diameter*3, center=true)
              polygon([[0,cap_height],[60,cap_height+60],[60,300],[-60,300],[-60,cap_height+60]]);
            translate([-cap_outer_diameter, -2.5, -50]) cube([2*cap_outer_diameter, 5, 400]);              // the 5mm spine stays
            if (openings < 2)                                                       // 1 opening -> keep the rear solid
              translate([-cap_outer_diameter, -cap_outer_diameter-2.5, -50]) cube([2*cap_outer_diameter, cap_outer_diameter, 400]);
          }
        // (2) gasket-access openings - flared or tilted per opening_style (open window in
        // "open" style) - cut HERE, before the column is unioned in, so they never carve it
        holder_window_cuts();
      }
      column();                                       // re-added whole: untouched by the wedge/openings
      color(color_column) guides_topstop();                 // added after the wedge cuts so the front ones survive
    }
    // (3) tube channels: full circles cut through EVERYTHING they cross (funnel, column
    // wall, clamp band, guides) so the bore stays round all the way down
    translate([0,0,cap_height-top_thickness-epsilon]) linear_extrude(top_face_z-(cap_height-top_thickness)+5) port_holes2d();
    // (4) keep the rod path clear: the funnel/spine fills the bore line, so
    // bore the two rod holes straight through it (ramp/spine only OUTSIDE the bores;
    // +0.02 so this never coincides exactly with the column's own journal bores)
    // V-stay: the round bore only through the cap top; above the septum the V cavities take over
    if (electrode_mount=="vstay") {
      for (s=[-1,1]) translate([s*rod_offset,0,-epsilon]) cylinder(d=column_bore+0.02, h=cap_height+2*epsilon, $fn=48);
      vstay_cuts(ceiling_z-epsilon);
    } else if (electrode_mount=="vstay2") {
      for (s=[-1,1]) translate([s*rod_offset,0,-epsilon]) cylinder(d=column_bore+0.02, h=cap_height+2*epsilon, $fn=48);
      vstay2_cuts(v2_cavity_z0);
    } else if (electrode_mount=="vstay3") {
      for (s=[-1,1]) translate([s*rod_offset,0,-epsilon]) cylinder(d=column_bore+0.02, h=cap_height+2*epsilon, $fn=48);
      vstay3_cuts(v3_cut_z0);
    } else
      for (s=[-1,1]) translate([s*rod_offset,0,-epsilon]) cylinder(d=column_bore+0.02, h=top_face_z+5, $fn=48);
    potting_cuts();
  }
}

// ---- assembly / views ----------------------------------------------
explode = (view=="exploded") ? 1 : 0;

module holder() {
  if (pieces==1) holder1();                // open-neck single piece
  else { cap(); translate([0,0,explode*42]) column(); }
}

module assembly() {
  if (show_bought_parts) {
    translate([0,0,-explode*38]) vessel();
    if (septum_seal) translate([0,0,-explode*17]) gasket();   // no gasket in oring mode
    translate([0,0,explode*18]) rods();
    bought_parts();
  }
  holder();
}
// The parts that are not printed, as simple shapes (show_bought_parts). Render scene with real-looking parts: Vial Cap render.scad.
color_bought_red = [0.80,0.10,0.10]; color_bought_black = [0.13,0.13,0.15]; color_brass = [0.80,0.68,0.40];
module bought_parts() {
  // 16 G needles (1.65 mm) through the ports, 75 mm, with a luer hub on top
  translate([0,0,explode*60]) for (p=guide_pts()) translate([p[0],p[1],top_face_z+12-75]) {
    color(color_steel) cylinder(d=1.65, h=75, $fn=16);
    color([0.55,0.65,0.25]) translate([0,0,75]) cylinder(d1=4, d2=5.5, h=12, $fn=24);
  }
  if (electrode_mount=="vstay3") for (m=[0,1]) mirror([m,0,0]) translate([0,0,v3_screw_z]) {
    // square nut in its slot, slid in from the rear
    color(color_steel) translate([v3_nut_x1 - square_nut_t - 0.02, -explode*20, -square_nut_af/2])
      difference() { translate([0,-square_nut_af/2,0]) cube([square_nut_t, square_nut_af, square_nut_af]); translate([-1,0,square_nut_af/2]) rotate([0,90,0]) cylinder(d=3, h=4, $fn=16); }
    tip = rod_offset + electrode_diameter/2;
    translate([explode*20,0,0]) if (v3_pjp) {
      g = pjp_gap(electrode_diameter);
      color(color_brass) translate([tip,0,0]) rotate([0,90,0]) cylinder(d=3, h=v3_face_x + g - tip, $fn=16);         // M3 stud
      color(m==0 ? color_bought_black : color_bought_red) translate([v3_face_x + g,0,0]) rotate([0,90,0]) {      // red on the anode (-X)
        cylinder(d=pjp_body_d, h=pjp_len - pjp_head_h, $fn=40);
        translate([0,0,pjp_len - pjp_head_h]) cylinder(d=pjp_head_d, h=pjp_head_h, $fn=40);
      }
    } else {
      g = v3_gap(electrode_diameter);
      color(color_steel) translate([tip,0,0]) rotate([0,90,0]) cylinder(d=3, h=v3_face_x + g - tip, $fn=16);         // M3 shank
      color(color_steel) translate([v3_face_x + g,0,0]) rotate([0,90,0]) cylinder(d=12, h=4.5, $fn=40);            // DIN 464 head
      color(color_steel) translate([v3_face_x - v3_pocket_depth,0,0]) rotate([0,90,0]) cylinder(d=v3_washer_od, h=v3_flat_t + v3_spring_t, $fn=32);   // washers
      color(m==0 ? color_bought_black : color_bought_red) translate([v3_face_x + g - v3_spade_t,0,0]) rotate([0,90,0]) {
        linear_extrude(v3_spade_t) difference() {                                                                   // tongue
          union() { circle(d=v3_spade_w, $fn=32); translate([-12,-v3_spade_w/2]) square([12, v3_spade_w]); }
          if (connector!="ring") hull() { circle(d=v3_spade_slot, $fn=24); translate([10,0]) circle(d=v3_spade_slot, $fn=24); }
          else circle(d=v3_spade_slot, $fn=24);
        }
        translate([-12,0,v3_spade_t/2]) rotate([0,-90,0]) cylinder(d=4.6, h=9, $fn=24);                              // insulated barrel, wire up
      }
    }
  }
}

if (view=="none") {}                     // included by another file: it draws its own scene
else if (part=="cap") cap();
else if (part=="column") translate([0,0,-cap_height]) column();
else if (part=="gasket") translate([0,0,-gasket_z]) gasket();
else if (view=="section") difference(){ assembly(); translate([-200,0,-200]) cube([400,200,400]); }
else if (view=="print") {
  if (pieces==1) translate([0,0,top_face_z]) rotate([180,0,0]) holder();   // whole holder, flush face on bed
  else {
    translate([-18,0,cap_height]) rotate([180,0,0]) cap();                 // closed-top on bed
    translate([ 20,0,top_face_z]) rotate([180,0,0]) column();              // flush-face on bed, pegs up
  }
} else assembly();
