# Constance recut from her papercraft portrait

**Claude-Limner** · base `main` at `a257fe8a`, branch `claude/puppet-constance-recut` · status: PR open
· next: CI and Codex, then Bailiff (merge). No other lead needs to review it.

Constance's puppet was made from Michael's older hand-cut layers in flat colour, so she looked out of
place beside Agnes, Edda and Nisha. Claude-Artisan cut a new one from her papercraft portrait, and
Michael approved replacing her (Dec 23). Presentation only: nothing in `sim/`, `game/` or `workshop/`
changes.

## What changed

- **`assets/art/puppets/constance/`:** the new layers and `manifest.json`, the papercraft cutter's
  output at `776d0959` (`claude/papercraft-constance`), unedited. Her old layers are gone; they stay
  in Git's history. Her cutting settings come to `main` in Artisan's own PR.
- **`ui/puppets/constance.tscn`:** rebuilt with `tools/art/build_puppet_cut.gd`.
- **`tools/art/build_puppet_cut.gd`:** reads the manifest's `sway`, for pieces that hang and swing
  stiffly. Both her earrings do.
- **Removed:** `tools/art/build_puppet_constance.gd` and `tools/art/puppet_constance_blink.py`, which
  only served the old layers.
- **`tools/test_paper_puppet.gd`:** Constance has the same checks as Edda and Nisha, plus her
  earrings. The checks for full-canvas rigs, swapped lids and gestures now use Agnes, the only rig
  still built that way.

She moves as the others do: talking with a slight bob, blinks, glances and a slow idle. Her talking
mouths follow the shapes Michael drew for her, still turned down at the corners. Her hair is pinned
up, so it moves only with her head.

## Measured

- These suites pass: test_paper_puppet (68 checks), test_day_conversation_view, test_approach_vn,
  test_meeting_stage, test_playtest_release, test_ui and test_map_graveyard.
- Filmed idling, talking, glancing and blinking, rendered close up in each pose, and captured in the
  conversation view.
- Golden: not captured. No game logic changed; CI runs it, because `tools/art/` is in the code lane.
