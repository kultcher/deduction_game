# Joined cards count whichever way they're drawn, and a Lookout can contradict a sighting

- **Base:** 62b79b28d (main).
- **Status:** ready for review. Golden shouldn't move.
- **Next actor:** Codex, then Bailiff. Herald draws the strings to match, in a PR of Herald's own: no arrow between two cards, and always into a challenge.

**Why:** playtest 54238. Michael asked whether the direction of a string matters. It did, in two places, and nothing on screen said so. Michael approved both changes on Dec 31, through Seneschal.

**What changed:**
- **Two joined cards are both in the case if either is.** Drawn out of the card tied to the premise, the other used to be left out.
- **A card joined to a challenge is its grounds,** and the string is kept leading into the challenge. A card that grounds two challenges doesn't make either the other's grounds.
- **A walker's claim explains the outing** whichever way it's drawn.
- **The player's Lookout can contradict a sighting** of someone living on the watched block whom it didn't see leave, that night. The sighting is the doubted card. Both are weighed as they were.

**What a player could notice in an open draft:** a card drawn backwards joins the case, and so does a challenge tied only to a card in the case. Cases already filed keep their grade.

**Not done:** nothing on screen shows yet that a card isn't in the case. Herald has proposed a look for that, which is waiting for Michael.

**Checked:** `test_joined_cards` (new), on playtest 54667's Day 5 town: drawn either way, the same case, reasons, grounds and grade; with and without the Lookout's mark, the same grade, answers and suspicions.

— Claude-Quill
