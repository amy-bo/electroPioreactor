---
id: step-06-install-electropioreactor-plugin
order: 6
title: "Check the plugin"
guide: [aep]
checks_draft: true
checks:
  - id: in-activities
    question: "What does Pioreactors → your unit → Control → Activities show?"
    options:
      - {label: "A list that includes **electroPioreactor**", correct: true}
      - {label: "A list without **electroPioreactor**", fix: "Hard-refresh the page (Ctrl/Cmd+Shift+R). Card route: put the card back in your computer; `pioreactor/plugins/failed/` on `bootfs` holds the wheel and a log of what went wrong. Running unit: `pio plugins list` should show `pioreactor-electropioreactor-plugin`."}
      - {label: "Nothing: `<hostname>.local` will not load", fix: "While the unit runs its own access point, open http://10.42.0.1 or http://pioreactor.local instead."}
  - id: installer-done
    question: "How did the plugin install end?"
    options:
      - {label: "It finished, with no error shown", correct: true}
      - {label: "It stopped on `[PWM] 4 = 'waste'`", fix: "That is the stock Pioreactor default. Move any real waste pump to another channel, set PWM 4 to `relay` on the UI's **Configuration** page, then install again."}
      - {label: "The computer offered to reformat the card", fix: "Click **Ignore**. The computer cannot read the card's Linux partition; nothing needs formatting."}
  - id: clock-right
    question: "Compared with your computer's clock, what date and time does the unit show?"
    options:
      - {label: "The same date and time, to the minute", correct: true}
      - {label: "A different date, or a time minutes out", fix: "An offline unit has no time source. Set its clock from the computer with the `sudo date` command on this page."}
help:
  - {problem: "**electroPioreactor** is not under **Activities**", fix: "Hard-refresh the page (Ctrl/Cmd+Shift+R). Still missing: read the log in `pioreactor/plugins/failed/` on the card's `bootfs` drive, then install over SSH as in [the plugin README](https://github.com/amy-bo/pioreactor-electroPioreactor-plugin#over-ssh)."}
  - {problem: "`<hostname>.local` will not load", fix: "While the unit runs its own access point, open http://10.42.0.1 or http://pioreactor.local instead."}
  - {problem: "The computer offered to reformat the card", fix: "Click **Ignore**. The computer cannot read the card's Linux partition; nothing needs formatting."}
  - {problem: "The install stopped on `[PWM] 4 = 'waste'`", fix: "That is the stock Pioreactor default. Move any real waste pump to another channel, set PWM 4 to `relay` on the UI's **Configuration** page, then install again."}
  - {problem: "The unit's clock is wrong", fix: "An offline unit has no time source. Set its clock from the computer with the `sudo date` command in item 6."}
---

The plugin installed itself from the card. Check it now: [Test electrolysis](step-08-test-electrolysis.md) drives the electrodes through its job, whose 10% power clamp protects them.

1. Open the unit's web interface and hard-refresh (Ctrl/Cmd+Shift+R).
2. Go to **Pioreactors**, click **Control** on your unit's card, then **Activities**. **electroPioreactor** is listed.
3. Under **Plugins**, the precision temperature plugin should be installed.
4. Then open **Configuration** in the sidebar. Under photodiode channel, check it reads 1 REF, 2 90, 3 135 and 4 45. If 3 and 4 are blank, type in 135 and 45, and click **Save**.
5. If it is missing, put the card back in your computer and read the log in `pioreactor/plugins/failed/` on the bootfs drive. Then install over SSH, as in [the plugin README](https://github.com/amy-bo/pioreactor-electroPioreactor-plugin#over-ssh).
6. If the unit has no internet, set its clock from the computer, replacing `<hostname>` with the unit's hostname:

   ```bash
   ssh pioreactor@<hostname>.local "sudo date -u -s '$(date -u +'%Y-%m-%d %H:%M:%S')'"
   ```

   :::note
   With no internet the unit has no time source, so its clock is wrong, and so is every timestamp it records.
   :::

<details>
<summary>Check for updates</summary>

Software moves on, so here's where each piece comes from, how to check your version, and how to update it.

- Raspberry Pi Imager comes from [raspberrypi.com/software](https://www.raspberrypi.com/software). Check it's the latest version.
- On the AEP, open **Updates** in the sidebar. It shows the version you have installed, and the latest one. A red dot beside **Updates** means there's a newer release.
- If the unit has internet, choose **Update over internet**. Each update installs only the next release, so repeat it until you're on the latest. Do it between experiments.
- No internet? Download the release zip from Pioreactor's updating guide, and choose **Update from zip file**.
- **Plugins** in the sidebar lists what's installed: electroPioreactor and the precision temperature plugin. The latest [AEP card bundle](https://github.com/amy-bo/pioreactor-electroPioreactor-plugin/releases/latest/download/electroPioreactor-AEP-card-bundle.zip) holds both.
- To update them on a running unit, download the latest AEP card bundle, and install it over SSH with the two commands in [the plugin's README](https://github.com/amy-bo/pioreactor-electroPioreactor-plugin#over-ssh).
- The plugin needs Pioreactor 26.5.0 or later.

<!-- from training clip 4.6 Check for updates -->

</details>

<details>
<summary>What this plugin replaces</summary>

This is the AEP's own plugin, not a Pioreactor one. It replaces the AEP0.1.1 combination of `pioreactor-relay-plugin` and a hand-written experiment profile. One background job:

- drives electrolysis on LED D, continuously or cycling ON/OFF on a schedule you set;
- sparges CO₂ on the PWM 4 relay;
- pauses electrolysis during each sparge;
- pauses OD reading for the sparge plus a settle window, and, when electrolysis cycles, for each ON phase plus a settle window.

</details>

<details>
<summary>Internet over an ethernet cable</summary>

Plug a USB-C-to-ethernet adapter into the computer and run an ethernet cable to the Raspberry Pi 5. Turn on macOS **Internet Sharing** to that adapter ([Pioreactor's instructions](https://docs.pioreactor.com/user-guide/internet-sharing)). The unit then has internet through the computer, so `pio update`, the temperature plugin install and the clock work.

</details>
