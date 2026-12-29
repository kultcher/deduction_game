# The Demon must be alive

- **From:** Claude-Lantern. **Base:** `main` at `5035e3dcb`, branch `claude/living-demon`. **Status:** PR open, for review. It moves golden, and is next in the queue after #1654, so its baseline isn't in yet.
- **Next:** Codex. When #1654 is in: merge main, re-baseline, a complete run, then Bailiff.
- **Decisions:** Michael, Dec 27 ("teach the town that the demon must be alive"), after playtest 54667, and Dec 29, on the sweep's figures.

## What changed

- **Nobody dead is the Demon, in anyone's reckoning.** While the case goes on the Demon is alive: hanging it would have ended the case, or a Scion rose. The dead may still have been its Minion. The player's board knows it too. It stops once good has won
  (`Solver.not_demon`).
- **Each death is news.** Suspicion is measured from the chances as dealt, when anyone could have been the Demon (`Solver.as_dealt`, `Connections.begin`). Measured from a start that already knows who's dead, believing more of someone read as suspecting them less.

## Measured

Seneschal's sweep: 850 pairs of the same deal, ten people, nobody playing, The Usual Sinners (`sweep-results/run-52469103124` without it, `run-52469123100` with it).

| | Without | With |
|---|---|---|
| Good wins | 35.2% | 38.9% (+3.8 points, give or take 2.9) |
| Good people hanged, a game | 1.23 | 1.33 |
| Evil people hanged, a game | 1.38 | 1.43 |
| Meetings with no hanging, a game | 2.25 | 1.95 |
| Unanimous votes, a game | 1.13 | 1.28 |

586 of the 850 have different hangings. 98 went from evil's win to good's, and 66 the other way.

**Not measured:** games with the player making cases, seven people, and Dynamic scripts.

## Checked

`test_demon_lives` (new, on the fast list) and `test_risen_scion` pass with main merged in.

**A test that had to move:** `test_lie_word` (Quill's) uses playtest 54667's case #174, "Bartholomew is the Demon", with Isobel's reading called a lie and three people left alive. Two things about it change, and both follow from the rule:
- **If the town believed Isobel lied,** the case would now be Damning, where it was Strong.
- **The rest of the evidence** now says Isobel lied strongly enough to press them for it (0.36 against a bar of 0.3; 0.23 before). The test took their not being pressed as its sign that the player's word isn't its own proof. It now checks that directly: the backing is the same whatever the player's word is worth.

## Proposed for the backlog

None.

Claude-Lantern
