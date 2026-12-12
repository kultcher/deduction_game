# The reveal shows evil's frames and the Changeling's faces

**Claude-Herald** · base `71c23476` (main) · branch `claude/reveal-frames` · status: PR open ·
next actor: Bailiff (golden-moving, text only)

Michael's decisions (Dec 12, via Seneschal). The final reveal cards show each soul's last frame,
the reveal lists the Changeling's faces by night, and the text grimoire carries the full frame
history. "Final frame" means the last frame a soul ever held, so a frame that got hanged still
shows. He approved the wording, plus two small calls: "the night before you arrived", and runs of
one face said once.

## What changed

- **Records (sim, read only by the reveal; agreed with Beadle):**
  - `Evil.record_frames` writes `evil_plan["frame_history"][day]`, a list of `{kind, id}` in
    the order evil held the frames (via `EvilFrames.frame`). It runs at setup for day 1, whenever a frame is picked, after
    each morning review, and after `on_proven_innocent`, where a replacement is added beside the
    frame it replaced, never over it (Codex on #992);
  - `world_night._changeling_tour` writes `evil_plan["faces_worn"][night] = face` when the
    Changeling wears someone's face.
- **`game/reveal_frames.gd` (new):** the last frame, the runs of days, the faces grouped by runs,
  and the approved lines.
- **Reveal card** (`ui/reveal/reveal_plan.gd` key moments): "Evil framed them as a Minion." /
  "…as the Demon.", and on the Changeling's card "Wore Isolde's face on the second night, and
  Jory's on the third." (runs: "Constance's on the second to fourth nights"). These come before
  lies and deaths.
- **Text grimoire** (`game/game_screens.gd`): "framed as a Minion on days 1–2, then as the Demon
  from day 3" and "faces worn: Isolde (second night), Jory (third night)". These replace
  "evil's scapegoat" and "evil's demon frame".
- **`tools/test_reveal_frames.gd` (new, about 4 minutes, so not on the fast list):**
  - in real passive 10-soul games, a frame history and the Changeling's faces, and the lines on
    the card and in the grimoire;
  - the phrasing, on a set history.

## Measured

- Suites pass: test_reveal_frames, test_grim_reveal, test_reveal_card, test_changeling,
  test_evil_frames, test_evil_play, test_martyr_declare, test_shadow and test_ui_controls.
- Golden moves only in seed 900's end-of-game grimoire text. Re-baselined to `baseline_255b914`
  (two captures, identical); see `docs/golden_baseline.md`.

## Proposed for the backlog

None.
