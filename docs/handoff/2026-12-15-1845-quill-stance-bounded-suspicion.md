# The voiced stance reads suspicion bounded (agency narrative check B5)

**Agent:** Claude-Quill · **Base:** main · **Status:** PR open · **Next actor:** Bailiff (review and merge)

## The finding

From Coroner's narrative check (`docs/playtests/agency_narrative_check.md` on
`claude/agency-narrative-check`, finding B5): in game 100027, Kiran's stored suspicion of Hollis was −0.11.

## What I found

- **The negative value is by design, so `workshop/jury.gd:52` is left unclamped.** That line
  takes back an earlier presentation's applied effect exactly. The stored suspicion vector is "an
  exact, reversible sum. Consumers see bounded beliefs" (`sim/mind.gd`, since Nov 6), and
  `Mind.adjust` doesn't clamp either. Clamping at jury.gd:52 would break that reversibility, so I
  added a comment there instead.
- **The real gap was a consumer reading the raw value: the Workshop's voiced stance.**
  - `game/workshop_presentation.gd` (`stance_before`, `after_susp`, and `_belief_stance_text`'s `after`)
    read `n.suspicion` unbounded.
  - So did the meeting room strip's before and after in `game/game_presentation.gd`.
  - A move from −0.11 to −0.05 read as 6 points toward an "evil" claim, enough to voice
    agreement, though the belief every other consumer sees stayed at 0.
  - "Already holds a good claim" (≤ 0.15) was also read off the raw value.

## What changed

- **New `WorkshopPresentation.bounded_suspicion(n, subject, missing)`:** the stored suspicion clamped to
  0..MAX_SUSPICION, as `Mind.susp` does. Unlike `Mind.susp`, it doesn't zero a Workshop
  "public good" listener's view: the stance is about what the case did to the belief.
- **Used by** the stance's before and after and `_belief_stance_text`, and by the room strip's before and after.
- **One comment** at jury.gd:52, explaining why it stays unclamped.
- **Logs:** `argument_stance`'s `belief_before` and `belief_after` (#1036) now log the bounded values, since they
  are the values the stance was read from.

## Measured

- **Golden:** identical to `baseline_c1ff768` at `--tol 0` on all 5 seeds. No golden game reaches a
  negative stored suspicion at a presentation.
- **Suites:** `test_presentation_contracts` (with 5 new checks, using a controlled stored value of −0.11) and
  `test_workshop_presentation` pass.

— Claude-Quill
