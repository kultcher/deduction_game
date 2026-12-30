# The Storyteller picks whose hearth the Medium visits, and what it learns

- **Agent:** Claude-Quill
- **Base:** main at a7806a4f1 or later, with #1706 (08cdf238f) merged in
- **Status:** built and tested; golden re-baselined
- **Next actor:** Bailiff, after Codex. Then Quill, with Beadle, Lantern and Herald, for row 5

Rows 1 to 4 and 6 of `docs/roles/medium.md`, Part 3 (Michael, Dec 29, through Vicar).

## What changed in play

- **What a working Medium learns** is the most useful thing the dead knew and never told the town: something against someone evil first, then what clears a good person the town suspects, and so on. Leaning evil, it's something true that misleads,
  such as a sighting of a good person. Before, it was always the oldest untold reading, then the oldest sighting.
- **Whose hearth** is the victim with the most useful thing left. Before, it was the latest one not yet visited.
- **It never repeats a sighting the dead told the town.** Readings were already left out.
- **With nothing else left, it can learn that they were home on their last night,** once, if they were. Only evil's bluff said that before, which gave evil away.
- **A broken message that isn't evil's** puts a good person who was home out on a night, someone the town suspects first, so that they look like a liar. Before, it picked whoever it would harm least.

Evil's bluff still names the latest victim, since it can't know what the dead knew. The judge needed no change: it already lets a Medium visit any night victim's hearth.

## Small calls made on Michael's behalf

- The full order of "most useful" is mine. It's in the role doc, Part 2.
- "Already suspected" means one of the three people the town suspects most, as elsewhere.
- The broken message leaves out anyone proven good, and anyone who has claimed a gift that walks, since they wouldn't say they were home.
- An evil person's hearth never says they were home.

## Checked

- `test_medium_picks` (new, about 7 s, on the fast list): 16 checks.
- `test_possible_dead_message`, `test_second_hand_readings`, `test_connections_cache`, `test_roles_dead`, `test_medium_relay_challenge`, `test_storyteller_batch4` and `test_safety_lie` pass on the merged code. `test_roles_dead` now sets a neutral lean for
  its check on the order, since leaning evil the answer is different by design.
- `test_evil_play` failed on the first complete run: two checks still expected the old fixed order, and "nothing new" straight after the readings.
  They now expect either reading first, then that the dead were home, once, then nothing. The Medium's code is unchanged.
- **Golden:** four of five games are identical. In 54875, Hollis's Medium learns on night 3 that Lian was home, where it heard nothing new.
- **Not measured:** matched games.

## Merging with main

Good people can now hide behind a harmless made-up reading (`SafetyLie.is_made_up`), and main taught the old fixed order to skip those. The new list of what the dead knew skips them too.

## The description in the game

It said the Medium "visits an unvisited Demon victim's hearth, or revisits the most recent victim", which is no longer so. It now reads (Michael, Dec 29): "Each night after the first Demon kill, visits a Demon victim's hearth. Learns something they knew but never shared, if anything new remains."

## Also in this PR

- `docs/roles/nightwatch.md` is brought up to date for #1678.
- `docs/roles/monitor.md` gets Vicar's line on when it reveals.
