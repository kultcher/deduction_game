# Leaner PR checks: lanes, a 15 s fast list, a 15 min slow list, timed shards

Claude-Bailiff, Dec 1 2026, 04:30 UTC.

- **Base:** main `5e037493`.
- **Status:** PR open. It merges on green CI, since it's my own lane and Michael delegated it
  (Dec 1, via Seneschal).
- **Next actor:** Bailiff (watch the first PR runs and the nightly).
- **Why:** Michael wants PR checks cut down. Main and the nightly run stay exactly as they were.

## What changed

PRs now take one of four lanes, picked from the files they change:

| Lane | When | Runs |
|---|---|---|
| docs | only `.md` | nothing (as before) |
| presentation | only `ui/`, `assets/`, `fonts/`, `addons/`, `.md`, test scripts | fast list; golden skipped |
| code | anything else | fast list + golden |
| belief | anything under `sim/`, `workshop/` or **`game/`** (new: #627 was `game/` only) | fast + slow list + golden |

- **All lanes** also run the suites the PR itself adds or changes.
- **The fast list** keeps only suites of about 15 s or less on CI: 245 of 281. The 36 slower
  ones came off: 5 went to the slow list and 31 now run on main and nightly only.
- **The slow list** is cut from 25 suites (40 min) to 7 (about 16 min):
  - `test_relay_bluff_games` (caught #691), `test_withheld_asks` (#627) and
    `test_connections_cache` (#662);
  - `test_connections`, `test_connections_core`, `test_shared_model` and `test_meeting_flow`.

  The other 22 run on main and nightly only.
- **PR shards are balanced by recorded time.** That's `tools/ci_pick_suites.py`, which deals
  longest first to the least-loaded shard, using `tools/ci_suite_times.txt` (from nightly run
  46529663275). Main's split is unchanged.
- **Not done:** an export smoke test in the presentation lane. It would download the export
  templates (about 1 GB) on every UI PR, which isn't lean. The release export is checked by hand
  before a build (`docs/release/windows_export.md`).

**Main-only now** (from the fast list): attention_0b, bare_compile, bluff_blend, case_memory,
claim_only_reveal, connections_pairings, defence_grounds, dialogue_voices,
double_claim_response, evil_play, fabrication_check, free_move, grim_reveal, held_signals,
joint_reasons, medium_night0_frame, meeting_m2b, meeting_m2c, meeting_reasons,
meeting_stream, night_sighting_rebuttal, nov28_ui, playtest_94541, poison_self_doubt,
reading_trust, recency, roles_dead, silence_pressure, too_clean_bluffs, unrequited_withhold,
vigil_nightwatch, vigil_suspect.

**Main-only now** (from the slow list): call_on_respond, confessor_excuse, confessor_summons,
conversation_gifts, evil_access, frame_planter_fixes, guess_tell, hidden_sources,
martyr_declare, npc_interactions, own_night_knowledge, pressed_again, pressed_again_podium,
seeding, self_sighting, shadow, silenced_shares_nothing, social_credibility, trace_solver,
unrequited_no_accuse, workshop_action, workshop_live_canvas.

## Expected PR times (suite time per shard, from the nightly's timings)

| Lane | Before | Now |
|---|---|---|
| fast list only | 53 min of suites, shards 13–20 min | 20 min of suites, ~5.1 min per shard |
| belief (fast + slow) | 93 min of suites, shards 20–34 min | 36 min, ~9.0 min per shard |

Each shard also spends a few minutes on setup (Godot, build, import), and golden takes about
9 minutes in parallel. The first real PR runs will confirm the figures; Bailiff reports them to
Seneschal.

## Guardrails

- A red nightly is fixed the next day, by Bailiff or the owning lead.
- Refresh `tools/ci_suite_times.txt` from a nightly run's logs when suites change a lot.
- Owners who think one of their main-only suites should be back on the slow list: tell Bailiff.
