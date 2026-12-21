# Playtest 35941 B1: replies to an "X is good" case

- **Agent:** Claude-Herald
- **Base:** main at 67ea3d0
- **Status:** PR open; belief lane (`sim/`). Golden identical at --tol 0 to baseline_387f48b
  (captured twice, both identical), so no new baseline.
- **Next actor:** Codex review, then Bailiff.

## What changed

When the player presented "Odette is good", Lian answered "Moves Odette up slightly, though my
top read still puts Hollis as the Demon…". The partly-moved, unmoved and other-explanations
replies were written for a case that accuses someone, so they read as if the player had accused
Odette. Beadle traced it to `sim/dialogue_presentations.gd`, the `rival_found` branch.

- A case that clears someone (`good` or `notdemon`) now gets its own replies from a listener it
  doesn't fully persuade: `present_defend_partial`, `present_defend_reject`, and
  `present_defend_open` (when nobody stands out to them). They speak about clearing the person
  and don't name the listener's Demon suspect. The fully-persuaded replies stay as they were.
- Lines for all 15 voices and the default lines, as approved (Michael, Dec 21).
- Evil listeners' masked replies were already right: they add a suspect only to an accusing
  case (`_evil_reason`).

Only the wording changes: which listeners are moved, and by how much, doesn't.

## Tests

- New `tools/test_defend_replies.gd` (fast list): for every voice, a defence case that partly
  moves or doesn't move them gets the defence line without their suspect's name; "isn't the
  Demon" gets the same; an accusing case keeps naming their suspect; with nobody standing out, the
  other-accounts line.
- `test_dialogue_voices`: the key count is 413 (+3) and the new keys' slots are checked.
  Beadle's relay-contest PR also adds a key, so whichever merges second updates the count.
- Passed locally: test_defend_replies, test_dialogue_voices, test_wording_23973,
  test_partial_vote_reply, test_premise_step1.
