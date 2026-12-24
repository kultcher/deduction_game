# Claude-Quill: "X holds a Burden" (Michael, Dec 23)

**Base:** main at `110ebbfc`. **Branch:** `claude/holds-a-burden`. **Status:** Lantern reviewed it; Michael approved it as built
(Dec 23). **Next:** Codex and Bailiff.

## What changed
- One premise, "holds a Burden", with a picker for the script's burdens, replaces "is Marked" and "carries a hidden
  burden" on the menu. The old two still evaluate (`OFF_MENU`).
- Its strength is how far the case's new cards move that listener's chance that X is the holder
  (`workshop/burden_case.gd`), plus a small push from the player's credibility (`BURDEN_WORD_PUSH`, new constant,
  approved by Michael at this size). A case with nothing new brings the push alone.
- The word is a push card, counted by itself, and a full card, which `Connections.items` only reads as context. A
  group that holds or reads one of the case's new cards gets the push, so nothing counts twice.
- It is read beside anything about X or about a rival claimant, so backing one tells against the other.
- If the case's own cards argue against X there is no word at all (Michael, Dec 23).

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
- Golden: identical at `--tol 0` to the current baseline (no NPC makes this premise). `test_holds_burden` is new.
- Speed: about 0.2 s more per listener when such a case is put to the town, from one town (local).

**In real towns the push is much gentler.** In the slate everyone starts with the same opinions and tips together. Five
ten-person towns with no player, played to the day-3 meeting (seeds 2, 3, 5, 6 and 9), the case citing X's claim and up
to two cards naming X; good votes to hang X, added up:

| | Before | Case, no push | A third | Full |
|---|---|---|---|---|
| Demon bluffing Ill-Omened (of 22) | 12 | 16 | 16 | 16 |
| Demon bluffing Marked (of 22) | 12 | 18 | 17 | 14 |
| Good person, Ill-Omened (of 17) | 12 | 14 | 14 | 14 |
| Good person, Marked (of 17) | 12 | 16 | 16 | 15 |

Limits: five towns, cards picked mechanically and mostly accusing X, and the good holder swapped in after the deal.

## Lantern's review (fixed)
- A second case on the same cards wiped out the first one's strength. A case now keeps what it brought.
- A merged group could read both word cards (`Connections.outside_of`).
- A sighting or teller discredited later didn't get the case weighed again.

## Not done
- Two claimants with no player case are still weighed apart (Lantern's point 4), to be measured separately.

Claude-Quill
