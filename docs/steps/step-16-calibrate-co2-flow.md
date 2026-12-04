---
id: step-16-calibrate-co2-flow
order: 16
title: "Calibrate CO₂ flow"
guide: [aep]
parts:
  - {component: co2-needle-valve, qty: 1, cat: prev}
tools:
  - {component: phone-stopwatch, qty: 1}
checks_draft: true
checks:
  - id: target-flow
    question: "How does the measured flow rate compare with your target?"
    options:
      - {label: "On target, within your tolerance", correct: true}
      - {label: "Above target, beyond your tolerance", fix: "Close the needle valve a little (clockwise), and repeat the measurement until it matches."}
      - {label: "Below target, beyond your tolerance", fix: "Open the needle valve a little (anti-clockwise), and repeat the measurement until it matches."}
help:
  - {problem: "Not sure which way to turn the needle valve", fix: "Clockwise closes it and lowers the flow; anti-clockwise opens it. Repeat the measurement after each adjustment."}
  - {problem: "The regulator no longer reads 1 bar", fix: "Set it back to 1 bar as in [Set up the CO₂ flow test](step-15-set-up-co2-flow-test.md), then measure again."}
---

<!-- from video: session-21 0:45:37-0:47:14 - this calibration was described, not performed (no scales in the room) -->

The regulator was checked at 1 bar in [Set up the CO₂ flow test](step-15-set-up-co2-flow-test.md).

1. Pick a volume mark on the measuring cylinder. A full large cylinder should give the most accurate flow rate, but only if it fills in under 10 minutes; if not, use a lower mark.
2. Start a new **10 min Continuous Sparge**, so the gas keeps flowing while we measure.
3. Record how long the CO₂ takes to fill the measuring cylinder.
4. Calculate the flow rate.
5. Adjust the needle valve, then check the pressure is still 1 bar and repeat until you hit your target.
6. Turn **10 min Continuous Sparge** off, and stop the job.
7. Then take the cap off the second gas outlet, and the tubing off the first. Both gas outlets must be open, through their vent filters, before a run.
