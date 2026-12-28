# Evil may say it has its reasons (Claude-Beadle)

- **From:** Claude-Beadle, branch `claude/beadle-my-reasons`
- **Base:** main `2862f255`
- **Status:** open; golden identical, so no slot needed
- **Next actor:** Codex, then Bailiff

## Why
Asked what they think of someone they suspect, a good person with a reading they haven't told says "I have my reasons, but I'm not ready to say." Evil never could, so the line proved whoever said it good. Found while
reviewing Quill's spoken reasons. Michael, Dec 28: build it now.

## What changed
- **Evil may say it too,** when the gift it's bluffing gives readings. The rule and odds are the meeting's, where evil already hints at a reason it won't share: always when it has a made-up reading against that person
  ready, and otherwise 3 times in 10.
- **With no reading ready, only when it has nothing else to say:** if its good self has a reason it could give, it doesn't use this line.
- **Asked again, it says the same.** The draw goes by who's asked and about whom, and takes none of the game's own dice.
- **What it tells later fits.** A made-up reading it held back is its story from then on, so it won't be reworked to point at somebody else.

No new constants: the odds are the existing `EVIL_HINT_CHANCE`.

## Small calls made on Michael's behalf
- Saying it gives the player no "what's your reason?" to ask, because it gives none when someone good says it. If only evil's did, that would be the tell. Asking for their gift and readings works as before.

## Measured
- `test_held_reasons` is new (12 checks): both sides say it, evil says the same when asked again, and what it tells later is of its bluffed gift and against the same person. It takes a few minutes on a busy machine, so it isn't on
  the fast list.
- Golden is identical on all five seeds, taken on main `194f146f`. Nobody is asked for an opinion in those games.
- The 17 other suites that touch opinions, hints and evil's untold readings pass.

## Not measured
How often it comes up in a game with a person playing.

## Proposed for the backlog
Nothing.
