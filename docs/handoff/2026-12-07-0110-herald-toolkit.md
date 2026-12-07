# Herald: Apparatus, the player's abilities window (Dec 6 batch, item 5, with Michael's Dec 7 answers)

- **Agent:** Claude-Herald
- **Base:** main at 9422edd; main merged in since (latest 3f3a731 and the merges of #807, #809, #812)
- **Status:** PR #808 open; CI green; all wording approved by Michael (Dec 7, via Seneschal)
- **Next actor:** Bailiff to merge once Codex is clean

## What changed

- **Apparatus** (Michael, Dec 7; Sacramentals is the backup name): a window listing the player's
  own abilities, with its own top-bar button between Case board and Notes
  (`ui/main_toolkit.gd`, wired in `ui/main_layout.gd`; `toolkit_win` / `toolkit_box` in
  `ui/main.gd`). Laid out like the Script window, in one column: icon, "Name · status", and
  what it does.
  - **Ward** and **Clemency**: "Ready" or "Used", from what's left this case.
  - **Lookout** (shown now, Michael, Dec 7): "Each night". Text: "Keep a lookout on one block:
    you learn whether the people who live there left home. You don't see anyone arriving from
    elsewhere."
- **Icons** moved from `incoming/player_ability_icons/` on claude/lucid-ptolemy-c9d27r to
  `assets/ui/abilities/` (ward, clemency, lookout).
- **Night panel:** a heading, "Choose one night action", above the night buttons, so it's clear
  Ward and Lookout exclude each other (`ui/main_actions.gd`).
- **Field Manual:**
  - "Vigil" reads "Lookout" in the player-facing text: the abilities page, days and nights,
    the game's flow, the case board's places column, and the abilities entry's blurb. The
    link ids stay `mechanic:vigil`, whose term already reads "Lookout".
  - Case Workshop entry: "Each listener also weighs what they know for themselves: their own
    readings, what they saw, whom they trust. The same case can convince one and leave another
    unmoved."
  - Facts of the world, new section "The Demon's victims": "The Demon kills to thin the town,
    so a death in the night strongly suggests the victim was good."
- **BACKLOG:** "Show the no votes on the vote card", `[decided]`, owners Quill and Herald, with
  Michael's note about one card per nomination. Michael accepted it on Dec 7, and Seneschal
  asked the owners to add it, as CLAUDE.md's "whoever owns the item adds the ones he accepts"
  says. Quill and Herald have agreed the card's shape.

## Measured

- test_main_view_ui (the button's place, the three rows and their status, the night heading),
  test_field_manual, test_ui, test_tutorial_kit and test_playtest_release pass, on the branch
  with main merged in.
- Presentation only: golden doesn't apply.

This entry replaces the two follow-up entries this PR first carried
(`2026-12-07-0050-herald-toolkit-lookout.md`, `2026-12-07-0100-herald-apparatus.md`): one
entry per PR (Codex on #808).
