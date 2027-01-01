# Martyr

**Status:** Michael's comments are in (Dec 31, 2026). Not checked by the leads yet. Written by Claude-Vicar.

- **Part 1 is how it should work:** Michael's rulings, dated. How people should *read* a Martyr was only partly written up, so the sections marked *(proposed)* are mine.
- **Part 2 is how it works today,** read from the code (Dec 31), with figures from 32 test games.
- **Part 3 is where the two differ.**

The rules every role shares are in [general_rules.md](general_rules.md). The original design is in [martyr_rework.md](../archive/design/martyr_rework.md).

| | |
|---|---|
| **Side and kind** | Good; protection, once per case |
| **In game** | "Once per case, at a meeting's end, may publicly declare and offer to die in place of the condemned. If the condemned is good, the Martyr is executed instead. Can't declare for a nomination they voted for." |
| **Walks at night** | No |
| **Code** | `sim/martyr_declare.gd` (the declaration, and evil's bluff); `sim/roles/martyr.gd` (the save) |
| **On a script** | On the default one, not on Lesser Evils |

---

# Part 1. How it should work

## The declaration

**Once per case, when a hanging has been decided, it may say so aloud and offer to die instead** (Nov 22 and 28).
- **If the condemned is good,** the Martyr hangs in their place. Both are proven good to the whole town, and it counts as that day's hanging.
- **Otherwise the condemned hangs,** and the Martyr says they were evil or its gift failed.
- **It can't declare for someone it voted to hang or nominated,** or while its voice is stolen.
- **A Marked person may register as evil,** and then it fails.

## Reading "it worked"

**Both are good, for certain.** It's one of the few real proofs in the game. Anything either of them said is far easier to believe afterwards.

## Reading "nothing happened"

One of these is true:
- **the condemned was evil,** or was Marked and registered as evil;
- **the "Martyr" was an evil bluffer,** so the condemned was good;
- **the Martyr was poisoned or is Delusional,** and the condemned may have been good.

**It counts a little against the Martyr** (Nov 28), since a real one would have died for someone good. A Gravedigger's reading of the condemned settles most of it.

## Watching the votes *(proposed)*

A Martyr that means to step in has to vote no. So someone who votes no on a hanging that's sure to pass may be keeping the offer open. It's a hint, and evil can copy it.

## Choosing whom to die for

- **It must trust them, and think them good enough** (Nov 28). It gets less picky as the town shrinks.
- **It's pickier about a spent gift,** and less so about one with more to learn.
- **Your no vote counts for something,** by how far it believes you.
- **Never for its top two suspects,** once it thinks them as likely evil as not (Dec 10).
- **It doesn't speak against anyone it would die for** (Dec 10).

## Hiding and revealing

**When it reveals (Michael, Dec 29):** As late as possible. See [reveal_timing.md](../design/reveal_timing.md). Not built.

- **It wants to stay hidden so it can pick its moment** (Nov 22).
- **A claimed Martyr has a job.** When someone good hangs and it says nothing, people may fairly ask why. That can also catch a good person who claimed it as a [safety lie](../design/good_lies.md).

## With other readings *(proposed)*

*The strengths are my guesses, to be checked against the real odds.*

| Together | Suggests |
|---|---|
| "Nothing happened", and a Gravedigger says the condemned was good | **Strongly:** the Martyr was bluffing or broken, or the Gravedigger was. |
| "Nothing happened", and a Gravedigger says they were evil | **Strongly:** the Martyr is real. |
| "Nothing happened", and another gift went wrong that day | **Weakly:** only one of them can have been poisoned. |
| A save, and someone's reading called either of the two evil | **For certain:** that reading was wrong. Its teller was broken or lying, unless it was a Marked soul or a Red Herring. |
| Two people claim the Martyr | **Strongly:** at least one is lying, though it may be a good person's safety lie. |

## Other gifts and the Martyr

- **It's rarely put in a Clerk's, Archivist's or Chronicler's reading** (Dec 10), because a save would solve the reading outright.
- **A Gravedigger or Coroner who reads a Martyr that died for someone** nearly always reads it rightly, even when broken. Evil always does (Dec 11).

## When it's poisoned or Delusional

**The offer just fails,** and someone good can hang despite it. That's intended: "good misdirection" (Nov 22). Poison from the night before lasts through that day's hanging.

## Evil's side

- **Its bluff is to declare for someone good.** Nothing happens, so the wrong hanging looks right.
- **Once per case for the whole team,** and never for a teammate.
- **Only when the Martyr is one of evil's own bluffs** (Michael, Dec 31: "have evil never bluff Martyr unless it's in their bluffs, so this situation should never come up"). Evil's bluffs aren't in play, so it can never clash with a real Martyr. This ends the rare grab on the spot
  that Michael allowed on Nov 29.
- **It chooses its moment** (Michael, Dec 31):
  - **when the condemned is one of its frames,** always, unless the Gravedigger puts it off;
  - **when the town was split,** meaning the hanging passed with exactly enough votes or one more (5 or 6 where 5 are needed);
  - **a claimed Gravedigger who's alive usually puts it off,** since that night's reading could expose it. Whether it dares goes by its Confidence: about 1 time in 5 for someone average. *(This replaces "never while one is alive", from earlier the same day.)*
  - **it won't offer once a sighting of it out at night is public,** since a real Martyr stays in (Michael, Dec 31). Nor once somebody has told it so themselves, or the Demonologist has shown it the sighting. A careless one still might. A sighting nobody has told yet doesn't stop it;
  - **a careless one doesn't stop to think,** and does it for 3 in 10 good nominees, as today.

---

# Part 2. How it works today

It matches Part 1, apart from when it reveals.

## How often it steps in

**32 ten-person games, nobody playing, a Martyr always in town** (Dec 31):

| | |
|---|---:|
| Games where the Martyr stepped in | 14 of 32 |
| It worked, and the Martyr died for someone good | 8 |
| It failed, and the condemned was evil every time | 6 |
| Games where the Demon killed it | 12 |
| It had claimed the gift before the town without stepping in | 13 |
| Someone good hanged while it was alive and could still have stepped in | 7 times |

- **In all seven of those, it had voted to hang them,** so it believed they were evil.
- **Evil never bluffed the Martyr in these games,** and now never can while a real one is in town.
- *With you making cases it may differ. That wasn't measured.*

## Claiming the gift

It hides like other gifts that aren't information: a good deal on day 1, less on day 2, and hardly at all from day 3.

## Evil and the Martyr

**Killing it.** Claiming the Martyr adds nothing to how much the Demon wants someone dead.

**Bluffing it.**
- **Only from evil's own pool.** No other route leads to it: not a double claim, nor a new story after being caught out. A turned Martyr keeps its own gift as its cover.
- **It decides at the vote,** once for each good person nominated, and votes no so that it can still offer.
- **Whether it stops to think goes by its Insight,** as when evil checks its other lies.
- **One that thinks** always means to offer for a frame. For anyone else it offers only after a close vote.
  - It counts hands as its turn comes. Once too many are up for a close vote, or the hanging can't pass without its own yes, it votes as it otherwise would.
  - With a claimed Gravedigger alive it rolls on its Confidence first: from about 1 in 100 for the least confident townsfolk to 1 in 3 for the most. A teammate's claim doesn't count, nor does a Gravedigger who is the one to hang.
  - **It gives up its offer once it knows it was spotted out at night:** the town has heard so, somebody has told it so, or the Demonologist has shown it the sighting. It looks again at the hanging, since a sighting can come out during the trial. What nobody has told it, it doesn't know.
- **A careless one** means to offer for 3 in 10 good nominees, whatever the vote and whoever has claimed.

**How often, and whether it works.** 43 ten-person games, three of them cut short, nobody playing, a Minion always given the Martyr as its bluff (Dec 31):
- **It offered in 7 of 43 games:** 6 times for a frame, once from a careless one. The old rules gave 1 in 17.
- **The town mostly didn't believe it.** By the next meeting, good people suspected the hanged person clearly less in 3 of the 7, about the same in 3 and more in 1.
- **They suspected the bluffer more every time,** from about 19% to 33% on average.
- *There was nothing to compare with, so some of that may come from the rest of the day's news.*
- **Seven of these games were played again with the spotted rule.** Two bluffers that had offered now held back all game. Four offered, and suspicion of them rose by 2 to 8 points. The seventh played out differently and had no offer.
- **Michael is content with it as built** (Dec 31). Lantern is looking at how the town reads a failed offer.

## The values

`sim/tuning.gd` is the source of truth; these are in `Roles.MARTYR`.

| Constant | Value | What it does |
|---|---|---|
| `trust_min` | 0.45 | How far it must trust the condemned |
| `sure_start`, `sure_end` | 0.60, 0.40 | How sure it must be that they're good, from a full town down to four alive |
| `spent_gift` | 0.1 | How much pickier it is over a spent gift, and less picky over an ongoing one |
| `player_no_base`, `player_no_max` | 0.03, 0.12 | How much your no vote helps, by how far it believes you |
| `top_suspects`, `suspect_from` | 2, 0.5 | It never dies for these suspects |
| `bluff_chance` | 0.3 | How often a careless bluffer plans it for a good nominee |
| `close_over` | 1 | How many votes over just enough still count as close |
| `bluff_gravedigger` | 0.2 | How often one of average Confidence risks a claimed Gravedigger |
| `bluff_gravedigger_confidence` | 0.4 | How much that moves with Confidence |
| `average_confidence` | 0.58 | The cast's average Confidence |

**Tests:** `test_martyr_bluff` (evil's bluff), `test_martyr_declare`, `test_martyr_failed_save`.

---

# Part 3. Where they differ

*The changes Michael asked for on Dec 31 are built: evil bluffs the Martyr only from its own pool, it chooses its moment, and it makes no offer once it knows it was spotted out at night. The numbers are starting points for testing.*

*When it reveals is part of [reveal_timing.md](../design/reveal_timing.md), also Beadle's.*
