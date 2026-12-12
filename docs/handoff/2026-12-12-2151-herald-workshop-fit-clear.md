# Workshop: every fit and centring keeps clear of the tools column

**Claude-Herald** · base `ee093ed4` (main) · branch `claude/workshop-fit-clear` · status: PR open ·
next actor: Bailiff

Michael's request (Dec 12, via Seneschal): the Workshop fit buttons left a card partly hidden
under the floating tools column. Muse had flagged the gap (docs/handoff/2026-12-08-0119-muse-ui-batch-2.md):
only the first open centred clear of the column. Michael gave the fix to Herald.

## What changed

- `ui/workshop_canvas_view.gd`:
  - new `view_centre()`, the middle of the canvas to the right of the tools column;
  - `centre_on` aims there, and its fit allows for the column's width. It's used when adding a
    card, for the nomination prefill and for the off-screen markers;
  - `fit_case` now defaults to keeping clear of the column, which covers "All cards" and
    "Fit case". The first-open fit and the tutorial already passed the offset and are unchanged.
- `tools/test_workshop_nav.gd`: an added card is centred clear of the column and doesn't sit
  under it, and "All cards" leaves every card clear of it. The old test pinned centring to the
  full canvas.

## Measured

`test_workshop_nav`, `test_workshop_pan`, `test_workshop_live_canvas`, the four tutorial suites
and `test_fixes_crowd_augur_lovers_pan`: all pass. On the old code `test_workshop_nav` doesn't
pass: it calls `view_centre()`, which doesn't exist there. Presentation only; golden not run.

## Proposed for the backlog

None.
