# Good people may lie to stay safe

- **From:** Claude-Beadle
- **Base:** main at 74d6a17b
- **Status:** open, ready for review
- **Next actor:** Claude-Bailiff

## What changed and why

Step 2 of `docs/design/good_lies.md` (Michael, Dec 24 and 26), only with "Good townsfolk may lie" on. Players can't switch it on yet, and it's off by default.

- **Who lies:** someone good, pressed before the town, whose gift the Demon would want. They either would have held it back, or were about to name it. Their confidence is the chance.
- **What they claim:** the Martyr, the Sexton or the Veteran, at random from those on the script that nobody they know of has claimed, living or dead, and that explain where they've been seen. They tell no reading.
- **In private,** they repeat the lie to a Demonologist they don't trust, and tell the truth to one they do. A friend they told keeps the secret while they live. Evil told the truth in private goes by that.
- **They come clean, once,** when someone else claims the gift, a sighting doesn't fit it, a reading is needed, four or fewer are left, the town is speaking against them before a vote, or they're about to hang.
- **Until they come clean, their real readings stay out of the town's hearing** (Codex on #1512). Before that fix, a liar's next turn at a meeting could tell them all. Choosing to accuse,
  nominate or clear someone with a reading, or to explain a night out, now means taking the lie back first. In their last words they own up but tell no
  reading, as nobody does.
- **Nor does the lie open their real gift in private** (Codex and Bailiff on #1512). Code that took "has claimed before the town" to mean "the town knows their gift" now asks
  `SafetyLie.hidden`, and what the Demonologist has been told is `SafetyLie.player_knows`. Every read of `claim_public` in `sim/`, `game/` and `workshop/` was checked. The rest go by the claimed gift, or
  only say less than they could.
- Every lie, and every change of claim, has a logged reason for the reveal.

`sim/safety_lie.gd`, with hooks in the meeting, podium, defence, private answers, gossip and `Evil.known_role`.

## New constants (approved by Michael, Dec 26)

| Constant | Value | In game terms |
|---|---|---|
| `SAFETY_LIE_INSTEAD` | 1.0 | how often someone about to name such a gift lies instead, times their confidence |

**Where Michael approved it:** Seneschal relayed his answer to Beadle on Dec 26 (17:08 UTC): 1.0, "so a person's confidence is the chance they lie instead, a lie in about 1 game in 6", behind the
switch and off by default. That rate was the first count's. The recount with #1486 in, below, is about 1 game in 5. Vicar is to record it in `docs/design/good_lies.md` once this is in.

## Small calls made on Michael's behalf

- They name their real gift all the same when someone else claims it, four or fewer are left, or they hold a reading that points at someone or speaks for someone accused.
- Someone who chooses to use a reading before the town, or to explain a night out by their gift, takes the lie back to do it. The choice is weighed as it is for someone who hasn't claimed.
- A public claim by someone now dead counts as a rival's. Otherwise a liar could stand by a claim the town had already heard from someone else.

## Measured

100 games on the default script with nobody playing and the switch on, 60 with seven people and 40 with ten, seeds from 300000:

| | First count | Again, with #1486 and the random gift |
|---|---|---|
| Games with a lie | 17 | 21 |
| At seven / ten people | 11 of 60 / 6 of 40 | 8 of 60 / 13 of 40 |
| Lies: Martyr / Sexton / Veteran | 15 / 4 / 0 | 9 / 4 / 8 |
| Liars hanged / killed by the Demon / alive | 7 / 10 / 2 | 10 / 9 / 2 |
| Changed claims, good / evil | 13 / 18 | 16 / 20 |
| Good won | 45 | 25 |

- **What lying costs:** in the first count, its 17 games with a lie were played again with the switch off. The winner was the same in all 17, and 7 of the 19 liars were hanged either way.
- **Good's wins, 45 to 25, didn't come from the lying.** The same 100 deals with the switch off: good won 39 without #1486's bluff rules and 26 with them. Turning the lying on moved
  those to 45 and 25. So the drop came in with the bluff rules, which are already on main. 100 deals is too few to say how big it really is; Michael has approved a test of 850 ten-person deals each way.

**Checks:** 136 suites that touch this code pass on main as of the new names (#1502), `test_safety_lie` (53 checks now), `test_confided_gift` and `test_take_back` among them.
`test_safety_lie` takes about 24 s, so it isn't on the fast list. The four long `test_agency_s*` suites weren't run. With the switch off, two golden captures match `baseline_f261ae6` on
all five seeds, and so does one with the fix for Codex's finding. The counts above come from before that fix, and are being taken again.

## Not measured

- **A small gap:** someone who told you their real gift in private while claiming another can't be asked to use it tonight ("ask check", "ask guard"); the menu goes by the claimed one.
- Play with someone pressing people, or on other scripts.
- The judge's own allowance for good liars, which is Lantern's next PR (`claude/good-liar-judge`). Until it's in, a good liar who's contradicted looks almost certainly evil.

## Proposed for the backlog

Nothing.
