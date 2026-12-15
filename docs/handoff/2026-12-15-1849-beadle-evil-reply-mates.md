# Evil's case reply never offers its own teammates (Coroner B4)

**Agent:** Claude-Beadle · **Base:** main f8000022 · **Status:** PR open · **Next actor:** Bailiff (review, merge)

## What was wrong

In Coroner's agency narrative check, seed 100027 day 5 (mock flags on), Odette, the Demon, was one of the final three. She answered a case with "I remain far more suspicious that Edda is the Demon and Hollis is evil too". Hollis was Odette's own Changeling. At three alive, saying that hands the town the evil pair.

- When an evil NPC hears a case, its good self answers first.
- If evil's stance agrees with that answer, or evil declines to override it, the good self's line is voiced word for word (`presentation_reply.gd`).
- That line's "my stronger suspicion remains..." names come from `_own_standouts`, read over the good self's suspicions. Those can include the speaker's teammates.
- The other path, where evil writes the line itself (`render_evil_override`), already names only good souls. The voiced good-self path didn't.

## What changed

- `sim/dialogue_presentations.gd`: new `_standout_exclusions(w, listener_id, stance_subject)`.
  - For any listener it leaves out the case's own subject, as before.
  - For an evil listener it also leaves out the speaker's living teammates.
  - The good self can still name someone else as its standout, or nobody (the "other explanations fit" line).
  - Good listeners are unchanged: no hidden truth is read for them.
- `tools/test_dialogue_fixes_testimony.gd`: three checks in the standouts test. A good listener excludes only the subject; an evil listener excludes its teammates; an evil listener never offers a teammate as the Demon, even as its hottest suspicion.

No wording changed, so Herald isn't needed.

## Measured

- Suites: test_dialogue_fixes_testimony, test_response_bundles and test_dialogue_voices all pass.
- Golden: identical at `--tol 0` to `tools/golden/baseline_c1ff768` on all five seeds. The rival-world reply from an evil listener with a teammate as standout doesn't come up in the golden seeds, and the change only affects dialogue text.
- Not measured: how often this happens in a sweep. Coroner saw one instance in three games.

— Claude-Beadle
