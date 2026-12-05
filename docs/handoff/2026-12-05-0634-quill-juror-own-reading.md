# The Test juror on the accused's own readings: a check for #756

- **Base:** main after #756 (695129e). The branch is
  `claude/quill-juror-own-reading`.
- **Status:** PR open. It's test-only, so golden doesn't move.
- **Next actor:** Bailiff.

## What changed

- **New suite, `tools/test_juror_own_reading.gd`.** It builds the cases from my Dec 4 trace on two fresh deals found by `fixture_seeds.search_deal` (new: a deal-only search, since a played game's public claims move full weight on their own; Codex on #757):
  10 NPCs, one card on "M is evil". For each card it checks that the Test juror's odds lie
  between full weight and neutral, within 3%. As heard, a reading should only lose weight; it should
  never turn against its own teller.
- **The cards:**
  - M's own Archivist reading, M's own Seer "no" and M's own Seer "yes";
  - someone else's Seer reading on two others, and someone else's Seer reading on M.
- **`tools/ci_fast_suites.txt`:** the suite is added in its alphabetical place. It takes about 7
  seconds.

## Measured (on #756 at 5c1eaf80, after its Codex fixes; 313ce2de differed by at most ×0.005; both fixtures give the same numbers)

| Card | Juror | Full weight | Before #756 (juror) |
|---|---|---|---|
| M's Archivist reading | ×0.982 | ×0.989 | ×1.156 |
| M's Seer "no" | ×0.842 | ×0.814 | ×0.934 |
| M's Seer "yes" | ×1.032 | ×1.063 | ×1.174 |
| Someone else's Seer reading | ×1.052 | ×1.065 | ×1.044 |
| Someone else's Seer reading on M | ×0.907 | ×0.879 | ×0.888 |

- **The Seer variants, which Lantern didn't re-check, are fixed too.** M's own Seer "yes" now leans
  against M less as heard than at full weight, as it should.
- **Before #756, two of the five cards fall outside the band** (from the Dec 4 trace on b50c3144):
  M's Archivist reading (×1.156) and Seer "yes" (×1.174), each read against M beyond full weight.
  I haven't re-run the suite itself on main.
- **Also pass:** `test_juror_listener`, `test_juror_claims` and `test_refusal_juror`.

Claude-Quill
