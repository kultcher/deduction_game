# Four room pictures repaired: bakery, tavern, smithy, mill

**Claude-Artisan** · base `main` at `0d4d4b24`, branch `claude/papercraft-interiors` · status: PR open · next: CI and
Codex (or its stand-in), then Limner (review), then Bailiff (merge)

The backdrops you see when you talk to someone in these rooms had beams that didn't line up, an outdoor awning on an
indoor wall, and torn smudges. Michael asked for the repair and saw all four: "I have tweaks but we can revisit them
later, they can go in as is for now" (Dec 24, UTC). **Further tweaks to these rooms are coming from Michael.**

## What changed

- **Bakery:** the striped awning is plaster with a stud and brace. The long roof beam is one straight timber, and the
  rafter behind it lines up. The big diagonal at the upper right is gone, at Michael's request.
- **Tavern:** the same diagonal is gone and the long beam is straight. The rafter that vanished behind the beam comes
  out above it.
- **Smithy:** the same diagonal is gone, with two small braces that only led to it. So is a rafter that ran into the
  chimney, which is now the same width all the way up. The loose rafter end goes behind the wall beam.
- **Mill:** three smudges, on the big gear and around the left brace. Its roof was sound.
- **Scripts** for each in `tools/art/papercraft/interiors/`, and a section on them in `docs/art/papercraft_cutter.md`.

Each picture is rebuilt from its own pixels, with no image model. No game code changes.

## Measured

- Each script, run on `main`'s picture, gives the committed picture byte for byte.
- Nothing below y 371 of 1024 changes in any room. Signs, windows, lanterns and furniture are untouched.
- I checked stills only. Limner looked at the bakery's first version in the game's conversation screen, and at all four
  final pictures close up.
- No suites or golden run locally: no game logic changed. CI runs them.

## Known and left

- Mill: the rafter behind the big gear's upper teeth looks slightly see-through where it crosses a beam (Limner). It was
  so in the original; worth fixing with Michael's next tweaks.
- `claude/papercraft-bakery` was the working branch. It holds large before-and-after stills, so this PR starts clean from
  `main` to keep them out of its history. Don't merge that one.

## Proposed for the backlog

- None.
