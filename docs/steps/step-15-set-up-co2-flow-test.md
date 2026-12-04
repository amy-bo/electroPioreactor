---
id: step-15-set-up-co2-flow-test
order: 15
title: "Set up the CO₂ flow test"
guide: [aep]
parts:
  - {component: co2-regulator, qty: 1, cat: prev}
  - {component: luer-lock-cap, qty: 1, cat: prev}
  - {component: silicone-tubing, qty: 1, cat: prev}
checks_draft: true
checks:
  - id: one-bar
    question: "What does the regulator's outlet gauge read?"
    options:
      - {label: "About 1 bar", correct: true}
      - {label: "Well under 1 bar", fix: "Screw the regulator in until it reads 1 bar, before touching the needle valve."}
      - {label: "Well over 1 bar", fix: "Turn the regulator anti-clockwise until it reads 1 bar, before touching the needle valve."}
  - id: gas-at-vent
    question: "While sparging, where does the gas leave the vial?"
    options:
      - {label: "Only through the open outlet, into the measuring cylinder", correct: true}
      - {label: "Through both outlets: neither is capped", fix: "Cap one gas outlet with a luer lock cap, or the measuring cylinder catches only part of the flow."}
      - {label: "Nowhere: nothing leaves the open outlet", fix: "Check **10 min Continuous Sparge** is on and the needle valve is open."}
help:
  - {problem: "Not sure which way to turn the regulator", fix: "Screw it in to raise the outlet pressure; turn it anti-clockwise to lower it. Set 1 bar before touching the needle valve."}
  - {problem: "The measuring cylinder catches only part of the flow", fix: "Cap one gas outlet with a luer lock cap, so all the gas leaves through the other."}
  - {problem: "Nothing comes out of the open outlet", fix: "Check **10 min Continuous Sparge** is on and the needle valve is open."}
---

<!-- from video: session-21 0:45:37-0:47:14 - this calibration was described, not performed (no scales in the room) -->

Set up and check the test here; [Calibrate CO₂ flow](step-16-calibrate-co2-flow.md), next, measures and adjusts the flow. A wrong regulator pressure found after that would mean measuring again.

1. Set the regulator to 1 bar.
2. Cap one of the two gas outlets with a luer lock cap.
3. Run 1/16" tubing from the open gas outlet into a water bath, under a measuring cylinder full of water.
4. Start the job with electrolysis power at zero.
5. Turn on **10 min Continuous Sparge**, so the gas keeps flowing while the water takes up CO₂. It stops after 10 minutes, so set a timer and repeat if the pH is still falling.
6. Sparge until the water has taken up all the CO₂ it will. Check the pH has dropped and stabilised.

<!-- VIDEO CUT: session-21 - cut after the water has equilibrated (item 6), before the measuring cylinder is timed; Calibrate CO₂ flow starts there. -->
