# Weather and chimney smoke on the town map

**Claude-Limner** · base `main` at `a31a61ef`, branch `claude/map-weather` · status: PR open
· next: CI and Codex, then Bailiff (merge). No other lead needs to review it.

Michael picked this from a list of visual ideas (Dec 25), asking for chimney smoke that goes out when the person dies,
as the windows do. They saw a clip and approved it. Presentation only.

## What changed

- **`ui/map_air.gd`** (new), drawn by `ui/map_view.gd` under the time-of-day grade, so night darkens it, and under the
  standees and signs:
  - **Chimney smoke**, in paper puffs, from every living person's cottage and the town's own chimneys, all day and
    night. It's the same whether or not anyone's home, so it gives nothing away. A dead person's chimney goes cold.
  - **Mist** on the river at dawn, with a trace at night.
  - **Cloud shadows** crossing on dry days.
  - **Rain** on about one day in four, all day and night, never on the first day. The case's seed and the day fix it,
    with no draw from the game's random stream.
- It changes with the light, over about four seconds, and waits behind a headline or meeting as the light does.
- Reduced motion holds the smoke and mist still, and drops the cloud shadows and falling rain. A wet day is still grey.
- **`tools/test_map_air.gd`** (new, on the fast list); `tools/test_map_lighting.gd` allows for the new layer.
  `DESIGN.md`: the map's entry.

## Measured

- Captured at 1536x1024 in each phase, dry and wet, zoomed in, and as a clip through dawn, afternoon, evening and night.
- Local: `test_map_air` (26 checks) and the five other map suites pass. No golden capture, as no game logic changed.

## Limits

- Frame time isn't measured on a real graphics card. The smoke is about 15 to 20 small quads, and the sky is one
  pass over the map, switched off on dry nights. Because it moves, the map now changes every frame.
- Nobody's dialogue mentions the rain, and rooms and meetings don't show it.
- Chimney places are fixed to today's cottage art (`CHIMNEYS`). New art needs its own entry.

## Proposed for the backlog

Nothing.
