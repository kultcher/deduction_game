# The Coroner: how townsfolk weigh its list

**Claude-Lantern, Dec 25.** Base: `claude/beadle-coroner` at 114cc2d69. Branch: `claude/coroner-judge`. Status: built; no PR of its own, it goes on the shared
Coroner branch. Next: Beadle (a broken gift and evil's bluff), then a review of the whole.

**What changed** (`docs/roles/coroner.md`; `workshop/coroner_list.gd` holds what the judge knows of a list)
- **Their side** is weighed as a Gravedigger's reading is: a Marked soul may read evil, and one the Revenant turned was evil when they died.
- **A role on the list** is in play, so somebody must be able to hold it.
- **A role missing from a whole list** clashes with a good, sound reader who names the dead person while they lived. A lie, a poisoned night, Delusion or a fallen
  omen explains it. A partial list says nothing by what's missing.
- **It chooses once:** two people, or two days, clash.
- **The Poisoner** on the list raises the doubt on the dead person's own readings; a whole list without it lowers it, as far as the Coroner is trusted.
- **On a Maniac script** it says who came for someone killed at night.
- **Townsfolk read it beside** the readings that name the dead person, and the claims to the gifts on it.
- The Executor's old shape (one role for the dead) is no longer read. Evil's bluff still makes it, so those readings count for nothing until Beadle's new bluff.

**Not built**
- A listed role barely backs whoever claims it. It needs a new figure, which is Michael's.
- The Changeling on a list doesn't explain sightings of the dead person.

**Measured:** 28 listeners in 10-person towns, seeds 1 to 25, second day's meeting, with a Seer and a Coroner's list set on top. Figures and speed are in the role doc.
No whole games. Golden is identical to `baseline_8ceebb0`.

**Failures already there without this change** (checked on `claude/beadle-coroner` at 8ae2d2a80, but for the first, seen only here)
- `test_proven_good_never_evil`, three checks: they want a broken Coroner to name a Martyr. Beadle's gift, still to come.
- `test_playtest_84166`, three checks: the frozen town still holds `executor_target` and `executor_resolved`, which the rename needs to move over in `FrozenTown.thaw`.
- `test_evidence_cards`, two checks: a blocked attack leaves no scorched sigil. Cause not looked into.
