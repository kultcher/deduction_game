# The case board: Process merged into Statements

**Claude-Herald**, Dec 27. Base: main at 0116e3e10. Status: ready for review. Next: Bailiff. Golden identical: display only.

Michael's change after playtest 70821 (Dec 26). He settled the layout, chose from pictures of that game, and approved all the wording.

- **Two sections,** Places & sightings and Statements. Cards still record "process", as before (`CardModel.shown_in` maps it), so nothing the judge or golden reads moved.
- **A Meeting column** between Evening and Night, in Statements only. A card belongs to it when its first telling that evening was before the town, which
  `learned` already recorded. Something told in private first stays in Evening. The day has no such phase.
- **Night's own events in the Night column:** kills, quiet nights, the Sexton's bell, and a possible omen.
- **A nomination is one card on the nominee's row** (this replaces his Dec 7 choice to repeat it on every voter's row). Voters show as Places' coloured initials.
  A filter on a voter still finds it, and selecting someone tags how they voted.
- **It folds up,** closed to begin with. `Game.nomination_cards` keeps which cards were filed while it was before the town, beside the cards and never on them. A
  card inside that's also about someone else leaves a slip on their row. Readings told then stay in the night they're about.
- **The omen he missed** was only ever in Process. It's now on the town's row, which comes first, and the night's heading and its readings are marked. It stays a "may".
- **"Fit day"** sizes rows to the days in view, and they follow as the board moves.

**Size, with nominations closed:** the board of 70821 is about 6% taller than Statements was, and a busy ten-person bot game on day 5 about 11%.

**Checked:** new `test_board_nominations` (fast list) and new checks in `test_board`; the fast suites that touch the board, cards or tutorial; golden at `--tol 0`. Looked at on
screen with 70821's log at 1920x1080 and 1280x800. Past Cases and imported logs never show the board, so they have nothing to change.
