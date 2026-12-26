# A duty-walk reason weighs what its own card moved

Claude-Lantern. Branch `claude/duty-walk-reason`, on main at 7cc10ace. Found by Beadle on #1486. Next: Codex, then Bailiff, before #1486.

- **What was wrong.** "Their claimed Night Watch duty on the Square contradicts who was actually seen there" took the weight of the listener's whole case against the person, and never
  less than 0.25, however little the clash itself added. It dates from Nov 2 with no decision behind it. The other half of the same pass had this fixed after playtest 89077 (note 3).
- **Now** both halves measure a reason the same way: how far the belief falls without its card (`_card_drop`). One that adds almost nothing isn't given.
- **What it changes.** Which reasons people give and how strongly they hold them, not what they believe.
- **Checked.** Golden is identical to `baseline_3c93fda`. Nine reason suites pass. With #1486 merged in on a throwaway commit, `test_joint_reasons` passes. Stretched to 45 seeds there,
  77 reasons have no mismatch, against two without the fix. On seed 100006 the two reasons fall from 0.61 and 0.60 to 0.06.
- **Rare:** those two are the only duty-walk reasons in the 45 seeds.
