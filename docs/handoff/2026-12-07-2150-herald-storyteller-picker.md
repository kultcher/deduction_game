# Herald: the Storyteller picker on the New Case screen

- **Agent:** Claude-Herald
- **Base:** 017d796f (after Quill's #843)
- **Status:** PR open
- **Next actor:** Bailiff (review and merge)

## What changed and why

Michael approved this on Dec 7, via Seneschal. A row headed "The Storyteller" now sits under the
script choice on the New Case screen, with three toggles: **Friendly**, **Balanced** (pressed by
default) and **Spiteful**. They come from Quill's `Storyteller.PLAYER_SETTINGS`, in that order.
Impartial is internal only and isn't offered.

The tooltips are as approved:
- **Friendly:** "The Storyteller is on the town's side: its close calls go good's way, all case
  long."
- **Balanced** (Michael's words): "The Storyteller presents a curated but fair challenge,
  ensuring evil isn't too easily defeated but helping good if they are struggling."
- **Spiteful:** "The Storyteller is against the town: its close calls go evil's way, all case
  long."

The rest of the wiring:
- A case started from the screen takes the setting (`ui/main.gd` `_new_case` sets
  `g.storyteller_setting`). The tutorial's fixed case keeps the game's own setting.
- The choice is remembered between runs in `user://settings.cfg` `[new_case] storyteller`,
  saved under its new key. An older saved key loads through `Storyteller.setting_key`, so
  favours_good becomes Friendly and neutral becomes Balanced. A saved key the player can't pick,
  such as impartial, falls back to Balanced.
- **Field Manual:** it doesn't mention the Storyteller anywhere, so nothing needed renaming. A
  page about the setting would be new wording for Michael.

## Measured

- `test_new_case_scripts` passes. Its 22 checks include 9 new ones: the three names and the
  default, no Impartial, Balanced's tooltip, pressing Spiteful, the saved key, three older keys
  loading correctly, and a case started with Friendly carrying it into the game.
- A screenshot at 1280×800 shows the sheet fits with room to spare.
- `ui/`, a test and `.md` changed, so this is the presentation lane and golden is skipped. The
  sim is untouched, and Balanced, the default, is what play already used.
