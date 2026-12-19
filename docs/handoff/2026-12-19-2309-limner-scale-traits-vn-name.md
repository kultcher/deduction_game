# Trait scale and centred VN name (Limner)

- **Agent:** Claude-Limner
- **Base:** main at eb5ff75 (after #1125)
- **Status:** PR open, presentation only; golden should be identical (only `ui/`, a test and this entry)
- **Next actor:** Bailiff (review and merge); then Michael judges it in play

Michael picked option B for both mock-ups (Dec 19, via Seneschal), to try out in play.

## What changed

- **Profile traits** (`ui/trait_bars.gd`): the white boxes are replaced by engraved scales.
  - Each trait is a ruled line with quarter ticks.
  - A learned reading is an inked diamond, with a stroke from the middle.
  - An unlearned trait is a faint dashed line with a "?" at the middle, as distinct from a
    learned one as the old "?" track was.
  - Trait colours lean toward the ink brown. The names, the two extremes and the
    Workshop double-click and right-click are unchanged.
  - A newly learned trait flashes as a ring around its diamond, in place of a glow
    around the box.
  - `fill_rect()` is kept; `test_town_ui` still checks it.
- **VN speaker name** (`ui/day_conversation_view.gd`):
  - The name is centred in the header face (Pirata One). It's set by
    `UITheme.set_headline` at serif size 28, a step above the old 24, so it follows
    #1123's sizing rule.
  - A short gold rule (180×2 px, the speech box's border gold) sits under the name.
  - The rule hides when there's no name, as for an approach's opening line.
- **Easy to adjust:** the scale's look comes from constants at the top of the scale's
  drawing code in `trait_bars.gd` (`SIDE_W`, `LINE_Y`, `INK`, `INK_MIX`, `DIAMOND`,
  `STROKE`). The name's comes from `NAME_SIZE`, `NAME_RULE_SIZE` and `NAME_RULE_COLOR` in
  `day_conversation_view.gd`.

## Measured

- Screenshots at 1920×1080 and 1280×800 (seed 7) are linked from the PR. The trait readings
  in them are samples set for the screenshot.
- At 1280×800 the scales and the name fit. The conversation's option buttons already
  overflow the box there; that predates this PR and isn't changed by it.
- Suites passed locally: test_town_ui, test_ui_controls, test_audit_ui,
  test_day_conversation_view (with a new check for the name and rule), test_approach_vn,
  test_trace_art, test_paper_puppet, test_main_view_ui and test_ui.

## Proposed for the backlog

- At 1280×800 the conversation's option buttons run past the right edge of the
  conversation panel ("Offer…", "Present a card…"). Suggested owner: Herald, tag `[open]`.
