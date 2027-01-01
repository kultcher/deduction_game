# The Conspiracist: the review version, and the first test

**Status: for Michael to review, on `claude/conspiracist`. No PR, and nothing merges until Michael has seen it** (Jan 1: "Yes to both the badge fix and the Conspiracist"). The rule is in [reasoning_styles.md](reasoning_styles.md#the-conspiracist-reworked-on-paper-dec-31) and the lines in [conspiracist_lines.md](conspiracist_lines.md). Built and tested by Claude-Lantern.

## The review version (Jan 1)

On this branch, a new ten-person game deals two Conspiracists. To be sure of meeting one on The Usual Sinners, start seed 300002 (Finnegan, Day 2, about Agnes) or 300024 (Nisha, Day 3, about Agnes). Play goes its own way, so neither is guaranteed.

**What changed since the first test:**
- **Only about somebody they already suspected.** They have to think that person likelier to be evil than on the day they were dealt, by as much as one claim has to bring (6 points).
- **Nothing told in private is given away.** They speak of a plot only when the people listening have heard at least two of the claims themselves, and name only those who made them. To the Demonologist alone, what the Demonologist has heard counts too. Otherwise they give another reason, or none.
- **The approved lines,** with a line for each way a plot can end.
- **Two per ten-person town,** whatever side they're on.

### How often you'd meet one

24 ten-person games with two dealt at random, the bot playing:

| | Games of 24 |
|---|---:|
| A good Conspiracist sees a plot | 8 |
| You hear of one, at the meeting or as a reason | 8 |

So **about 1 game in 3, not half.** The same people tend to see plots in the same towns, so a second Conspiracist adds less than the first. Worked out from the same 24 deals with nobody dealt the style: one per town gives 1 game in 5, two gives 1 in 3, and three gives a little under 1 in 2.

### What they did

11 plots. Suspicion of the accused went from 53 to 27 on average, and whom they suspected most changed in 5. Five of the accused were evil. They voted to hang the accused 2 times of 7 (the same people without the style, 5 of 8), and a teller 5 of 7 (3 of 6). Good won 17 of 24 either way, and 26 innocents hanged against 22. That's too few games to read much into.

### Seven-person towns: none

In 24 seven-person games only 10 of 120 good people would ever have seen a plot. One per town would show in about 1 game in 17. There are too few people for two to speak against a third before the game's decided, and this is the size people learn on. **Recommendation: deal none.**

### How evil is dealt it

- It's dealt by its own draw, with no look at anyone's side. Over 6,000 deals, 29.7% of Conspiracists were evil, as 3 people in 10 are. So being one says nothing either way.
- An evil one's good self sees the plots, and it says what that self would, in the same words, without believing it.
- It keeps quiet about a plot that would cast doubt on a teammate. That's no giveaway, since a good one often keeps quiet too, when the town hasn't heard enough.

### For Michael to confirm

These were my calls:
- **Each claim must raise suspicion by 6 points by itself,** and by 3 beside everything it's weighed with.
- **It doesn't fade as people die.** They remember the plot until something ends it.
- **One plot per person accused.** Once it's over, they don't see another against the same person.
- **A hanged teller's claim still counts,** but the suspicion goes to the living.
- **A third voice joins the plot** and shares what has moved. No more moves.
- **If the Demon takes one of three tellers, the whole plot ends.**

**Checked:** `test_conspiracist` (30 checks). Golden would move in the three ten-person towns. It isn't re-baselined, as this isn't for merging yet.

---

## The first test (Jan 1)

An earlier version, switched off in the real game. Every line quoted here is a placeholder, since replaced.

## What was played

Ten-person games on The Usual Sinners with the bot playing, each against the same deal without the style.

- **24 games with nobody a Conspiracist,** noting what the rule would do for each good person. 51 of 168 (3 in 10) would see a plot, in 16 of the 24 towns.
- **Those 16 towns again with one Conspiracist,** and 11 of them with two, picked at random from the people who'd see one. So these games show what a Conspiracist does when it happens. Dealt at random, a good Conspiracist would see nothing in 7 games out of 10.

## What the Conspiracists did

| | One in town (16 games, 18 plots) | Two in town (11 games, 26 plots) |
|---|---:|---:|
| Their suspicion of the accused, before and after | 56 to 28 | 51 to 26 |
| The plot changed whom they suspect most | 11 | 10 |
| ... to someone evil / innocent | 6 / 5 | 7 / 3 |
| The accused really was evil | 5 | 11 |
| Times they told the meeting of a plot | 16 | 22 |
| Times they gave it as their reason | 6 | 4 |
| Times they said a killing had ended it | 4 | 5 |

- **Votes to hang the accused:** with one Conspiracist, 3 yes of 15, where the same people without the style gave 8 of 14. Against innocents, 1 of 11 (it was 4 of 10). Against evil, 2 of 4 (it was 4 of 4).
- **Votes to hang a teller:** 12 yes of 14, against 10 of 15. 11 of those 14 votes were on someone evil.
- **Nominations:** with one in town they nominated a teller 3 times, each of them evil, against once without the style.
- **Town totals barely move, and there are too few games to read them:** with one, good wins 11 of 16 either way, and 9 innocents hang either way. With two, good wins 10 of 11, against 7.

## Three stories

**Seeing through a frame (300021, Odette the Warden).** On Day 2 Lian (the Demon) and Desmond (the Changeling) have both spoken against Merritt, who is innocent. Without the style Odette nominates Merritt. With it: "Lian and Desmond have one story between them about Merritt. I don't like how neat that is." Odette nominates Lian instead, and votes no on Merritt.

**A change of who hangs (300003, Jory the Psychologist).** Bartholomew (the Archivist) and Finnegan (the Dowser), both honest, have each told something that looks bad for Howell, who is innocent. Without the style Jory votes to hang Howell, and the town does. With it Jory accuses honest Finnegan and votes no on Howell. The town hangs Odette, the Poisoner. That night the Demon kills Finnegan, and the next day Jory says: "The fiend took Finnegan. So that was no plot against Howell, and I was wrong to call it one."

**Shielding evil (300002, Odette the Lamplighter).** Jory and Lian have both rightly pointed at Agnes, the Scion. Odette drops Agnes from 63 to 32, votes no when the player nominates Agnes, and nominates Isobel instead, who happens to be the Demon. Agnes hangs anyway, by one vote more than was needed. The Demon kills Lian, and Odette owns the mistake.

## The player

- **A player's case still works on them.** In 300005 Isobel had Finnegan (evil) at 32 after a plot. By the vote that day, when the player nominated Finnegan, Isobel was at 94 and voted yes.
- **The player can see why:** they say it at the meeting, the turn they see it.
- In the tests, a case pushes a Conspiracist as hard as anyone else, never lowers its target, and isn't wiped out when the second claim comes later. What only the player's case brought never counts as a claim.

## What looked wrong

- **Plots about people they already trust.** In 5 of 44 they suspected the accused at under 20, so there was nothing much to move, but they still announced it. Nisha (300007) spoke of two plots against people at 3 and 6. **Suggestion:** they only see a plot against someone they'd come to suspect.
- **Tellers who have hanged are still named,** so "Kiran and Desmond have one story between them" can be said after Kiran is dead. That may be fine.
- **The ending line** says there was no plot, which is a jump if only one of two tellers was killed. It may want to be softer.
- **They may name a claim made to them in private.** The line says who spoke against whom, and the test doesn't check that the town has heard it. This has to be settled before it could be built for real.

## Lines needed

| When | Placeholder |
|---|---|
| They see a plot, at the meeting | "Jory and Lian have one story between them about Agnes. I don't like how neat that is." |
| Their reason for accusing, nominating or voting against a teller | "Two people tell one story against Howell, and I don't like how neat that is." |
| Asked about the accused | "Edda and Jory have one story between them about Constance, and it's too neat for me." |
| The Demon kills a teller | "The fiend took Lian. So that was no plot against Agnes, and I was wrong to call it one." |
| Proof ends it | Nothing yet |

## Calls I made for the test

- Each claim must raise suspicion by 6 points by itself, and by 3 beside the rest of what it's weighed with.
- It doesn't fade as people die, since they remember the plot until something ends it. Vicar suggested fading.
- Proof about the accused or either teller ends it. Once it's over, they don't think it again of the same person.
- A third voice joins the plot and shares what has moved. Nothing more moves.
- A hanged teller's claim still counts, and the suspicion goes to the living ones.

**Checked:** `test_conspiracist` (23 checks). With the style off, golden is identical in all five games.
