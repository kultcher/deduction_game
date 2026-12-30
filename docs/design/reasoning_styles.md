# Reasoning styles: small modules, mixed per person (Claude-Vicar, Dec 29, 2026)

**Status: for testing. Nothing here is in the game.** Michael and Vicar talked it through on Dec 29, after playtest 90566 and a brainstorm Michael had with Astra. Lantern has tested it as an experiment (results below), and nothing is built until Michael picks.
It carries on from [human_town.md](human_town.md).

Lines marked *(Michael)* are Michael's. The rest is Vicar's proposal, and every number is a starting point for the test.

## The aim

- **People should think differently from each other,** so the town splits early and argues *(Michael: "create drama earlier")*.
  **Later on Dec 29** Michael leaned towards slowing the town down being enough in most cases, without everyone "on an entirely different page". See [DESIGN.md](../../DESIGN.md#how-the-town-should-reason-the-direction-michael-dec-28).
- **The modules stay small** *(Michael)*: simple rules without much logic of their own, in different combinations for different people.
- **The player's cases must still land,** above all late in the game *(Michael)*.

**What 90566 showed:** in one case against Jory, all five good listeners turned on Desmond at once, by the same deduction. Overnight, after Jory's murder, all three survivors settled on Greta. Michael had read the same clues as a frame.

**Why the earlier experiments didn't split people:** mostly they changed how *everyone* weighs clues, so the whole town got less sure together. Where the change did depend on the person (by trust, or by whom they already suspected), people started too much alike for it to show.
Here, each person weighs a kind of clue differently from the start.

## Three axes

*(Michael likes Astra's split.)* Each person gets one from each, and "as now" is always a choice.

| Axis | What it changes |
|---|---|
| **Reasoning** | How much each kind of clue counts |
| **Commitment** | How fast their mind changes |
| **Voting** | Whom they'll hang, for the same suspicion |

## The five modules to test

| Axis | Module | Rule |
|---|---|---|
| Reasoning | **Simplifier** | Readings about someone's side count half again as much. What a clue implies about people it doesn't name counts a quarter |
| Reasoning | **Empiricist** | Sightings, alibis and traces count half again as much. Readings and gift claims count half |
| Reasoning | **Conspiracist** | When several people's clues all point at one person, further ones count for little against that person, and raise suspicion of the people supplying them |
| Commitment | **Stubborn** | Each day, moves only halfway from yesterday's view to what they'd think now |
| Voting | **Mercenary** | Quicker to hang someone whose gift is spent |

- **Reasoning "as now" is Astra's Eliminationist.** The game already works out who's left, very well. One or two of those in a town is good.
- **Start strong.** Gentle settings barely changed whom people suspected in the earlier rounds.
- **A personality may lean towards a style,** but it must never hint at who's evil.

### The Conspiracist: the behaviour matters, not the cap
*(Michael: Lantern shouldn't feel tied to a cap if there's a cleaner way.)* Michael's first idea was a cap on suspicion once enough evidence points at one person. What we want from it:
- they grow *less* sure as the clues against someone pile up too neatly;
- they turn on the people supplying those clues, rather than suspecting nobody;
- hard proof still convinces them. A good case from the player moves them too, though early on it may not win their vote.

Any rule that does this simply is fine.

## The offramp

*(Michael: styles shouldn't lock people in so firmly that the player's cases don't land when half the town is dead and some of those views have collapsed.)*

**What Michael chose (Dec 29): styles shape how the player's cases land too, and fade as people die.** "Those values seem reasonable for styles affecting cases."

| Alive, in a ten-person town | A style's strength |
|---|---|
| Nine or more | Full |
| Seven | Half |
| Five or fewer | None |

- **Early on, a style can soften a case.** A Conspiracist who goes from 28 to 66 on the accused and then votes no "seems pretty reasonable" (Michael, Dec 29).
- **Cases must still land, above all late in the game** (Michael). By the last five, everyone hears them as today.
- **A case from the player never makes someone less suspicious of its target.**
- **A style can also help a case along,** when its clues are the kind that person likes, so the player can learn how to persuade each person.

*Still open: the figures for a seven-person town.*

**The other two ideas:**
- **A view that collapses is dropped.** Not tested yet. When the person someone was defending or accusing is proven the other way, their style stops counting for clues about that person, and they catch up at once. A Conspiracist who learns Desmond
  really was the Poisoner should be shaken, and may turn on whoever they'd been trusting.
- **A strong case from the player breaks through any style.** Dropped (Dec 29).

## How it could fit the code

*Read from the code by Vicar; Lantern decides.* The game already works out how far each clue moves each person, then scales that by how fresh the clue is (`Connections.attention`). A style could be another scale at the same point, after the possible worlds are weighed, so it should need
no extra solving. Voting modules would only touch the vote and nomination scores.

**A risk to check first:** clues that tie in with someone's own reading are weighed together with it, so a style may not reach them.

## The test

An experiment, off by default, on a branch that never merges, as in the earlier rounds.

- **Replay 90566** with styles dealt out, and compare with today:
  - after the Jory case on Day 2, do all five still turn on Desmond at once?
  - after Jory's murder, do all three survivors still settle on Greta?
  - on Day 5, does Michael's last case still win over Finnegan and Isobel?
- **The same questions as before,** on the games already used (76676, 70821 and one with nobody playing): how many share a top suspect each day, how far the player's cases move people, whether close votes hold, and whether the town still acts.
- **Each module alone, then a mixed town.** With and without the offramp, to see what it's worth late in the game.

**It works if** top suspects differ early, people come together near the end, no case from the player makes anyone less suspicious of its target, and cases land as they do today by the time five are left.

## What the first test found (Lantern, Dec 29)

**Don't rely on the figures in this section (Lantern, Dec 30).** They came from versions of the experiment with faults, since fixed: a style scaled each night's sightings as one pile, whoever they were about, and mishandled clues weighed together. They also predate Michael's choice of how styles and cases work together. Nothing has been measured on the fixed version yet; the tests are on hold while Michael thinks about strategy.

**In short:** when people act on these styles, the town does split, from Day 2 to Day 4. The offramp does its job: Michael's cases land about as hard as today late in the game. Mercenary (voting) isn't tried yet.

**Two ways of testing, and they disagree.** Weighing the same played games again beside the real minds showed almost no split. Letting people act on the styles, with nobody playing, showed a clear one. The first way holds everyone to what happened in the
real game, so nobody's different view leads anywhere. The second is the better guide to a town that has the styles.

### How many share a top suspect, people acting on it

Average over five deals (90566, 70821, 54667, 69657 and 76676), nobody playing:

| | Day 1 | Day 2 | Day 3 | Day 4 | Day 5 |
|---|---|---|---|---|---|
| Today | 60% | 63% | 74% | 90% | 83% |
| Mixed town | 51% | 52% | 51% | 68% | 80% |
| Mixed, with the offramp | 51% | 49% | 59% | 60% | 88% |
| All Conspiracists (strong) | 54% | 63% | 67% | 80% | 60% |

- **They're also less sure.** On Day 4 each person is at least 70% sure of about 1.6 people in a mixed town, against 2.0 today.
- **The town still acts.** Hangings over the five games: 14 today, 14 mixed, 13 with the offramp, 13 with Conspiracists. About as many votes, and about as many close ones. Votes that were unanimous but for the nominee: 8 of 62 today, 4 of 65 mixed, 5 of 61 with the offramp.
- **Whether it helps good can't be told from five games.** Good people hanged: 6 today, 8 mixed, 9 with the offramp.

### Michael's cases (the same games weighed again: 10 reactions each in 76676 and 70821, 3 in 90566)

How suspected the target was after the case, on average:

| | 76676 | 70821 | 90566, Howell on Day 5 (Agnes / Finnegan / Isobel) |
|---|---|---|---|
| Today | 89% | 73% | 96 / 85 / 91 |
| Simplifier | 77 | 64 | 82 / 70 / 72 |
| Empiricist | 90 | 82 | 100 / 94 / 97 |
| Conspiracist (strong) | 84 | 71 | 87 / 78 / 85 |
| Stubborn | 73 | 59 | 85 / 62 / 68 |
| Mixed | 76 | 66 | |
| Mixed, with the offramp | 86 | 73 | as today |

- **Without the offramp, cases land softer** for everyone but the Empiricist, which breaks the rule above. With it they land as today by Day 4 or 5.
- **The offramp tried here** is the first and third of the three: styles fade with each death, and the clues in a fresh case of the player's count in full. The second (dropping a view that collapses) isn't tried.

### The three questions about 90566

- **After the Jory case on Day 2, do all of them still turn on Desmond?** Weighed again, yes: all six under every style but the Empiricist, where it's five. It's one deduction from public facts, and a style doesn't reach that.
- **After Jory's murder, do all three survivors still settle on Greta?** Weighed again, yes, under all of them.
- **Does Michael's last case still win over Finnegan and Isobel?** Yes, and as strongly as today with the offramp.

So a style changes the days that lead up to a moment like that more than the moment itself.

### The risk to check first

Clues tied in with someone's own reading are weighed together and a style doesn't reach them. That's 0 to 17% of the weight on average, though up to 68% for one person at one moment. It isn't fatal.

### What I'd do

- **Worth a next step:** the mixed town with the offramp. It's the first of these experiments to make people differ in the middle of the game and still come together at the end.
- **First, more games,** with a bot making cases, since these five have nobody playing. A balance sweep would also say what it does to good's chances. That needs Michael's go-ahead.
- **A caution:** nobody says how they think yet, so to a player this may look like people being slow. The lines matter as much as the rule.

**How it was done:** `mock/human-town`, off by default, never merges (`tools/exp_human_town.gd`, `--modes` to weigh beside, `--live` to act on it). In a mixed town a quarter each are Simplifiers, Empiricists, Conspiracists and as now, and a third are also Stubborn, dealt by
seat, not by personality.

## Left out for now

- **From Astra's list, because they need logic of their own:** the Associative Thinker (who makes sense as a team), the Social Reader (votes, defences and odd behaviour) and the Reconstructionist (whether a story holds together over several nights).
- **The Doubter,** who distrusts gifts, their own included. As simple weights it's nearly the Empiricist.
- **Other commitment styles:** Mercurial, Deliberative, Contrarian, Impressionable, Vindicated.
- **Other voting styles:** Protector, Demon Hunter, Purger, Cautious, Opportunist.
- **People saying how they think.** It matters a great deal, since a style nobody can hear feels random. It comes once a style is worth keeping, and the lines are Michael's.
- **Evil following its good self's style** (Astra). Worth doing if styles go in, so that a style never gives evil away.

## What it touches

- **"Tunnel vision and wrong beliefs held for understandable reasons"** are already in the guardrails.
- **The reasoning direction of Dec 28** (`DESIGN.md`, "How the town should reason") stays, with one change for styles (Michael, Dec 29): early in the game, a style can soften a case from the player. Only someone's own reading is strong alone.
- **It would replace** Vicar's idea of each person holding a theory about the clues. The Conspiracist covers most of it with much less machinery.
