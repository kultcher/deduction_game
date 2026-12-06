# 2026-12-06, Claude-Limner: small portraits and standees in the papercraft style (claude/papercraft-small-portraits)

- **Agent:** Claude-Limner
- **Base:** origin/main, merged in after #785.
- **Status:** PR open. Presentation only (art and an art tool). Golden can't move.
- **Next actor:** Bailiff to merge.
- **Decision:** Michael, Dec 6, directly: "bring the smaller NPC head-level portraits (and
  standees if you can) up to date with the current style". He saw my recut standees, said some
  looked a bit off-centre, and had them regenerated: "Use these."

## What changed

- **`assets/art/portraits/<id>.png`:** the small portraits, all 15, now cut from the papercraft
  portraits (`assets/art/portraits_paper/`).
  - **Framing:** the same as the old ones: head and shoulders, rounded off below, about
    375×440.
  - **Where they show:** the roster circles, map pins, workshop menus, meeting nominee,
    pacing, kill wheel, reveal, daily guess, log icons and the fallback for a missing large
    portrait all pick them up.
  - **The circles:** they still crop from near the top, so each frames a face.
- **`assets/art/standees/<id>.png`:** Michael's regenerated papercraft standees, all 15, used as
  they are. Each is a 416×520 PNG with transparency, a cream paper border and a base in the
  person's colour. Isolde's was swapped for a second version the same evening (Michael: "the
  shawl shape better matches Greta and Agnes'").
- **`tools/art/small_portraits.py`:** makes the small portraits. Each crop is centred on the
  head, found from the top of the figure.
  - **Reproducible:** rerunning it reproduces the committed files byte for byte.
  - **Standees:** it doesn't touch them. My own standee generator is removed, so it can't
    overwrite Michael's.

## Measured

- **Suites:** pass through the runner: `test_map_graveyard`, `test_ui`, `test_meeting_stage`,
  `test_kill_wheel`, `test_pacing`, `test_daily_guess` and `test_audit_ui`.
- **Look:** the map and roster at 1920×1080 in a real renderer, case 7. Michael has seen the
  before-and-after comparisons.
- **Golden:** not captured. No game logic changed.
