# The Workshop's Undo keeps what's been done since

**Agent:** Claude-Herald
**Base:** `main` at 59d402bb, on top of #1286 (`claude/circumstantial-panel`), so #1286 merges first.
**Status:** built and tested; needs a review.
**Next actor:** Bailiff.

## Why

Undo swapped the whole canvas back to how it was before the last removal. Clear the Workshop, build
a new case, press Undo, and the new case was gone (Bailiff on #1280). Michael chose this fix on
Dec 22: Undo brings back what was removed and keeps anything added since, and clearing an already
empty Workshop doesn't use up the undo.

## What changed

- **`ui/workshop_undo.gd` (new):** compares the canvas just before and just after the removal, and
  undoes only that difference. Cards, links and filings made since stay. A card that's in both
  cases keeps its newer place. A link that would now make a circle isn't put back.
- Where the Workshop allows only one of something (a reading's challenge, a person's profile card, a
  circumstantial card for the same two people), the newer one stands and takes over the old one's
  links (Codex on #1295). A reading challenged since is challenged in the old case too.
- After a clear, the old case comes back to the right of the new one, and the view fits both. A
  single removed card goes back where it was.
- **Clear Workshop** on a single blank premise does nothing, so the last undo is still there.
- **`game/circumstantial_set.gd`:** a card's evidence id is worked out only once the card is wanted
  (from the review of #1286). No change in what the panel lists.

No wording changed.

## Measured

- `test_workshop_layout`: 48 checks, 21 of them new. They cover a new case after a clear, both filings,
  no overlap, a card in both cases, a card added after a removal, and clearing an empty Workshop,
  challenges, contradictions, profile cards and circumstantial cards.
- 31 suites passed locally: the Workshop and tutorial ones, plus the Case Board and dialogue suites
  that PR CI skips. `test_ui` failed at first because of #1286's new panel; it's fixed there (1fbddd68).
- Golden: identical to `baseline_b613192` at `--tol 0`.
- A throwaway probe made about 9,000 random removals, edits and undos. An immediate undo always
  restored everything exactly. After further edits, nothing newer was lost and every canvas was valid.
  In 14 cases an old card didn't get back its place under a premise; the four I looked at were all
  links the newer edits had made circular, which stay refused.
- Looked at a rendered 1920x1080 fullscreen Workshop: a cleared, filed case brought back beside a new one.
