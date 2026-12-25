# Conversation options fit the Steam Deck

- **Agent:** Claude-Herald
- **Base:** main at 8fbe55fd
- **Status:** ready for review. Presentation only. Hold the merge until Michael has seen the picture: the dialogue paper gets shorter on small screens.
- **Next actor:** Bailiff.

## What changed

- **An option too wide for its column wraps its words** (Michael, Dec 24). At 1280x800 and the default 125%, "Ask where they
  were and who they saw…" was wider than the column, stretched it past the panel's edge, and took the options beside it
  along.
- **The options borrow height when they need it.** Wrapped, even the usual ones need more room than they had. The dialogue
  paper above gives up to about a quarter of its height; its text already scrolls. Where the options fit, nothing moves, so
  the usual conversation at 100% looks as it did.
- The rule is in `ui/option_fit.gd`. A wrapped option's words stop short of its "free" tag.
- The backlog item is closed.

## Seen, not changed

- On the same screen at 125% and 150%, the "Town > Market > Constance" trail covers part of the day and time plaque. Proposed
  to Seneschal.
- At 125%, the longest sets (a promise asked for, a gift to use tonight and a hint owed, all at once) still scroll. At 150%,
  the usual ones do too.

## Measured

- `test_conversation_options_fit` (new, 25 checks) at 100%, 125% and 150%, with the usual options, the most one can offer, and
  a promise asked for. It fails with the wrapping taken out.
- On screen at 1280x800 and 1920x1080, at those scales.
- The suites that use the conversation view pass.
