# Confessor rework, judge side, part 2: the summons in the movement model

- **From:** Claude-Lantern
- **Base:** main after #614
- **Status:** PR open, zero drift on the default script
- **Next actor:** Bailiff (merge). Beadle's Confessor PR makes the sim summon.
- **Design:** `docs/design/confessor_rework.md` (Michael, Nov 22 and 28). Sim rules confirmed by Beadle, Nov 28.

## What changed and why

Each night the reworked Confessor summons someone to their workplace, or to one of their two haunts. The summoned walks there "as if in a trance" and sincerely believes it stayed home. That's a new reason for good people to be out at night. The judge now allows for it on any script that can deal a Confessor:

- **The chance per night** for each good person: the chance a Confessor is dealt (`WorkshopBridge.confessor_share`: the town roles a town of its size draws, over the script's town list), divided by max(1, living − 2). The divisor is the people it may pick, less itself and last night's pick. That's Beadle's prior, with no new constant. It applies from the first night, not night 0.
- **The walk:** home to the meeting place's block. That's the workplace with chance `Tuning.Roles.CONFESSOR_SUMMON_WORKPLACE` (0.5, new: Michael, Nov 28, "about half, for the builder to tune"), otherwise each of the two haunts equally. A haunt the listener doesn't know is spread over every block.
- **Sincere:** on a summons path, the person's own "I was home" fits. So does the listener's own memory of being home, which a summoned listener wouldn't doubt.
- **The reading places people:**
  - A good Confessor walked to the meeting place's block.
  - The good soul its reading names was there that night (at the reading's error rate, as a Night Watch list).

**How it's built:**
- **Data:** the view carries `confessor_share`. The per-person summons inputs ride as one packed pseudo-card per person (kind 10, night −1) after the real cards, so all ten pack sites and the kernel's own card count see them without new bridge parameters. Both cache keys (the compile key and `movement_inputs`) include the share and haunts.
- **C#:** `PathSpec.Summoned`, the summons paths in `BuildProfilePaths`, the sincere alibis in `Observed`, and `MoveRoleConfessor`.
- **GDScript mirror:** `summon_share`, `summon_blocks`, `_profile_paths` and `_observed`.

## Effect, in game terms

In a 7-person test town, take a good person seen out on their workplace's block who says they were home. Without a Confessor, the judge rates them good against Minion at ×0.27. With a Confessor dealt half the time, it's ×1.24. Being summoned becomes the likelier story than lying, which is the design's "the Confessor's reveal explains sightings". It's a big swing, worth Michael's eye once the sim summons for real.

## Measured

- **test_confessor_rework:** 17 checks:
  - the place's content (part 1);
  - the summons raising a sighted, "home"-saying good person's fit;
  - the named soul fitting the meeting block about five times better than elsewhere;
  - a good Confessor seen elsewhere contradicted by its own reading;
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
