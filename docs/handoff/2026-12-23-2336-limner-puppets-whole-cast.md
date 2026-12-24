# The rest of the cast as paper puppets, and Agnes recut

**Claude-Limner** · base `main` at `97d666b7`, branch `claude/puppets-batch-4` · status: PR open
· next: CI and Codex, then Bailiff (merge). No other lead needs to review it.

Dorian, Isolde, Greta, Odette, Kiran, Bart, Fenwick and Hollis get puppets, and Agnes's is recut like
everyone else's. With batch 1 (#1341), all 15 characters now have one. Michael approved these from clips
(Dec 23: "All in, recoloured"). Presentation only: nothing in `sim/`, `game/` or `workshop/` changes.

## What changed

- **`assets/art/puppets/`, `ui/puppets/`:** the nine characters' layers and scenes. Claude-Artisan's
  papercraft cutter made the layers: Dorian, Isolde and Agnes at `2998bfef`, Greta and Kiran at `de03ed4b`,
  Odette at `f394125b`, Bart, Fenwick and Hollis at `000e972c`. The settings come in Artisan's own PR;
  neither PR needs the other first.
- **Agnes's mouths** are still Michael's. Their smile crease is recoloured to the portrait's brown, so it no
  longer turns reddish while she talks (Michael, Dec 23).
- **`ui/paper_puppet.gd`:** a beard or chin tuft drops as the mouth opens (`jaw` in the manifest). Kiran, Bart,
  Fenwick and Hollis use it. Eyelids that swapped pictures are gone: only the old Agnes used them.
- **`ui/puppet_portrait.gd`:** the eight are registered.
- **Removed:** `tools/art/build_puppet_agnes.gd` and `puppet_agnes_prep.py`, which made her old puppet.
- **`docs/art/puppet_decompose_skill.md`:** says the papercraft cutter has replaced it.
- **`tools/test_paper_puppet.gd`:** the Agnes checks use her new rig; new checks for the beard movement, and
  that everyone with a paper portrait has a rig. An unknown id now stands in for someone without one.
- **`tools/test_day_conversation_view.gd`:** Isolde's checks no longer assume she has no puppet; they check that
  expression cues leave her picture alone.

They move as the others do: a slight bob and mouth movement while talking, blinks, glances and a slow idle.
No nod, tilt or shrug.

## Measured

- Local, on this branch with `main` merged: `test_paper_puppet` (107 checks), `test_day_conversation_view`
  (274), `test_meeting_stage`, `test_grim_reveal` and `test_map_graveyard` all pass.
- Each character was filmed for 10 seconds in the rig and looked at close up: at rest, glancing, half shut,
  shut, talking and leaning.
- No golden capture run locally, as no game logic changed. CI runs it, because `tools/art/` changed.

## Limits

- Enlarged, a faint darker band shows on some closed eyelids where the open lash was. At the game's size it
  passes in a blink.
- Speed and memory weren't measured. Only the character you're talking to is loaded as a puppet.

## Proposed for the backlog

- None.
