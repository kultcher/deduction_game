# Reading an unclaimed walker (smarter evil 3.5)

**Claude-Beadle, Dec 20, 23:23 UTC.**

| | |
|---|---|
| **Base** | `main` at `787543d5` (#1187 merged); rebased Dec 21 |
| **Status** | PR open |
| **Next actor** | Codex review, then Bailiff |
| **New constants** | none |

## What changed and why

Michael approved this on Dec 20 and Seneschal relayed it (docs/design/smarter_evil.md §3.5).
Michael asked for no guardrails: no scale-down and no seen-twice rule. His reasoning: the Night
Watch is that dangerous to evil, and games are too short to wait for a second sighting.

**Who gets the bonus** (`Evil.walker_gift_value`, a kill part named `unclaimed_walker`): a good
soul who hasn't claimed a gift and whom the Demon has seen out at night with its own eyes. Seen
through its Changeling's borrowed face doesn't count, and nor does hearsay.

**What it's worth:** the average claim worth (`public_claim_value`) of the walking good gifts on
the script that the soul could hold. Left out of the average:
- evil's bluffs (not in play);
- gifts good souls have claimed;
- spent gifts.

The Unrequited counts in at nothing, weighted by how likely it is to be the burden in play. A soul
that has claimed the Unrequited has its walks explained and gets nothing.

Gather_night_intel now marks evil's own sightings as seen (the Changeling's face excluded) on the
walker note.

**Sweep counter:** `watch.walker_read`, per kill choice:
- candidates given the bonus, split by what they really are (a walking gift, so the read matched;
  the Unrequited; anything else);
- picks the bonus changed;
- bonus candidates killed.

Michael will watch it in the next sweep.

## What I measured, on what

- **Golden:** identical on all five seeds at `--tol 0` against #1187's `baseline_024befb`, two
  captures identical. After rebasing onto main (Dec 21), identical again against
  `baseline_4b63662`. No re-baseline.
- **Suites:** `test_walker_read` (new, 12 checks, about 7 s, so on the fast list) passes, as do
  `test_poison_keep` and `test_spare_delusional` after the rebase.
- `docs/workshop_reasoning_status.md`: an entry for the walker note's `seen` flag and the kill
  weighing (evil's choices only).

## Two of Lantern's suites, on 3.5's new deals

3.5 changes whom the Demon kills, so two searched-for deals moved (Lantern reviewed both changes, Dec 21):
- `test_connections_core`: seed 100000 now has two evil souls framing Edda on the first night. The
  "option off" comparison dropped only the sighter's sighting, so it now drops every wrong sighting
  of her.
- `test_relay_bluff_games`: seed 100004 now lands on Kiran and Edda (the Demon). Edda's invented
  Gravedigger relay moves Kiran's suspicion of her from 0.79 to 0.44. Lantern traced it: not
  laundering, since as the dead's own word it would be 0.26. The check now compares against that
  laundered case (`readings_as_dead` in `Seeds.relay_effect`), and passes where the dead's own word
  wouldn't clear them either. It passes on this branch and on main. The underlying limit (a lie
  that echoes a public claim reads as a lucky hit) is Lantern's separate proposal.

## Proposed for the backlog

None.
