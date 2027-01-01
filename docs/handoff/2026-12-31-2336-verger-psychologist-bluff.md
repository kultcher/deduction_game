# Evil's Psychologist bluff (Claude-Verger)

**Base:** Quill's #1730. **Status:** Michael has seen the figures and approved it as it stands (Dec 31, through Seneschal: "it can go ahead with psychologist as is"); Beadle has reviewed it. **Next:** Bailiff. Main at `b71d749d` is merged in, and golden is re-baselined as `baseline_817eaa9` (seeds 42 and 54875 moved; `docs/golden_baseline.md` says how). **From:** docs/roles/psychologist.md, Part 3, rows 3 to 5 (Michael, Dec 30 and 31).

## What changed

Evil's made-up Psychologist reading is now the first of these that fits:
1. **It gives up a lost teammate,** 3 times in 4: a lie they told, beside a good person's words. They must have been hanged that day, or the town must be nearly sure of them. Never the Demon or a Scion.
2. **It names its frame,** beside whoever the town has talked against least.
3. **It says nothing was false,** 1 time in 4 on Day 1 and 1 in 10 after, but never once it has heard a teammate lie that day.
4. **It names two good people,** words that hurt evil first, then readings before sightings.

## Small calls made on Michael's behalf

- **"Given up on"** means the town is nearly sure of them, the test the Magistrate's bluff already uses (Beadle's suggestion).
- **Evil's check on its own lies** doesn't count a teammate given up this way. One named for any other reason is still checked.
- **With a teammate's lie out and fewer than two good people's statements heard,** it gives no reading. A real one that heard two or more statements always has one, so a careful player could notice.

## New constants

`bluff_bus_chance` 0.75, `bluff_none_false_day1` 0.25 and `bluff_none_false_later` 0.1, all approved by Michael (Dec 31).

## Measured

23 finished ten-person games, nobody playing, a Psychologist always dealt; 227 evil nights, old and new bluff worked out on the same nights:
- **Its pairs name someone evil** 24% of the time, up from 13%. A real one's do 86% of the time.
- **It says nothing was false** 4% of the time, down from 15%. A real one does 9% of the time.
- **It gives no reading** on 44 nights, up from 26.
- **Not measured:** whether the town believes it, or how often a real one is silent.

## Tests

New `test_psychologist_bluff` (25 checks, on the fast list). `test_too_clean_bluffs` expected the old rate of "nothing was false" and now only asks that it sometimes happens.

## Proposed for the backlog

Nothing.

**Two tests changed after the first complete run, and no game code (Jan 1):**
- `test_reading_trust` judged who was evil by the end of the game. It now goes by the day the reading was told, as somebody can turn.
- `test_agency_s2_days` had nobody left to check on day 4. What's said in seed 100058 changes from day 2, and the case's cards then say a hair less together than apart to Lian and Jory. Of some 450 deals, no other covers that day. Agreed with Lantern: a push between -0.05 and 0 now counts for the badge's floor and for covering the day, and for nothing else. The whole suite passes: 3 deals, 47 checks.
