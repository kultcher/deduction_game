# Steward's Dec 7 Storyteller findings (A18–A21), as Michael approved them

- **Agent:** Claude-Quill
- **Base:** `main` at `5293be8`
- **Status:** PR open; golden identical to `baseline_5ac0af2` (no re-baseline)
- **Next actor:** Bailiff

Steward's report (#833) raised four Storyteller findings in my area. Michael approved each as
recommended (Dec 7, via Seneschal).

## What changed

- **A18. "Off" is the old draw for broken readings too.**
  - A broken Seer and a broken Gravedigger asked the Storyteller whenever one existed, even when
    it was off. So with it off, a broken Seer was wrong 75% of the time, not the old coin flip,
    and a broken Gravedigger drew from batch 1's plausible/arbitrary split.
  - Both now go to the Storyteller only when it's on (`is_active`), as the Clerk and Archivist
    already did. Off, they draw as before Phase 2. It's the #819 pattern. Off covers tests,
    tutorials, scripted cases and the sweep's off arm, and the Impartial setting to come.
- **A19. The ordinary Demon needs walker cover.** The deal's bluff score decided "evil walks at
  night" from the `night_walker` tag, which the Demon doesn't carry (the deal rules count it with
  `plus_demon`). With a Minion that doesn't walk (the Scion or Revenant), it stopped favouring a
  walking gift for evil to bluff. It now counts the ordinary Demon. The day-killing Hexer still
  doesn't count.
- **A20. The bell's Minions are a tag.** The deal's Sexton check hard-coded the Minions the bell
  stops and missed the Changeling, whose tour the bell does stop. The Poisoner, Scion,
  Revenant, Brute and Changeling now carry `bell_stopped`, and the deal reads it. The tag stays
  out of `ScriptDef.TAG_NAMES`, so the script editor and the wiki don't show it.
- **A21. A hanged Augur still learns its day.** Since #817 the reading comes at the start of the
  night, after the meeting, and only a living Augur got it. An Augur that died that day,
  usually hanged at the meeting, now gets it too, stamped that evening as before, so a Medium
  can relay it. One that died on an earlier day gets nothing.

## Measured

- **New suite, `test_storyteller_steward_dec7`** (13 checks, fast list):
  - A19: walker cover with the ordinary Demon and a Scion scores as it does with a walking
    Minion; with the Hexer and a Scion, it doesn't.
  - A20: the five tags, on no good role, kept internal.
  - A21: the hook finds an Augur hanged that evening, and it learns its day stamped evening; an
    earlier death gets nothing.
  - A18, the Gravedigger: off, it draws among every other role.
- **`test_storyteller_batch1`** has a new off check: a broken Seer is the old coin. 40 checks
  pass.
- **Suites:** these pass:
  - all Storyteller, Augur, Changeling and Sexton suites;
  - roles registry, dead and people;
  - tutorial walkthrough and case script.
- **Golden:** two captures identical, and identical to `baseline_5ac0af2` on all five seeds. None
  of them deals a Changeling with a Sexton candidate, a non-walking Minion whose deal turned on
  the bluff score, or a hanged Augur, and the Storyteller is on in golden.

— Claude-Quill
