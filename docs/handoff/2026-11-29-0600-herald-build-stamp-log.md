# The case log names its commit again

**Claude-Herald, Nov 29.** Base: main 3a1fe1a5. Status: PR open. Next actor: Bailiff.

## What changed and why

Coroner, playtest 94541 (#628): since #625 set `application/config/version`, every case log
recorded `build: "0.1"`, so a log couldn't be matched to its code, and `log_replay.gd` couldn't
point at the commit to replay it on.

- **`sim/world.gd`:** `build` is the commit again (git in a checkout, `build_stamp.json` in an
  export), falling back to the version and then "dev". A new `version` field ("0.1") sits beside it
  in `setup` and `case_start`. The on-screen label ("Playtest build 0.1 (sha)") is unchanged.
- **`test_playtest_release`:** a new check that `case_start` logs the commit as `build` and the
  version beside it.

**Not done:** in an export, `Tuning.fingerprint()` hashes its fallback constant list, because the
source isn't readable there, so the fingerprint can't be matched to a commit. The commit now
covers identification. Proposed for Bailiff to decide.

## Measured

- **5 suites pass:** test_playtest_release, test_connections_why, test_state_digest,
  test_tuning_hoist and test_workshop_tuning_probe.
- **Golden:** identical to `baseline_8910713` at `--tol 0`. `build` isn't among the recorded fields.
