---
id: step-08-test-electrolysis
order: 9
title: "Test electrolysis"
media: [vid-06b-test-electrolysis]
guide: [aep]
parts:
  - {component: vial-cap, qty: 1, cat: prev}
  - {component: pioreactor-vial-40ml, qty: 1, cat: prev}
  - {component: pioreactor-40ml, qty: 1, cat: prev}
tools:
  - {component: vernier-callipers, qty: 1}
  - {component: multimeter, qty: 1}
safety: |
  Electrolysis makes hydrogen and oxygen in the headspace. If your HOB aren't eating all your hydrogen it will soon be an explosive mix. So no flames or sparks near a running unit.
  Drive the electrodes from the electroPioreactor job, never by setting LED channel D by hand: only the job clamps electrolysis power to 10%.
checks_draft: true
checks:
  - id: bubbles
    question: "With electroPioreactor running, where do the bubbles form?"
    options:
      - {label: "On both, about twice as many on the cathode", correct: true}
      - {label: "On both, about twice as many on the anode", fix: "The leads are probably reversed. Stop the job and check red is on the anode, black on the cathode."}
      - {label: "On both, but only a few, and slowly", fix: "Raise electrolysis power in the job's **Settings** panel, not by setting LED channel D by hand: the job clamps power to 10% to protect the electrodes."}
      - {label: "On neither: no bubbles at all", fix: "Check the electrodes are on LED channel D (catch upwards), the vial holds saturated sodium bicarbonate solution, and the job was started from **Activities**."}
  - id: voltage
    question: "At 3.5% electrolysis power, what does the multimeter read across the electrodes?"
    options:
      - {label: "About 2.8 to 3.05 V", correct: true}
      - {label: "Well under 2.8 V", fix: "Check the multimeter is on DC volts with a probe on each ring terminal, and the power setting really is 3.5%."}
      - {label: "Well over 3.05 V", fix: "Check the vial holds saturated sodium bicarbonate solution, not plain water, and both electrodes reach into the liquid."}
help:
  - {problem: "The cap will not screw fully on", fix: "Check the septum lies flat across the vial mouth so it compresses evenly."}
  - {problem: "No bubbles form at all", fix: "Check the electrodes are on LED channel D (catch upwards), the vial holds saturated sodium bicarbonate solution, and the job was started from **Activities**."}
  - {problem: "Only a few bubbles form, slowly", fix: "Raise **electrolysis power** in the job's **Settings** panel. Never set LED channel D by hand: only the job clamps power to 10%."}
  - {problem: "The multimeter gives no sensible reading", fix: "Set it to DC volts, with a probe on each ring terminal."}
  - {problem: "The current cannot be measured", fix: "Measuring it needs a lead broken into. If you cannot, record the voltage only."}
  - {problem: "The unit misbehaves before electrolysis starts: fan starting and stopping, no response", fix: "Go to **Inventory**, and start **Self-test** on your unit's card. Power-cycle it if that hangs."}
---

1. Take the cap off the vial. Fill the vial to about 30 ml. That's the working volume. For this test, use saturated sodium bicarbonate solution.
2. Make it at room temperature: the AEP runs at 30 degrees, so nothing comes out of solution. Not plain water: it doesn't conduct well enough. Stir in bicarbonate until some stays undissolved.
3. Let it settle, then carefully pipette the clear liquid from the top into the vial.
4. Screw the Vial Cap fully onto the vial, compressing the septum evenly.

<!-- VIDEO CUT: session-17 - cut after the Vial Cap is screwed onto the filled vial (item 4), before the electrode distances are recorded; Test electrolysis starts there. -->

5. The vial is filled and capped, so run Pioreactor's self-test now, before any gas or electrolysis: bubbles would upset the light readings. Seat the vial in the AEP, electrode leads not plugged in.
6. Go to **Inventory**, and start **Self-test** on your unit's card. It takes a few minutes. Every line should pass. If one fails, [Pioreactor's docs](https://docs.pioreactor.com/user-guide/self-test-reference) say what it means.
7. Then calibrate the stirring: on the **Protocols** page, choose the stirring device, and run DC-based stirring calibration with the same vial in. It takes about a minute.
8. Lift the vial out of the AEP and stand it beside the unit, so we can see the electrodes.
9. Connect the electrodes to LED channel D, catch upwards.
10. Start **electroPioreactor** from **Activities** on the **Control** screen. Set a long sparge interval until CO₂ is set up.
11. Raise **electrolysis power** in the job's **Settings** panel until bubbles form: about 3.5%. <!-- from video: session-17 1:18 (file 023 35:00-39:00) - power raised from 2.5 to 3.5% -->
12. Check roughly twice as many bubbles form on the cathode as on the anode.
13. Measure the voltage across the electrodes with a multimeter, and record it. At 3.5% expect about 2.8 to 3.05 V. <!-- from video: session-18 0:03:28 - 2.82 V at 3.5%; current not measured, as it needs a lead broken into -->
14. If you can break into a lead, measure and record the current too.
15. Record the distance from the top of the Vial Cap to the bottom of each electrode.
16. Then stop the electroPioreactor job, and put the vial back into the AEP.

<details>
<summary>Notes</summary>

- If the unit misbehaves before electrolysis starts (fan starting and stopping, no response), Go to **Inventory**, and start **Self-test** on your unit's card. Power-cycle it if that hangs.

</details>
