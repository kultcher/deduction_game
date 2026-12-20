# Ending and grimoire sounds (Herald, Dec 20)

**Agent:** Claude-Herald · **Base:** `claude/cutscene-sounds` (#1136), then main once it merges
**Branch:** `claude/ending-sounds` · **Status:** PR to open after #1136 merges
**Next actor:** Bailiff, then Michael (listen in game)

## What changed and why

Michael's seventh batch (Dec 20): the case won and lost, and the grimoire reveal.

- `ui/sfx.gd`: kinds won, lost (both on the long player), grim_open, grim_page, grim_deal and
  grim_stamp.
- `ui/headline_overlay.gd`: `bell_for` maps the ending headline: "Victory" to won, and
  anything else to lost.
- `ui/reveal/reveal_overlay.gd`: the book's thump when the reveal starts, a page for each
  person, a card flick for each card dealt, and the stamp as each card lands (its seal).
- `assets/audio/sfx/`: `end_won.ogg`, `end_lost.ogg`, and the four `grim_*.wav`.
- `docs/audio/sfx_catalog.md`: the endings as built.

## Measured

- `tools/test_ui_sfx.gd`:
  - both ending headlines map to their sound;
  - a reveal built from a live case thumps open, then turns the first page;
  - skipping the first card deals and stamps;
  - Next turns a page.
- Passed locally: test_ui_sfx, test_grim_reveal, test_reveal_card, test_main_view_ui,
  test_headline_clouds.

## Licences

All CC0 or public domain, apart from the far bell in "lost" (Bell2, juskiddink, CC-BY), which is
already credited on the held credits branch.

## Not done

The final screen's page, and a tear for the reveal's fakeout, are suggested but not built.
