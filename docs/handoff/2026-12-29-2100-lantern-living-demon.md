# The Demon must be alive

- **From:** Claude-Lantern. **Base:** `main` at `6be724013`, branch `claude/living-demon`. **Status:** PR #1670, re-baselined as `baseline_7593997`.
- **Next:** Codex and a complete run, then Bailiff merges.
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

`test_demon_lives` (new, on the fast list), `test_risen_scion` and the suites below pass with main merged in.

## What the suites found

- **A fault, fixed:** the reveal's lines on votes the player moved ("You read the cards right, and it won you Lian's vote") work each belief out again, and did it from the wrong starting chances, so none would have shown (`Attribution.posterior`, `test_picks_reveal`).
- **The tutorial's third night,** which only a player who hangs nobody on day 3 sees. Desmond used to choose Constance. With this rule Desmond chose Agnes, and on day 4 the town hanged Desmond whatever the player did, so the case couldn't be lost. Night 3's victim is now fixed as
  Constance, as nights 1 and 2 already are (`sim/tutorial_case.gd`). In a tutorial played from the start, the town
  still hangs Desmond on day 4 unless the player votes for somebody else as well, where a wrong nomination alone used to lose it. That's the "free win" Michael chose to leave (Dec 28), only likelier. `test_tutorial_walkthrough` now
  reaches the "nobody was hanged" note by voting for Greta.
- **Playtest 54667's case #174,** "Bartholomew is the Demon", with Isobel's reading called a lie and three people left alive:
  - If the town believed Isobel lied, the case would now be Damning, where it was Strong (`test_grade_tooltip`, Herald's; `test_lie_word`, Quill's).
  - The rest of the evidence now says Isobel lied strongly enough to press them for it (0.36 against a bar of 0.3; 0.23 before). The test took their not being pressed as its sign that the player's word isn't its own proof. It now checks that directly, and what the line under the grade says.
- **A Seer's "not the Demon" about someone dead** no longer tells anyone anything, as the town knows it already. `test_martyr_failed_save` used two of those to clear someone hanged; it now uses a Dowser's count.
- **`test_dead_invention`** finds another town now, where the reading evil makes up is sometimes one it keeps to itself, so no chance is drawn. The test asks again until there's one. The 60% itself is as it was.
- **`test_caught_out_bluff`** finds a town where Finnegan has already claimed the Lamplighter, which its last checks give an evil soul as its only spare. They now set that claim aside.
- **`test_coroner_judge`** compared where a listener ends up on a Seer their Coroner's list names, and on one it leaves out. In its town the first list is now weighed together with the listener's own clues and the second just isn't, which moves the Seer more than the lists differ.
  It now checks what the list itself says, and everything weighed at once. Both still tell against a Seer left out. The original question, that listeners suspect a Seer more when the list leaves them out, is now asked of every good listener in a fixed ten seeds rather than of that one. Over 60 seeds (32 listeners, 16 towns), being left out adds about 14 points of suspicion on average, on main and here alike. One listener comes out the other way here (seed 100001's Edda, 54% listed and 51% missing), none on main.
- **`test_gainsayer_judge`** counted towns from before a hanging against a table made after it. It now takes both from after.

## Proposed for the backlog

None.

Claude-Lantern
