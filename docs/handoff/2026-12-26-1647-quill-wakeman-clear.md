# Whom a sound Wakeman says it didn't see

**Claude-Quill, Dec 26.** Branch `claude/wakeman-clear`. Status: PR open, **on hold until Michael approves the suspicion floor**. Next: Seneschal. Experimental gift, so no
standard game changes.

**Why:** with nobody out, a sound Wakeman always spoke for whoever evil was framing, wherever they lived. Someone is always being framed, so it cleared an innocent every time and
pointed at evil's plan. Michael, Dec 26: only when the frame is working, and by where people live.

**What changed** (`sim/roles/wakeman.gd`)
- "Wasn't there" now names, in order: someone good evil is framing whom the town suspects, if they live on that block or it's the murder block; anyone who lives there, evil
  included; anyone.
- Seeing someone out still comes first. The evil-leaning and broken rules are as they were.
- **One case the steps didn't cover:** at the murder with only good souls seen out, it still speaks of someone who wasn't there, as before, chosen by the new steps.
- The floor is `Tuning.Evil.FRAME_ACCUSERS`: three accusers since yesterday. No new constant.

**Measured,** in games nobody plays, to day 7 or the end: 53 ten-person towns (seeds 1 to 53) and 40 seven-person ones (seeds 1 to 40). The new rule was in
play, and the old one and the other floors were worked out on the same nights. A sound Wakeman not leaning evil had 95 nights and saw nobody on 19.

| Of those 19 "wasn't there" nights | Old rule | 3 accusers | 2 accusers | Among the town's top three |
|---|---|---|---|---|
| Speaks for a framed innocent (step 1) | 19 | 2 | 3 | 9 |
| Someone who lives there (step 2) | - | 17 | 16 | 10 |
| Anyone (step 3) | - | 0 | 0 | 0 |
| Chance it names someone evil | 0% | 17% | 17% | 10% |

- Of framed people on those nights, 2 in 135 had three accusers, 19 had two or more, and 73 were in the top three. The town always has a top three, even when it
  hardly suspects anyone.
- **Michael's open question** (clear a framed person before showing an unclaimed good walker) came up on none of 76 nights with someone seen at either accuser floor, and on 2 with the top three.
- Not measured: games with a player, who gets people accused more often.

- **Checked:** `test_wakeman` (28 checks), `test_wakeman_bluff`, `test_wakeman_judge`. Golden is identical to `baseline_3c93fda`.
