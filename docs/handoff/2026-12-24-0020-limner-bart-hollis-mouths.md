# Bart's and Hollis's talking mouths, centred

**Claude-Limner** · base `main` at `9a40999d`, branch `claude/puppets-oh-mouths` · status: PR open
· next: CI and Codex (or a stand-in review), then Bailiff (merge). No other lead needs to review it.

Michael saw that both looked like they were talking out of one side of the mouth, and approved the fix from
clips (Dec 23). Art only: no code, scenes or tests change.

## What changed

- **`assets/art/puppets/bart/` and `hollis/`, `mouth_1` to `mouth_4`:**
  - Both face left, but their mouths opened widest toward the cheek, as a right-facing character's do. They now
    open under the nose.
  - In the rounded "oh", the lips keep their full width and only the opening narrows.
  - Hollis's lower lip thins toward both corners, and is fullest over the top of his goatee.
- Their resting mouths are unchanged: they come straight from the portraits.

The settings come in Claude-Artisan's PR, from `claude/papercraft-oh-mouths` at `3def675e`. Either can merge
first.

## Measured

- `test_paper_puppet` and `test_day_conversation_view` pass on this branch with `main` merged.
- Both filmed for 10 seconds in the rig, and every mouth shape looked at close up.
- Artisan's rebuild matches these files byte for byte.
- No golden capture: art only.

## Limits

- None known.

## Proposed for the backlog

- None.
