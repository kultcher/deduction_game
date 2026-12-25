# The Poisoner strikes before the Demon, on every script

- **From:** Claude-Beadle
- **Base:** main `8fbe55fd`
- **Status:** ready for review. **Moves golden:** new baseline `baseline_8ceebb0`
- **Next actor:** Bailiff

## What changed and why (Michael, Dec 24)

- **One order for every night.** The Poisoner strikes, the Augur learns, then the Demon chooses. Before, that happened only with an Augur on the script; on
  the rest the Demon chose first, and the Poisoner was told whom to avoid.
- **The Demon passes over whoever was just poisoned** ("We can just invert who steers around who"), so the poison isn't wasted. It can still kill them when:
  - they're a suspected Veteran who hasn't been attacked yet: the two agree beforehand that the Poisoner breaks the gift and the Demon kills them;
  - they're an Augur the Demon has worked out (Michael, Dec 23);
  - nobody else is left to kill, or everyone else would survive the attack as far as it knows (Michael, Dec 24, answering Bailiff): an unattacked Veteran, or
    someone the player promised to ward.
    A Warden who might be at the door doesn't count: the Demon only guesses at that, and never knows whom they're guarding.
- If the bell stopped the poison, there's nobody to pass over.
- A faked quiet night takes the Poisoner's walk into account from the start. Before, it was settled in two steps.

**Constants removed:** `KILL_JUST_POISONED` (the old lean of 4, now a rule) and `POISON_WARDEN_INFO` (the Poisoner no longer knows who the victim is, so it can't
weigh them). None added.

## Fixed after Bailiff's review

- Someone who had survived an unexplained attack was still exempt from the pass-over, as a possible Veteran.
- The two could agree on a Veteran a Breathstealer had already marked.

## Two side effects

- **Whoever both want most is now poisoned again and again, and lives.** The Poisoner reaches them first and the Demon passes over them. That's why Wardens are
  poisoned more often, not a stronger pull to them. Michael has seen this; the next change lets the two agree on targets when they've talked.
- **A Hexer can kill the person just poisoned.** Its victim is drawn from the place it cursed. Also Michael's next: the Hexer tells the Poisoner where.

## Small calls made on Michael's behalf

- The first night follows the same order, which matters only for a Breathstealer.
- The Poisoner still weighs a Warden from the second night on, as before.

## Measured

**23 ten-person deals played both ways** (seeds 840000 to 840022, a Poisoner in each, no Augur, no player). I planned 30, but they reached the two-hour limit.

| | Before | After |
|---|---|---|
| The Demon attacked the person just poisoned | 3 of 61 nights | 9 of 64 nights |
| Readings broken by poison | 50 | 55 |
| Nights the Poisoner struck a Warden | 2 | 10 |
| Quiet nights evil faked | 2 | 1 |
| Good / evil wins | 6 / 17 | 8 / 15 |

- I replayed all seven games behind the nine attacks. Two were suspected Veterans. In the other seven the victim was the only one left to kill.
- The difference in wins is too small to mean anything.

**Hexer:** in 16 ten-person games (seeds 842000 to 842015), the Hexer's victim was the person just poisoned on 15 of 48 nights.

The games were played before the review's fixes and before Michael's rule about people who'd survive.

**Checks**
- Two golden captures, identical to each other. 42, 692 and 98933 differ from the old baseline; 54875 and 900 don't. `docs/golden_baseline.md` says how.
- New `test_night_order`: checks the whole official order and the passing over. 47 suite runs over two rounds pass, among them `test_fake_quiet`, `test_poison_keep`,
  `test_poisoner_choice`, `test_augur_night_order`, `test_breathstealer_demon`, `test_storyteller_deal` and `test_evil_play`. They ran before today's last merge of main
  (#1388, #1426 and #1430); the golden captures ran after it.
- After the review's fixes and Michael's rule, with main merged in again (`5dcbac8b`): two more golden captures, both identical to `baseline_8ceebb0`, so the baseline stands. 12 suites
  pass, with the new checks in `test_night_order` (15 in all), which fail without the review's fixes.

## Where the code differs from the official list

Neither changes anything a player would notice:
- whether the Vindictus's night is dark is settled before the bell;
- someone a Breathstealer marked on an earlier night dies just before tonight's kill.

## Not measured

- Games with a player.
- Seven-person towns, apart from the two golden games.

## Proposed for the backlog

Nothing.
