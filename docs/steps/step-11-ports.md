---
id: step-11-ports
order: 8
media: [vid-07b-ports]
title: "Ports"
guide: [aep]
parts:
  - {component: needle-80mm-316, qty: 1, cat: part}
  - {component: needle-75mm-304, qty: 3, cat: part}
  - {component: male-to-male-luer-lock-adapter, qty: 2, cat: part}
  - {component: hydrophobic-vent-filter, qty: 2, cat: part}
  - {component: luer-lock-cap, qty: 1, cat: part}
  - {component: mmo-anode, qty: 1, cat: prev}
  - {component: stainless-steel-cathode, qty: 1, cat: prev}
  - {component: vial-cap, qty: 1, cat: prev}
  - {component: silicone-septum, qty: 1, cat: prev}
  - {component: pioreactor-vial-40ml, qty: 1, cat: prev}
tools:
  - {component: luer-syringe, qty: 1}
checks_draft: true
checks:
  - id: eight-ports
    question: "Which of the cap's eight ports have nothing through them?"
    options:
      - {label: "Inoculation and the spare", correct: true}
      - {label: "Inoculation only", fix: "A needle went into the spare port. Pull it out (the septum self-heals the needle track and keeps the port sealed) and put it through the port it belongs to."}
      - {label: "The spare only", fix: "A needle went into the inoculation port. Pull it out: the inoculation syringe goes straight through the septum there. Put the needle through the port it belongs to."}
      - {label: "Inoculation, the spare and a gas outlet", fix: "Push the second bent needle through as Gas Out – safety. Short of needles? Each Pioreactor ships with four, and the BoM adds one per unit: check **Count what you received** in **Before you start**, and use the **Missing something?** line under it."}
help:
  - {problem: "A needle flows less than the others", fix: "It still has silicone in it. Unscrew the cap and blow it clear with a syringe."}
  - {problem: "A bent gas needle cannot be checked by eye", fix: "Push air through it with a syringe at a steady pressure and compare its flow with a straight needle's."}
  - {problem: "The Media In needle shows corrosion", fix: "Swap it for the box's 85 mm 316 needle, kept as a spare."}
---

The cap has eight ports. The electrodes already fill two, this step puts needles through four, and the septum keeps the last two closed:

- Anode and CO₂ In (6 mm)
- Cathode (6 mm)
- Media In
- Media Out
- Gas Out
- Gas Out – safety
- Inoculation (the large port): a syringe goes straight through the septum, with no tube and no pinch slider. A 21 to 23 gauge needle balances septum life against quick transfer.
- Spare: left unpierced, so the septum seals it

Put needles through Media In, Media Out and the two gas outlets only. Media Out is the 80 mm 316 needle; Media In and the two gas outlets are the 75 mm 304 needles from the Pioreactor box. Keep the box's 85 mm 316 needle as a spare: if the 304 Media In needle shows corrosion or other problems, swap it for the 316 one. The spare port stays sealed until you need it.

1. Screw the cap onto the empty vial. Four needles go through the septum.
2. The long 80 mm stainless needle is Media Out. The vial's still empty, so push it well down for now. It sets the liquid level: we set it exactly once the pumps are calibrated. <!-- from video: session-21 0:01:07 - 80 mm 316 stainless for the outlet, 75 mm for the inlet; the needle-75mm-304 component lists 75 mm, 304 -->
3. Push a straight 75 mm needle (Media In) through the septum, stopping above the liquid level.
4. Push the two bent needles (Gas Out and Gas Out – safety) through the septum, above the liquid level. <!-- from video: session-21 0:11:35 - Bingqiao suggests the bent needles may stretch the septum unevenly -->
5. Unscrew the vial cap and blow any silicone plug out of each needle with a syringe. Pushing a needle through the septum can cut a plug of silicone into it.
6. Check every needle is clear: push air through each with a syringe at the same steady pressure and compare the flow. A needle that flows less than the others still has silicone in it: blow it clear again. Then screw the vial cap back on.

   :::tip
   Light visible through a straight needle means it is clear. You cannot see through the bent gas needles, so compare their flow with a straight one.
   :::
7. Fit a male-to-male luer adapter to each of the two gas outlet needles, so outlets are marked as outlets.
8. Fit the female ends of two 0.2 μm vent filters to the male-to-male adapters on the two gas outlets, and cap any unused luer lock with a luer lock cap.
