# Phase D · Own-gift doubt

**Base** main 6cf40d0. **Status** tests only, ready for review. **Next actor** CI and Codex, Quill and Lantern for coverage, then Bailiff. Independent of any pending gameplay changes.

## What changed and why

RFC F7 and C6. The two searches could each play up to 40 ten-person games through day four and selected on the verdict. Now each scenario takes the first sober Dowser before its first reading within 16 deals. A missing card, absent judgement or wrong verdict fails that deal.

- The threshold check supplies an unsorted result just below, at and above the trigger on a disposable NPC. It exercises the public accessor, including order and equality.
- Night Watch lists in the review example have no checkable holds verdict (workshop/own_gift_doubt.gd). A Dowser gets real readings for the same pair on three days. The actual Poisoner targets the reader only on night one, and the evil-leaning Storyteller gives the plausible wrong count. For 0,1,0 only day two should cross the trigger. For 1,1,1 every judgement should fall below its prior. Check all days against the held cards after a belief refresh.
- Three incompatible own counts would be impossible on the no-break script. In a temporary probe, stripping Poisoner after those counts erased the prior but still left 99.8% doubt. The judge has a residual own-reading error. Use a legal conflict for the script comparison. A trusted evil Seer bluff challenges the Dowser's zero. With poison possible the challenge raises doubt and agreement lowers it. Without Poisoner, Delusional, Ill-Omened or Marked the challenge leaves under 2% doubt.
- Passive incidence is a separate opt-in measurement. Run the same script with `-- --incidence` to report all 20 fixed games, including early endings and misses. The historical rate is approximate. Keep CI membership unchanged until the timing audit.

## Measured

Linux Godot 4.7.2 .NET. Five concurrent runs passed 30 checks each, median 7.58 s and slowest 7.66 s. On the first eligible deal the poisoned reading rose from 5% to 97.35% doubt. Both adjacent readings stayed at 2.66%. The Seer challenge produced 6.87%, agreement 3.75%, and the no-break challenge 0.88%.

The full checks also passed with the search start advanced by 3, 7 and 11. The Seer scenarios passed at 20 more starting points. Temporary faults changing the inclusive threshold to strict and weighing only the queried card caused one and five failures respectively. The no-break control stayed below 2% in both probes. No probes committed. No production changes or golden run.

The old suite passed 5 checks in 359.66 s on this machine. Compare CI runs separately. A one-game smoke test of the incidence loop reached day four with no hit and counted the miss (0/1). The full 20-game study was not run.

## #1025 review follow-up

The Seer now generates its requested-pair bluff for the dealt evil plan. The fixture stamps and marks the entry through Evil, updates the cover mind, and uses Social._deliver at 0.8 trust. Require both the Seer claim and the exact held report ID. Keep the night isolated here because a full night can rework a bluff to protect an earlier story or add unrelated sightings. Defer the refresh until both reports arrive. The separate repeated-count cases still resolve two complete nights and print the trigger margin.

The revised suite passed 33 checks in 12.49 s locally. With poison possible, the Seer challenge raised doubt from 5% to 6.56% and agreement lowered it to 3.65%. Without a legal break route the challenge left 0.84%. All three controls passed at five additional search starts (+3, +7, +11, +15, +20). Temporarily dropping delivery failed the role and ID checks in all three cases. Incidence scheduling remains a separate follow-up.
