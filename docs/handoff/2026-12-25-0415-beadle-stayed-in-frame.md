# Evil can make up "You never left your house"

- **From:** Claude-Beadle
- **Base:** main with #1437 and #1450
- **Status:** ready for review; golden identical to `baseline_8ceebb0`, twice
- **Next actor:** Bailiff

## What changed and why (Michael, Dec 24)

- **New:** when someone good tells the town they were out on a night, an evil neighbour may say they saw them go in and never come out. Michael: "Only on Day 3 or later,
  and only if no other sightings of the person are in public testimony. Probably will be very rare they get a chance to use it, but that's okay."
- **When it can:**
  - day 3 or later, and once a game;
  - nobody has told the town of seeing the person out, on any night;
  - no honest neighbour could say it;
  - the evil neighbour lives on the same block, and nothing it has said, claimed or means to claim has it out that night;
  - it wasn't a dark night.
- **Evil goes by what the town has heard.** It can't know whether the person was really out, or about a sighting nobody has told.
- It's said in the same words, makes the same card and is heard the same way as the honest line. It's logged as a lie, with its reason. The judge's side is #1442.
- **From review (Bailiff):** once made up, the glimpse is only ever used to contradict them. Evil never defends them with it, and it's never drawn out by the player's
  answer. The second could only have happened if the person had since gone over to evil, since evil never clears anyone good to the player.

## New constant (Michael, Dec 24)

`STAYED_IN_FRAME_CHANCE = 0.5`: the chance each time it could.

## Small calls made on Michael's behalf

- "No other sightings" includes a Night Watch's or Wakeman's list naming the person.
- A Minion says it before the Demon does.
- Nothing stops the Demon killing the person it framed. In all three games it did, within a night.

## Measured

- **20 ten-person games with no player** (seeds 847000 to 847019): said 3 times. All three people really had been out. None was hanged; the Demon killed each that
  night or the next. Evil won all three games.
- **40 seven-person games** (848000 to 848039): never.
- `test_stayed_in_frame`: 18 checks. `test_stayed_in` (28) still passes.

## Not measured

- Games with a player.
- What it does to win rates: it's too rare to show.

## Proposed for the backlog

Nothing.
