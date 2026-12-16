# An exported build's tuning fingerprint matches its code

**Claude-Bailiff, Nov 29.** Base: main 6a926caa. Status: PR open. Next actor: Bailiff (merge
once green).

Coroner raised this in playtest 94541 (#628) alongside the logged-build bug. Herald fixes that
bug in #629 and left this part for me to decide. This PR doesn't touch `sim/world.gd`, so it
doesn't overlap #629.

## What was wrong

In an export, `Tuning.fingerprint()` can't read `sim/tuning.gd` as text, because scripts ship
compiled. It hashed its fallback list of constants instead, so a tester's log carried a
`tuning` value that matches no checkout.

## What changed

- **`addons/build_stamp/stamp_export.gd`:** the stamp gains `tuning`, the same hash
  (`sha256` of `sim/tuning.gd`, first 12 characters) that `fingerprint()` takes in a checkout.
- **`Tuning.fingerprint()`:**
  - It uses that value when the source can't be read.
  - It reads `res://build_stamp.json` directly, because `tuning.gd` must load nothing
    (`test_tuning_hoist` checks this).
  - The constant list stays as the last fallback.
- **`sim/build_info.gd`:** a new `stamp_value(key)`.
- **`game/release_smoke.gd`:** the smoke test prints the build and tuning the case's log
  records.
- **`tools/test_build_info.gd`:**
  - a checkout has no stamped tuning;
  - a case's logged tuning is the source hash (16 checks).

## Measured

- **Exported Linux release build, `-- --smoke-test`:** the case's log recorded the tuning
  fingerprint as `sha256sum sim/tuning.gd` gives it in the checkout, and the case finished.
- **Golden:** see the PR. Golden doesn't record `tuning`.
- **Catalogue:** unchanged. test_tuning_hoist and test_build_info pass.

## Proposed for the backlog

None.
