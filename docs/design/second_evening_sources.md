# What tells the town so much by the second evening?

A measurement for Michael, who said yes on Dec 26. It follows [fooling_study.md](fooling_study.md). Nothing in the game was changed.
By Lantern, Dec 27, on main `43be39cf1`.

**Since then (Dec 28):** these towns forgot some of the night sightings told at meetings: any given as a reason to nominate, in a defence, for or against a nominee, when called on, or as last words. #1579 fixed that, so the
town now has a little more to go on than these figures show. They haven't been measured again.

## The short answer

**Good people's readings do about three quarters of the work.** Who was seen out at night comes a distant second. Role claims and nominators'
cases add a little. Votes and accusations add nothing to what people believe, by design. No single gift carries it.

**Evil's own false readings barely help evil.** Take them all away, and the town picks out evil about as well as before.

## How it was measured

At the close of the second evening I had every living good listener judge the town again with one source taken away. The towns had no
player: 58 with ten people (352 listeners) and 60 with seven (242).

The main figure is **the gap**: how much more the town suspects evil people than good ones, on average, in points out of 100. It's steadier than who
comes top, which can turn on a hair. With everything in, the gap is 18 points with ten people and 25 with seven. With no evidence at all it's 1
and 2.

## What each source is worth

How much of the gap goes when a source is taken away. The sources overlap, so these don't add up to the whole.

| Taken away | Ten people (of 18) | Seven people (of 25) |
|---|---|---|
| **Good people's readings** | **13** | **18** |
| ...only what others told the listener | 11 | 13 |
| ...only the listener's own | 3 | 5 |
| **Who was out at night** (sightings, "I was home", people vouching) | 6 | 8 |
| Role claims, and clashes between them | 1 | 1 |
| Cases that nominators cited | 1 | 2 |
| Evil people's readings | 2 | 0 |
| What evil people said of the nights | 1 | 2 |
| Readings held back, and whom the Demon spared | 0 | 0 |

"Readings" are what a gift tells its holder, including the Night Watch's list. Evil's readings in ten-person towns could be worth anything from
nothing to about 4 points.

- **Votes, nominations and accusations** never enter the judgement of who is evil. That's how it was designed. They can still
  sway a vote, which I didn't measure here.
- **Traces** don't appear, because finding them takes a player.
- **Day 3 looks much the same.** With ten people the gap is 25 points. All readings together, good and evil, are worth 18 of them and
  the nights 8.

**Who comes top.** The town's most suspected person is evil in 78% of ten-person towns. Without good people's readings that falls to 53%. With *only*
good people's readings, plus claims, it's 74%. With seven people it's 68%, 45% and 80%.

## Which gifts

What the gap loses without one gift's readings, in towns that had any, good or bluffed:

| Gift | Ten people | Seven people |
|---|---|---|
| Night Watch | 7 | 5 |
| Dowser | 4 | 12 |
| Rumormonger | 3 | 4 |
| Lamplighter | 2 | 3 |
| Surveyor | 2 | 2 (unclear) |
| Archivist | 2 (unclear) | 5 |
| Seer, Clerk, Psychologist, Warden | 1 or less | 1 or less |

The Night Watch and the Dowser matter most, and neither is most of it. It's the pile that tells: by the second evening a listener in a ten-person
town holds about five readings from good people, and about six in seven of them are true. With seven people it's four or five.

## Why evil's lies don't help much

A listener in a ten-person town also holds two or three readings from evil people, nearly all false.

- **On their own,** with only claims beside them, the town picks out evil no better than chance (36%, against 33%). So they do muddy things.
- **Beside good people's readings,** they hardly count. Without them, the gap goes from 18 to 16 with ten people and doesn't
  change with seven.
- **They don't shield evil.** On average they leave suspicion of evil people about where it was.
- **They do make people surer.** Without evil's readings, people are about 6 points less sure of their top suspect, right or wrong.

Good people's own false readings, from poison or a misled gift, hurt the town more, each for each. Only about one in seven good readings is
false, but in towns that had any, taking those out widens the gap by about 3 points.

## Where evil could get more room

For Michael to decide. None of these is built or tried.

1. **Make evil's false readings do more.** At present a bluffed reading costs evil effort and buys little. They could be aimed so that they
   agree with something the town already half-believes, or with each other. This keeps every lie with a reason, takes nothing from
   good players, and is Beadle's ground. *My recommendation, once the bluff rules sweep has reported, since those rules touch the same lies.*
2. **Spoil more of good's readings early.** The strongest lever for its size, since it works on the main source. But it makes honest
   people look like liars, and it's felt by the player too.
3. **Let readings come out more slowly.** If people held back more in the first two days, the town would know less by the second
   evening. That suits "information arrives over time", but gives the player less to work with early on.
4. **Leave it.** The town still loses more than half its games alone, and it often fails to hang the evil person it suspects.

I wouldn't turn down how far people believe readings in general. That would weaken the player's cases as well.

## How far to trust this

- Ranges for the main rows, 19 times in 20: good people's readings 10 to 17 points with ten people and 13 to 23 with seven;
  the nights 4 to 8 and 5 to 11.
- The replayed judgement rebuilds each listener's memory from scratch. It names the same top suspect as the real game for 96% of listeners with ten
  people and 98% with seven.
- Taking a source away also takes away what it would have confirmed or contradicted, so sources that work together each look
  bigger than they'd be alone.
- No player, and the default script only.

---

# Playtest 70821: who was cleared, and by what

Added Dec 27. Michael's read was that better lies might not have changed 70821, because "a big part of it was confirmation chains from
first-night roles, plus the Diviner clearing was still doing a fair amount of work" (Dec 26). I replayed the game on its own build
(`224c8dbe7`); its beliefs match the log at the dawn of Day 3. **He was about half right.**

## Reading the log's suspicion figure

**A 0 in the log doesn't mean "cleared". It means "somewhat less likely than most".**

- Everyone starts at 10 (0.1), whatever their real starting chance, which is about one in three.
- Below that, the figure falls by the *share* of the starting chance that's been lost. Losing about a fifth of it, say 33% to 27%, already
  brings it to 0. Listeners differ a little with their confidence.
- It can go lower still, but the log shows anything below 0 as 0. So 25% and 4% look the same.
- The real belief is `posterior` in the connections result, or the replay tools.

## "One of these two" readings don't clear people too much

On the first night, before anyone had talked:

| Reader, on | Chance of being evil | In the log |
|---|---|---|
| Finnegan (Rumormonger), on Agnes | 29% → 21% | 0 |
| Finnegan, on Constance | 29% → 20% | 0 |
| Desmond (Clerk), on Constance | 42% → 38% | 3 |
| Desmond, on Isobel | 35% → 30% | 1 |

- **The Rumormonger's is about right.** If exactly one of two people is surely good and the other could be anyone, each is evil about 19% of the
  time in a ten-person town. The judge says 20%.
- **The Clerk's is weaker than it should be:** 27%, as if it only said "at least one of them is good". Putting that right would clear people more, so it stays
  (my advice, which Seneschal took, Dec 26).
- **This will need another look when the Rumormonger's pair becomes a Storyteller choice** (approved Dec 26). The 19% rests on the
  other person being anyone. If the other is evil every time, each of the two is evil *half* the time, and being named should raise suspicion.
  If it's two times in three, each is about 33%, and being named should say nothing. The judge would still say 20%.

`clears()` returns both names for these readings. Belief doesn't use it. It feeds who speaks up for someone, what people volunteer, trust in
the reader, and whom evil avoids framing.

## Who cleared whom by the end of Day 2

Chance of being evil with no evidence and with all of it, and how many points it goes back up when a source is taken away:

| About | Seen by | None → all | First-night pairs | Diviner | Both | Lian's Monitor reading |
|---|---|---|---|---|---|---|
| Finnegan | Isobel | 39 → 25 | 6 | 9 | 16 | -2 |
| | Desmond | 28 → 17 | 4 | 7 | 12 | -1 |
| | Edda | 24 → 23 | 5 | 9 | 15 | -3 |
| Isobel | Finnegan | 40 → 16 | 0 | 8 | 8 | 6 |
| | Edda | 33 → 12 | 1 | 6 | 7 | 6 |
| | Desmond | 38 → 4 | 15 | 2 | 23 | 2 |
| Desmond | Finnegan | 32 → 19 | 1 | -2 | -1 | 7 |
| | Isobel | 35 → 21 | 2 | -3 | -1 | 9 |
| | Edda | 43 → 27 | 2 | -3 | 0 | 10 |

On average people dropped 16 points: 4 from the pairs, 4 from the Diviner, 9 from the two together. The one real chain is Desmond on Isobel: Desmond's
Clerk reading named Isobel or Constance as the Veteran, and Constance proved to be the Diviner. Trust was held as it was, so any effect of a confirmed
reading raising trust isn't counted.

## How Lian's lie cleared Desmond

- On Night 1 the Demon killed Constance on Chapel Hill. Lian, bluffing the Monitor, lives on the Market and said **"no one walked by my house"** that night, to
  cover Kiran, who lives on the Square.
- Desmond and Isobel also live on the Market. A Demon living there would have had to walk past Lian's door to reach the Hill. So if Lian is
  honest, neither of them is the Demon.
- The town reasoned well. The slip was evil's: **Desmond had been evil's own scapegoat since that night.** Lian cleared the person evil wanted hanged.

## How often evil does this

120 more ten-person towns with no player, half on the default script and half on the script from 70821. I took away each of the 302 readings evil had told by the
close of Day 2. A lie that frames someone well lowers everyone else a little, which is no accident, so I counted lies that lowered a good person by 5 points or
more *and raised no good person by as much*.

- **About 1 lie in 8** (36 of 302) did that, in about 1 town in 4 (31 of 120). Only 6 of the 36 also lowered an evil person by 5 or more.
- **In 13 of the 120 towns a lie lowered evil's own scapegoat** by 5 or more. In about half of them it was at least framing someone else.
- **The usual culprits are readings that say "nothing here":**

| Bluffed reading | Cleared someone and framed nobody |
|---|---|
| Monitor, "no one walked by" | 6 of 7 |
| Diviner, "no Minion" | 4 of 7 |
| Dowser, a count of 0 | 2 of 3 |
| Wakeman | 5 of 31 |
| Rumormonger | 3 of 13 |
| Night Watch, naming someone | 3 of 20 |

The counts for each gift are small.

## What evil's check would have to notice

Evil already tries out its made-up readings on the public record before telling them (`sim/fabrication_check.gd`), and may rework one, helped by Insight. It
only looks at one thing: whether the lie makes *evil* look worse. It would also need to ask:

1. **Does this make our scapegoat look better?** That would have caught Lian's.
2. **Does this clear any good person while framing nobody?** Then there may be a more useful lie to tell.

The sum it already does could answer both, by looking at more people. Two limits:

- It skips Night Watch, Wakeman and Medium bluffs altogether, which made 8 of the 36.
- `clears_demon_frame` works from whom a reading names. "No one walked by my house" names nobody, so it can't see whom that clears.

If this is built, evil should still slip sometimes. The present check already lets a careless liar miss things, and the same roll could serve here. It's
Beadle's ground and Michael's decision, and it fits option 1 above.
