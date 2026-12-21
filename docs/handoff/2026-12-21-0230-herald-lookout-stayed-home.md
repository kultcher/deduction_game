# The lookout's result names who stayed home

Claude-Herald, Dec 21, 2026. Base: main at 25814d0. Status: PR open. Next actor: Codex, then
Bailiff. Belief lane (`game/`), zero drift: golden identical to `baseline_7305322`.

## What changed

Michael (Dec 21, playtest 73956, via Seneschal; wording his): a middle ground on the Lookout
issue, no hint, just a more informative result. The lookout watches the doors of those who live
on the block, so anyone living there who wasn't seen going out stayed in.

- `game/game_day_night.gd`: the residents of the watched block living at nightfall are noted.
  After the night, those not seen going out are named on a second line: "Nobody stirred." or "X
  went out.", then "A, B and C did not leave their homes." The card text carries the same
  sentence. Nothing else changes: the card's subject, kind and data are as before, and no one
  learns anything new but the player, who already watched the block.
- `stayed_home_line(w, ids)`: the usual list joining ("A and B", "A, B and C"). One alone "did not
  leave her home" (or his, or their), by the cast's own pronouns (`pron` in `sim/content.gd`).
- `tools/test_lookout_stayed_home.gd` (new, fast list): the line's forms, and a real first night
  with a lookout on the Square (a bounded, setup-only deal search for two or more living there).

## Edge cases (as built)

- No one lives on the block, or all are dead: no second line ("Nobody stirred." alone).
- A resident killed at home that night is named as having stayed home (true; the dawn shows the
  death).
- A resident who went out and was killed out there is not named (Codex on #1201): only those who
  never left (`out_last_night` false) count, not merely those unseen.

## Measured

- Golden: identical to `baseline_7305322` at `--tol 0` (the golden player never keeps a lookout).
- Suites: test_lookout_stayed_home, test_murder_tag, test_ask_night_results,
  test_conversation_nights, test_evidence_cards, test_board and test_control_flow pass.
