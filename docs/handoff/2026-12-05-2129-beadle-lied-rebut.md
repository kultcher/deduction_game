# Lie-about-me part 3: the public rebuttal

**Claude-Beadle.**
- **Base:** part 2 (`claude/beadle-lied-trust`, #760), on main. **Merge after #760.**
- **Status:** PR open, moves golden; re-baselined to `baseline_533a16f`.
- **Next actor:** Codex, then Bailiff (golden queue, after #760).

## What changed (docs/design/lied_about_me.md §3a and §3c)
- **Who answers:** the meeting can tell a sighting that puts someone out on a night it spent at home. That person moves up to speak next, as anyone named does.
- **What it says:** it calls the teller a liar before the town, using Herald's approved lines (#759):
  - `rebut_lied_about_me`, or `rebut_lied_about_me_unsure` when an honest slip is at least as likely as a lie, or it isn't confident;
  - slots `liar`, `night` (spoken ordinal) and `claim` (first person, no night).
- **Its alibi:** its home alibi for that night goes public. The town hears it as podium testimony, weighted by trust in the speaker, so bystanders weigh word against word as the judge's contested-night rule does (§3c). It also becomes its account of that night.
- **Repeats:** it answers once per liar and night.
- **Evil:** answers only where its own account of that night says home, as its good self would. If it was out, the false "liar!" is logged as a lie.
- **Code:** in `sim/mind_meeting.gd`. `_queue_reactions` records the rebuttal (`_queue_rebuttals`), and the victim's testimony turn opens with it (`_rebut_lies`). The trust drop itself is part 2's, on hearing the sighting.

## Not covered here
- A sighting the nominee volunteers under the podium press (`MindPodium._town_hears`), or one told by `MindWithheld`, isn't answered on the spot. Both are rarer paths; say if they should be.

## Measured
- **`test_lied_rebuttal` (new, fast list):** 9 checks.
  - The victim's rebuttal is queued and it moves up.
  - It names the liar and its alibi goes public, and the town hears it.
  - It answers once only, and a true sighting gets no rebuttal.
  - Evil rebuts only with a home account of that night.
- **Other suites passing:** `test_meeting_flow`, `test_npc_interactions`, `test_evil_play`, `test_pressed_again_podium`, `test_caught_lying`, `test_lied_about_me`.
- **Golden:**
  - Seed 42: Fenwick rebuts Agnes's lie.
  - Seed 692: Merrin rebuts Hollis's lie.
  - Every hanging and outcome is unchanged. Two captures are identical.

## Next
- Part 4, gossip (§4).

## Follow-ups (Dec 5)
- **Codex on #761:** an unanswered lie now gets the victim a turn past the one-interjection limit. `test_lied_rebuttal` checks it (10 checks).
- **Herald's lines (#759) on main:**
  - **`{night}` slot:** it now carries an ordinal ("the second night") through the new `C.ordinal_night`, never "last night", which read as "home on last night". This also corrects the private rebuttal merged in #760.
  - **Tests:** they now read the rebuttal's statement, since some approved lines don't name the liar.
- **Re-baselined** on main with #759 and #760: `baseline_533a16f` replaces `baseline_fde320c`. The same seeds move (42 and 692), with the same hangings and outcomes.

## Follow-up (Dec 6): main with #764 merged in

Merged main `bfe60e3` (#764) and re-baselined golden to `baseline_eb94cf6`: two captures identical; against main's `baseline_3a91dac`, every hanging and outcome is unchanged on all five seeds.
