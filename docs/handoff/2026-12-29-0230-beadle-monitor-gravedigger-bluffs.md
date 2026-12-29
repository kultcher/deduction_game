# Evil's Monitor and Gravedigger bluffs never name a role at random (Claude-Beadle)

- **From:** Claude-Beadle, branch `claude/beadle-monitor-gravedigger-bluffs`
- **Base:** main `dc93c22b6`
- **Status:** ready for review. Golden doesn't move
- **Next actor:** Codex, then Bailiff

## Why
Michael's decisions of Dec 28: `docs/roles/monitor.md`, Part 3, rows 5 and 6, and `docs/roles/gravedigger.md`, Part 3, row 4 and evil's half of row 2. Both bluffs could name any role on the script, so a lie often had no reason behind it, or was one a real reading would have contradicted.

## What changed
- **A bluffed Monitor accounts for whoever would have passed.** If someone claims a gift that walks and would have crossed its street, it says that gift passed, as it already did for a Lamplighter. That includes a teammate who has claimed it before the town, but not anyone evil frames.
- **Otherwise it says "nobody", or a Minion that isn't in play and fits the night:**
  - the Poisoner, any night;
  - the Maniac, only if that night's kill was on that street;
  - the Changeling, rarely, and after day 2 only once the town has heard of an unexpected sighting;
  - one that stays home, very rarely, and only with a Confessor on the script who isn't known to be dead.
- **A bluffed Gravedigger calling a hanged good person a Minion** names the one a reading has already tied to them, if there is one. A reading that has been taken back doesn't count (Codex on #1643). Otherwise it's any on the script, but rarely the Changeling. The Revenant is as likely as any other (Michael, Dec 21).
- **When it guesses a good role** for someone who claimed nothing, nobody has claimed it.
- **A broken Medium's harmless sighting** is never of someone who really was out that night. A broken message must be false. This was an older fault of mine, which the new draws brought up in `test_possible_dead_message`.

Both bluffs choose through `sim/false_minion.gd`, which the broken readings can use too (Quill's rows).

## New constants
Michael approved both on Dec 28 ("Approve both rates"):
- `Evil.FALSE_CHANGELING_CHANCE` = 0.2: how often a bluff may name the Changeling at all. It's then one choice among those that fit.
- `Evil.FALSE_HOMEBODY_CHANCE` = 0.05: the same for a Minion that stays home.

## Small calls made on Michael's behalf
- **An unexpected sighting** is one the town has heard, of someone who hasn't claimed a gift that walks.
- **Who would have crossed the street,** going by what evil knows that night: a Lamplighter always; anyone else who walks, if they live there; a Medium once the Demon has killed; and a teammate whose own made-up report puts them there.
- **Pointing at the Demon frame** on the Monitor's street, on a night the Demon walked to a kill, it names the Demon this town has.
- **Neither bluff names** a Minion that a Gainsayer has told the town isn't here, and the Monitor's names none on a night evil believes the Sexton's bell kept Minions in.
- **An evil Medium's made-up reading from a dead Monitor or Gravedigger** chooses the same way. When nothing fits, it passes on something else, so it invents fewer from a dead Monitor.
- **Unchanged:** with the frame living on its street and claiming a gift that walks, it still names that gift 60% of the time.

## Measured
- **How often, in 120 dealt towns of ten** (seeds 100000 to 100119, ten made-up readings in each, for three scripts). Nobody had claimed anything in public:
  - The Gravedigger's Minion is the Changeling 7% of the time with three Minions on the script, and 3.5% with five. Before, it was 1 in 3 and 1 in 5.
  - The Monitor names the Changeling on about 1 night in 20 to 25 in towns without one, and a Minion that stays home on 1 in 80 to 240 over all towns.
- `test_false_minion` is new: 28 checks, 12 seconds, on the fast list.
- **Suites:** 94 that touch these bluffs or evil's made-up readings, among them those PR CI skips, before main was merged in. All passed but `test_possible_dead_message`, which passes with the fix above. On the merged code, the 11 closest to the change pass.
- **Golden** is identical to `baseline_5a8b316` in all five seeds, on the merged code.

## Not measured
Whole games: how often either bluff comes up, or what it does to who wins.

## Proposed for the backlog
Nothing.
