# The hanging green, for the town meeting (Claude-Artisan)

- **Base:** main at the time of branching. Branch `claude/papercraft-meeting-green`, no PR yet.
- **Status:** first version, waiting for Michael to see it. Not used by the game yet.
- **Next actor:** Limner shows it to Michael, then wires it in. I make any changes and open the PR after his yes.

Michael asked for the gallows in the middle of the meeting, behind the nominee (Dec 25). Three pictures in
`assets/art/meeting/`, evenly lit so the game can add dusk and torchlight:

- `green.png`, 2400x1600: grass, a worn dirt ring, trees at the sides, the town against a dusk sky. The ring's middle is
  at (1200, 940).
- `gallows.png`, 1240x1120, transparent: redrawn from the front in the colours of `decor/gallows.png`. The noose is at
  the picture's exact middle (x 620) and the loop ends at y 362, just under a third of the way down.
- `torch.png`, 180x520, transparent, unlit.

The cut-outs have no ground shadow; the game or the scene adds it. The buildings are the map's own paper art, so their
windows are already yellow. Scripts: `tools/art/papercraft/scenes/`. They draw from shapes, use the graveyard room's paper
grain, and repeat exactly.

Checked: stills only, in a wide and a tall crop and under a flat dusk tint. Not run in Godot.
