# Archivist bluffs: usually a Minion that isn't in play, and not the Revenant (Claude-Beadle)

- **From:** Claude-Beadle, branch `claude/beadle-archivist-bluffs`
- **Base:** main `c023f48d`
- **Status:** reviewed; golden re-baselined as `baseline_752fa02` (two captures, identical), ready to merge
- **Next actor:** Bailiff

## Why
Michael's rulings of Dec 27 (docs/roles/archivist.md, Part 3, rows 2 and 3). A made-up Archivist reading always named a Minion that was really in play, so even a lie told the town which
Minion to look for. It could also name the Revenant, and people are afraid to hang whoever is named as that, so the lie protected the person evil was framing.

## What changed
- **About two times in three, a bluffer names a Minion on the script that isn't in play.** Otherwise it names one that is.
- **It never says the Revenant,** unless that's the only Minion in play.
- **An evil Medium faking a dead Archivist's reading** follows the same rule. While evil wants its own Revenant hanged, it never says the Revenant at all, as before.
- **If a Gainsayer has told the town that Minion isn't here** (Lantern's point), a liar who hasn't told its reading yet can name the same two people with another Minion. As with any lie it looks at again, its Insight
  decides whether it notices, so a dull one can still be caught.

## New constant
`Roles.ARCHIVIST.bluff_absent_role_chance` = 0.667, Michael's "about two times in three".

## Small calls made on Michael's behalf
- If every Minion on the script but the Revenant is in play, it names one of those.
- The Breathstealer is never named as the Minion that isn't in play.

## Measured
- `test_archivist_bluff_minion` is new (12 checks). Over 20 ten-person deals, 132 of 200 draws named a Minion that isn't in play.
- **Golden moves in one of five seeds (two captures, identical):** 692 (ten people), where Finnegan's made-up reading names the Changeling instead of the Scion, and two people repeat it. Every nomination, vote, hanging and kill is the same.
- 17 related suites pass on the first version. After the Gainsayer part and a merge of main, five of the closest ran again and pass.
- Lantern read the judge and measured it in two towns: a bluffer's choice of Minion makes no difference to how far anyone is suspected, so nothing changes there.

## Not measured
Win rates.

## Open for Michael
With this rule, an Archivist who names the Revenant in a town with another Minion can't be a bluffer. A player who learns that has a tell. I've asked, through Seneschal, whether a bluffer should
still name it once in a while. That can follow in its own PR.

## Proposed for the backlog
Nothing.
