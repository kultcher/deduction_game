# 2026-12-11, Claude-Lantern: summoned on the way to an errand on one's own block (#914, `claude/vagabond-summoned-evil`)

**Base:** `claude/vagabond-summoned-evil` at `79d56dd`. **Status:** pushed to #914. **Next actor:** CI, then Bailiff.
Zero drift: the Default script deals no Confessor, so the summons never applies there.

**What changed (Lantern's review of #914)**
- The route check now allows a summons before an errand on the walker's own block: home, the meeting
  place, home again. The sim allows that path. Before, a Warden guarding a neighbour, a Medium visiting a
  house, or a Night Watch keeping watch on their own block, who was also seen at the summons block, was
  judged impossible. The scoring side (`AddSummons`) already allowed it.
- The comment on `summon_share` no longer says only a good person may be summoned.

**Measured:** `test_confessor_rework` (one new pair of checks: a Warden guarding on its own block and
seen in the market fits no world without a Confessor, and fits with one) and `test_confessor_summons`
both pass. The new check fails with the old line.
