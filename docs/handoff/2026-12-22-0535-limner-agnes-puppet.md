# Agnes's paper puppet, and a calmer Constance

**Claude-Limner** · base `main` · status: PR open · next: Bailiff (merge)

Agnes is the second character, after Constance, to show as a moving paper puppet in conversations.
Presentation only: nothing in `sim/`, `game/` or `workshop/` changes.

## What she does (Michael, Dec 22)

- **Talking:** her mouth moves through Michael's five shapes, with a slight, uneven head bob that
  eases in and out.
- **Eyes:** she blinks, and now and then glances back toward the player.
- **Idle:** slow breathing and a light head drift. Her bun, curl, earring and pendant sway.
- **Not for now:** the nod, tilt and shrug. Michael isn't sold on the larger head movements.
  Their settings stay in her rig, so `line_gestures` turns them back on.

**Constance is calmed to match (Michael, Dec 22):** no nod, tilt or shrug on her lines, and the
same slight bob while she talks, in place of her steady head sway. Nothing else about her changes.

## What changed

- **`assets/art/puppets/agnes/`:** her 32 pieces, from the layers and mouth set Michael directed in
  Nano Banana 3. `tools/art/puppet_agnes_prep.py` makes them from his files: it names and splits
  them, paints what motion uncovers, evens out the blouse and teeth colours, and draws the
  half-shut and shut lids. His source layers aren't in the repo.
- **`tools/art/build_puppet_agnes.gd`** writes `ui/puppets/agnes.tscn`. Edit the builder, not the
  scene.
- **`ui/paper_puppet.gd`:** two new rig settings, `talk_bob` (off by default) and `line_gestures`
  (on by default). Both rigs set them.
- **`tools/art/build_puppet_constance.gd`** and `ui/puppets/constance.tscn`: the calmer settings.
- **`ui/puppet_portrait.gd`:** Agnes is registered, and a rig can turn off gestures on new lines.
- **`tools/test_paper_puppet.gd`:** checks for Agnes's rig, mouth, bob and blinks, and that
  neither puppet gestures on a line.
- **`docs/art/puppet_decompose_skill.md`:** a note that directing the model by hand worked better
  than the skill.

## Measured

- These suites pass: test_paper_puppet, test_day_conversation_view, test_approach_vn,
  test_meeting_stage and test_playtest_release.
- Recorded in a real renderer: at rest, talking, glancing and blinking, with no gaps between
  pieces. An earlier build was also recorded in the conversation view.
- Golden: not captured. No game logic changed.

## Limits

- Like Constance, she shows no expressions while the puppet is up, and other screens still use her
  still portraits.
