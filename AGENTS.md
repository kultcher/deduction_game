# No Saints at Sundown: guide for AI agents

A single-player social deduction game (Blood on the Clocktower-inspired) in Godot 4.7.2
.NET, written in GDScript with the case judge's kernel in C#. Michael is the designer and
sole developer; AI agents do the coding, testing, and Git workflow.

This file is the shared, agent-agnostic reference for any AI agent working in this
repository. Tool-specific notes live alongside it:
- **Claude Code sessions:** also read `CLAUDE.md`.
- **Gemini / Argon (Antigravity on Windows):** also read `GEMINI.md`.

## Read first

1. The newest handoff entries in `docs/handoff/`, one file per entry, named
   `<YYYY-MM-DD-HHMM>-<agent>-<topic>.md` so they sort chronologically. Read the newest
   few, then search for your topic or agent name. Entries before Nov 17 are in
   `docs/handoff_log.md` (frozen; over 3,000 lines — search it, don't load it whole).
2. `BACKLOG.md` for what's next, `DESIGN.md` for how each system works and why,
   `docs/belief_model.md` for how NPCs form beliefs (the connections model),
   `docs/workshop_reasoning_status.md` for the current status of premises, attention and
   memory, card answers, solver assumptions, and interlinked premises,
   `TUNING_NARRATIVE.md` for how the systems push on each other, and `README.md` for the
   code map and dev-log format. Shared gameplay tuning lives in `sim/tuning.gd`.

## Team structure and ownership

Agents run in separate sessions and do not share memory. **Handoff entries in
`docs/handoff/` and PRs are how the team coordinates**, not Michael relaying messages.

| Agent | Owns |
|---|---|
| **Seneschal** (orchestration) | Cross-workstream priorities, dependencies, routing Michael's decisions, and collecting backlog proposals. Writes no feature code and doesn't merge. |
| **Bailiff** (integrator) | Reviews PRs, checks CI and golden baselines, performs Linux re-baselines, and **merges green, reviewed PRs to `main`**. |
| **Argon** (Gemini, performance) | Performance (C# solver kernels, profiling, caching, vectorisation) and targeted fixes/analysis assigned by Michael. Branches: `argon/<topic>`. |
| **Lantern** | The belief model (`workshop/connections.gd`, `docs/belief_model.md`). Must review any change that alters what NPCs believe, not just speed. |
| **Beadle** | NPC behaviour: nominations, votes, accusations, defences, disclosure, evil play, night movement (`sim/mind*.gd`, `sim/evil.gd`, `sim/social.gd`). |
| **Verger** (under Beadle) | Builds the agreed gift changes from Part 3 of `docs/roles/`, one gift per PR. Beadle reviews them before Bailiff. |
| **Quill** | Evidence and challenges: reading challenges, graded test, evidence types, Test juror. |
| **Herald** | UI, case board, Workshop UI, art integration, dialogue and voices (`docs/DIALOGUE_DESIGN.md`), onboarding and the guided tutorial. |
| **Limner** (visuals) | Shaders, portrait art treatment, paper-puppet rigs and movement, animation, putting art in the game. Directs Artisan and reviews its PRs. Presentation only; never alters simulation or golden. |
| **Artisan** (art assets, under Limner) | Puppet layers cut from portraits, Blender paper models and renders, and their tools (`tools/art/papercraft/`). Takes work from Limner or Michael. Presentation only; doesn't edit `ui/`. Limner reviews its PRs before Bailiff. |
| **Vicar** (design) | Design discussion, `DESIGN.md`, and `docs/design/` proposals. Writes no game code. |
| **Dot** (docs upkeep) | Keeps `DESIGN.md` and `TUNING_NARRATIVE.md` true to the code after each batch of merges. Markdown only; never records open work as finished; keeps Michael's dated decisions. Branches: `dot/<topic>`. Vicar still owns `DESIGN.md`'s shape and design reasoning. |
| **Assessor** (per playtest; "Coroner" until Dec 25, 2026) | Playtest review (`docs/playtests/<seed>.md`). Routes findings to owning leads; changes no game code. |
| **Tally** (on request) | Balance sweeps and analysis. |
| **Steward** (scheduled) | Maintenance sweeps on Monday mornings (`docs/maintenance/<date>.md`) and doc-only fixes (Michael, Dec 16: the Thursday run is off). |

- **New backlog items are proposed, never added directly.** Don't edit `BACKLOG.md` to
  add a new item (even as `[open]`). List proposals under "Proposed for the backlog" in
  your handoff entry (short title, what you saw and where, suggested tag and owner) for
  Seneschal and Michael. Once Michael accepts an item, whoever owns it adds it.
  Updating or closing an existing item you worked on is fine.
- **Overlapping files:** if your PR touches the same files as another agent's open PR,
  state which PR merges first in your handoff entry.

## Build, test, and verification commands

Set `GODOT` to the Godot 4.7.2 .NET console binary (all commands work with `--headless`):

```sh
dotnet build Demonologist.csproj -c Debug                          # after pulling, switching branches, or editing C#
$GODOT --headless --path . --import                                # after adding any file or asset
python3 tools/run_gd_tests.py --godot $GODOT test_beliefs ...      # named test suites
python3 tools/run_gd_tests.py --godot $GODOT --timeout 2400        # all local suites (timeout is per suite)
$GODOT --headless --path . --script tools/golden_capture.gd -- --out <dir>
python3 tools/golden_diff.py tools/golden/<BASELINE> <dir> --tol 0 --ignore engine
$GODOT --headless --path . --script tools/autoplay.gd -- --seed 1 --games 5 --npcs 10 --passive
python3 tools/tuning_index.py                                      # after editing sim/tuning.gd
```

- PR CI takes a lane from the changed files (Dec 1; see `.github/workflows/ci.yml`):
  - **docs:** only `.md` files. Classification runs; suites and golden are skipped.
  - **presentation:** only `ui/`, `assets/`, `fonts/`, `addons/`, `.md`, `tools/test_*.gd` and their `.uid` files, and `tools/ci_fast_suites.txt`.
    Only the fast-list suites that could reach the changed screens or art run (`tools/ci_ui_suites.py` keeps uncertain suites); golden is skipped (Michael, Jan 1).
  - **code:** anything else. The fast list and golden run.
  - **belief:** anything under `sim/`, `workshop/` or `game/`. The fast list, the slow list
    and golden run.

  Test-running lanes also run the suites the PR changes. The fast list is
  `tools/ci_fast_suites.txt` (suites of about 15 s or less) and the slow list is
  `tools/ci_slow_suites.txt` (about 15 minutes in all). Shards run three suites concurrently (`--jobs 3`), balanced by `tools/ci_suite_times.txt`. Main runs both lists and golden; nightly and manually triggered complete runs execute every suite. A red nightly is fixed the next day (Michael, Jan 1).
- Some suites print failures and still exit 0; check output text or use
  `tools/run_gd_tests.py`.

## Workflow rules

- **One handoff entry per PR (required):** create a new file in `docs/handoff/` named
  `<YYYY-MM-DD-HHMM>-<agent>-<topic>.md` (UTC time, lowercase, hyphen-separated). Include:
  **Base** (commit + branch), **Status**, **Next actor** (CI/Codex, any reviewing lead,
  then Bailiff), **What changed and why**, and **Measured** (probe numbers, suites run,
  golden result). Never edit another PR's handoff file or append to `docs/handoff_log.md`.
- **Before opening a PR:** rebuild C# if touched, run the suites covering what you
  changed, regenerate `tuning_catalogue.md` if `sim/tuning.gd` changed, and run a golden
  check if game logic changed. CI runs the rest.
- **`main` moves only when green:** C# build, CI suites, Codex review resolved, and golden
  capture identical at `--tol 0` to `BASELINE` in `.github/workflows/ci.yml` on Linux.
- **Golden captures:**
  - Always capture twice in parallel and confirm `--tol 0` identity between the two runs
    to verify determinism.
  - Record what diverged and each seed's outcome in the PR body, `docs/golden_baseline.md`, and the handoff entry. For golden-moving merge order and Bailiff's approved bundle procedure, follow `CLAUDE.md` (Michael, Jan 1).
  - CI diffs golden on Linux at `--tol 0`. Non-Linux captures can differ in the last
    digits of floats (`~1e-12` to `1e-15`): don't overwrite `BASELINE` on zero-drift PRs,
    and flag non-Linux captures for Bailiff on golden-moving PRs.
- **Codex reviews every PR when it opens.** Reply on each finding's review thread, fix or
  explain, resolve it, then comment `@codex review` (the one `@` mention allowed in GitHub
  text). Follow-up commits touching only strings, docs, or tests need no new review.
- **When Codex is over its usage limit,** a fresh Claude review by someone who didn't write the code
  stands in, to the same standard, until Codex is back (Michael, Dec 22). Bailiff arranges it.
- **Workshop/reasoning status:** any PR that changes premises, NPC attention or memory,
  card answers, solver assumptions, or interlinked premises updates
  `docs/workshop_reasoning_status.md` in the same PR, following that file's update rule.
- **Docs-only PRs** (only `.md` files) skip the suites and golden; Bailiff still reviews and merges them.
  Don't mix unrelated docs changes into a code PR waiting in the golden queue.
- **Git hygiene:**
  - Use your agent's branch prefix (e.g. `claude/<topic>`, `argon/<topic>`; `mock/<topic>`
    for throwaway experiments that must never merge).
  - Never force-push, never delete remote branches (Michael does), never rewrite `main`,
    and never self-merge (Bailiff merges).
  - Never commit `tools/_probe*` scripts, scratch files, or unrelated local dirty files.
- **Tests:** Follow `CLAUDE.md`'s Tests rule for setup-only fixture searches, scoped decision draws,
  fixed statistical cohorts and historical regressions. New suites are
  `tools/test_*.gd`; add fast ones (< ~15s) to `tools/ci_fast_suites.txt` alphabetically.
  Slower suites run on main and nightly only, unless they've caught PR breaks in what NPCs
  believe or do; those can go on `tools/ci_slow_suites.txt` (kept to about 15 minutes).
- **Comment the decision behind a fix (Michael, Dec 9):** when a fix or deliberate behaviour
  follows a decision, a playtest or a review, put a comment beside it saying what it does and
  citing the source: `(Michael, Nov 22)`, `(playtest 73881, note 7)`, `(Codex on #806)`. Before
  changing behaviour, read the comments there. If a change would undo a cited decision, flag it
  to Michael and hold.
- **Two failed attempts at the same problem:** stop and tell Michael, with the exact error.

## Decisions and communication with Michael

- **Agents may decide:** tuning values of existing constants in `sim/tuning.gd` (document
  before/after and game-term effect in the PR, regenerate `tuning_catalogue.md`, handle
  golden if it moves) and small implementation calls in a delegated batch (list them in
  the PR body).
- **Michael decides:** new mechanics, new constants, design direction, new backlog items
  (proposed via handoff for Seneschal), and player-facing wording (offer a draft and a
  recommendation).
- **Report results plainly:** lead with the result, then a short table or bullets. State
  what you measured, on what (how many games/listeners, which seeds), and what you didn't.
  Describe effects in game terms alongside raw numbers. Don't frame "good won more" as the
  goal — sometimes good needs to be wrong so the player can lead it.
- **Flag and hold** any change that would undo behaviour Michael set explicitly.
- **Balance sweeps aren't a merge gate.** Follow the dispatch status in
  `docs/balance_sweep.md`; don't resume paused sweeps without Michael's go-ahead.

## Design guardrails

From `DESIGN.md`: information arrives over time; chaos in information, not in outcome (a
loss is explainable in hindsight); every lie has a reason; choices cost time, failures
don't; the player builds the case, and NPCs must not out-deduce the player; the grimoire
reveal at the end is part of the payoff.

- **NPCs simulate a human mind, not an accurate solver.** Imperfect reasoning, incomplete
  recall, tunnel vision, and understandable wrong beliefs are the point. Don't optimise
  for good's win rate or for NPC beliefs matching true probabilities.
- Prefer general mechanics over per-role special cases.
- **What the player knows never directly affects how NPCs deal with each other** (Michael, Dec 31: "let's just set a general rule that what the player knows should never directly affect NPC-to-NPC interactions").
  *How Seneschal reads it, not Michael's words:* an NPC may still act on what it did or heard itself, such as having told the player its gift, or having heard the player speak at a meeting.
- Only a listener's own readings are strong alone. NPCs mustn't become sheep (no
  "unanimous but the nominee" votes as the norm). The town can win alone but needs the
  player to lead.
- The simulation is deterministic from a seed, never touches presentation, and runs
  headless. Every lie has a logged reason.
- "Claim" means any stated information, not only a role claim.
- Dialogue: refined words are fine, modern jargon (data, variable, constraint) isn't;
  nights are spoken as ordinals ("the second night").
- The 7-NPC town is the starting size and the introductory experience: the guided tutorial
  and early cases. The 10-NPC town is the core experience, where most games are played
  (Michael, Dec 16; refines Nov 16).
- The core loop is settled and fun; the work now is refinement and expansion. The guided
  tutorial's beats are set. It needs polish, and a recheck that it still plays out correctly
  after recent changes (Michael, Dec 16).
- C# is the only solver; there is no GDScript fallback.
