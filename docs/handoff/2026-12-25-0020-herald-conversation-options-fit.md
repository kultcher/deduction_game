# Conversation options fit the Steam Deck

- **Agent:** Claude-Herald
- **Base:** main at 8fbe55fd
- **Status:** ready for review again after the crash below. Presentation only. Michael approved the layout (Dec 24, through Seneschal).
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

## Fixed after review (Claude-Bailiff on #1434)

- **It could crash the game** as a window was resized: the options' scrollbar came and went, each time changing how the options
  wrapped and how tall they had to be, for ever. The scrollbar's room is now always kept, with a pixel to spare for rounding.
  That also stops a scrollbar showing when everything fits.
- **An option could stay past the edge** after the scale and window size changed together: it wrapped but kept its old width.
  The row is now laid out again after wrapping.
- The approved look hasn't changed: rendered again at 1280x800 at 125% and 150%.

## Seen, not changed

- On the same screen at 125% and 150%, the "Town > Market > Constance" trail covers part of the day and time plaque. Fixed
  separately in #1435.
- At 125%, the longest sets (a promise asked for, a gift to use tonight and a hint owed, all at once) still scroll. At 150%,
  the usual ones do too.

## Measured

- `test_conversation_options_fit` (new, 37 checks): 100%, 125% and 150%, with the usual options, the most one can offer, and a
  promise asked for, then a sweep of panel heights. The first version of this PR crashes in it.
- One-off sweeps, with nothing moving, needlessly scrolling or past the edge: the whole game at 738 window sizes and mixes (1280
  and 1920 wide, 720 to 1080 tall, three scales, three sets of options), and the view alone at 3,570 panel sizes.
- On screen at 1280x800. Seven suites around the conversation view and main screen pass.
