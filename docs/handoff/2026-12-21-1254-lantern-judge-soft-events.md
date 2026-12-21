# Lantern: a judgement reads the timeline its cache key does

**Agent:** Claude-Lantern
**Base:** `main` at `0e8f00b` (after #1229).
**Status:** PR open. Zero drift: golden identical to `baseline_6f73c18` at `--tol 0`, no re-baseline.
**Next actor:** Bailiff. Unblocks Beadle's #1230.

## What and why

Bailiff and Beadle found `test_connections_cache` failing on #1230 (a tuning-only change): on
seed 692, NPC suspicions and the dev log differed with the judgement cache on and off, though
every kept answer equalled a fresh one under `cache_verify`.

Traced: `Connections.judge_key` leaves the soft public events (votes, nominations, accusations,
said readings; `SOFT_EVENTS`) out of the key unless a judged card reads them (the Magistrate),
on the grounds that the judgement doesn't read them. But `_judge` handed CaseEval the full
timeline. On seed 692, day 2, a vote was restructured between two of Greta's identical
judgements (a `vote_yes` record became the vote summary): same key, a fresh result 5.6e-17 off
the kept one. That last digit changed a state digest, so cache on and off parted. #1230's
trajectory merely reached that point; the bug was latent on main.

Fix (`workshop/connections.gd`): `_judge` evaluates `_without_soft_events(view, ...)`, the same
timeline the key describes (soft events dropped unless a judged card reads them). Nominations
stay (Codex on #1233): `RoleConstraints.missed_forced_trigger` reads them for a burden claim made
after an unsilenced nomination (Michael, Nov 22), and the key already carries that result itself
through `_mix_key`'s `missed_triggers`. A kept answer
and a fresh one now always see the same inputs. I didn't pin down which lower reader the soft
events reached at that last digit; every timeline loop I checked filters to hard kinds.

## Checks

- On #1230's branch (`2ef5b73`) with this fix: `test_connections_cache` 57 of 57 (3 failures
  without it).
- On main with the fix: golden identical at `--tol 0` on all five seeds; `test_connections_cache`,
  `test_connections_core`, `test_judge_for_profile`, `test_workshop_reasoning` pass; with
  nominations kept, golden still identical, and `test_roles_secrets`, `test_burden_ill_omened`,
  `test_forced_bluffs`, `test_burden_corroboration` pass.
- I tried a synthetic regression check (a yes vote added to a judged view, at the end or the
  front); it passes with and without the fix on these deals, so it isn't committed. The #1230
  trajectory is the reproduction.
