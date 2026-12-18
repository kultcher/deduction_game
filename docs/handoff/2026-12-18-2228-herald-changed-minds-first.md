# Herald: case reactions put changed minds first (Dec 18, item 2)

- **Agent:** Claude-Herald
- **Base:** main `74c4067` (current main merged in before the PR)
- **Branch / PR:** `claude/changed-minds-first`
- **Status:** ready for review; zero drift (golden identical, paired bot games' state identical).
- **Next actor:** Bailiff (review and merge once CI and Codex are green).

## What changed and why

Michael (Dec 18): when the town answers a case, at least one townsperson whose vote the case
changed should be among the answers shown in full.

- `GamePresentation.hear_town` reads each listener's vote on the case's subject just before and
  just after they hear it (`MindVote.dry_vote`, which leaves the game as it found it) and marks
  the answer `vote_changed`.
  - An evil listener is read through its good self, as its cover answers.
  - That self is read as it stands, not through `Mind.shadow_eval`. Its sync would update the
    good self sooner than play does: an earlier version did, and moved an evil mind's state
    in a bot game.
  - A listener with no good self yet, a dead one, or the subject themself is not read.
- `ResponseBundles._representative`: within a stance group, the full speaker is chosen from
  those whose vote changed when some (not all) did; otherwise the strongest agreer, as before
  (Michael, Dec 6).

## Measured

- **Golden:** identical on all five seeds at `--tol 0` (the golden player never presents).
- **Paired bot games, branch vs main** (`autoplay.gd`, 10 NPCs, seeds 1 and 10, 3 games
  each): all 822 `state_digest`s match (every mind and the random stream). Only the reply text of a
  presented case differs; e.g. seed 1 game 3, Lian (whose vote the case changed) speaks for the
  accepting side where Kiran did.
- **Suites passed:** test_response_bundles (a new check: changed minds speak for their groups,
  and with none changed the strongest agreer still does), test_presentation_contracts and
  test_workshop_presentation.
- **Not measured:** how often a changed mind is among the full answers across many games.
