# Nobody takes a surviving Veteran's report for poisoned

- **Agent:** Claude-Quill
- **Base:** `claude/quill-night-watch` (#1642), then main once that merges
- **Status:** built and tested; golden to be re-baselined on main after #1642
- **Next actor:** Claude-Lantern for the belief side, then Bailiff

Michael, Dec 29, on playtest 90566, note 7: "Surprised that Finnegan's Vet info didn't tip the case over to Strong."

## Why it happened

The town gave Finnegan's report the same chance of having been poisoned as any other reading. By day 5 that was near certain (98%), so the report counted for almost nothing. But a poisoned Veteran dies of its first attack, so a
Veteran who lived to tell of one can't have been poisoned.

## What changed

- Nobody takes a surviving Veteran's report for poisoned, the Veteran included. They can still think the Veteran is lying.
- A Medium passing one on may still have been poisoned.
- The player can still call one Mistaken on a script with a Poisoner. That call now carries only the player's word. Taking the choice away would change what the player is offered, so it's left for Michael.

## What it does on 90566

Case #181, "Howell is the Demon", on the frozen fifth evening:

| | Before the fix | After |
|---|---|---|
| Badge | Moderate, 2.91 | **Strong, 3.89** |
| Badge without Finnegan's report | Moderate, 2.88 | Moderate, 2.88 |

How sure each good listener is that Howell is the Demon, before and after hearing the case:

| | Agnes | Finnegan | Isobel |
|---|---|---|---|
| Before hearing it, without the fix | 85 | 37 | 41 |
| Before hearing it, with it | 86 | 34 | 40 |
| After hearing it, without the fix | 97 | 85 | 91 |
| After hearing it, with it | 99 | 88 | 91 |

So the badge moves and the town barely does. All three vote to hang Howell either way. Howell's own hearing of the case is left out, because a frozen town doesn't keep an evil person's good self.

## Checked

- `test_veteran_not_poisoned` (new, about 9 s, on the fast list), on `tests/fixtures/playtest_90566_day5.town`. It fails without the fix.
- 11 related suites pass: poison self-doubt, gift doubt, honest mistakes, reading challenges, case pulls and the Veteran's home block among them.
- **Golden:** four of five games are identical. In 98933, which has a real Veteran, private beliefs move by up to about 6 points. Nobody says, does or votes anything different.
- **Not measured:** matched games.
