# 2026-11-30, Claude-Limner: selection highlights, where-you-were outlines, end screens (claude/selection-highlights)

- **Agent:** Claude-Limner
- **Base:** origin/main `e5465679`
- **Status:** PR open. Presentation only: nothing in `sim/`, `game/` or `workshop/` changes, so
  golden can't move.
- **Next actor:** Bailiff to merge.
- **Decisions:** Michael, Nov 30, through Seneschal. These are the visual parts of the UI batch
  Herald leads:
  1. the Case Workshop's selected card gets a light cyan highlight;
  2. Places & sightings gets a slight outline round where you spent each phase and where you
     kept your lookout;
  3. selecting text on the end-of-game screens no longer turns them tan.
- **Also recorded:** #282, the line boil, was closed on Nov 29 (Michael). The paper-puppet
  direction supersedes it. The branch `claude/line-boil` is left for Michael. `docs/line_boil.md`
  only ever lived on that branch, so nothing on main needed marking.

## What changed

- **End screens (`ui/theme.gd`):**
  - **Cause:** the grimoire, lies and talk tabs are read-only `TextEdit`s. Clicking one gives it
    focus, and the theme's focus box was a *filled* paper panel, drawn over the field. The first
    click covered the tab in tan, text and all.
  - **Fix:** the focus box for `TextEdit` and `LineEdit` is now an edge only. Editable fields
    look the same as before, since their normal box is already paper.
  - **Read-only text:** now has its own look, light ink on the navy inset panel with a gold
    edge, instead of Godot's default grey. The existing gold selection band shows through. This
    also applies to the debug decision window's detail pane, which keeps its own text colour.
- **Workshop (`ui/theme.gd`, `ui/workshop_canvas_view.gd`):**
  - **The highlight:** `UITheme.selected_card_style(zoom)` is a light cyan ring just outside the
    card with a soft cyan glow. The colour is the palette's `"selected"`. The canvas draws it
    behind the selected card through one helper, `_card_frame()`, which all seven card kinds use.
  - **Why it stays legible:** the ring sits on the canvas, not on the paper, and the card keeps
    its own darker edge. It reads the same on the cream, tan, teal and green papers.
  - **Linking:** the card you're linking from keeps the gold edge, so the two states no longer
    look alike.
  - **Cost:** one extra style box with a shadow, on the selected card only.
- **Places & sightings (`ui/board_marks.gd`, new; Herald wires it):**
  - **The split:** Herald is in `board_view.gd` and `board_model.gd` for this batch. So this PR
    only adds the look, and Herald calls it for each cell (Herald, Nov 30).
  - **`draw_presence_outline(canvas, rect, kind, zoom)`:** a slight outline, 2 px at about half
    opacity, inset 3 px. Kind `"visit"` is warm gold, for a day phase spent on that block. Kind
    `"lookout"` is pale moon blue, for a night's vigil. The colours are in the palette as
    `presence_visit` and `presence_lookout`.
  - **`presence_cells(game)`:** `"block|day:phase"` maps to `"visit"` or `"lookout"`. It reads
    `g.watched` (the day phases, the same record the location solver uses for "you saw everyone
    there") and the player's own vigil cards, and writes nothing. Herald may use it or replace
    it.
  - **Rows by person:** I suggest no outlines there, because a person row has no one place.
  - **Cost:** one unfilled style box per marked cell.
- **`tools/test_selection_highlights.gd`:** 20 checks, about 5 s, added to
  `tools/ci_fast_suites.txt`.
  - **Theme:** the focus boxes are edges only, and read-only text is light on dark.
  - **Outlines:** which cells are marked, by rule (day phases, a quiet vigil, a vigil that saw
    someone, someone else's sighting, a night sighting that wasn't a vigil). Also checked in a
    played day on case 7.
  - **Colours:** the outlines are slight and the two kinds differ.
  - **Workshop:** the ring is a light cyan that stands out on the canvas, sits outside the card,
    and every card kind uses the helper.

## Measured

- **Suites:** all pass through the runner: `test_selection_highlights` 20/20, `test_audit_ui`,
  `test_board`, `test_burdens_ui`, `test_evidence_context`,
  `test_fixes_crowd_augur_lovers_pan`, `test_grim_reveal`, `test_ui`, `test_ui_controls`,
  `test_playtest_release`, `test_theme_checkbox`, `test_workshop_canvas`, `test_workshop`,
  `test_workshop_card_adapters`, `test_workshop_card_answers` and `test_workshop_attention`.
- **Screenshots** at 1920×1080 in a real renderer, case 7:
  - **Workshop:** fullscreen, with a premise, a profile and evidence cards each selected in turn.
  - **Places & sightings:** after a day on the Square, the Market and the Docks and a vigil on
    Chapel Hill. I took this with the outlines wired into `board_view` locally, before handing
    the wiring to Herald.
  - **Read-only text:** a field focused with text selected, before and after.
- **Golden:** not captured. No game logic changed.

## Not done

- **Wiring the outlines into the board:** Herald's, in the same batch.
- **"Both themes":** Seneschal confirmed this was Seneschal's own phrasing; there's no light
  theme. Michael asked only for a light cyan highlight.
