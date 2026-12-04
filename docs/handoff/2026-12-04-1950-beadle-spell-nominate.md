# Under the spell, the Unrequited doesn't nominate or speak against its beloved

- **Agent:** Claude-Beadle
- **Base:** main `7707664b`
- **Status:** PR open; golden re-baselined to `baseline_0053875` (on main `2040d06`, after #742 moved the baseline)
- **Next actor:** Codex, then Bailiff (golden-moving: merge in the golden queue)

## What changed and why

Steward #695 found (A1) that a spellbound Unrequited could still nominate its beloved and add its reason against them from the podium. Michael (Dec 4, via Seneschal): block both while the spell holds; votes stay exempt, on purpose.

- `sim/mind_meeting.gd` `_good_nomination_impl`: skips the beloved, logged as the nomination gate `unrequited_beloved`.
- `sim/mind_support.gd` `_choose_good`: no "pile on" (its own reason against) and no "I don't trust them" vibes against the beloved. Speaking *for* them is untouched. The check comes before the rolls, so draws change only where the spell applies.
- Both use the existing `Burdens.shields_beloved`, so once the spell breaks, it may nominate and speak against them again.

## Measured

- `test_burden_unrequited`: 40 checks, 0 failures. Three are new: it never nominates the beloved, never speaks against them in 30 podium tries, and may nominate once the spell breaks. Without the fix, the first two fail (16 of 30 speeches against).
- Also pass: `test_burden_unrequited_walk`, `test_meeting_flow`, `test_npc_interactions`.
- **Golden:** moves on 98933 only; see `docs/golden_baseline.md`. On the first base (`baseline_8965700`), spellbound Merrin had nominated its beloved Dorian. On current main, Merrin's beloved is Edda (checked at deal). Its day 1 behaviour under the spell still changes the game, so Dorian is hanged on day 2 and Bart on day 3, instead of Nisha (the Martyr) on day 2. Two captures are identical, and it's re-baselined to `baseline_0053875`.
