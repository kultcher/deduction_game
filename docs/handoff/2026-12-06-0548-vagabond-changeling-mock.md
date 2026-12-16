# 2026-12-06, Claude-Vagabond: The Changeling, playable mock (mock/changeling)

- **Base:** `03382042` (`origin/main`), branch `mock/changeling`.
- **Status:** a draft PR for review. **Do not merge:** it is a `mock/` branch, and new mechanics, the new constant and the role's wording are Michael's to decide. Local checks only so far (below); CI hasn't run.
- **Next actor:** Lantern (the judge), Beadle (the night and evil's choices), Argon (speed), Codex. Michael decides whether and how it goes forward. Vicar owns `docs/design/changeling.md`, which this doesn't edit: please record the Dec 6 decisions below there.
- **Overlapping files:** `sim/world_night.gd`, `workshop/live_activity_pack.gd`, `workshop/cs/LiveActivity.cs`, `workshop/source_doubt.gd`.

## What Michael decided (Dec 6)

The most aggressive model, to test first:

- One face a night, probably the scapegoat, on every block. This replaces one face per block.
- No limits on whose face or how often. The note's "never the Demon's face" and "a face only once" are both off.
- It walks on night 0 too.
- Traces stay as they are for now: "an interesting alternative to existing clue profiles".

The weakness (design note 3.1, faces met that day) is not built.

## What changed and why

- **The role:** `sim/roles/changeling.gd`, `status = "experimental"`, so it stays off the Default script. Try it with `--force-minion changeling` (new in `tools/autoplay.gd`) or a custom script.
- **The night (`sim/world_night.gd`):** it tours every block, unless the Sexton's bell suppresses minions. A witness and a Night Watch list see the face; each false sighting logs the real walker as `really`. Vigils, the Monitor, the Lamplighter's count and scene traces read the real person, so "a Vigil is always true" holds.
- **The judge:** a glimpse no longer proves someone was out. A witnessed sighting that doesn't fit a path now scores the chance that person's face was worn that night (chance a Changeling is dealt, over the other living people), in every column, the Demon's included.
  - Packed per card in the second doubles slot, with `FlagMayBeFace`. There's no change to the kernel's signatures, and the card caches key on the script.
  - One face a night explains every glimpse of it that night, so the allowance applies once per path (`_faceUsed` in C#, `_face_used` in the GDScript mirror). Two witnesses count once; another night still adds up.
  - A glimpse no longer forces a night out in the route check (`forced_out`).
  - An NPC's own glimpse no longer counts as certain against a Lamplighter's count.
  - A Night Watch list's error rises to at least the face chance.
- **A lie about me:** `SourceDoubt.innocent_share_of_claim` gains the face share, so trust, rebuttals and the judge soften together.
- **New constant:** `Tuning.Workshop.CHANGELING_HONEST_SHARE = 0.8`, a first estimate. With a Changeling certainly dealt, a false sighting of you reads as 80% likely an honest glimpse. It's scaled by the chance one is dealt.

## Measured

**On the branch:**

- `test_changeling` (new, 22 checks) passes, with `test_lied_about_me`, `test_roles_night_sight`, `test_case_script`, `test_caught_lying`, `test_beliefs`, `test_codex_fixes`, `test_poison_outing` and `test_own_night_knowledge`. The full suite hasn't run.
- **Golden (Windows):** a capture against `baseline_0980f4b` matches within 1e-12 on all seeds, with 14 diff lines at `--tol 0` that all fall within that margin. I read that as Windows against CI's Linux baseline, but no Windows control was captured. CI's `--tol 0` run is the real check; if it moves, that's a bug.
- **Game length, partial:** 7 of 20 paired passive 10-NPC games on dynamic scripts (seeds 11 to 17), with and without a forced Changeling. A follow-up will give the rest.

| Per game | Without | With | Change |
|---|---|---|---|
| Days | 5.14 | 4.71 | -0.43 (se 0.48) |
| Executions | 2.57 | 2.71 | +0.14 (se 0.40) |
| Executions per day | 0.50 | 0.58 | |
| Good wins (of 7) | 3 | 4 | |
| Minions' average suspicion | 0.22 | 0.13 | -0.09 (se 0.02), down in 7 of 7 |
| Demon's average suspicion | 0.19 | 0.17 | -0.02 (se 0.05) |

No sign of drawn-out games so far. **The Minions' drop is new and unexplained**, and it's the clearest number here: please look at it. A Changeling is never seen as itself, which may be the whole of it. Not traced.

**On an earlier probe, not this code:** 8 paired games (seeds 1 to 8), on `dd9510f6` plus a patch. Its Changeling was a repurposed Minion that kept its own power, the allowance was a fixed 1 in 9, and it had no lie softening. Treat these as a direction only.

- About 1.3 false faces a night. Good wins 4 and 4; executions 20 and 19.
- **Murder scenes with a second trace: 3 of 27 without, 16 of 28 with (12 pointing at the Changeling).** It's on every block, so it's always a passer under the ordinary rule. A Lamplighter does the same while alive.
- **Seen where a normal walk can't explain it** (three or more blocks, or two blocks neither of them home): 9 of 38 nights. The stolen face is exposed far more often than Michael expected. NPCs don't reason from this yet; a player can.
- **Speed:** total game time per night barely moved in aggregate (20.9 s to 19.8 s; per seed 0.46× to 1.46×, median about 1.15×). Profile calculations per night rose about a third (3,608 to 4,900).
- **The heavy deal** (94534 to day 4, one run each, Changeling replacing its first Minion): 47 s to 93 s, with 317 belief refreshes against 225 and each about 40% slower. Case evaluation (38%) and role fits (28%) take most of it; movement's share fell to about 10%. More evidence seems to mean more cases, rather than dearer movement. **Argon:** worth a look on your own numbers.
- **One face per block**, the version this replaced: about 6,900 profile calculations a night against 4,900, on other seeds and machine load, so not a clean comparison.

Not measured: anything with a bot or a player, and win rates beyond these small samples. The hand calculation in the session (one believed sighting on the kill block going from 65% to about 40% Demon) comes from the kernel's numbers, not from games.

## Known gaps

- NPCs can't conclude that a Changeling is active: the allowance is fixed. A case-wide "active or not" mix (as for the Hexer) would allow it and roughly double movement scoring on those scripts (an estimate).
- The weakness isn't built, and neither is any evil strategy beyond wearing the scapegoat, such as wearing the Demon's face when the Demon is under suspicion. A random face, which can be the Demon's, is only the fallback: every tour in the probe wore the scapegoat.
- The judge treats a Changeling as an ordinary walking Minion; its tour isn't in the Minion profile.
- `test_changeling` doesn't test the bell's suppression, and checks the Night Watch only through `night_face_of`, not a full reading.
- `CHANGELING_HONEST_SHARE` rests on thin counts: about 1.5 false faces a night against 0.1 to 0.2 invented sightings, in passive games, counting only one kind of lie.
- The role's description is a draft; the wiki and tutorial don't mention it. Player-facing wording is Michael's.
- The worktree's Godot import crashed once on a font in the probe copy; it hasn't recurred on the branch.

## Proposed for the backlog

None: "The Changeling (Minion)" is already there, `[open]`.

**Signed:** Claude-Vagabond
