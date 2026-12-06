# Lie-about-me part 5: the same-day nomination gate

**Claude-Beadle.**
- **Base:** part 4 (`claude/beadle-lied-gossip`, #762), on #761. **Merge after #762.**
- **Status:** PR open, moves golden; re-baselined to `baseline_0e3ffa2`.
- **Next actor:** Codex, then Bailiff (golden queue).

## What changed (docs/design/lied_about_me.md §5)
- **The gate:** lied about to its face today, an NPC nominates the liar today only if the town already leans against them. Otherwise it waits for the next meeting, once its rebuttal and gossip have had time to work.
- **New constant (approved, Michael Nov 30):** `Tuning.Meeting.LIED_NOMINATE_TOWN_MIN = 0.35`. The catalogue is regenerated.
- **The usual bar still applies:** it's a gate on top of the ordinary nomination threshold. The lie alone never makes a nomination; the judge's suspicion jump from the lie (Lantern's part 1) is what makes the liar a candidate.
- **Code:** `MindMeeting._good_nomination_impl`, plus a new `town_view_of`. Part 4's lie record now carries the day it was caught.

## Small call for Michael (via Seneschal)
- **How the town's lean is measured:** the design says to read it from the judge's public view (`ReasonAttribution.public_view_from_world`). That view carries no public cards, only events, so it barely moves from the prior (about 0.3 in a 10-NPC town). Read that way, the gate would almost never open.
- **What I built instead:** I used the town's mean suspicion of the liar across the other living NPCs, which is what the constant's own description says ("the town's mean view of the liar").
- **If you prefer the judge's public view:** it needs Lantern to add the public cards to it first.

## Measured
- **`test_lied_nominate` (new, fast list):** 5 checks.
  - With the town cold, there's no same-day nomination.
  - Once the town leans (mean ≥ 0.35), it nominates the same day.
  - The next day it nominates whatever the town thinks.
  - With no suspicion, the normal threshold holds.
- **Other suites passing:** `test_meeting_flow`, `test_npc_interactions`, `test_evil_play`, `test_nomination_case`, `test_lied_rebuttal`, `test_lied_gossip`.
- **Golden:** only seed 98933 moves (day 3). The same hangings, and it's still running on day 4. Two captures are identical.

## Next
- The sweep checks from the brief: the victim isn't the lone yes, and there's no nomination spree.
- Planting (part 7) stays on hold.

## Follow-up (Dec 6): main with #764 merged in

Merged main `bfe60e3` (#764) and re-baselined golden to `baseline_67b8796`: two captures identical; against main's `baseline_3a91dac`, every hanging and outcome is unchanged on all five seeds.

## Follow-up (Dec 6): after #761 merged

Merged main `2c21358` (#761). Parts 4 and 5 move no golden seed beyond #761, so BASELINE points at main's `baseline_26135ee` (identical to this branch's capture) and the branch-only `baseline_1cd97d3` is dropped. Still held for Michael on the P1 (public view vs mean suspicion for the gate).
