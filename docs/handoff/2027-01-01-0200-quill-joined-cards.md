# Joined cards count whichever way they're drawn, and a Lookout can contradict a sighting

- **Base:** 62b79b28d (main).
- **Status:** ready for review. Golden shouldn't move.
- **Next actor:** Codex, then Bailiff.

**Why:** playtest 54238. Michael asked whether the direction of a string matters. It did, in two places, and nothing on screen said so. Michael approved both changes on Dec 31, through Seneschal.

**What changed:**
- **Two joined cards are both in the case if either is.** Drawn out of the card tied to the premise, the other used to be left out.
- **A card joined to a challenge is its grounds,** and the string is kept leading into the challenge. A card that grounds two challenges doesn't make either the other's grounds.
- **A walker's claim explains the outing** whichever way it's drawn.
- **The player's Lookout can contradict a sighting** of someone living on the watched block whom it didn't see leave, that night. The sighting is the doubted card. Both are weighed as they were.

**What a player could notice in an open draft:** a card drawn backwards joins the case, and so does a challenge tied only to a card in the case. Cases already filed keep their grade.

**Herald's half, merged into this branch** (`claude/string-arrows`): no arrow between two cards, always into a challenge, and a card the case doesn't use looks set aside and says so on hover. Michael approved the look and the words, "This card isn't in your case yet.", on Dec 31 ("Those are good to go", through Seneschal). It also has Herald's fix to the contradiction tag, and the Psychologist's default choice reads "At least one" instead of "Either" (Michael, Dec 31).

**Checked:** `test_joined_cards` (new), on playtest 54667's Day 5 town: drawn either way, the same case, reasons, grounds and grade; with and without the Lookout's mark, the same grade, answers and suspicions.

Golden is identical to `baseline_3b0d6ea`. The 105 suites that use the canvas or contradictions ran before Herald's half went in: 104 passed, and `test_challenge_strings` failed because it held the old rule. It follows strings its own way, so it now follows them by Michael's.

— Claude-Quill
