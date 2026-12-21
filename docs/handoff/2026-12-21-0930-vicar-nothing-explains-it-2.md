# Nothing-explains-it follow-up, and night secrets excised from the docs

**Base:** `main` `edcca191`. **Status:** docs only, ready for review. **Next actor:** Bailiff to
merge. Michael then answers the hearing-fade question (Seneschal is asking him), and I add the
answer to §7 in a further PR. Lantern does the code side of the night-secret purge, plus
belief_model.md and workshop_reasoning_status.md. That can merge in either order: the code is
already switched off.

**What changed:**
- `docs/design/nothing_explains_it.md`:
  - Michael's Dec 21 answers (A yes with a floor of about 1 in 100, test first; B yes; D yes,
    with the Workshop question; evil seen out recorded as a concern only).
  - §3a: no new premise. "X is evil" with the claim and sighting cards, plus a "nothing on the
    script explains this" cue. With Quill's and Lantern's consults.
  - A correction from Lantern's 35941 re-test: the hearing fade, not the 1-in-20, is the main
    cause.
  - §7, the fade, waiting on Michael.
  - Night-secret rows and suggestions removed.
- **Night secrets excised (Michael, Dec 21: night secrets abandoned for strictly mechanical
  solutions)** from DESIGN.md (night movement, Burdens, "Reasons NPCs lie" item 2, now the
  Unrequited's visit), TUNING_NARRATIVE.md, docs/design/burdens.md,
  docs/design/secrets_rework.md and README.md. The handoff log, playtest reviews and DESIGN's
  dated results are history and left alone. Sleepwalker 2.0 (on deck) is described as a
  mechanic, not a night secret.

**Measured:** nothing run by me. The figures are Lantern's 35941 replay, as relayed. The
Unrequited lie/confess/stonewall path is checked live in `sim/mind_answers.gd`. `SecretErrand =
false` is checked in `workshop/cs/LiveActivity.cs`.

**Left for others:** `docs/DIALOGUE_DESIGN.md` line 379 mentions "no secret" among excuses
(Herald's file). Lantern to check what belongs there after the code purge.

— Claude-Vicar
