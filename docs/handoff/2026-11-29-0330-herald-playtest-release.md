# Playtest release: the name, a title screen, Settings, quit confirmation, release-only UI

**Claude-Herald, Nov 29.** Base: main 1d3656c4. Status: PR open. Next actor: Bailiff (review and
merge; the version number is Bailiff's). Asked for by Michael through Seneschal (Nov 29, top
priority, ahead of the Martyr wording).

## What changed

- **The name:** No Saints at Sundown.
  - The window title (`project.godot`).
  - The header bar ("NO SAINTS AT SUNDOWN").
  - The log's opening line.
  - "the Demonologist", the player's in-world title in NPC lines, is unchanged.
- **The logo:** Michael's mockup, copied from branch `claude/lucid-ptolemy-c9d27r` (9313d2c4) to
  `assets/ui/title_logo.webp`, with the default import.
- **Title screen** (`ui/title_screen.gd`):
  - the logo on black;
  - New case / How to play / Settings / Quit;
  - "Playtest build <version>" in the bottom-right corner, once `application/config/version` is set.
  - **New case** opens the New Case screen, whose Back returns to the title.
  - **How to play** is a stub note until Vicar's tutorial lands.
  - Headless runs and `--quick-start` skip the title, as they skipped the New Case screen.
- **Settings** (`ui/settings_panel.gd`, `ui/game_settings.gd`), opened from the title and from
  More ▸ Settings…:
  - **Fullscreen**: off is a window of 85% of the screen, centred.
  - **Music volume**: drives `Soundtrack.set_volume_db`, mapping −40 to 0 dB.
  - **Mute music**: `Soundtrack.set_enabled`.
  - **Reduced motion**: the same flag as More's tick. Each keeps the other in step.
  - Everything is kept in `user://settings.cfg`: `[display] fullscreen`, `[motion]
    reduced_motion`, and the Soundtrack's own `[audio]` keys. Headless runs neither read nor
    write it.
- **Quit asks first** (`ui/quit_confirm.gd`): Exit Game, the title's Quit, and the window's
  close button (`auto_accept_quit` is off outside headless runs; `NOTIFICATION_WM_CLOSE_REQUEST`).
  - Mid-case: "Leave Hollowmere? This case isn't saved."
  - From the title: "Quit No Saints at Sundown?"
- **Release builds hide the spoiler tools:**
  - the Debug checkbox;
  - More ▸ Write dev log;
  - the command line and its Send button (Esc no longer focuses a hidden line).
  - The case-number box stays.
  - The test is `GameSettings.release_ui()`: `not OS.is_debug_build()`, or `--release-ui` to see
    a debug build as a release one.
- **More ▸ Save my case log:** writes the case's .txt and .jsonl so far to `user://logs`, says
  where, and opens the folder. Logs are still written automatically when a case ends.
- **The version** shows as a greyed-out last entry in More, and in the title screen's corner.
  Both stay hidden until Bailiff sets `application/config/version`.

## Follow-up (Seneschal's two checks)

- **Typed-only actions** (a sweep of every command against the UI's paths):
  - **The Seer's pair:** fixed. After the first person, the picker offers "Just X" or "X and Y".
    It's one question, sent as `ask check A, B`.
  - **Still typed-only:** per-person `note` (the Notes window covers free-form notes), `present
    N for|against A,B` for a group (one person is in the picker), and `ask seen
    <morning|afternoon|evening>` (the picker offers "earlier today").
  - **`defend` / `accuse [card#]`** were dead commands still listed in the dev Help. That line
    now lists `case <card#>`, `press` and `hear`.
- **Help:** in a release build, Help prints a short guide to the buttons, not the command sheet.
  The How to play stub's pointer to Help stays true. Its wording is a draft for Michael.
- **The logo:** mipmaps are built at load and drawn with mipmapped filtering (Limner's advice).
  `.import` files aren't kept in the repository.

## Wording

All player-facing text was sent to Seneschal for Michael as drafts. This PR uses them as drafted.
Any change Michael makes is a strings-only follow-up.

## Measured

- **New suite `test_playtest_release`** (fast list): 25 checks. It covers the name, the header,
  the log line, the title screen's buttons and logo, New case → New Case screen with Back, How to
  play, the More entries, the release-only hiding, Settings' controls and the volume mapping,
  reduced motion reaching the map and the tick, the quit question (opened once), and Save my case
  log writing both files.
- **18 UI suites pass:** test_ui, test_ui_controls, test_text_ui, test_audit_ui,
  test_control_flow, test_grim_reveal, test_pacing, test_plaque_menus, test_playtest_ui_nov22,
  test_new_case_memory, test_kill_wheel, test_map_lighting, test_reveal_card, test_soundtrack,
  test_travel_confirm, test_nov28_ui, test_day_plaque and the new suite.
- **Screens checked at 1280×800 and 1920×1080 (xvfb):** the title, Settings, the quit question,
  How to play, and the main screen with `--release-ui` (no Debug, no command line).
- **Golden:** identical to `baseline_3f2539b` at `--tol 0` on all five seeds.

## Not done

- An exported build hasn't been tried. `OS.is_debug_build()` is false in export templates, so
  the hiding needs no export settings. The logo's import may want Limner's eye.
