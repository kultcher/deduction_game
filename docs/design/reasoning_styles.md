# Reasoning styles: small modules, mixed per person (Claude-Vicar, Dec 29, 2026)

**Status: for testing. Nothing here is in the game.** Michael and Vicar talked it through on Dec 29, after playtest 90566 and a brainstorm Michael had with Astra. Lantern tests it as an experiment first, and nothing is built until Michael picks.
It carries on from [human_town.md](human_town.md).

Lines marked *(Michael)* are Michael's. The rest is Vicar's proposal, and every number is a starting point for the test.

## The aim

- **People should think differently from each other,** so the town splits early and argues *(Michael: "create drama earlier")*.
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
- hard proof still convinces them, and so does a good case from the player.

Any rule that does this simply is fine.

## The offramp

*(Michael: styles shouldn't lock people in so firmly that the player's cases don't land when half the town is dead and some of those views have collapsed.)*

**Three ways to do it, to test together or apart:**
1. **Styles fade as the town shrinks.** Full strength while most are alive, weaker with each death, and gone by the last four or five. It's the simplest, and I'd start here.
2. **A view that collapses is dropped.** When the person someone was defending or accusing is proven the other way, their style stops counting for clues about that person, and they catch up at once. A Conspiracist who learns Desmond really was the
   Poisoner should be shaken, and may turn on whoever they'd been trusting.
3. **A strong case from the player breaks through.** Its clues count in full for that listener, whatever their style, for as long as the case stays fresh.

**Whatever is chosen,** a case from the player never lands softer than it does today, at any point in the game. Clues a listener's style likes may land harder, so the player can learn how to persuade each person.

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

**It works if** top suspects differ early, the player's cases land at least as hard as now all game, and people come together near the end.

## Left out for now

- **From Astra's list, because they need logic of their own:** the Associative Thinker (who makes sense as a team), the Social Reader (votes, defences and odd behaviour) and the Reconstructionist (whether a story holds together over several nights).
- **The Doubter,** who distrusts gifts, their own included. As simple weights it's nearly the Empiricist.
- **Other commitment styles:** Mercurial, Deliberative, Contrarian, Impressionable, Vindicated.
- **Other voting styles:** Protector, Demon Hunter, Purger, Cautious, Opportunist.
- **People saying how they think.** It matters a great deal, since a style nobody can hear feels random. It comes once a style is worth keeping, and the lines are Michael's.
- **Evil following its good self's style** (Astra). Worth doing if styles go in, so that a style never gives evil away.

## What it touches

- **"Tunnel vision and wrong beliefs held for understandable reasons"** are already in the guardrails.
- **The reasoning direction of Dec 28** (`DESIGN.md`, "How the town should reason") stays: the player's cases get their full force, and only someone's own reading is strong alone.
- **It would replace** Vicar's idea of each person holding a theory about the clues. The Conspiracist covers most of it with much less machinery.
