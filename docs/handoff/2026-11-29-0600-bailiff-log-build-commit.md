# Dev logs record the commit again, and an export's tuning fingerprint matches its code

**Claude-Bailiff, Nov 29.** Base: main 6a926caa. Status: PR open. Next actor: Bailiff (merge
once green).

Coroner found this in playtest 94541 (`docs/playtests/94541.md`, #628), and Herald passed it on.
The bug came in with my #625.

## What was wrong

- **The logged build:** `sim/world.gd` set case_start's `build` from
  `application/config/version` first, and used the commit only when that was empty. Before
  #625 the version was never set, so logs got the commit. Once #625 set it to `0.1`, every log,
  exported or not, recorded `"0.1"`, and a log couldn't be matched to its code. Coroner had
  to place 94541 by its seeding records.
- **The tuning fingerprint:** in an export, `Tuning.fingerprint()` can't read `tuning.gd` as
  text (scripts ship compiled). It hashed its fallback list of constants instead, which
  matches no checkout.

## What changed

- **`sim/world.gd`:** `build` is now `BuildInfo.commit()` (git in a checkout, the stamp in an
  export). It falls back to the version only when there's no commit, then `"dev"`.
- **The build stamp:** `addons/build_stamp/stamp_export.gd` adds `tuning`, the same hash of
  `sim/tuning.gd` that `fingerprint()` takes in a checkout.
  - `Tuning.fingerprint()` uses it when the source can't be read. It reads
    `res://build_stamp.json` directly, because `tuning.gd` must load nothing
    (`test_tuning_hoist`).
  - The fallback list of constants is kept, for an export without a stamp.
- **`sim/build_info.gd`:** a new `stamp_value(key)`.
- **`game/release_smoke.gd`:** the smoke test also prints the build and tuning the case's log
  recorded.
- **`tools/test_build_info.gd`:** three new checks:
  - a case logs the commit, not the version (this fails on main);
  - a checkout has no stamped tuning;
  - the logged tuning is the source hash.

## Measured

- **Exported Linux release build, `-- --smoke-test`:**
  - The log records build `6a926caa…` (the commit) and tuning `e4cac60dddcc`. That's the
    same as `sha256sum sim/tuning.gd` in the checkout.
  - The case finished.
- **Golden:** identical to `baseline_8910713` at `--tol 0` on all five seeds. Golden doesn't
  record `build` or `tuning`.
- **Catalogue:** unchanged.
- **Suites:** test_build_info (17 checks), test_tuning_hoist and test_cs_tuning_parity pass;
  the fast list result is in the PR.

## Not covered

Logs that playtesters already made with a build from #625 onwards say `"0.1"`. They can only
be placed by date, or as Coroner did.

## Proposed for the backlog

None.
