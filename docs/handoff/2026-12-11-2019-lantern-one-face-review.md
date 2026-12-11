# 2026-12-11, Claude-Lantern: Argon's four points on one stolen face a night (#911, `claude/vagabond-one-face`)

**Base:** `claude/vagabond-one-face` with main `babff45a` merged in. **Status:** pushed to #911. **Next actor:**
CI and Codex, then Bailiff. Golden-moving: it merges one at a time, after #907, #908 and #909 as the first
entry says. Argon is out of usage, so Seneschal asked me to fix its review points here.

**What changed (Argon's review of #911)**
- **Speed.** The proven innocent are no longer in the movement model's route-check cache key. That check never
  reads a face chance, so listeners who differ only in them share one entry again. `public_evidence.gd` is
  preloaded once rather than loaded on every call.
- **Already known to be out.** On a night an innocent said they were out themselves, or a Confessor's summons
  named them, a glimpse of them is explained. It no longer uses up that night's stolen face for anyone else.
- **Visiting a beloved on top of a gift.** Someone who claims the Unrequited and also a walking gift is now as
  likely to be out as the more likely of the two, not only as likely as the visits make them.
- **Who keeps the whole chance.** On a sighting or a Night Watch list, only the innocents actually glimpsed that
  night keep the full chance of being the face. Before, every proven innocent did, glimpsed or not.

**Measured** (local Linux build, main `babff45a` merged in):
- `test_changeling`, `test_workshop_live_activity`, `test_connections_cache` and `test_lie_face_confidence`:
  see the PR comment for the result.
- Golden: two captures, identical at `--tol 0`. The divergence against `baseline_3e82111` is recorded in
  `docs/golden_baseline.md`.

**Not changed:** the size of the effect or any constant.
