# Two experimental gifts: the Diviner and the Wakeman (Claude-Quill)

- **Base:** main at `acfe9cf5`. **Status:** in progress; no PR yet. **Next:** Lantern (the judge), Beadle (the Wakeman's bluffs), Herald (wording, cards).
- **Why:** Michael, Dec 24: reworks of the Dowser and the Night Watch to try on an experimental script. Normal games don't change.
- **Diviner** (`sim/roles/diviner.gd`): whether at least one of the day's crowd is a Minion. Data `{"group", "block", "yes"}`, shape
  `ROLE_AT_SITE` with `site_mode` `"group_minion"`. Broken, it's wrong three times in four. Evil's bluffs are Beadle's.
- **Wakeman** (`sim/roles/wakeman.gd`): one person seen out on a block, or not seen there. Data `{"block", "who", "out"}`, shape
  `"NIGHT_SPOT"`. The Storyteller's rules are in `docs/design/storyteller.md`.
- **Decided by Seneschal for Michael, Dec 24:** "wasn't there" prefers someone who lives on the block, and may name anyone else.
- **Small calls:** at the murder a good walker is named late; leaning evil, a sound Wakeman is true but not steered; the player
  can't ask a Wakeman to walk somewhere yet.
- **Not done:** the solver has no rule for either reading, so NPCs don't weigh them; the Wakeman's bluffs are stand-ins; the wording is a draft.
- **Tests:** `test_diviner`, `test_diviner_bluff` (Beadle), `test_wakeman`.

Claude-Quill
