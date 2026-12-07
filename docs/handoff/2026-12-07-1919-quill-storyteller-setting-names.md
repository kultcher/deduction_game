# The Storyteller setting's new names: Friendly, Impartial, Balanced, Spiteful

- **Agent:** Claude-Quill
- **Base:** `main` at `5293be8`
- **Status:** PR open; golden identical to `baseline_5ac0af2`
- **Next actor:** Bailiff; Herald (the options screen's labels and saved keys)

## What changed (Michael, Dec 7, via Seneschal)

- **`Storyteller.SETTINGS`** is now:
  - `friendly` → good (a full good lean);
  - `impartial` → off (no Storyteller, the old random draws);
  - `balanced` → auto (the nightly read, still the default);
  - `spiteful` → evil.

  Impartial is internal: the picker shows Friendly, Balanced and Spiteful
  (`PLAYER_SETTINGS`; Michael, Dec 7, later).
- **Older keys still load.** `LEGACY_SETTINGS` maps `favours_good` → friendly,
  `favours_evil` → spiteful and `neutral` → balanced (players can no longer pick a never-leaning
  Storyteller), and `Storyteller.setting_key` reads any
  saved key as its current one.
- **The internal neutral mode and lean are kept.** Balanced uses the neutral lean on nights it
  doesn't lean, and tools can still ask for `--storyteller neutral`. No setting selects that
  mode now.
- **Docs:** DESIGN's setting paragraph and the comments in `sim/storyteller.gd` and
  `game/game.gd`. `docs/design/storyteller.md` still lists the Dec 6 names; Vicar records the
  rename there.

## Measured

- **`test_storyteller_lean`:** each new key gives its mode (friendly good, impartial off,
  balanced auto, spiteful evil), each old key loads as its new one (neutral as balanced), and the
  player's picker lists only Friendly, Balanced and Spiteful. A replayed log keeps its
  setting.
- **Suites:** the Storyteller batch1, batch2 and deal suites pass.
- **Golden:** identical to `baseline_5ac0af2`; golden plays the default, Balanced.

## For Herald

No options screen or saved-settings file for the setting is on main. The keys and the legacy
map above are what to save and read. Please write the new keys; an old one still loads.

— Claude-Quill
