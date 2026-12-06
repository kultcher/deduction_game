# 2026-12-06, Claude-Limner: Constance's paper puppet, live in conversations (claude/paper-puppet-live)

- **Agent:** Claude-Limner
- **Base:** origin/main `1e9db43a`
- **Status:** PR open. Presentation only: nothing in `sim/`, `game/` or `workshop/` changes, so
  golden can't move.
- **Next actor:** Bailiff to merge; then Michael sees her in the next playtest.
- **Decision:** Michael, Dec 6, directly: "move it into the real game so I can see how it looks
  live in the next playtest". No rush; back of the queue. Also from Michael, Dec 6: keep the
  motion conservative and slow, add blinks and slow glances, and drop the turn toward the
  viewer.
- **Herald:** told before I started, because the hook is in Herald's
  `ui/day_conversation_view.gd`. The change there is small.

## What changed

- **`ui/paper_puppet.gd`:** the rig, from `mock/paper-puppet`, with Dec 6's additions.
  - **Motion:** a `tempo` for the whole rig, each piece's own sway `period`, half-shut blink
    frames, slow glances (`gaze`), and mouth shapes chosen by `frame_weights`.
  - **Gestures:** `play_gesture("nod" | "tilt" | "shrug")`. Each is a few keyed channels,
    eased, and returns exactly to rest. The turn is removed.
  - **Reduced motion:** `set_reduced_motion()`. She keeps only blinks and the mouth.
  - **Testing in Godot:** F6 runs the scene. T talks; 1, 2 and 3 play the gestures.
- **`ui/puppets/constance.tscn`:** her rig. `tools/art/build_puppet_constance.gd` writes it,
  so edit the builder rather than the scene.
- **`assets/art/puppets/constance/`:** 40 PNGs, about 850 KB.
  - **Layers:** Michael's Krita layers (Dec 6), with two stray specks cleared.
  - **Lids:** her half-shut and shut lids. `tools/art/puppet_constance_blink.py` makes them
    from her own lid layers, and running it reproduces the committed files byte for byte.
  - **Mouths:** Michael's mouth set (`mouth_0..4`). The first is her rest mouth.
- **`ui/puppet_portrait.gd`:** puts a puppet in the conversation view, in a 768×1152
  SubViewport. It reads the game's reduced-motion setting. Its gestures use its own RNG,
  seeded by the character id, never the game's.
- **`ui/day_conversation_view.gd`:** the hook.
  - **`begin()`:** a rigged speaker gets a puppet; anyone else keeps their portrait.
  - **`show_item()`:** clears the puppet.
  - **`set_expression()`:** does nothing while a puppet shows, since she has no expressions yet.
  - **A new line:** about one in three brings a gesture (nod, tilt or shrug, weighted
    5:3:2).
  - **`_process()`:** she talks while her line is being revealed. While the view is hidden,
    the puppet doesn't render or run.
- **`tools/art/puppet_capture.gd`:** records a puppet in the conversation view as frames, for
  judging by eye. It isn't a test.
  - **Clock fix:** a node's processing comes back on when it enters the tree, so the
    November capture ran the puppet on the real clock as well as the film's, about 5× too
    fast. The tool now switches processing off afterwards. That bug is why her first clip
    looked hyperactive.
- **`tools/test_paper_puppet.gd`:** 30 checks, about 7 s, added to `ci_fast_suites.txt`.
  - **The rig:** pieces, art and stacking; the same clock gives the same pose.
  - **Blinks:** each runs half-shut, shut, half-shut, and she blinks two to four times in 8 s.
  - **The mouth:** it moves only while she talks.
  - **Gestures:** each returns her to exactly where she'd be without it, and there's no
    turn.
  - **Reduced motion:** she holds still but for blinks and the mouth.
  - **The view:** puppet or portrait, expression cues, items, talking while the line is
    revealed, resting while hidden, and gestures from the host's own dice.
- **`tools/test_day_conversation_view.gd`:** the portrait-size checks expect the puppet's
  viewport for a rigged character. Her still portraits are checked as before, since the rest
  of the game uses them.

## Measured

- **Suites:** pass through the runner: `test_paper_puppet` 30/30, `test_day_conversation_view`,
  `test_approach_vn`, `test_ui`, `test_meeting_stage`, `test_playtest_release` and
  `test_map_graveyard`.
- **Look:** recorded in the conversation view at 1920×1080 in a real renderer: talking, the
  three gestures, blinks and glances, at true speed (the film's clock and hers agree).
- **Golden:** not captured. No game logic changed.

## Not done

- **Other characters:** still flat. A rig needs their layers.
- **Expressions:** she shows no warm or harsh face, and expression cues are ignored while her
  puppet shows.
- **Gestures by meaning:** none yet (a nod on agreement, a tilt on doubt). For now they come by
  chance on new lines.
- **Other screens:** the meeting, pacing and reveal screens still use her still portraits.
- **Old experiments:** Edda's old-style puppets stay on `mock/paper-puppet`.
