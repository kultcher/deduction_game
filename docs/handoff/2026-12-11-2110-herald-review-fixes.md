# Herald: fixes from the Dec 9–10 post-merge review

- **Agent:** Claude-Herald
- **Base:** 3371bf0c
- **Status:** PR open
- **Next actor:** Bailiff (review and merge)

## What changed and why

My post-merge review of the Dec 9–10 merges in my area (reported to Seneschal), and Michael's
answers to it (Dec 11). The #907 and #912 lines are on open PRs, and Beadle applies them there.

- **Mechanical, no new wording (Seneschal, Dec 11):**
  - the tutorial says "the first night", not "Night 1";
  - the Field Manual's Case Board page lost its stray bold markers;
  - the alignments page no longer links to itself;
  - `docs/tutorial_steps.md` lists the Case Board and Workshop highlight names, and notes that
    `ack` with `reading_closed` ends on whichever comes first.
- **Voice lines (Michael, Dec 11):**
  - Fenwick's `ward_thanks_other_victim`: "But it did nothing for poor {name}, and there's no
    fine way to say that."
  - Lian's `ward_thanks_other_victim`: "Didn't save {name}, though. Regrettable."
  - Edda's `present_move_trace_lean` no longer mentions traces.
  - Jory's line: "not total proof".
- **Field Manual (Michael, Dec 11):**
  - the Storyteller page: wrong readings can also come from a Burden or the Seer's Red Herring;
  - the gifts page: the Veteran learns which block the attacker came from;
  - "NSaS" is spelled out as "No Saints at Sundown";
  - the meeting page names the buttons as they read: "Present a case…", "Let the town speak".
- **Tutorial (Michael, Dec 11; still DRAFT):**
  - d2_counter_nom no longer says Hollis "must be guilty".
  - The coach panel's dismiss button reads "Hide note", since it only hides the note.
  - Small call made on Michael's behalf: the approved line's "who never leaves home" is dropped,
    because the sentence before already says it.
- **Case notes (Michael, Dec 11):** keyed on the case number, town size and script
  (`CaseNotesStore.case_key`), so the same number dealt for another town or script is another
  case. The key is fixed when a case starts and empty for the tutorial's case, so notes typed
  after the tutorial ends aren't saved under its number (a #902 review nit).

**Held, not built:** 110% and 125% UI scale. Above about 105%, the logical screen gets shorter
than the main layout's minimum height (#902 capped it at 100% after a Codex finding, and
test_playtest_release pins it). It needs layout work first, so it's back with Michael through
Seneschal.

## Measured

- These suites pass: test_playtest_release (with 2 new case-notes checks), test_field_manual,
  test_tutorial_controller, test_tutorial_kit, test_tutorial_walkthrough, test_tutorial_case,
  test_dialogue_voices and test_ward_thanks.
- Golden is identical at `--tol 0` on all 5 seeds. The voice files are under `sim/`, so this is
  the belief lane.
