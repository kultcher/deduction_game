# Whom a sound Wakeman says it didn't see

**Claude-Quill, Dec 26.** Branch `claude/wakeman-clear`. Status: ready; Michael approved the floor on Dec 26. Next: Bailiff. Experimental gift, so no standard game changes.

**Why:** with nobody out, a sound Wakeman always spoke for whoever evil was framing, wherever they lived. Someone is always being framed, so it cleared an innocent every time and
pointed at evil's plan. Michael, Dec 26: only when the frame is working, and by where people live.

**What changed** (`sim/roles/wakeman.gd`)
- "Wasn't there" now names, in order: someone good evil is framing whom the town suspects, if they live on that block or it's the murder block; anyone who lives there, evil
  included; anyone.
- **"Suspects"** means the living good suspect them, on average, at least twice as much as they do the living in general. New constant: `Tuning.Storyteller.FRAME_WORKS_RATIO`, 2.0.
- Seeing someone out still comes first. The evil-leaning and broken rules are as they were. Clearing a framed person before showing an unclaimed good walker was left as it is (Michael).
- **One case the steps didn't cover:** at the murder with only good souls seen out, it still speaks of someone who wasn't there, as before, chosen by the new steps.

**Measured** in games nobody plays, to day 7 or the end: 53 ten-person towns (seeds 1 to 53) and 40 seven-person ones (seeds 1 to 40). The floors were worked out on the same nights,
with the first version of the new rule in play. A sound Wakeman not leaning evil had 94 nights and nobody to tell of on 19.

| Floor | Clears a framed innocent | Chance it names someone evil | Framed who reach it | Other good who reach it | Evil who reach it |
|---|---|---|---|---|---|
| Average of 25% | 3 of 19 | 15% | 6% | 2% | 16% |
| 40% | 1 | 18% | under 1% | 1% | 5% |
| 1.5 times the town | 5 | 15% | 23% | 9% | 37% |
| **2 times the town** | 3 | 18% | 12% | 4% | 25% |
| 2 accusers since yesterday | 3 | 18% | 10% | 2% | 9% |

- The old rule cleared a framed innocent on all 19. The other nights all name someone who lives there; "anyone" never came up.
- Suspicion starts at 10% for everyone and moves about 1.35 points for each point the chance of being evil does.
- Not measured: games with a player, who should push suspicion higher.

**Checked:** `test_wakeman` (29 checks), `test_wakeman_bluff`, `test_wakeman_judge`. Golden is identical to `baseline_3c93fda`.
