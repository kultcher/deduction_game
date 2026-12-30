# Slow commands and testimony no longer freeze the window

**Agent:** Claude-Herald. **Base:** main fc59eacd0. **Status:** PR open. **Next:** Bailiff. Presentation only: golden is identical.

**Why.** Michael's playtest 97629 froze on Days 4 and 5. Only a listed set of commands went to the worker thread; `hear`, `search`, `case` and others ran
on the main one. Found by Argon and Seneschal; asked for by Seneschal, Dec 30.

**What changed** (`ui/main.gd`, `ui/main_layout.gd`)
- **Every command goes to the worker, with the popup if it's slow,** unless it's on `INSTANT_VERBS`: the ones that only show something or note it down
  (the board, a profile, a guess, the map). A command nobody has listed is safe by default.
- **Quick ones don't flash the popup.** Each verb keeps its own estimate, so a slow `hear` brings the popup up at once next time for `hear` alone.
- **Testimony is on the worker from the first speaker.** It used to move there only once the town had averaged 1.5 s.
- **A click on the speaker while the next one is being worked out still counts:** it's kept, then moves the stage on.
- Headless and scripted games run everything at once, as before.

**Measured.** 97629 replayed to Day 5 on this container, other work running, so read these as proportions: `hear` 79 s, `search` 6 and 14 s, `case` 4 to
5 s, single testimonies up to 20 s. All of these are on the worker now. They take as long as they did; the window just keeps going.

**The Workshop on the same Day 5 board** (210 cards; cases #181 and #210, 5 and 6 cards), all on the main thread and left alone:

| What | Time |
|---|---|
| Test juror, first grading after opening | 0.25 to 0.55 s |
| Test juror, after an edit | 0.15 s |
| Old-news and pull steps | 0.04 to 0.12 s typical, 0.5 s at worst, only while the player's hands are still |
| The why panel | 0.5 to 1.0 s |

None of it holds the window long enough to matter. The "Connections" list (`_show_connections`) takes 2.8 s, but nothing in the game opens it: it's dead
code, to be removed with the board tidy-up.

**Checked.** `test_commands_on_worker` is new (28 checks; 13 fail on main), run headless and with a real window. It finds its town
with a bounded, setup-only search (Codex on #1703). It takes about 24 s, so it isn't on the
fast list. `test_worker_overlap` (also with a real window), `test_worker_reads`, `test_deliberating_overlay`, the two tutorial suites, `test_ui`,
`test_ui_controls`, `test_meeting_stream`, `test_meeting_stage` and `test_playtest_release` pass.
