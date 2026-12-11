# Vial Cap render

`viewer.template.html` is an interactive, self-contained 3D viewer for the vial cap assembly. `build-viewer.mjs` embeds one gzipped STL per material group into it, producing a single HTML file you can open or share.

On the Mac (needs OpenSCAD and BOSL2 installed; Node 18 or newer):

```
./export-parts.sh ./parts                       # one binary STL per component (parallel; fails loudly)
node build-viewer.mjs ./parts vial-cap.html     # optional 3rd arg: template path
```

STL files in `extra-parts/` (the Pioreactor XR optics boards, which are not in the OpenSCAD model) are embedded as well; the viewer places one at each photodiode position. The CO₂ line, luer fittings and gas filters are drawn by the viewer itself (`setupFittings` in the template).

`OPENSCAD=/path/to/binary` overrides the binary (the macOS app path is tried automatically if `openscad` is not on PATH). `JOBS=n` sets parallelism. `DEFINE='connector="banana"'` passes one `-D` setting to every export, and `COMPONENTS="..."` picks the parts.

### Connector viewers

`renders/connectors/` holds one viewer per connector, each with a Connector switch in its View menu that opens the next file (all four must sit side by side). `Vial Cap viewer supported-fork.html` is the default design. To rebuild, from `render/`:

```sh
common="cap septum cathode anode anode_ti needles hubs glass flea thermal_pad pcb pcb_copper pcb_parts led led_die led_legs pd pd_die pd_board beam nuts potting"
thumb="screws flatw_p flatw_n springw_p springw_n spade_p spade_n sbarrel_p sbarrel_n"
banana="pjp_red pjp_black pjp_studs plug_red plug_black plug_pins lead_red lead_black"
V="supported-fork|Vial Cap viewer supported-fork.html;banana|Vial Cap viewer banana.html;fork|Vial Cap viewer fork.html;ring|Vial Cap viewer ring.html"
for c in supported-fork banana fork ring; do
  x=$thumb; [ $c = banana ] && x=$banana
  DEFINE="connector=\"$c\"" COMPONENTS="$common $x" ./export-parts.sh /tmp/vp_$c
  VIEWER_VARIANTS="$V" VIEWER_VARIANT=$c node build-viewer.mjs /tmp/vp_$c "renders/connectors/Vial Cap viewer $c.html"
done
``` The build warns if the HTML exceeds 15 MB.

You can also open `../Vial Cap render.scad` directly in OpenSCAD and press F5 for a coloured preview.

## V-stay 2 viewer

`renders/Vial Cap V-stay 2 viewer.html` is a separate single-file viewer for the proposed V-stay 2 electrode mount: AEP0.2 as printed, V-stay 2, V-stay 2 potted and side by side; section cuts through the electrodes, the screws and the nut slot; see-through cap; take-apart animation; front, ¾, rear, top and side views. Hash parameters (`#design=v2&cut=h&view=top`, also `pos`, `xray`, `explode`, `needles`, `vial`, `ui=0`) open it in a given state, e.g. for a slide.

Sources are in `vstay2-viewer/`. To rebuild, from `Components/Vial Cap` on the `vial-cap-potted` branch:

```sh
OPENSCAD=/path/to/openscad render/vstay2-viewer/export-v2parts.sh /tmp/v2parts
cd render/vstay2-viewer && npm install && node build.mjs /tmp/v2parts "../renders/Vial Cap V-stay 2 viewer.html"
```
