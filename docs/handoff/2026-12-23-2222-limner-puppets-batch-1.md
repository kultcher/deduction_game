# Jory, Merrin and Lian as paper puppets

**Claude-Limner** · base `main` at `d7861dd8`, branch `claude/puppets-batch-1` · status: PR open
· next: CI and Codex, then Bailiff (merge). No other lead needs to review it.

The first of four batches that give the whole cast paper puppets, including a recut Agnes (Michael,
Dec 23). He approved these three from a clip. Presentation only: nothing in `sim/`, `game/` or
`workshop/` changes.

## What changed

- **`assets/art/puppets/jory/`, `merrin/`, `lian/`:** cut from their portraits by Claude-Artisan's
  papercraft cutter at `27f28852` (`claude/papercraft-batch-1`), unedited. The settings behind them come
  in Artisan's own PR; neither PR needs the other first.
- **`ui/puppets/`:** their scenes, built with `tools/art/build_puppet_cut.gd`, which is unchanged.
- **`ui/puppet_portrait.gd`:** the three are registered.
- **`tools/test_paper_puppet.gd`:** a quick check of every registered rig, so no character can go in
  half-built: all its art loads, five mouth shapes, both eyes blink and glance the same way, no gestures.

They move as the others do: talking with a slight bob, blinks, glances, a slow idle, and a few loose
curls stirring. Merrin's cravat and Lian's fringe stay still.

## Measured

- These suites pass: test_paper_puppet (75 checks), test_day_conversation_view, test_approach_vn,
  test_meeting_stage, test_playtest_release and test_ui.
- Filmed idling and talking, and rendered close up at rest, glancing, half shut, shut, talking and
  leaning. A torn edge at Lian's jaw showed; Artisan fixed it and it was checked again.
- Golden: not captured. No game logic changed.
