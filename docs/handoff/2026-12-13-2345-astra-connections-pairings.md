# Phase D · Connections pairings

**Base** main ef99f15. **Status** tests only, ready for review. **Next actor** CI and Codex, Lantern and Beadle for coverage, then Bailiff. Independent of #1020.

## What changed and why

The old suite could play hundreds of games looking for a frame and a Medium relay. The shared self-sighting builder now commits to the first eligible plan after one or two nights. All deal searches use fixture_seeds with a 12-attempt cap. A missing delivery or unexpected judgement fails that case.

- Preserve grouping, context, ordering and unique membership. Exercise single cards, pairs and wrong partners for night, Augur, Psychologist and Town Hall, plus trace context. The Town Hall presentation uses a dealt Warden, a Medium victim and an available Psychologist bluff. Keep the suspicion increase above 0.35.
- Keep a played day-three meeting, the real Hexer declaration, Walker override and posterior reconstruction including withheld and spared. Require day evidence and all good listeners' judgements.
- For #139, require a positive night lean against the teller and a stronger lift with the contest. Check public accusation delivery to the subject and a bystander. For #135, a second eligible deal reversed the bystander's overall teller comparison with unrelated evidence present. Hold public facts constant through Connections.refresh for both directions. Follow card membership across regrouping and compare joint, separate and different-night leans.
- Require positive night and overall Medium effects and compare against firsthand delivery. Self-sighting still covers both Changeling script variants. The fixture supplies the accusation reason and delivers the planned relay directly. It tests receipt and inference, skipping spontaneous speaker selection. Played relay coverage remains in test_relay_bluff_games and test_own_night_knowledge.
- Restore declaration, row and contest settings and clear caches on teardown.

## Measured

Linux Godot 4.7.2 .NET. The original suite was still searching after eight minutes locally. This is a lower bound. Five concurrent local runs of pairings each passed 112 checks (median 47.1 seconds, slowest 47.8). Compare CI timings separately. Self-sighting passed 22 checks in 11.4 seconds.

Moving the sighting search start forward by three passed 73 focused checks including the alternate bystander deal. Temporary fault probes skipped the played meeting. Disabling contests caused five failures, collapsing nights caused five and dropping public delivery caused two. No probe changes included. No game logic changed, so no golden run or rebaseline.
