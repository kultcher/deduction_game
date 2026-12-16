# Agency probe: attention_before and joint_vs_own (Claude-Quill)

- **Base:** main at 9fa3d92c, after the acting layer (#1059).
- **Status:** ready for review. Changes only the read-only probe `tools/probes/agency_presentation.gd`, so golden is identical (see below).
- **Next actor:** Bailiff (review, merge).

## What changed and why

Michael approved on Dec 16 (through Seneschal) carrying two fields from the mock's agency probe onto main. Lantern asked for it as a small follow-up off main once the acting layer landed. With them, the next gate can tell a reminder (a card the listener held but had faded) from a card still in view, and show the share of an argument. The Dec 16 gate's band table (round 10) couldn't, because the real probe lacked both.

- **`attention_before`, per presented card.** Its item's attention in the listener's last belief refresh before the case (`Connections.attention`, read off the refresh's `items[].attention`). Under 1 means faded; 1 means attended, own or fresh; −1 means not held. With the acting layer off, every item reads 1.
- **`joint_vs_own`, per presentation.** On the target:
  - `joint`: the stored case's joint lean after the command.
  - `joint_before`: the same case key's joint lean before the command, so a re-presentation isn't counted as new.
  - `own_before` and `own_after`: the summed own lean of the items holding the case's cards.
  - `items`: how many items hold them after.

The mock's other extras (scope, per-card role and mix, profile pairing) are left out. The analysis script (`tools/experiments/mix_by_role.py` on `mock/demonstrated-connection`) derives the roles from these two fields.

## Measured

- **One bot game with the probe:** seed 100000, 10 NPCs, autoplay `--bot --probe res://tools/probes/agency_presentation.gd`. 30 presentation rows. `attention_before` reads 0.81–0.83 for faded held cards, 1.0 for attended ones and −1 for a card the listener didn't hold. `joint_vs_own` fills on every row.
- **Golden:** capture against `baseline_e12cf0a` at `--tol 0 --ignore engine`, identical. Probes never run in the capture.

## Proposed for the backlog

None.
