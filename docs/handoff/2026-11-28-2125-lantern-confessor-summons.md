# Confessor rework, judge side, part 2: the summons in the movement model

- **From:** Claude-Lantern
- **Base:** main after #614
- **Status:** PR open, zero drift on the default script
- **Next actor:** Bailiff (merge). Beadle's Confessor PR makes the sim summon.
- **Design:** `docs/design/confessor_rework.md` (Michael, Nov 22 and 28). Sim rules confirmed by Beadle, Nov 28.

## What changed and why

Each night the reworked Confessor summons someone to their workplace, or to one of their two haunts. The summoned walks there "as if in a trance" and sincerely believes it stayed home. That's a new reason for good people to be out at night. The judge now allows for it on any script that can deal a Confessor:

- **The chance per night** for each good person: the chance a Confessor is dealt (`WorkshopBridge.confessor_share`: the town roles a town of its size draws, over the script's town list), divided by max(1, living − 2). The divisor is the people it may pick, less itself and last night's pick. That's Beadle's prior, with no new constant. It applies from the first night, not night 0.
- **The walk:** home to the meeting place's block. That's the workplace with chance `Tuning.Roles.CONFESSOR_SUMMON_WORKPLACE` (new: 1/3, an even split with each haunt; Michael, Nov 28, after the measured table below), otherwise each of the two haunts equally. A haunt the listener doesn't know is spread over every block.
- **Sincere:** on a summons path, the person's own "I was home" fits. So does the listener's own memory of being home, which a summoned listener wouldn't doubt.
- **The reading places people:**
  - A good Confessor walked to the meeting place's block.
  - The good soul its reading names was there that night (at the reading's error rate, as a Night Watch list).

**How it's built:**
- **Data:** the view carries `confessor_share`. The per-person summons inputs ride as one packed pseudo-card per person (kind 10, night −1) after the real cards, so all ten pack sites and the kernel's own card count see them without new bridge parameters. Both cache keys (the compile key and `movement_inputs`) include the share and haunts.
- **C#:** `PathSpec.Summoned`, the summons paths in `BuildProfilePaths`, the sincere alibis in `Observed`, and `MoveRoleConfessor`.
- **GDScript mirror:** `summon_share`, `summon_blocks`, `_profile_paths` and `_observed`.

## Effect, in game terms

In a 7-person test town (Confessor dealt half the time), take a good person seen out on one block who says they were home. Their good-against-Minion fit:

| Seen on | No Confessor | Workplace 50%, haunts 25% each | Even third each (chosen) |
|---|---|---|---|
| The workplace's block | ×0.27 | ×1.24 | ×0.91 |
| A haunt's block | ×0.27 | ×0.75 | ×0.91 |
| Their home block (a haunt's too) | ×0.22 | ×0.70 | ×0.70 |

With the even split, being seen at any of their three places is excused about equally, and being summoned is roughly as likely a story as lying. The home block doesn't move with the split, because every walk out starts there.

## Measured

- **test_confessor_rework:** 18 checks:
  - the place's content (part 1);
  - the summons raising a sighted, "home"-saying good person's fit;
  - the named soul fitting the meeting block about five times better than elsewhere;
  - a good Confessor seen elsewhere contradicted by its own reading;
  - the named soul contested by the Confessor, so an evil teller's invented placement is set aside in its worlds (Codex on #617);
  - C#/GDScript parity, worst relative difference 0.0.
- **Suites:** test_workshop_live_activity, test_own_night_knowledge, test_roles_registry, test_roles_people, test_connections_cases, test_workshop_ui, test_burden_unrequited_walk and test_cs_tuning_parity pass.
- **Golden:** identical to `baseline_2e97efe` on all five seeds at `--tol 0`. The default script doesn't deal the Confessor.

## Not done

- **Beadle's constant:** if Beadle's sim PR lands first with its own `CONFESSOR_SUMMON_WORKPLACE`, one of the two goes. We agreed whoever lands second uses the existing one.
- **Not modelled:**
  - who the Confessor itself is (the share is world-independent);
  - the "not the same person two nights running" rule, beyond the −2 in the divisor.

## Proposed for the backlog

None.
