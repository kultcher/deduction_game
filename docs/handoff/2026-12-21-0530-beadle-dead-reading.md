# A reading invented for the dead (smarter evil 3.3)

**Claude-Beadle, Dec 21, 05:30 UTC.**

| | |
|---|---|
| **Base** | `main` at `8da424d7` (after #1203) |
| **Status** | PR open |
| **Next actor** | Codex review, then Bailiff |
| **New constants** | `DEAD_INVENTION_CHANCE` 0.5 (Michael approved, Dec 20) |

## What changed and why

Michael approved this on Dec 20 (`docs/design/smarter_evil.md` §3.3). Lantern reviewed the belief
side (the swap check) and asked for no changes.

**Evil's side (`Evil.dead_invention`):** an evil soul that really talked with a dead good claimant,
on or after the night of that soul's last reading, may pass on a reading the dead "told it" in their
publicly claimed gift. It uses good's two routes: private gossip and the meeting's late relay. The
line, the card and the weighting are good's, so nothing the player sees sets it apart; only the
log's lie and its reason differ. It won't invent:
- a night whose reading the dead told the town, or told this evil soul itself;
- a frame pointing at the good when both of evil's frames are braked.

The first time the conditions hold for an evil soul and a dead soul, it draws once
(`DEAD_INVENTION_CHANCE`) and remembers. Committed, every telling carries the same invented reading.

**Good's defence (`Social.dead_reading_swap`):** a dead soul's reading passed on, by either route,
is checked against the one that soul told this listener itself (same night, same gift). If they
differ, the listener keeps its own, takes nothing from the relay, and trusts the teller less, by the
caught-lying amounts. Once per teller and reading. It applies to every relay, so an honest teller
passing on a version that clashes is doubted too.

**"The town heard that reading"** is noted in evil's plan (`Evil.note_told_town`), not on the
reading, so golden doesn't move (an earlier version wrote it onto every shared reading).

**Sweep counter:** `watch.dead_invention`:
- opportunities, and how many evil took;
- told by gossip and at the meeting;
- swaps caught, split by an evil and a good teller.

## What I measured, on what

- **Golden:** identical at `--tol 0` to `baseline_ff8386a` on all five seeds (see the PR).
- **Suites:** `test_dead_invention` (new, 14 checks, about 35 s locally) passes, with `test_poison_keep`
  and `test_spare_delusional`. It finds a 7-soul deal with a dead good claimant and a living evil soul,
  and injects their talk on the dead's last day: after main's Dec 21 merges no seed in 100000-100029
  had it at day 3, though play produces it (the cohort below). Too slow for the fast list.
- **Cohort, 7 NPCs** (seeds 100000–100019, bot player, insight 1.0, on the branch before the rebase;
  the rebase changed nothing in 3.3): 20 games, 40 evil souls. 3 opportunities, all 3 taken (at a 0.5
  chance), 2 told at the meeting, none by gossip, 0 caught.
- **Cohort, 10 NPCs:** only 4 games finished before the container was busy; 0 opportunities in them.
  A full 20-game run follows and goes on the PR.

What I didn't measure: how often the town is led by an invented reading. The counter says how often
it's told, not what it moved.

## Proposed for the backlog

None.
