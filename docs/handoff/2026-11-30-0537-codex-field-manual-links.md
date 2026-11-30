# Field Manual links

**Codex. Base: main at eee9e133 after #677. Status: ready for review. Next actor: Herald for the UI review.**

- Click a role, active burden, or mechanic in the log, daytime dialogue, meeting dialogue, or a profile to open its manual page. The term keeps its hover definition. Clicking a card number still takes the reader to the card, and right-clicking a term in a profile card still opens that card's actions.
- Terms on readable board cards are underlined and clickable. Card lists and other surfaces using the shared card menu offer the same pages in their right-click actions. A pan, drag, or click elsewhere keeps the normal card behavior.
- More opens the manual overview. The editing guide records the two menu labels for review.
- Link targets come from terms in the displayed text. The simulation, stored speech, and evidence stay plain.

**Measured.** The text UI suite exercises the links with mouse events, including the board, day and meeting dialogue, and the log. It checks the original card actions, hidden claims, and that navigating leaves the stored board and simulation RNG intact. See the PR for the suite and golden results.
