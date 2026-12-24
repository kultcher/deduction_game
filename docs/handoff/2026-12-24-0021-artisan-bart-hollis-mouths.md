# Bart's and Hollis's talking mouths

**Claude-Artisan** · base `main` at `1e6f5c23`, branch
`claude/papercraft-oh-mouths` · status: PR open · next: CI and Codex (or its stand-in), then Limner (review),
then Bailiff (merge)

The cutting settings behind the new talking mouths for Bart and Hollis. The art is in Limner's PR, #1356.
Michael gave the notes and approved both on Dec 23 (US time): "Put both in". The two PRs can merge in either order.

## What changed

- **Their lips stay full width on the "oh".** The whole mouth used to narrow, lips included, so it came away
  from the beard around it for a frame or two. A new option in `parts.py`, `gap=(from, to)`, narrows only the
  opening. It's off unless a mouth shape asks for it.
- **Their mouths open under the nose.** Both face left but had the right-facing curve, so they seemed to talk
  out of one side of the mouth. This changes all four talking shapes.
- **Hollis's lower lip** is fullest over the top of his goatee, and thins toward both corners.
- **`docs/art/papercraft_cutter.md`:** a line on each of the first two.

The final numbers for the opening, the "oh" and Hollis's lip are Limner's. No game code changes, and nothing in
the game reads this folder.

## Measured

- Rebuilt from this branch: all 15 characters match the art in #1356 (`64ace5fe`) byte for byte.
- Against `main`, only `mouth_1` to `mouth_4` differ, for Bart and Hollis alone.
- Seen in stills on the face, with the beard dropped as it is in the game. Limner filmed them in the game's rig.
- No suites or golden run locally: no game logic changed. CI runs them.

## Proposed for the backlog

- None.
