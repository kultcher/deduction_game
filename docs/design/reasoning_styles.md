# Reasoning styles: small modules, mixed per person (Claude-Vicar, Dec 29, 2026)

**Status: nothing here is in the real game (Michael, Dec 31).** Lantern tested [the smaller version](#the-smaller-version-michael-dec-31), and it isn't being merged: evil people were still hanged one after another. Michael isn't giving up on styles: "it could be an interesting thing to add some flavor even if it doesn't fix our immediate problems."
**Lantern is developing the reworked Conspiracist into a real version** for Michael to review. Nothing merges before that (Michael, Jan 1). See [the proposal](#the-conspiracist-reworked-on-paper-dec-31). The rest of this note is the wider design.

**Before that:** Michael and Vicar talked it through on Dec 29, after playtest 90566 and a brainstorm Michael had with Astra. Lantern has tested it as an experiment ([results](reasoning_styles_results.md)), and Michael put it on hold, not shelved (Dec 29), until Dec 31.
It carries on from [human_town.md](human_town.md).

Lines marked *(Michael)* are Michael's. The rest is Vicar's proposal, and every number is a starting point for the test.

## The smaller version (Michael, Dec 31)

**The goal:** "primarily to change the early game, and ensure that the town doesn't just find its 3 evils and hang them successively with no friction."

| Style | How they weigh clues |
|---|---|
| **Empiricist** | As below: sightings, alibis and traces count for more, readings and gift claims for less |
| **"Believer"** (a working name, not final) | The opposite: readings and gift claims count for more, sightings, alibis and traces for less |
| **Normal** | As now |

- **In a ten-person town, five people have a style and five are normal.** It's two of one style and three of the other, and which gets the extra is random.
- **The other styles are left out for now:** the Simplifier, Conspiracist, Stubborn and Mercenary.
- **Still open:** how many in a seven-person town, how strong a style is, and how the player learns someone's style.

**What came of it:** Lantern's test didn't stop evil hangings coming in a row, so it isn't being merged.

## Ruled out: telling fewer people

Seneschal suggested that people tell their readings to fewer others, so the town has less in common to reason from. **Michael ruled it out** (Dec 31): it "takes the 'big picture' away from the player too". Please don't propose it again.

## The Conspiracist, reworked, on paper (Dec 31)

**After the first test, Michael agreed to a real version** (Jan 1), to review before anything merges. Lantern builds it. The results are in `conspiracist_test_results.md`, on the branch `claude/conspiracist`. What changes from the test:
- **They only see a plot against someone they already suspected.**
- **They never give away something told in private.**
- **Two in a ten-person town.**
- **Proper lines,** approved by Michael (Jan 1): see [conspiracist_lines.md](conspiracist_lines.md).

*How it got there:*

**Michael said yes to a test version** (Dec 31), switched off in the real game. Lantern has it. Nothing goes into the real game until Michael says so.

**The settings Michael saw for the test:**
- Clues that name several people count.
- The plot is remembered until there's proof or a source is cleared.
- The Demon killing one of the sources also ends it.
- They say why they doubt it.

**Two settings Lantern and Seneschal chose for the test.** Michael hasn't seen these:
- A claim counts only if it adds at least 6 points, by itself, to that person's suspicion.
- It must still count against the person when weighed with the other claims about them.

**Michael's rough idea:** "once someone has been implicated by two direct claims (Seer yes, Dowser ping, Archivist read, night sighting, Surveyor mixed block, etc., exact list can be determined later), half of their suspicion of that person's is redistributed to the sources of those claims."

**In short:** one person's word against Desmond is a clue. Two people's word is a plot.

### The rules agreed so far

*Seneschal's suggestions, which Michael accepted, unless marked.*

- **It goes by stated evidence,** not accusations *(Michael)*.
- **Each claim must raise real suspicion by itself** to count as one of the two.
- **The second claim lowers suspicion of the target.** Half of it moves to the two sources, and the total stays the same.
- **A ringleader:** more of it goes to whichever source they already trust less.
- **These sources don't count:** the Conspiracist's own readings, and anyone the Demon has killed.
- **It ends** on proof, or when one of the sources is cleared, or when the Demon kills one (the test's settings).
- **The player is exempt** *(Michael)*. As Seneschal put it, and Michael has seen:
  - what the player saw, or a case the player puts together, never counts as one of the two claims;
  - suspicion never moves onto the player;
  - a player's case raises suspicion by as much as it would for anyone else, from wherever that person is now. It doesn't undo the shift;
  - a later second claim never wipes out what the case added.

### How it would look

*Made-up figures, to show the rule.* Finnegan is the Conspiracist. Greta says her gift read Desmond as evil. Then Isobel says she saw Desmond by the victim's house.

| Finnegan's suspicion of | At first | After Greta | After Isobel, anyone else | After Isobel, Finnegan |
|---|---:|---:|---:|---:|
| Desmond | 30 | 55 | 75 | 38 |
| Greta | 20 | 20 | 20 | 33 |
| Isobel, whom he trusts less | 20 | 20 | 20 | 44 |

Everyone else wants Desmond hanged. Finnegan now suspects Isobel most. If the player then makes a case that would raise anyone by 15, Desmond goes from 38 to 53.

### What's good about it *(Vicar)*

- **It makes people disagree about a person, not only about how sure they are.** The styles tested so far mostly did the second.
- **It fits a human mistake.** "Two of them, with the same story? How convenient."
- **It's sometimes right.** Evil does pile made-up readings on its frame, so a Conspiracist is the one who notices. That gives the player an ally worth finding, and one worth steering.

### What to watch *(Vicar)*

- **It has to be heard.** Without a line, someone who suspects Desmond *less* after a second clue looks broken. This matters more here than for any other style.
- **It can turn on two honest people at once.** If both are real gift-holders, the town may lose one of them to a suspicion they earned by telling the truth. That's good friction once. Two Conspiracists doing it together could sink a game.
- **It may shield evil.** The more good evidence there is against the Demon, the safer it is from this person. Proof, a cleared source and the player's cases are what get them back, so those have to come up often enough.
- **Beliefs are worked out afresh from every clue each time,** not added up as clues arrive. So the shift has to be a rule about which claims someone holds, not a one-off event. Keeping what a player's case added is the awkward part. Lantern would say how.

### Still open

*Each with Vicar's suggestion. The test's settings answer one of them, and part of another. Michael hasn't answered the rest.*

| Question | Suggestion |
|---|---|
| **Which claims count** | A reading that points at one person, and a night sighting with no good excuse. Not gift claims, alibis or votes |
| **How much a claim must weigh by itself** | About what it takes for someone to give it as a reason today. The test uses 6 points. Michael decides after the results |
| **One of two evil sources:** if one of the two is found to be evil, what happens to the other? | The shift stays on the evil one and lifts from the other. "So *they* were the liar" |
| **Claims about two people** (a pair, a mixed block) | **They count in the test** (Dec 31). Vicar had suggested leaving them out at first |
| **Two claims from one person** | They count once. A plot needs two people |
| **Does a third claim shift more?** | No. The third source joins the plot and shares what has already moved |
| **How it fades as people die** | As the other styles do: full at nine alive, half at seven, gone by five in a ten-person town |
| **How the player hears it** | **They say why they doubt it** (the test's settings). Vicar's suggestion for when: as the second claim lands, and whenever they give their reason. The approved lines are in [conspiracist_lines.md](conspiracist_lines.md) |
| **How many in a town** | **Two in a ten-person town** (Michael, Jan 1). Vicar had suggested one. A seven-person town is still open: none at first, I'd say |

### Testing it, when it comes

**Michael cares how the Conspiracist themself suspects and votes,** more than how the whole town plays. So: follow one through real games, and ask whom they suspected, how they voted, what they said, and whether a player could have seen why and talked them round.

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
*(Dec 29. [The rework on paper](#the-conspiracist-reworked-on-paper-dec-31) replaces it.)*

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

## What the tests found (Lantern, Dec 30)

**Measured on 13 deals, each played as today and at four strengths:** [reasoning_styles_results.md](reasoning_styles_results.md). It replaces the first figures (Dec 29), which came from versions with faults.

**In short:** styles take the edge off the town's certainty, but they don't split it. The Empiricist does most of the work, and strength matters little. The player's cases land about as hard as today. Mercenary (voting) and the dropped view haven't been tried.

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
