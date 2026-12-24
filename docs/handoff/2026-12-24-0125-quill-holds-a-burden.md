# Claude-Quill: "X holds a Burden" (Michael, Dec 23)

**Base:** main at `110ebbfc`. **Branch:** `claude/holds-a-burden`. **Status:** with Lantern for review; no PR yet.
**Next:** Lantern (belief changes), then Seneschal takes the side-by-side, the push and the wording to Michael before it merges.

## What changed
- One premise, "holds a Burden", with a picker for the script's burdens, replaces "is Marked" and "carries a hidden
  burden" on the menu. The old two still evaluate (`OFF_MENU`).
- Its strength is how far the case's new cards move that listener's chance that X is the holder
  (`workshop/burden_case.gd`), plus a small push from the player's credibility (`BURDEN_WORD_PUSH`, new constant,
  Michael's to confirm). A case with nothing new brings the push alone.
- The word is a push card, counted by itself, and a full card, which `Connections.items` only reads as context. A
  group that holds or reads one of the case's new cards gets the push, so nothing counts twice.
- It is read beside anything about X or about a rival claimant, so backing one tells against the other.
- If the case's own cards argue against X there is no word at all (my recommendation; Michael to confirm).

## Measured
`tools/case_slate.gd`, `holds_*` cases, 6 towns of 10 each (5 for one). "Cards alone" is the same case with the word off
(`SLATE_NO_WORDS=1`). Votes are good voters to hang, averaged.

| Case | X's votes, cards alone | with the word | Rival, cards alone | with the word |
|---|---|---|---|---|
| Real Marked, one Seer "yes" | 2.5 of 6 | 1.0 | | |
| Demon bluffing Marked, same cards | 2.5 of 7 | 1.7 | | |
| Two claimants, bluffer backed | 5.3 of 7 | 1.8 | 3.7 | 6.0 |
| Two claimants, real holder backed | 3.7 of 6 | 1.3 | 5.0 | 5.8 |
| Real Ill-Omened | 1.5 of 6 | 0.3 | | |
| Demon bluffing Ill-Omened | 6.5 of 7 | 1.7 | | |
| Real Unrequited's walk | 0.2 of 6 | 0.2 | | |
| Demon framed as Unrequited, kill night | 5.8 of 6 | 4.8 | | |
| Clashing Seer argued Delusional | 5.3 of 6 | 5.3 (old premise: 3.2) | | |

The cards-alone column was run before the last context fix; that fix only touches how the word is read.
- Marked but unclaimed: the listener's chance goes from 3% to 6%.
- Hanged Ill-Omened, real: 3% to 92%, with or without a Poisoner on the script. Bluffed: 3% to 82%.
- Golden: identical at `--tol 0` to `baseline_f801a3c` (no NPC makes this premise). `test_holds_burden` is new.
- Speed: about 0.2 s more per listener when such a case is put to the town, from one town (local).

## Not done
- Two claimants with no player case are still weighed apart (Lantern's point 4), to be measured separately.
- Whether other suites and `test_playtest_84166` pass is in the PR, once opened.

Claude-Quill
