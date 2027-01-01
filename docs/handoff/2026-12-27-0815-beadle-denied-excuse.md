# Evil weighs what the town has been told before it picks an excuse (Claude-Beadle)

- **From:** Claude-Beadle, branch `claude/beadle-denied-excuse`, on top of #1556 and #1540
- **Base:** main `745ce1ac`
- **Status:** ready for review; merges after #1556 and #1540
- **Next actor:** Bailiff

## Why
Playtest 76676 (Michael, via Seneschal, Dec 27): Desmond, a Gainsayer, had told the town there was no Changeling and nobody was Ill-Omened, and the Demon then killed him. Greta
blamed a Changeling anyway, and later claimed the omen, "so her defenses fell pretty flat".

## What changed
Before evil blames a Changeling (in an answer, or as the early "I saw my own face" story), blames the Confessor, or claims a burden, it weighs what rules that out (`sim/denied_excuse.gd`):
- a Gainsayer who told the town the Changeling isn't in play, or that nobody holds that burden;
- a Gravedigger who told the town the person hanged was the Changeling, for nights after the hanging;
- for the Confessor, a Town Hall record it has been shown with the Confessor on it, once someone claims the record's other gift.

It minds on its Insight, less the more the town suspects whoever said it. So a dull liar still blunders into it. It decides once for each excuse and speaker, and keeps to that all game. A story it
has already told, it keeps up. Good people aren't affected: theirs is an honest guess.

**A Gainsayer's third fact (Bailiff and Codex, in review):** one that kept the burden back and told the town only its first two facts was taken to have told the third as well,
once it had told anyone at all. What the town has been told now marks the kept fact apart, for this and for evil's other checks of what the town has heard.

**Note 3 of the same playtest:** Greta raising the Changeling before anyone accused them was the approved early telling. Edda had glimpsed them that night. It now weighs this too.

## Small calls made on Michael's behalf
- Only what the town has been told counts, or a record evil itself has been shown. A denial heard in private doesn't.
- No new constant: the chance is Insight times (1 - how suspected the speaker is).

## Measured
- `test_denied_excuse` is new: 18 checks, one of them failing without the third-fact fix, with a real Gainsayer who tells the town two facts and then the third.
- Before the third-fact fix, golden was identical (one capture) and 20 suites on burdens, the Gainsayer, the Confessor and denials passed.
- After it, with #1540 merged in: `test_denied_excuse`, `test_caught_out_bluff` and `test_gainsayer` pass. Golden and the wider suites are for CI.

## Not measured
How often this comes up in bot games, and win rates.

## Proposed for the backlog
Nothing.
