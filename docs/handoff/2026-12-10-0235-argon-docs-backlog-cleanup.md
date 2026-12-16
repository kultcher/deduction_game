# Dec 10, 2026 — Argon: docs and backlog cleanup (`argon/docs-backlog-cleanup`)

**Signed:** Argon  
**Base:** `origin/main` at `0045e479` (`Merge pull request #895 from kultcher/claude/vagabond-wiki-revamp`)  
**Status:** PR open (docs-only lane).  
**Next actor:** Michael (review what was moved/closed), then **Bailiff** to merge once approved.  

## What changed and why

Cleanup requested by Michael across two areas (backlog completion sweep + archiving inactive/smaller-scoped docs and older handoffs):

### 1. Backlog cleanup (`BACKLOG.md`, `BACKLOG_COMPLETED.md`, `BACKLOG_POLISH.md`)
Moved completed items out of `BACKLOG.md` into a new `## Built, Dec 9, 2026` section at the top of `BACKLOG_COMPLETED.md` and trimmed superseded prose:
- **Closed and moved:** `Show the no votes on the vote card` (`#818`, `#825`), `Meeting flow overhaul` tracking note (`docs/archive/meeting_flow_plan.md` slices M0–M4 built), core **Lookout (Vigil) redesign** (`#662`, `#692`, `#812`; ward-promise outranking, anger line, and watch concern stay open), **Breathstealer Demon promotion** (`#804`, `#832`, `#840`, `#874`, `#875`; silence-proves-good options, default-slot decision, and Dec 9 audit gaps stay open), **Storyteller Phase 1–2** (`#732`–`#751`, `#843`–`#860`; solvability check and Medium visits stay open), and **Diabologue revamp + 3-day intro tutorial** (`#670`–`#699`, `#870`–`#892`, `#895`; draft blurbs/thumbnails and later tutorials stay open).
- **Updated in place:** marked Changeling `Lies about oneself` built (`#759`–`#761`, `#805`–`#806`, `#815`), removed empty `Tentative social tuning` and `Performance` headings (moving the `BACKLOG_WATCH.md` / `BACKLOG_POLISH.md` / Dec 1 audit pointers to the header), dropped the stale Quill double-count sentence in Section 6, synced the Table of Contents (marking `* Pointing the player to who knows more` for open `#686` and listing `The Brute's hunts in the movement model`), and updated links pointing to archived docs (`docs/archive/design/secrets_rework.md`, `docs/archive/performance_audit_2026_12_01.md`).

### 2. Docs & handoffs archive (`docs/archive/`)
Moved inactive, completed, or superseded docs into `docs/archive/` (using `git mv` to preserve history):
- **`docs/handoff/` -> `docs/archive/handoff/` (609 files):** all Nov 16 – Dec 5, 2026 handoff files, leaving `README.md` and Dec 6–10 entries (134 files before this entry) live; updated `docs/handoff/README.md` with the archive pointer.
- **Top-level `docs/*.md` -> `docs/archive/` (11 files):** `migration_notes.md`, `orchestration_plan.md`, `meeting_flow_plan.md`, `connections_purge_plan.md`, `demon_types_plan.md`, `storyteller_gentle_deal_plan.md`, `performance_audit_2026_12_01.md`, `oracle_sweep_plan.md`, `evidence_catalog.md`, `evidence_catalog_code.md`, `evidence_catalog_measured.md`.
- **`docs/design/*.md` -> `docs/archive/design/` (16 files):** `augur_rework.md`, `confessor_rework.md`, `martyr_rework.md`, `vigil.md`, `withheld_readings.md`, `poisoned_not_lying.md`, `premise_centring.md`, `lied_about_me.md`, `hanging_and_night_reveal.md`, `nisha_register.md`, `burdens_wording.md`, `burdens_feasibility.md`, `burdens_perf_feasibility.md`, `secrets_rework.md`, `premises_plan_review.md`, `open_questions.md`.
- **`docs/maintenance/*.md` -> `docs/archive/maintenance/` (13 files):** `2026-11-05.md` through `2026-11-19.md` (keeping `README.md`, `2026-12-07.md`, and the Nov 19 & Nov 27 audits live).
- **`docs/playtests/*.md` -> `docs/archive/playtests/` (8 files):** `16010.md`, `23973.md`, `51795.md`, `51795_journeys.md`, `52102.md`, `89077.md`, `90470.md`, `94541.md` (keeping `README.md` and `73881.md` live).

## Measured / verified
- Docs-only PR (only `.md` files added, edited, or `git mv` renamed; CI docs-only lane).
- Verified all `docs/` references in `README.md`, `BACKLOG.md`, `BACKLOG_POLISH.md`, and `docs/handoff/README.md` point to live paths.

## Proposed for the backlog
None.
