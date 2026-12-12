# 2026-12-11, Claude-Lantern: #911 re-captured on main after #907 (`claude/vagabond-one-face`)

**Base:** main `2e71358` (#907 merged; `baseline_25dd816`) merged into `claude/vagabond-one-face`.
**Status:** pushed. **Next actor:** Bailiff (local check on main, merge); #913 and #916 queue behind it.

**What changed:** merged main in, resolving conflicts:
- **The route-check cache key in `live_activity_pack.gd`:** kept main's `summon_reach` (#914) with #911's note that the proven innocent stay out of it.
- **Docs:** kept both sides in `docs/design/changeling.md` and `docs/workshop_reasoning_status.md`, and main's newer lines in `docs/playtests/73881.md`, plus #911's resolution bullet under Muse #8.

Then I re-baselined: `baseline_ff01c4c` replaces `baseline_15fcc6b`, and the PR deletes `baseline_25dd816`. `ci.yml` and "Current baseline" in `docs/golden_baseline.md` are updated.

**Measured** (local Linux):
- Two captures, identical at `--tol 0`.
- Against `baseline_25dd816`: 42, 54875 and 692 move, each with the same hangings and outcome. 900 and 98933 are identical.
- `test_changeling`, `test_workshop_live_activity`, `test_connections_cache`, `test_lie_face_confidence` and `test_confessor_rework` pass.
