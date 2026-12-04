---
id: step-10-calibrate-pumps
order: 11
title: "Calibrate the pumps"
guide: [aep]
parts:
  - {component: peristaltic-pump, qty: 2, cat: prev}
  - {component: power-supply-12v, qty: 1, cat: prev}
  - {component: male-to-male-luer-lock-adapter, qty: 1, cat: part}
tools:
  - {component: analytical-balance, qty: 1}
  - {component: vernier-callipers, qty: 1}
checks_draft: true
checks:
  - id: pumps-calibrated
    question: "Which pumps have you calibrated?"
    options:
      - {label: "The media pump and the waste pump", correct: true}
      - {label: "The media pump, not the waste pump", fix: "Calibrate the waste (product) pump too."}
      - {label: "The waste pump, not the media pump", fix: "Calibrate the media pump too."}
  - id: four-needles
    question: "Where do the needle tips sit relative to the water?"
    options:
      - {label: "Media Out at the surface, all the others above it", correct: true}
      - {label: "Media In under the surface, the others above it", fix: "Pull Media In up above the water: only Media Out sits at the water level."}
      - {label: "A bent gas needle at or under the surface", fix: "Pull it up above the liquid level: only Media Out sits at the water level."}
  - id: thirty-ml
    question: "What does the vial hold while the pumps run?"
    options:
      - {label: "30 ml, holding steady", correct: true}
      - {label: "More than 30 ml", fix: "Push the Media Out needle a little further down, run the pumps and re-weigh until it holds 30 ml."}
      - {label: "Less than 30 ml", fix: "Pull the Media Out needle up a little, run the pumps and re-weigh until it holds 30 ml."}
  - id: immersion-recorded
    question: "What have you recorded for the electrodes in this step?"
    options:
      - {label: "Each insertion depth, after setting the standard immersion", correct: true}
      - {label: "Each insertion depth, before setting the standard immersion", fix: "Adjust them to the standard immersion depth, then record the new insertion depths."}
      - {label: "Nothing yet for either electrode", fix: "Measure the immersion depths, adjust them to the standard if needed, and record each insertion depth."}
help:
  - {problem: "Not sure where to start a pump calibration", fix: "On the **Protocols** page, choose your unit and the pump (`media_pump` or `waste_pump`), then **Run protocol** for **Duration-based pump calibration**."}
  - {problem: "The tubing is not full when the calibration starts", fix: "Put both tubing ends in the water container and prime the pump until the tubing is fully filled."}
  - {problem: "A pump was calibrated before the 12V supply went in", fix: "Plug the 12V supply in and calibrate that pump again."}
  - {problem: "The new calibration is not being used", fix: "Set it active from the **Calibrations** page."}
  - {problem: "The vial will not hold 30 ml", fix: "Move the Media Out needle up or down: it sets the level. Run the pumps and re-weigh after each move."}
---

1. Calibrate both pumps now, before their lines go on the vial. Put DI water in the media bottle. You calibrate with it, then use it to set the level. Each pump's outlet line goes into the beaker on the balance, not onto the vial yet. The product pump's inlet line goes into a container of water.
2. [Calibrate the pumps](https://docs.pioreactor.com/user-guide/hardware-calibrations#pump-calibration).
3. Then put the product pump's outlet line back on its bottle.
4. Empty out the bicarbonate, rinse the vial with DI water, and dry it.
5. Stand the dry, empty vial on the balance with its cap on, and tare it.
6. Take the cap off, add 30 g of DI water, put the cap back on.
7. Move the Media Out needle up or down until it is just exactly touching the surface of the 30ml you just added and no more.
8. Lock the media line onto Media In, and the product line onto Media Out through the male-to-male adapter.
9. Then run the pumps and check the vial stays at 30 g, while the pumps run.
10. Measure the electrode immersion depths, adjust them to the standard if needed, and record each insertion depth. <!-- TODO: the AEP0.2 standard depth is still to be measured on the first build (BoM open item 2.3) | assignee: @Martin -->
11. Check the Media Out needle is at the water level and every other needle is higher.
