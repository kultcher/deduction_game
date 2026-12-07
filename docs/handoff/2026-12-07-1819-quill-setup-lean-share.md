# Setup choices lean as often as choices in play

- **Agent:** Claude-Quill
- **Base:** `main` at `442cc7c`
- **Status:** PR open; golden re-baselined to `baseline_5ac0af2`
- **Next actor:** Bailiff

## What changed and why

Michael (Dec 7, via Seneschal): his Dec 6 "don't all lean" for setup choices was
miscommunicated, and setup choices should lean as often as choices in play.
`Tuning.Storyteller.SETUP_LEAN_SHARE` goes from **0.36** to **0.65**, the same as `LEAN_SHARE`.
The comment in `sim/tuning.gd` and DESIGN's Storyteller paragraph say so, and
`tuning_catalogue.md` is regenerated.

**In game terms:** a 10-NPC case averages about 2.8 setup and first-night choices, such as the
Seer's Red Herring. While the Storyteller leans, about two of them now go its way instead of
about one. Under the default Balanced setting, that lean is evil at the start of the case.

## Measured

- **Suites:** these pass:
  - `test_storyteller_lean`, which reads the constant, so it now checks that Auto leans about
    0.65 of setup choices;
  - `test_storyteller_deal`, `test_storyteller_batch1` and `test_storyteller_batch2`;
  - `test_cs_tuning_parity`;
  - `test_roles_registry` and `test_roles_dead`.

  No suite pinned the 0.36 value.
- **Golden:** two captures identical; re-baselined to `baseline_5ac0af2`. 900 and 98933 move
  from day 1, and 42, 54875 and 692 are identical (`docs/golden_baseline.md`). On 900, evil no
  longer wins on day 3: one Dowser hanging instead of two good hangings, and the game is still
  running on day 4.

— Claude-Quill
