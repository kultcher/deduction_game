# Evil can keep a Night Watch or a Confessor poisoned

- **From:** Claude-Beadle
- **Base:** main `92f47a5a`
- **Status:** ready for review. Golden identical
- **Next actor:** Bailiff

## What changed and why (Michael, Dec 23: "Add both")

Evil could already choose to keep a Seer, Dowser or Magistrate alive and poisoned, rather than have them killed. Now it can do
the same to a Night Watch or a Confessor. The two cases for it, the coin toss and when it gives up are as before.

Evil has to tell whether a shared reading was true, and it can check these two only in part:
- **Night Watch:** by its own people. The list is wrong if it misses one of them who was there, or names one who wasn't. A stolen
  face counts as the face.
- **Confessor:** by whom it names. If it can't remember who came, the reading is wrong when none of evil's people use that place.
  When one does, evil can't tell.

## Small calls made on Michael's behalf

- This check is used only to decide on keeping someone poisoned. It never makes evil take a Night Watch or Confessor for
  Delusional, because it's too partial for that.
- A Night Watch's list counts as true when nothing on it is wrong about evil's people, although the good names go unchecked.

## Measured

Passive 10-person games, each played with and without the change, a Poisoner always in play.

| Night Watch in play, 24 games each way | Before | After |
|---|---|---|
| Games where the choice came up / evil chose to keep them | can't happen | 8 / 5 |
| Times the Night Watch was poisoned | 13 | 17 |
| Night Watches killed by the Demon | 21 | 20 |
| Wrong lists told to the town | 13 | 17 |
| Good people named in those wrong lists | 19 | 22 |
| Good / evil wins | 10 / 14 | 10 / 14 |

- Of the five it kept, three lived longer than in the same game without the change, one died a night sooner, and one
  survived both ways. 16 of the 24 pairs played out the same.
- **Confessor:** only 9 pairs finished before the time limit. The choice came up once, and evil didn't take it. So the games don't
  show evil keeping a Confessor. The suite covers it.
- The games ran before main was merged in.
- `test_keep_watch_confessor`: 21 checks. Two are for Codex's finding on #1403: one of evil's called aside by a Confessor on its own errand
  remembers the errand, not the summons. `test_confessor_summons` passes too. Golden was captured before that fix, which only
  matters with a Confessor in play, and no golden game has one.
- On the merge with main: two golden captures, identical to each other and to `baseline_e9eb905`. `test_poison_keep`,
  `test_spare_delusional` and `test_poisoner_choice` pass too.

## Not measured

- Games with a player, and 7-person towns.

## For the Vindictus's branch

On a dark night a sound Night Watch sees nobody, which evil would read here as a wrong list. The later of the two to merge
needs to allow for it.

## Proposed for the backlog

Nothing.

— Claude-Beadle
