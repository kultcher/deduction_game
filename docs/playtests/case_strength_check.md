# Is the case-strength badge misleading? (Claude-Assessor, Dec 28, 2026)

Michael felt the badge had been "a bit misleading" lately. **He's right.** It says how strong a case is in a vacuum, to a made-up listener who hasn't heard its cards. That has almost nothing to
do with how much the case moves the town that's really there.

**Checked:** 30 cases from eight of Michael's recent playtests, each replayed at its own build. "Moved" is the average change in how sure the good people were, in points out of 100,
the first time they heard the case. For a case that someone is good, it's how far suspicion fell. When the case was first heard as a nomination, it includes what was said straight after.

## The badge against what happened

| Badge | Cases | Average move | Smallest to largest |
|---|---:|---:|---|
| Weak | 8 | 8 | 0 to 22 |
| Moderate | 8 | **18** | 2 to 46 |
| Strong | 11 | **14** | 4 to 45 |
| Top tier | 2 | 0 | -2 to 2 |
| Argues against | 1 | 13 | |

**Strong cases moved people less than Moderate ones.** The size of the move the badge implies misses the real one by 17 points on average.

## The twelve recent cases
"Heard everything" is the first option below: what the case adds for someone who has heard all that was said in public.

| Case | Badge | Note shown | Really moved | Vote | Heard everything |
|---|---|---|---|---|---|
| 54667 D2, Greta | Weak | Mostly heard | +2 (from 50) | Hanged | Negligible |
| 54667 D3, Merritt | Strong | none | +19 (from 78) | Hanged | Strong |
| **54667 D4, Isobel** | **Strong** | none | **+8 (from 53)** | Hanged | Weak |
| **54667 D5, Bartholomew is the Demon** | **Argues against** | none | **+13 (from 16)** | Failed, 1 of 2 | Weak |
| **69657 D2, Agnes** | **Moderate** | none | **+46 (from 39)** | Hanged | Strong |
| 69657 D3, Isobel | Weak | none | +2 (from 63) | Reached 4, but Greta had 5 | Negligible |
| 69657 D4, Isobel | Weak | none | +5 (from 62) | Hanged | Negligible |
| 70821 D1, Agnes | Moderate | none | +28 (from 38) | Hanged | Strong |
| 70821 D3, Kiran | Moderate | none | +26 (from 59) | Hanged | Strong |
| 76676 D2, Constance | Weak, points elsewhere | none | +4 (from 83) | Hanged | Moderate |
| 76676 D3, Greta | Strong | Already heard | +5 (from 87) | Hanged | Moderate |
| 76676 D4, Finnegan | Moderate | none | +16 (from 81) | Hanged | Moderate |

**On current `main` every one of these badges comes out the same.** I loaded the state of each game into `main`'s grader. As a check, the same method gave 70821's own badges back exactly.

**Votes don't follow the badge either.** The two hangings by the widest margin, Constance (9 of 10) and Agnes (8 of 10), were on Weak and Moderate badges. What carries a vote is how sure the town
ends up, and the badge doesn't show that.

## Why they miss
1. **It ignores what the town already knows.** This is the biggest cause. The badge compares with a town that has never heard these cards. Greta's Strong on Day 3 was nearly all old news.
2. **It ignores everything the case doesn't cite.** Agnes had told Michael she was home. In public she'd said she was out watching the Square that same night. The town put the two together and jumped 46 points. The badge couldn't,
   because the second statement wasn't in the case.
3. **Its listener makes links the town doesn't.** See Isobel, below.
4. **It's graded after people's caution, but the case then lifts that caution.** Townsfolk act on about 70% of what they work out. A presented case gets most or all of the rest back, and the badge
   leaves that out, so it reads low on fresh evidence. Without the caution, both 70821 cases would have been Strong. Michael chose this on Dec 16, and it was known then to grade
   some cases one step lower.
5. **The "already heard" notes go missing.** They're switched off for any case that calls a reading a lie. Both of 69657's Isobel cases were old news, with no note.

**Not the cause:** trust in the player. The badge assumes middling trust, and the town's was almost exactly that. The cut-offs aren't the main problem either: moving them wouldn't fix a badge that
measures the wrong thing.

### Isobel's Strong for +8
The case was Odette's reading plus the Town Hall record "Archivist or Wakeman, not both".
- **The town had already heard Odette's reading.** It was counted in full.
- **The Town Hall record added nothing for the real townsfolk, and a lot for the badge.** The badge's listener knows every public claim, sees that nobody has claimed Wakeman, and nearly proves Odette honest. When real
  people update their beliefs they don't bring in everyone's claims, so the record tells them nothing about her. This follows a decision of Dec 7: public claims count when a case is judged, not in people's own
  thinking. **For Lantern and Quill:** is this gap meant?
- **What the townsfolk worked out didn't change at all.** The whole +8 came from the badge itself, because a Strong case makes people act on more of what they already think.

### Bartholomew's "argues against"
- **Without any of its cards,** the badge's listener is 48% sure of Bartholomew. With all of them, 40%. So: "argues against".
- **But the town had already heard the cards that clear him,** and had dropped to about 16%. What the case added was the link between the killings, and it raised him.
- So the badge was true of the pile of cards and wrong about what presenting it would do.

**On the log's numbers for this one:** `chance` is the chance of being evil, even for a "is the Demon" case. `belief` is suspicion above where someone started, and it can't go below zero. He was under
that line before and after, so it shows no change.

## Would "this mostly raises suspicion of X" have helped?
**No, not on Moderate and Strong cases.** Across 18 such accusations (this count includes a ninth playtest, 58715):
- The old line would have shown twice. Once it named someone who tied with the target at +2. Once it was wrong: it said Howell, when Greta rose most.
- Someone else really did rise more than the target twice, by a point each time.

**A different line would have been true more often:** "also raises suspicion of X", when someone else rises by 10 or more. That happened in 4 of the 18. The best example is 70821's lookout, which raised Nisha as much as
Kiran.

The existing "points elsewhere" was right on Constance: Greta rose 11, Constance 4.

## Options
None of these uses anyone's private readings or who is evil. Averaging the real townsfolk would be the most accurate, but it would **leak**: a low grade could tell the player that someone secretly knows
better.

| | What it says | How close (30 cases) |
|---|---|---|
| **Today's badge** | How strong the cards are in a vacuum | Out by 17 points on average. Two or more grades off in 8 |
| **A. What it adds today** | The same made-up listener, but they've heard everything said in public | Out by 7. Two or more grades off in 2 |
| **B. Both, apart** | "Strong case. Adds a little today." | As A for the second part |
| **C. Compare only with the cards already heard** | What the "mostly heard" note already works out | Out by 8. Two or more grades off in 7 |

**I'd suggest B.** Today's badge answers a real question, "is this a good argument?", and a player building a case wants that. It misleads because it looks like an answer to "will this move them?"

- **A isn't perfect.** It called 84166's case on Nisha Negligible, and it moved the town 17. It called 35941's case that Desmond was good Strong, and it moved nobody.
- **With B, Bartholomew** reads "Argues against. Adds a little today." Those pull against each other, so it needs careful wording.
- **Be careful if the badge itself changes.** The game uses it to decide how hard a case lands. Changing what's shown is safe. Changing the grade underneath changes play.

## How far to trust this
- Thirty cases, one player, all ten-person towns.
- A's figures include the lift the current badge gives. Without it, A is out by 8, with two or more grades off in 6.
- A is a test version I built for this, not finished code.
- Older cases were graded on their own builds. I regraded the recent ones on `main`, and some of the older ones.
