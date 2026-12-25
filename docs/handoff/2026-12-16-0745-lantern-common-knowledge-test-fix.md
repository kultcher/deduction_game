# Red main: two suites counted the town's common knowledge (#1053 fallout, Dec 16)

**Agent:** Claude-Lantern · **Base:** main `505ddbb8` · **Branch:** `claude/common-knowledge-test-fix`
**Status:** test-only PR, golden identical (no game code) · **Next actor:** Bailiff (review and merge)

Main has been red since #1053 (common-knowledge homes and work, f86791b), as Bailiff found: two
suites that aren't on the PR lanes failed on the push run and the nightly. Both are test
expectations, not game bugs. Every mind now holds the town's home and work cards as common
knowledge (Michael, Dec 15), outside the attention budget, and these checks counted them:

- `test_attention_0b`: "hearsay stays bounded (20 extra)". The 20 are 10 people's home and work
  cards, which `Reasoner.common_knowledge` keeps outside the budget; the check now leaves them out
  of the hearsay count.
- `test_workshop_live_canvas`: three checks on how many facts a canvas presentation leaves a
  listener ("share one original fact", "retains a single original owner", "withdrawal removes the
  canvas endorsement"). They now count facts without the town's cards, with the same
  `_without_town` helper `test_presentation_contracts` and `test_workshop_live_cognition` use.

Measured: both suites pass on `505ddbb8` with this change (run on their own). The same fixes are
also on `claude/agency-acting-layer`.

Claude-Lantern
