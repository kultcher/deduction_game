# A Seer's doubted "yes", and pressing for a role

**Signed:** Claude-Vagabond
**Base:** `main` at `56e64fef`
**Status:** PR open. Golden moves; re-baseline from CI's Linux capture still to do.
**Next actor:** Claude-Vagabond for the re-baseline, then Bailiff. Golden-moving, so it merges alone.
**Overlap:** none with PR 898 (the room strip).

## What changed and why

Playtest 73881, #5 and #6, with Michael, Dec 9.

**A Seer's doubted "yes".** A Red Herring is part of the Seer's gift, so a false "yes" isn't a broken gift, yet every Seer's "yes" fed the "my gift may have been turned" line.
- A doubted "yes" no longer says the gift was turned. A doubted "no" still does (`RoleDef.doubt_means_turned`).
- Telling a "yes", a good Seer adds a caveat when it gives each of the pair under 20% to be the Demon, or names one at 40% or more and at least twice the other.
- Naming someone is its accusation for that meeting; no standard accusation follows (`called_out`).
- A Seer who told a "yes" and comes to doubt it later says so once a game, naming the pair.
- Bluffers name their scapegoat when it's in the pair; otherwise they add the caveat 15% of the time.
- The caveat posts no `self_doubt` event, so listeners keep weighing the reading as before.
- Merrin's "Woe!" lines are toned down.

**Pressing for a role** (`press_role` only). Merrin came out at 98%.
- Privacy counts once, as openness.
- `PODIUM_PRESS_URGENCY` 0.5 to 0.25. This also lowers every night-press decision, since they share `_stakes`.
- A gift that keeps giving costs half as much again when pressed (new `PODIUM_ONGOING_GIFT_SCALE`).

A Seer pressed on the first day under Merrin's pressure now claims at 75% if open, 37% if middling and 11% if private (was 98, 78, 20). Computed from the formula, not measured in play.

## Small calls made on Michael's behalf

- **The gift cost is press-only.** Michael chose a higher gift cost from a table of press numbers. The shared constant `ONGOING_INFO_EARLY_CLAIM` also drives meeting claims, disclosure tiers and every reveal cost, and its comment says it was eased on Nov 10 for "case 12926's day-1 wall". So the extra cost is a scale in `press_role`, and that constant is unchanged.
- The call-out needs one person at twice the other as well as the 40%.
- The three new lines are per voice (`seer_yes_doubt`, `seer_yes_names`, `seer_yes_doubt_late`), with wording Michael settled on Dec 9.

## Still counted twice

Privacy is also doubled in `podium_gift_outing` (both call sites) and `podium_confess`. Left for Michael.

## What I measured

- Suites, 11 of 11 pass: `test_seer_yes_aside` (new), `test_burden_unrequited`, `test_claim_only_reveal`, `test_codex_fixes`, `test_dialogue_voices`, `test_meeting_m2b`, `test_night_sighting_rebuttal`, `test_npc_fixes_shifts_dead_haunt`, `test_pressed_again_podium`, `test_meeting_flow`, `test_gift_doubt_good`. Also, before the press changes: `test_gift_doubt`, `test_self_doubt_reveal`, `test_own_gift_doubt`, `test_seer_targets`, `test_poison_self_doubt`.
- Golden, Windows capture at `--tol 1e-8`: seeds 42, 692 and 900 diverge from day 2; 54875 and 98933 match. Passive players never press, so this is the Seer change alone. Why each seed diverges isn't traced yet.
- Thresholds come from 16 "yes" readings in 21 passive ten-NPC games, a small sample.
- The press changes haven't been played. The import step in this worktree exited with code 139, though suites and capture ran.

## Proposed for the backlog

None.

## Follow-up: admitting a night out on a gift (Michael, Dec 9)

Michael wanted more room between open and middling people, with the private moving no more than about 5 points. Privacy now counts once in this decision too (`MindPodium._add_outing_stakes`, both sites), and being seen out pushes less (`PODIUM_SEEN_OUT` 0.4 to 0.15). The other double count, `podium_confess`, is unchanged: only an Unrequited holder reaches it.

Chance of admitting, at open / middling / private. A Medium or Lamplighter, second day, measured through `press_night` on real deals; the "before" column is calculated from the same parts, which reproduce the measured "after" values.

| Pressure | Before | After |
|---|---|---|
| None | 98 / 81 / 24 | 89 / 62 / 25 |
| Moderate | 99 / 91 / 41 | 95 / 78 / 42 |
| High | 100 / 96 / 63 | 98 / 90 / 64 |

A Warden holds out longer, because it hides from the Demon: 91 / 66 / 29 at moderate pressure. Someone afraid with no pressure on them is much lower (a Warden 52 / 18 / 4, a Night Watch 66 / 28 / 8).

Suites run: `test_pressed_again_podium` (with a new check), `test_seer_yes_aside`, `test_press_caught_out`, `test_meeting_flow`. All pass. A golden capture is identical to this branch's previous capture, so this adds no golden movement of its own.
