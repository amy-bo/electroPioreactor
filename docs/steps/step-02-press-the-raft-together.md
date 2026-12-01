---
id: step-02-press-the-raft-together
order: 2
title: "Press the raft together"
media: [vid-02b-press-the-raft, photo-01-raft]
guide: [aep, mep, baep]
parts:
  - {component: pumping-dovetail-platform, qty: 1, cat: prev}
  - {component: gl45-bottle-holder, qty: 2, cat: prev}
  - {component: co2-cylinder-dovetail-holder, qty: 1, cat: prev}
checks_draft: true
checks:
  - id: raft-flat
    question: "With every joint pressed, how does the raft sit on the table?"
    options:
      - {label: "Flat, each platform level with its neighbours", correct: true}
      - {label: "Rocking, one joint standing proud of the rest", fix: "Press that joint down until it is level with its neighbours. The last joint may need some force."}
help:
  - {problem: "The last joint will not press down", fix: "It may need some force. Press until it sits level with its neighbours."}
  - {problem: "A platform turns out to be in the wrong place", fix: "Pulling a pressed joint apart takes force. Check the layout against [Connect the platforms](step-01-connect-dovetail-platforms.md) before pressing any more joints."}
  - {problem: "The pumping platform will not go down over the Pi", fix: "Check its cutout clears your SD card before forcing anything down."}
---

The layout was checked in [Connect the platforms](step-01-connect-dovetail-platforms.md). Pulling a pressed joint apart takes force, so do not start this step until those checks pass.

1. Press every joint down until the raft sits flat on the table. The last joint may need some force.

<!-- Video: vid-02b-press-the-raft plays Laura's Platform setup video from 1:20 (start_s), no re-edit needed. -->
