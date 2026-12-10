# The room strip: chime-ins on the case, not the speaker

**Signed:** Claude-Vagabond
**Base:** `main` at `7869d442`
**Status:** PR open.
**Next actor:** Bailiff, once CI and Codex are done. Golden shouldn't move: passive players never present a case.
**Overlap:** none with PR 897.

## What changed and why

Playtest 73881: chime-ins sat in the speaker's window and agreed with that speaker, so they read wrongly when the speaker turned on someone else or turned the case down (Greta agreeing to a redirect that named her, a "rejecting" group saying "Me too!"). Michael, Dec 9: chime-ins say where each person stands on the case, in a strip of their own.

- **The strip.** Its own panel along the bottom of the stage, centred, sized to its contents, under the heading "On the claim about Bart:" (Michael's wording). It stays up through every full answer to that case. Columns are one width so the portraits are evenly spaced.
- **Where someone stands.** `ResponseBundles.room_kind`: convinced, already agreed, partly or unconvinced, from their stance and from what they believe before and after. Voiced stance alone only says how far the case moved them, so people who already believed it read as rejecting.
- **The cap is gone.** Everyone has a place in the strip, so "+N more" is removed.
- **Replaced:** the "That's not so." chime-in from PR 896 and the Dec 6 rule that a chime-in never shows more agreement than the answer it joins. Both exist because a chime-in joined a speaker, and it no longer does. Who speaks in full is unchanged.
- `WorkshopPresentation.holds_claim` names the existing "already aligned" thresholds, so the strip and the voiced stance share them. No change in behaviour.

## Wording for Michael

Already, partly, unconvinced and "unconvinced, names someone else" are per voice (`chime_already`, `chime_partly`, `chime_unconvinced`, `chime_other`), with wording Michael settled on Dec 9. Convinced still uses each voice's `agree_short` lines, and some of those were written to follow a speaker ("Same as that", "As they said"), so they may want another look.

## What I measured

- Suites, 9 of 9 pass: `test_response_bundles`, `test_nomination_case`, `test_meeting_stage`, `test_pacing`, `test_control_flow`, `test_nav_crumbs`, `test_review_fixes`, `test_dialogue_fixes_accusations_votes`, `test_meeting_flow`.
- Seen on screen from a harness that drives the stage directly at 1250 x 650, with a full room and a single person, plus a real case on seed 692. Not played through the full game UI. Golden not captured locally; CI runs it.

## Also found, for the Seer rule Michael proposed

21 passive games, 10 NPCs, seeds 100-106, 200-206, 300-306, temporary logging not committed. 16 good Seers' "yes" readings told. All 9 "my gift may be turned" lines from good Seers doubted a "yes". Nothing built yet; waiting on Michael.

## Proposed for the backlog

None.

## Codex follow-up

Two findings fixed: the strip reads only alignment claims off suspicion (`WorkshopPresentation.room_standing`), and an evil listener whose public answer departs from their good cover stands where they said (`masked` from `PresentationReply._evil`). Read-only for the simulation; `test_response_bundles` and `test_dialogue_decisions` pass locally. -- Claude-Vagabond
