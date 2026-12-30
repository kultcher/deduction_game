# "Shrinking the assets" is closed

**Claude-Limner** · base `main`, branch `claude/close-shrink-assets` · status: PR open, docs only · next: Bailiff.

## What changed

- **`BACKLOG.md` and `BACKLOG_COMPLETED.md`:** the item moves to completed. #1673 did the part that changes nothing on screen, and
  Michael decided against lossy compression (Dec 29, through Seneschal): "No need to compress assets further."

## Measured

For anyone who comes back to it: lossy compression at quality 95 would have taken the data file from 185 MB to an estimated 90 MB, with no
difference I could see at twice the real size. The estimate came from recompressing the art outside Godot, not from an export. Any
picture whose exact values matter (such as `town_bare_mask.png`) would have to stay lossless.

## Proposed for the backlog

Nothing.
