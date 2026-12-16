# Field Manual links

**Codex. Base: main at eee9e133 after #677. Status: ready for review. Next actor: Herald for the UI review.**

- Click a role, active burden, or mechanic in the log, daytime dialogue, meeting dialogue, or a profile heading to open its manual page. Terms keep their hover definitions. Inside a profile card entry, a regular click selects the card, Ctrl-click opens the term, and right-click opens the card's actions.
- Board cards and card lists offer manual pages through their right-click actions. Single click selects a board card and double-click sends it to the Workshop.
- More opens the manual overview. The editing guide records the two menu labels for review.
- Link targets come from terms in the displayed text. The simulation, stored speech, and evidence stay plain.

**Measured.** The text UI suite exercises the links with mouse events, including board selection and activation, day and meeting dialogue, and the log. It checks the original card actions, hidden claims, and that navigating leaves the stored board and simulation RNG intact. See the PR for the suite and golden results.
