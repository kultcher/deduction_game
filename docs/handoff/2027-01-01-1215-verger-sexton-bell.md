# The Sexton saves its bell, and evil's fake toll does a job (Claude-Verger)

**Base:** `375ed72db`. **Status:** PR open. It moves golden in 692 and 98933 and isn't re-baselined yet. **Next:** Beadle's review, Lantern's second read of the judge's part, and Codex; then a golden slot from Bailiff. **From:** docs/roles/sexton.md, Part 3, rows 1 and 3 (Michael, Dec 31 and Jan 1).

## What changed

- **A clever Sexton waits for a night that matters.** It leans towards ringing when somebody the town has been talking against, whom it suspects too, may hang tomorrow and a Scion or Revenant is possible. It also does when somebody it trusts reads tonight and a Poisoner is possible. Each death still hurries it, and so does a small town. A dull one rings as before.
- **Evil's fake toll explains a walk, or covers a poisoned reading.** Once evil hears its bluffer was seen out, the toll it hasn't told of yet moves to that night. Otherwise a clever fake leans towards a night its Poisoner struck somebody who claims to read every night, but never the first night.
- **What the fake keeps to** (Codex and Beadle on #1781). Once anyone has heard of its toll, in private too, the night stays put. It never falls on a night it told the town it was home, and one chosen for such a night is dropped if nobody has heard of it. A toll moved or dropped unheard isn't on the end-of-case list of lies, and the bluffer's good self forgets it. Evil that takes the Sexton in place of another gift prepares the toll for the night it was seen out, so the claim explains it. A real Sexton turned evil after ringing keeps its real toll and fakes no second. On a script where a clever real one wouldn't wait, nor does the fake.
- **The town gives a silent Sexton longer** (Lantern). The doubt now follows how a real one rings, through `Sexton.rung_by`, and is never more than 9 in 10 sure that one would have rung by now.

Row 2, confiding in one person while the bell holds, waits for reveal timing and for a line Michael approves.

## Michael's answers (Jan 1, through Seneschal)

- **"Approve both"** covers the numbers below as a starting point, with no extra hurry, and "a likely hanging" counting only somebody the Sexton suspects too.
- **"Hold back first night"**: a clever fake doesn't name the first night to cover a reading. It still may if the town has heard it was out that night. Dull fakes stay as they are.

## New constants, all in `Tuning.Roles.SEXTON`

| Constant | Value | What it does |
|---|---|---|
| `toll_waits` | 0.6 | How hard a clever one holds on with nothing to ring for |
| `toll_hanging`, `toll_reading` | 0.8, 0.45 | How much each reason to ring counts |
| `toll_suspects`, `toll_talked_of`, `toll_trust` | 0.3, 0.3, 0.6 | The suspicion, talk and trust those take |
| `toll_sharp_share`, `toll_hanging_nights`, `toll_reading_nights` | 0.45, 0.25, 0.3 | What the town supposes: how many Sextons wait, and how often each reason comes up |
| `toll_sure_at_most` | 0.9 | The surest the town gets that one has rung |

## Measured

**A real one:** 28 ten-person games, nobody playing, with a Sexton that was never allowed to ring. These chances are worked out from what each night held, not played out.

| | Dull (as before) | Clever |
|---|---|---|
| Rings before it dies or the game ends | 78% | 63% |
| Rings on the first night | 34% | 15% |
| The bell matters for the next day's hanging | 32% of rings | 40% |
| Somebody it trusts reads that night | 32% of rings | 52% |

It still saves a hanging in about 1 game in 4, so it's more sensible, not stronger.

**Evil's fake:** 20 matched ten-person games, before the first-night rule. The night moved in 2, 12 bluffers hanged and good won 14 either way, and good people suspected the bluffer about as much. Most sightings reach it too late, once it has told its story.

**With the first-night rule:** 15 games with a clever fake. 6 named the first night: 4 to explain a walk, 2 by chance. I didn't rerun the matched comparison.

**Checks:** the 55 suites that mention the Sexton pass, `test_sexton_bell` (new) among them. Golden captured twice, identical:
- **98933:** the Sexton no longer rings on the first night. The Demon kills Bartholomew that night, where nobody had died, and the game goes its own way from there.
- **692:** small changes in what people believe at the start of day 4. Every word, vote and death is the same.
- **42, 54875 and 900:** identical.
