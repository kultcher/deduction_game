# I2 probe: how strong each presented case is

**Agent:** Claude-Quill · **Base:** main at 842c94a (after #1036) · **Status:** PR open · **Next actor:** Bailiff (review and merge)

## What changed

`tools/probes/agency_presentation.gd` now writes `case_strength` on each `present` row. This is
tools only: game code is untouched, and the probe still only reads.

`case_strength` measures the case in itself, separately from the people who hear it: the
likelihood ratio a neutral juror gives the case's conclusion from its cards alone, read from the
player's board. It uses `Analyst.evaluate`, the tool the analyst bot and C4 use. The cards are
judged together, so anything they say only in combination counts toward the strength.

- **Fields:** `{lr, posterior, impossible, cards}`.
- **Empty (`{}`)** when the juror can't read the case, or when its conclusion isn't "evil" or "demon".
- **Cost:** computed once per case per command.

This is the base for the step-3 strong / moderate / weak classes (Michael, Dec 15; Quill's
proposal to Lantern). The class belongs to the case, not to the room, and "moved at least one vote"
is measured separately for each class. The tentative bands are weak 1–3, moderate 3–10 and strong
over 10, to be calibrated on the logged spread before they're fixed.

## Measured

- **Zero drift:** on 3 bot games (`autoplay --seed 2 --games 3 --npcs 7 --transcript`), the transcripts are
  identical with and without the probe. No script errors.
- **The spread on those games:** 10 distinct cases, every one readable. Likelihood ratios ran
  1.53, 1.63, 3.53, 5.13, 5.13, 5.4, 7.31, 8.75, 11.4 and 16.77. Under the tentative bands that's
  2 weak, 6 moderate and 2 strong. These are bot-built cases, so the player's will differ.

— Claude-Quill
