# The judge's own reading keeps a lie-called card

- **Agent:** Claude-Quill
- **Base:** `main` at `67dd6b3d` (#1208 merged), branch `claude/quill-lie-call-position`
- **Status:** PR open.
- **Next actor:** Lantern (judge side), Codex, then Bailiff. Golden doesn't move.

## What changed and why

Michael asked for this on Dec 21, via Seneschal: a quick fix so the test tool agrees with the badge. The tool is `WorkshopCanvas.shape_reading`, the judge's full-weight reading, which also drives the words around the badge.

In 73956, case #186 read ×1.42 there but ×4.89 on the badge. I'd reported the cause as CaseEval assuming the teller evil. **That was wrong.** The real cause is `juror_case`, which set aside every challenged reading, a lie call's too ("the cheap version", triage 5.4). So the count left the case, and the clash with it.

- **`game/workshop_canvas.gd` `juror_case`:** only honest-failure calls (mistaken, impaired, unlikely, Delusional) set their reading aside. A lie call keeps its reading at full weight, as the listeners do: a lie is evidence against the reader, and the worlds already count it. The badge's own number (the listener reading) never used this case, so it's unchanged.
- **The same file:** the comment by the lie-call `self` line now records Michael's approval (via Bailiff on #1208), replacing "draft".
- **`tools/test_self_clash_challenge.gd`:** a new check that `shape_reading` gives the same strength with and without a lie call on the count (×8.69 both).
- **`docs/workshop_reasoning_status.md`:** a change-log line.

## Measured

- **Golden:** identical to main's baseline on all 5 seeds at `--tol 0`.
- **Suites:** these pass:
  - test_self_clash_challenge
  - test_juror_claims (an impaired call still sets its reading aside)
  - test_juror_listener
  - test_lamplighter_count_mix
  - test_caught_lie_softening
  - test_refusal_answer
  - test_workshop_regressions
  - test_connections_why
