# Reasoning styles in play: four bot games, both ways (Claude-Assessor, Dec 29, 2026)

Michael asked for a few bot games on the reasoning styles branch, to see where each person's suspicion lands differently from today and which clues drive it. The design is in [reasoning_styles.md](../design/reasoning_styles.md).

**Four ten-person games on The Usual Sinners, each played twice from the same deal:** once as today, once with the mixed town and the offramp. Lantern supplied both builds. Nothing here is in the game.

## The short version
- **At the same moment with the same clues, the styles rarely change whom someone suspects most.** From Day 2 on, 4 times in 84. On Day 1, 9 in 50.
- **Where they do, one mind can turn a game.** In 300006 one Empiricist's vote got an innocent hanged.
- **The Empiricist and the Simplifier feel like people. The Conspiracist mostly does nothing. Stubborn just looks slow.**
- **My first run found a fault, now fixed.** Cases were landing softer than today on two styles. Much of what the styles seemed to do came from it, and the five-game results in the design note were made with it too.

## The most telling moments

**1. One Empiricist hangs an innocent (300006, Day 2).** Howell, a good Clerk, was on the block with 7 votes when Desmond, the Changeling, was nominated. Isobel had to choose between them.
- **As today,** she'd have been at 79 on Desmond and 74 on Howell. In today's game she votes yes on Desmond. He ties with Howell and nobody hangs.
- **As an Empiricist,** two people saying they'd seen Howell out count half again as much, and Howell goes to 89. Desmond is at 84. She votes no, Desmond gets 6, and Howell hangs.
- Had she voted yes, it would have tied again. The town lost that game on Day 6. In today's version it won.

It's a very human mistake: she believed her neighbours' eyes. One of the two witnesses was the Demon.

**2. Simplifiers see through a false alibi (300002, Day 2).** Edda, who was evil, said everyone on the Docks was on the same side. That clears Agnes only by implication, so Simplifiers give it a quarter. They give more to the readings that name her. Before the bot's case, Finnegan was at 59 on Agnes and would have been at 40 today. For Merritt it was 73 against 52, and for Bartholomew 84 against 64. Agnes was the Scion. She hanged in both versions, so it changed how sure they were and not the result.

**3. An Empiricist shrugs at two rival Seers (300005, Day 1).** Merritt and Agnes both claimed the Seer. Desmond, an Empiricist, halves what people claim about their gifts, so was at 76 on Merritt, not 90. As today he votes to hang Merritt. As an Empiricist he doesn't. Merritt was the real Seer.

**4. Stubborn holds back someone who has caught a liar (300004, Day 2).** Lian made up a reading about Greta. As today Greta is 94 sure of Lian. Stubborn, she's at 76, and Nisha becomes her top suspect. **A player would find this odd:** the clue was plain, and nothing Greta says explains it.

**5. The Conspiracist goes quiet once there's a case.** Merritt was at 52 on Finnegan where today it's 70, because several people's sightings pointed the same way. Then the bot put its case, and from that moment Merritt saw Nisha, whom it was about, exactly as today. At the end of the day the Conspiracists' top suspect was as sure as today's in all 18 person-days from Day 2 on.

## How the games went

| Deal | Today | With styles | First split |
|---|---|---|---|
| **300002** | Agnes, then Isobel the Demon. Won on Day 3 | The same. Won on Day 3 | Day 1: people answer the bot's first case a little more warmly. No hanging changes |
| **300004** | Nisha the Demon. Won on Day 2 | The same. Won on Day 2 | Day 2, after Nisha's vote: Greta votes no on Lian (moment 4) |
| **300005** | Agnes, Finnegan, Bartholomew the Demon. Won on Day 4 | Finnegan, Agnes, then Merritt the Seer. **Lost on Day 5** | Day 1: Desmond votes no on Merritt (moment 3) |
| **300006** | Nobody on Day 2, then Desmond, Howell, Finnegan the Demon. Won on Day 5 | Howell, Desmond, then Bartholomew. **Lost on Day 6** | Day 2: Isobel's vote (moment 1) |

**Don't read anything into two losses.** In the faulty version the same four deals were all won. A small change early sends a game somewhere else. In 300005 the bot itself nominated the real Seer on Day 4, and named nobody on the last day. Tonight's sweep is what can answer the question of balance.

**What was style, and what was knock-on:**
- **Style:** Isobel's, Desmond's and Greta's votes, and the Simplifiers' extra certainty about Agnes.
- **Knock-on:** nearly everything after the first split. In 300005 the Demon killed Constance on Night 1, not Merritt, and from there it's a different game. By Day 4 or 5 the offramp has faded the styles to nothing, so any difference left is the game having gone another way.

## Which clues each style moves

| Style | What it did in these games | Feels like a person? |
|---|---|---|
| **Empiricist** | Leaned hard on sightings and alibis, right or wrong. Shrugged at gift claims | **Yes.** The clearest of the four, and its mistakes make sense |
| **Simplifier** | Trusted readings that name someone. Ignored what they imply about others | **Yes, when a reading clears someone by implication.** Otherwise much like today |
| **Conspiracist** | Doubted a pile-up of witnesses until a case was put. Then nothing | **Not yet.** You'd never notice one |
| **Stubborn** | Moved part of the way, whatever the clue | **No.** It reads as not listening |

## How the bot's cases landed
Average suspicion of the target after a case, in both versions of the four games, weighed both ways at the same moment. Each person counts once in each version of a game. The first build's later days aren't shown, because its games had gone a different way.

| | Reactions | Today | Styles, first build | Styles, fixed |
|---|---:|---:|---:|---:|
| **Day 2,** Conspiracist | 11 | 79 | **69** | 79 |
| Day 2, Simplifier | 19 | 76 | **73** | 80 |
| Day 2, Empiricist | 12 | 67 | 74 | 74 |
| **Days 3 and 4,** Conspiracist | 7 | 76 | – | 76 |
| Days 3 and 4, Simplifier | 15 | 83 | – | 83 |
| Days 3 and 4, Empiricist | 14 | 81 | – | 84 |

- **The rule now holds on average:** a case lands at least as hard as today, on every style, early and late.
- **One exception.** Nisha, a Stubborn Simplifier in 300006, ended at 66 where today it's 73, in both versions of the game. The case didn't cite Bartholomew's reading about Desmond's block, and a Simplifier gives that a quarter.
- **The fault:** all the nights' sightings are weighed as one pile, and a style scaled the whole pile. A lookout that caught the Demon was marked down along with everyone else's sightings.

## Do they look like different minds?
**A little, and mostly on Day 1 and early Day 2.** After that the bot's cases pull everyone together, as they do today. At the end of Day 2, 92% of people shared a top suspect in both versions, on average.

**What would confuse a player:**
- **Isobel agreed, then voted no.** To the case on Desmond she said "I... yes, I think so too", then voted against hanging him minutes later. The reason, that she suspected Howell more, was never said.
- **Greta** knew Lian's reading was about her and was slower to act on it than anyone would expect.
- **Nobody says how they think,** so a style can only be guessed at from votes.

## What I'd suggest
1. **Run the five games in the design note again** before trusting its finding that the town splits on Days 2 to 4. Lantern has said they came from the faulty build.
2. **Rework the Conspiracist.** Any case that cites one sighting switches it off for every sighting. It might keep its doubts about people the case isn't aimed at.
3. **Let Stubborn give way to something seen or known first-hand.**
4. **Try the Empiricist and Simplifier with a line each.** They're close to working, and a line would show it.

## Everyone's top suspect, by day
Today's game / the styles game, at the end of each day. Bold is evil. The number is how sure they are, out of 100.

### 300002

| | Style | Day 1 | Day 2 | Day 3 |
|---|---|---|---|---|
| Odette | Conspiracist | Greta 50 / Greta 50 | **Agnes** 70 / **Agnes** 69 | **Isobel** 71 / **Isobel** 67 |
| Bartholomew | Simplifier | **Agnes** 54 / **Agnes** 58 | **Agnes** 71 / **Agnes** 88 | **Isobel** 95 / **Isobel** 84 |
| Greta | As today | **Agnes** 72 / **Agnes** 72 | – | – |
| Lian | Conspiracist, Stubborn | **Agnes** 72 / **Agnes** 72 | **Agnes** 86 / **Agnes** 86 | – |
| Merritt | Simplifier, Stubborn | **Agnes** 50 / **Agnes** 54 | **Agnes** 72 / **Agnes** 88 | **Isobel** 88 / **Isobel** 88 |
| Jory | Empiricist | Greta 52 / Greta 52 | **Agnes** 87 / **Agnes** 88 | **Isobel** 75 / **Isobel** 71 |
| Finnegan | Simplifier | **Agnes** 48 / **Agnes** 52 | **Agnes** 81 / **Agnes** 95 | **Isobel** 98 / **Isobel** 98 |

### 300004

| | Style | Day 1 | Day 2 |
|---|---|---|---|
| Desmond | Simplifier | **Lian** 42 / Greta 42 | **Nisha** 78 / **Nisha** 79 |
| Edda | Conspiracist | Merritt 48 / Merritt 48 | **Nisha** 76 / **Nisha** 76 |
| Constance | Empiricist, Stubborn | Merritt 45 / Merritt 45 | **Nisha** 88 / **Nisha** 97 |
| Greta | Stubborn | Jory 41 / Jory 40 | **Lian** 95 / **Nisha** 90 |
| Merritt | Conspiracist, Stubborn | Jory 45 / Jory 45 | **Nisha** 87 / **Nisha** 87 |
| Jory | Simplifier | Merritt 47 / Merritt 47 | – |
| Finnegan | Simplifier, Stubborn | Merritt 37 / Merritt 37 | **Nisha** 99 / **Nisha** 99 |

### 300005

| | Style | Day 1 | Day 2 | Day 3 | Day 4 | Day 5 |
|---|---|---|---|---|---|---|
| Merritt | As today | **Agnes** 100 / **Agnes** 100 | dead or over / **Finnegan** 96 | dead or over / **Agnes** 82 | dead or over / Desmond 63 | – |
| Edda | Simplifier | **Agnes** 88 / **Agnes** 85 | **Agnes** 96 / **Finnegan** 99 | **Finnegan** 99 / **Agnes** 93 | **Bartholomew** 84 / Merritt 37 | – |
| Constance | Conspiracist, Stubborn | **Agnes** 44 / **Agnes** 40 | **Agnes** 93 / dead or over | **Finnegan** 99 / dead or over | **Bartholomew** 78 / dead or over | – |
| Desmond | Empiricist | **Agnes** 82 / **Agnes** 77 | **Agnes** 95 / **Finnegan** 98 | **Finnegan** 99 / Merritt 81 | **Bartholomew** 66 / Merritt 49 | dead or over / **Bartholomew** 32 |
| Odette | Simplifier, Stubborn | **Agnes** 48 / **Agnes** 41 | **Agnes** 96 / **Finnegan** 98 | **Finnegan** 100 / dead or over | **Bartholomew** 84 / dead or over | – |
| Lian | Empiricist, Stubborn | **Agnes** 45 / **Finnegan** 43 | **Agnes** 92 / **Finnegan** 99 | dead or over / **Agnes** 43 | – | – |
| Isobel | Empiricist | Odette 42 / Odette 38 | **Agnes** 48 / **Finnegan** 99 | **Finnegan** 97 / Merritt 40 | **Bartholomew** 77 / Merritt 46 | dead or over / **Bartholomew** 74 |

### 300006

| | Style | Day 1 | Day 2 | Day 3 | Day 4 | Day 5 | Day 6 |
|---|---|---|---|---|---|---|---|
| Odette | Simplifier | **Desmond** 38 / Howell 41 | **Desmond** 84 / **Desmond** 89 | – | – | – | – |
| Nisha | Simplifier, Stubborn | **Desmond** 50 / **Finnegan** 48 | **Desmond** 94 / **Desmond** 87 | **Desmond** 91 / **Desmond** 82 | **Finnegan** 56 / Bartholomew 69 | **Finnegan** 52 / **Finnegan** 70 | dead or over / **Finnegan** 92 |
| Lian | Empiricist, Stubborn | **Finnegan** 44 / **Finnegan** 44 | Howell 91 / Howell 88 | Howell 90 / **Desmond** 81 | Howell 75 / dead or over | – | – |
| Greta | As today | Bartholomew 45 / Bartholomew 45 | – | – | – | – | – |
| Bartholomew | Conspiracist | Greta 50 / Greta 50 | **Desmond** 90 / **Desmond** 78 | **Desmond** 89 / **Desmond** 79 | **Constance** 64 / **Finnegan** 89 | **Constance** 85 / dead or over | – |
| Isobel | Empiricist | Bartholomew 41 / Bartholomew 41 | **Desmond** 84 / Howell 89 | **Desmond** 80 / **Desmond** 83 | dead or over / Bartholomew 77 | – | – |
| Howell | Simplifier | **Desmond** 45 / **Desmond** 44 | **Desmond** 92 / **Desmond** 94 | **Desmond** 95 / dead or over | **Finnegan** 95 / dead or over | – | – |

## How it was done, and how far to trust it
- **Builds:** `10de0a477` (today) and `0bcb39271` (styles), one line apart. The first run used `b55ad0d39` and `53cedcc9c`.
- **How the deals were picked:** by setup only. Starting from 300001, the first four where the good people include all three reasoning styles and someone who reasons as today. 300001 and 300003 were skipped for missing one.
- **The clean test** is Lantern's probe, which weighs each person both ways every time they think, on the same clues. It changes nothing in the game.
- **The bot plays close to perfectly** and puts strong cases early, which pulls people together. A real player, or nobody playing, would leave more room for styles to show.
- **Four deals show how it feels, not how often anything happens.** The Mercenary, and dropping a view that has collapsed, aren't built.
- **Not traced:** why the Demon chose Constance over Merritt on Night 1 of 300005.
