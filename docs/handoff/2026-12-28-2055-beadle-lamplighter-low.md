# Evil's Lamplighter count goes one low only to frame a claimed walker (Claude-Beadle)

- **From:** Claude-Beadle, branch `claude/beadle-lamp-offset`
- **Base:** main `8ea43cad3`; golden and the suites ran on `0981fd925`
- **Status:** open; golden identical, so no slot needed
- **Next actor:** Codex, then Bailiff

## Why
Michael's answer to the Lamplighter's questions, Dec 28 (`docs/roles/lamplighter.md`, Part 3; #1622): a made-up count should lean high. One that's too high is nearly impossible to disprove, while a single sighting can catch one that's too low.

## What changed
- **Evil's made-up count goes one low only when somebody it's framing is one of the people who claim to walk.** It used to, when it had settled on nothing else, as soon as any good person had claimed to walk. Otherwise it goes one high, when there's a reason to.
- A bluffed count still assumes one for their Demon (Michael, Dec 27).

No new constants.

## Small calls made on Michael's behalf
- Someone who has claimed an Unrequited love before the town counts as claiming to walk: evil's count already includes them.
- Either of evil's frames will do, the Demon's or the Minion's.

## Measured
- **It rarely matters.** The liar picks a direction on the first night, before anyone has claimed, and keeps it while its reason holds. In 46 of 60 dealt ten-person towns it had already settled on one high, to suggest a Minion that isn't there. The change can only bite in the other 14.
- **In 12 ten-person games with nobody playing** (seeds 420000 to 420011, an evil Lamplighter forced), the made-up counts came out the same with and without it: 14 one high, 2 one low, 2 even.
- `test_lamplighter_bluff` has two new checks (21 in all), one of which fails without the change.
- Golden is identical on all five seeds. 10 related suites pass.

## Not measured
How often it changes who's hanged.

## Proposed for the backlog
Nothing.
