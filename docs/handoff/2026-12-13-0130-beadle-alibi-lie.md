# Evil's alibi lie for its Demon (Beadle, Dec 13)

**Signed:** Claude-Beadle
**Base:** main after #987 (`baseline_fde8ca0`)
**Branch:** `claude/beadle-alibi-lie`
**Status:** PR open; golden identical
**Next actor:** Bailiff (review and merge)

## What changed and why

BACKLOG section 2, NPC behaviour 11 (Michael, Dec 12). Before this, evil only left a teammate out
of its own night account; it never invented "X stayed in". Michael's answers: only when plausible,
when it shares a block with its Demon; gated by an Insight roll weighted by the Demon's pressure;
no special penalty, the existing catches apply. I sent Seneschal the plan, and Seneschal approved
it: no new constant, chance = Insight × `Evil.town_view(demon)`, a made-up stayed-in belief, the
existing wording, a logged lie. Seneschal's follow-up asked for the `bluff_forbids_window` gate and
a test for it.

- `Evil.alibi_lies(w, nd)`, called at the end of `_night_sightings`, after the real neighbour
  alibis. A living Minion qualifies when all of these hold:
  - it lives on the Demon's block;
  - it was home on a night the Demon went out;
  - it isn't silenced;
  - no bluffed or claimed gift of its own would have had it out (`bluff_forbids_window`) or blind at
    its window (a Monitor);
  - it didn't glimpse the Demon that night itself.

  It then rolls Insight × the pressure on the Demon (`town_view`, the town's public heat on the
  Demon).
- On a hit, it gains a `stayed_in` belief about the Demon (`fake: true`, a window glimpse) and logs
  a lie (`dlog.think` "lie" with its reason, plus an `alibi_lie` event). Its cover mind syncs
  beliefs from nights it was home, so the made-up alibi is told wherever a real one would be: a
  window alibi at the Demon's defence (`MindSupport.window_alibis`), or an answer about the night.
- Its own seeded draw (`hash([seed, minion, demon, night, "alibi_lie"])`), so it never moves the
  world's random stream.
- **Risk comes from the existing catches only:** a good soul that saw the Demon out catches the
  vouch (#997) and answers on the spot.

## Small calls made on Michael's behalf

- **No alibi when the Minion glimpsed the Demon out itself:** its cover mind would hold both, and
  set itself against itself.
- **The pressure term is `town_view`** (public heat, which starts at a 0.15 floor). So even with no
  accusations, a Minion at full Insight lies on about 15% of qualifying nights. Under heavy
  accusation (heat 0.87 in the test) it's about 90%.

## Measured

- New `test_alibi_lie` (9 checks, in the fast list):
  - the search finds seed 100002, where Minion Agnes shares the hill with Demon Isolde;
  - at the pressure floor it lies on 6 of 20 nights; under heavy pressure on 18 of 20; each lie is
    logged;
  - at Insight 0, never;
  - never with a walking bluff on nights it walks (Confessor), never with a claimed walking gift,
    and never with a Monitor bluff;
  - never when it glimpsed the Demon, when the Demon stayed home, or when it went out itself.
- Passing: test_alibi_lie, test_vouch_caught, test_meeting_flow, test_evil_owned_lie,
  test_shared_model.
- Golden: two captures identical to each other and to `baseline_fde8ca0` at `--tol 0`. No alibi
  lie happens in the five golden games.
- Not measured: how often a Minion shares its Demon's block across many games, so how often this
  fires in play.

## Proposed for the backlog

None.
