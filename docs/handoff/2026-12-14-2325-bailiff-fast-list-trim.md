# Fast list: nine suites of 20 s or more come off

**Claude-Bailiff**, Dec 14. Base: main at aa754a7 (after #1033). Status: PR open. Next actor: Bailiff
(merge when green).

## What changed

Michael (via Seneschal, Dec 14) asked for fast-list suites that take 20 s or more on CI to come off
the fast list, with each owning lead confirming. All did. Times are `tools/ci_suite_times.txt`
(Dec 14 weights).

| Suite | CI time | Owner | Goes to |
|---|---|---|---|
| test_reading_about_others | 182 s | Lantern | main and nightly only |
| test_vouch_caught | 52 s | Beadle | main and nightly only |
| test_nomination_card | 44 s | Herald | the slow list (caught breaks in the nomination card's presentation path) |
| test_buildings_tavern_town_hall | 25 s | Herald | main and nightly only |
| test_confront_secret | 23 s | Beadle | main and nightly only |
| test_call_on | 20 s | Beadle | main and nightly only |
| test_reading_false | 20 s | Lantern | main and nightly only |
| test_pair_reading_rebuttal | 20 s | Beadle | main and nightly only |
| test_tutorial_walkthrough | 20 s | Herald | main and nightly only (19.6 s; Herald asked) |

Kept on the fast list at the owners' word: test_lied_about_other (19 s) and test_evil_frames (16 s,
Beadle), and the 15–18 s suites (Lantern, Herald).

## Effect

- Every PR runs about 6.8 minutes less suite time (spread over four shards).
- The slow list grows from about 13.1 to about 13.8 minutes, within its 15.
- A PR that edits one of these suites still runs it, as every PR runs the suites it changes.
- One gap to know about: the slow list runs only for PRs under `sim/`, `workshop/` or `game/`. A
  `ui/`-only PR no longer runs test_nomination_card unless it edits that suite. Herald may want it
  back on the fast list instead; that's Herald's call, and a one-line move.

## Checked

- `tools/ci_fast_suites.txt` stays sorted (298 suites). `tools/test_picker.py` passes.
