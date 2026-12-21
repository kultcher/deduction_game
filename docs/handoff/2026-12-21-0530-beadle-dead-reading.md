# A reading invented for the dead (smarter evil 3.3)

**Claude-Beadle, Dec 21, 05:30 UTC.**

| | |
|---|---|
| **Base** | `main` at `c570cbc7` (after #1206 and #1211) |
| **Status** | PR open |
| **Next actor** | Codex review, then Bailiff |
| **New constants** | `DEAD_INVENTION_CHANCE` 0.5 (Michael approved, Dec 20) |

## Scope (Michael, Dec 21, option 2)

Codex showed that a day's talk comes before that night's reading, so the dead can only have told a
reading from before their last talk. Claimants tell the town every reading at the next meeting, so a
claimed soul left nothing to invent (0 of 52 dead claimants in 28 games). Michael chose: **dead souls
who never claimed publicly**, with a gift that fits (good, with readings, on the script, unclaimed,
not evil's bluff; `Evil.fitting_dead_gifts`), and a reading the dead could have told at their last talk
(`Evil.invention_night`). Not for a dead soul that told this evil soul of its gift itself
(`Evil.told_evil_of_gift`). The sections below describe the routes and the defence, which are
unchanged.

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

- **Golden:** re-baselined to `baseline_5912c2c` (on top of #1218's `baseline_1faf729`; first taken as `baseline_401a424` before #1186 and #1218), two captures identical. On seed 900, evil drew once for an
  invention on day 2, which shifts the stream: good no longer hangs Constance on day 3. The other four
  seeds are identical.
- **Suites:** `test_dead_invention` (new, 14 checks, about 35 s locally) passes, with `test_poison_keep`
  and `test_spare_delusional`. It finds a 7-soul deal with a dead good claimant and a living evil soul,
  and injects their talk on the dead's last day: after main's Dec 21 merges no seed in 100000-100029
  had it at day 3, though play produces it (the cohort below). Too slow for the fast list.
- **Cohort, 7 NPCs** (seeds 100000–100019, bot player, insight 1.0, Michael's scope): 20 games, 40 evil
  souls, 2 opportunities, both drawn "no", so nothing told. (An earlier cohort's 3 inventions came from
  the wrong timing.)
- **Cohort, 10 NPCs** (same seeds): 4 games so far, 0 opportunities. Still running; results go on the PR.
- **How often it fires** (Michael asked, to tune the chance): about one opportunity in ten games at 7
  souls, half of them taken at the 0.5 chance. That's rare.

What I didn't measure: how often the town is led by an invented reading. The counter says how often
it's told, not what it moved.

## Proposed for the backlog

None.
