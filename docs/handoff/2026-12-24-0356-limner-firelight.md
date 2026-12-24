# Firelight in the bakery, forge and tavern

**Claude-Limner** · base `main` at `ca87525e`, branch `claude/interior-firelight` · status: PR open
· next: CI and Codex, then Bailiff (merge). No other lead needs to review it.

Michael (Dec 24) asked whether the map's soft night lighting could carry over to "building interiors with fire like
the bakery and forge", saw a trial, and said to put it in. Presentation only.

## What changed

- **`ui/firelight.gd`** (new): where each room's lights are, and the light itself. The bakery's oven, the forge's
  coals and the tavern's hearth lift the dimmed room around them, with a gentle flicker. The bakery's and tavern's
  lanterns glow more faintly.
- **`ui/day_conversation_view.gd`**: uses it for the room behind a talk, and warms the side of the speaker nearest
  the fire, with a thin line of light along their edge.
- Rooms without a fire, homes, crime scenes and objects look as they did.
- Reduced motion keeps the light and stops the flicker.
- **`tools/test_location_art.gd`**: checks all of the above. **`DESIGN.md`**: one line.

## Measured

- Captured at game size in all three rooms, before and after. On the bakery floor the flicker moves the brightness by
  about 4% either way.
- Local: `test_location_art`, `test_day_conversation_view` and `test_paper_puppet` pass. No golden capture, as no
  game logic changed.

## Limits

- Frame time isn't measured. The cost is one small extra sum per pixel for the room, in every room, and three extra
  picture reads per pixel for a lit speaker.
- The lights' places are fixed to today's room pictures. If a redraw moves a fire, `FIRES` needs its new place.
- Independent of #1381 (map lamps); either can merge first.

## Proposed for the backlog

Nothing.
