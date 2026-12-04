---
id: step-13-admit-co2
order: 13
media: [vid-08b-admit-co2]
title: "Admit CO₂"
guide: [aep]
parts:
  - {component: co2-regulator, qty: 1, cat: prev}
  - {component: co2-needle-valve, qty: 1, cat: prev}
  - {component: polyurethane-co2-tube, qty: 1, cat: part}
  - {component: hydrophobic-vent-filter, qty: 1, cat: prev}
  - {component: barb-1-8-to-male-luer-lock, qty: 1, cat: part}
  - {component: anode-feed-tube, qty: 1, cat: prev}
  - {component: solenoid-valve, qty: 1, cat: prev}
  - {component: solenoid-wiring, qty: 1, cat: part}
  - {component: mmo-anode, qty: 1, cat: prev}
  - {component: crimp-connector, qty: 2, cat: part}
  - {component: crimp-housing, qty: 1, cat: part}
tools:
  - {component: pliers-wrench, qty: 2}
  - {component: cryogenic-gloves, qty: 1}
  - {component: eye-face-protection, qty: 1}
  - {component: lab-coat, qty: 1}
  - {component: needle-nose-pliers, qty: 1}
safety: |
  Keep all PPE on, including cryogenic gloves: if the adapter leaks you tighten the cylinder joint further, under pressure.
  Keep the solenoid manual override closed (horizontal line pointing at 0 on the front of the solenoid).
checks_draft: true
checks:
  - id: gas-tight
    question: "With CO₂ admitted, where can you hear or feel gas escaping?"
    options:
      - {label: "Nowhere along the train", correct: true}
      - {label: "At a threaded joint of the solenoid or needle valve", fix: "Every threaded joint without an o-ring seat needs Loctite 577. It fixtures in 10 to 60 minutes at 22 °C and reaches full pressure rating after 24 hours."}
      - {label: "Where the 4 mm tube meets a barb or ferrule", fix: "Soften the tube end in hot water and reseat it. The 1/8\" barb must grip the 4 mm tube, or the joint leaks under pressure."}
      - {label: "Round the blanking plug in the solenoid", fix: "It seals on its o-ring, not on sealant. Check the o-ring is present, and tighten with the 5 mm hex key."}
      - {label: "At the adapter on the cylinder", fix: "Tighten the adapter further with the large pliers wrench, holding the cylinder valve's flats with the small one. Keep the cryogenic gloves on."}
  - id: pwm4
    question: "Which PWM channel is the solenoid connector plugged into?"
    options:
      - {label: "PWM 4", correct: true}
      - {label: "PWM 3", fix: "Move it to PWM channel 4: the plugin maps that channel to the relay. PWM 3 is the product pump's."}
      - {label: "PWM 2", fix: "Move it to PWM channel 4: the plugin maps that channel to the relay. PWM 2 is the media pump's."}
help:
  - {problem: "The adapter leaks when the pin opens", fix: "Tighten the adapter further with the large pliers wrench, holding the cylinder valve's flats with the small one. Keep the cryogenic gloves on."}
  - {problem: "The 4 mm tube will not go onto the needle valve or the barb", fix: "Dip the tube end in hot water, then push it fully on."}
  - {problem: "A hiss, not at the adapter", fix: "If you can't find it, you may want to try squirting a little soapy water on each joint until you find one that bubbles. A threaded joint needs thread sealant. A tube joint, soften the tube end in hot water and reseat it."}
  - {problem: "Gas escapes at a threaded joint", fix: "Every threaded joint without an o-ring seat needs Loctite 577. It fixtures in 10 to 60 minutes at 22 °C and reaches full pressure rating after 24 hours."}
  - {problem: "Not sure which way round the solenoid wires go", fix: "Red (positive) on the solenoid's left screw terminal. In the crimp housing, clip facing away from you: black (or blue) on the left, red on the right."}
  - {problem: "The solenoid lead will not reach the PWM channels", fix: "Route it down behind the Pioreactor and through the pumps."}
---

The gas train was built and checked in [CO₂ gas train](step-12-co2-gas-train.md), with the pin backed off.

:::note[LabCrafter kits]
~Struck-through~ items are already done in a LabCrafter kit.
:::

1. Open the adapter's pin to admit CO₂. The cylinder gauge reads about 60 bar when full. If the adapter leaks, tighten the adapter further with the large pliers wrench, holding the cylinder valve's flats with the small one. <!-- from video: session-21 0:33:43-0:36:13 - the adapter leaked until tightened further -->
2. Screw the regulator in until its outlet gauge reads about 1 bar.
3. Remove the compression nut and ferrule from the top of the needle valve, thread the nut onto the 4 mm polyurethane CO₂ tube, and push the tube fully onto the needle valve (dip it in hot water if it will not go). Refit the ferrule, and screw the nut down.
4. Cut the tube just long enough to run over the regulator and down to the vial's CO₂ inlet (cut every other unit's tube to the same length), and push a 1/8" hose barb to male luer lock adapter into the free end (hot water if needed).
5. The vial's in the AEP with all three filters on, so now we connect the CO₂ line. The tube's male luer goes into the filter on the CO₂ inlet.
6. ~Wire the solenoid: connect the two-core cable to the solenoid's screw terminals, red (positive) on the left. Crimp a contact onto each free end and push both into a crimp housing: with its clip facing away from you, black (or blue) on the left and red on the right, as for the electrodes.~
7. Route the solenoid lead down behind the Pioreactor and through the pumps, and plug it into PWM channel 4.

<!-- VIDEO CUT: session-21 - this step starts where the pin is opened (about 0:33:43). -->

<details>
<summary>Notes</summary>

- CO₂ enters through the anode and leaves through its open base. The gas rises past the anode surface and clears oxygen bubbles from it, with no separate sparge tube. <!-- TODO: frit dispersion at the anode base is deferred to AEP0.3 | assignee: @Martin -->

</details>
