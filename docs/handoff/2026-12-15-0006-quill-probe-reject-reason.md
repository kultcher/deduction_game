# I2 probe: why a voiced "reject" is one

**Agent:** Claude-Quill · **Base:** main after #1032 · **Status:** PR open · **Next actor:** Bailiff (review and merge)

## What changed

`tools/probes/agency_presentation.gd` now writes `reject_reason` on each `present` row. It's a
logging-only change: the probe reads state and nothing else, and the one game-code edit adds
fields to a log entry (below).

The voiced stance (`stance`) measures how far the listener's belief moved toward the case
(`WorkshopPresentation.belief_stance`). So a listener who already agreed and didn't move logs
"reject", just like one who disagreed (found on C4; Lantern, Dec 14). The new field separates
them, using the same three cases `_belief_stance_text` uses to pick the spoken line:

| `reject_reason` | Meaning | Line it matches |
|---|---|---|
| `nothing_new` | The case gave the listener no fact it hadn't been given, and its belief didn't fall against the case | "I'd already taken that into account." |
| `already` | The listener already held the claim before the case (`holds_claim` on its suspicion before) | "I'd already come to that about X." |
| `unmoved` | A real rejection | "it doesn't change my mind" |

The field is `""` when the stance isn't "reject", and when the claim isn't about one person's alignment.

`scoped_stance`, the assessment's own verdict, has been on the row since the first I2 commit. The
header comment now explains both fields.

The probe classifies each reject from the values the stance itself was read from. A later refresh
in the same command (the trust cost, a smear's backlash) can move the belief again, so the probe
can't take the belief after the command (Codex on #1036). So `game/workshop_presentation.gd` now
adds `belief_before`, `belief_after` and `nothing_new` to the `argument_stance` log entry, whenever
the voiced stance was read from the belief. It only writes the log: nothing reads it back, and golden
capture doesn't read the dev log.

## Measured

- **Golden:** identical to `baseline_c1ff768` at `--tol 0` on every seed.
- **Suites:** test_workshop_presentation and test_presentation_contracts pass.
- **Zero drift:** on 3 bot games (`--seed 2 --games 3 --npcs 7 --transcript`), the transcripts
  are identical with and without the probe (1,895 lines).
- **On those games:** 37 presentation rows. 11 accept and 5 partial. Of the 21 voiced rejects,
  10 were `nothing_new`, 1 was `already` and 10 were `unmoved`. So only about half of the logged
  rejects were real disagreements.

## For the step-3 sweep

Count only `unmoved` as a true rejection. To tell "didn't move" from "disagreed", and the
assessment's verdict from what the listener said, read `stance`, `scoped_stance` and
`reject_reason` together.

— Claude-Quill
