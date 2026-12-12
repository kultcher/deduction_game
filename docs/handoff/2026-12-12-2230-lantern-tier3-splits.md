# Tier 3 file splits: five workshop files become inheritance chains

**Claude-Lantern**, Dec 12. Base: main `5077bb9`. Status: committed on `claude/tier3-splits`, not yet pushed. Next actor: open the PR, then CI and Codex, then Bailiff. Zero drift: golden identical, no behaviour change. Closes the BACKLOG item "Tier 3 file splits" (section 2) once it merges.

## What changed

The Tier 2 pattern (#450 `case_eval`, #456 `live_activity`), applied to the five files left in Argon's audit (`docs/maintenance/bloat_and_obsolescence_audit_2026-11-19.md`). A group of related static functions moves verbatim, with its doc and inline comments and citations, into a new file. The original file `extends` the new one, so every `Jury.foo(...)`, `Shared.foo(...)` and the rest still resolves with no call-site change. Each new file has a short `##` header ("split from `workshop/X.gd`; part of X's inheritance chain"), and each original's header names its chain. The preloads, and constants used across the chain, move to the chain's bottom file. A base file never calls into a file above it. The split script checked that for every function, constant and static var before writing.

Seams follow responsibility. Line counts are after the split.

| Original (before) | Chain, bottom first | Lines |
|---|---|---|
| `workshop/reasoner.gd` (842) | `reasoner_search.gd`: search(), candidate orderings, live-world matching and its memo, preloads | 518 |
| | `reasoner.gd`: profile, prepare, attention (focus, salience, groups), direct_checks | 334 |
| `workshop/jury.gd` (1082) | `jury_base.gd`: preloads, the per-run eval memo, listener and case adapters, source and card trust, pattern, signature and quality | 256 |
| | `jury_target.gd`: the headline assessment, provisional confidence, response, objections, changes | 344 |
| | `jury_consequences.gd`: directional confidence, `_consequences_eval`, `_eval_claim` | 338 |
| | `jury.gd`: evaluate, refresh and their implementations | 160 |
| `workshop/shared_ledger.gd` (1091) | `shared_ledger_facts.gd`: preloads, adding and matching receipts, route trust, lied_about_me, the player's words, premise targets | 305 |
| | `shared_ledger_evaluate.gd`: evaluate, evaluate_question, the doubt-adjusted plan, the last-run captures | 245 |
| | `shared_ledger.gd`: receipts (reading, roots, supported, endorsed_facts), prepare, response | 554 |
| `workshop/live_assessment.gd` (1151) | `live_assessment_validity.gd`: preloads and shared constants, reading_valid and its helpers | 167 |
| | `live_assessment_cards.gd`: activity, anonymous sighting, Medium and testimony cards, excuse marking | 473 |
| | `live_assessment.gd`: prepare, evaluate, cases, canvas and conclusion issues, listener | 524 |
| `workshop/reason_attribution.gd` (1528) | `reason_attribution_base.gd`: preloads and tuning aliases, subset-fits math, trust and mention helpers | 208 |
| | `reason_attribution_whys.gd`: the wording of a reason (report, movement, circumstantial, joint) | 278 |
| | `reason_attribution_loo.gd`: the joint leave-one-out pass, same-model drop, weighed-together groups | 296 |
| | `reason_attribution_scoring.gd`: single-card scoring and the in-world scoring for evil planning | 351 |
| | `reason_attribution.gd`: attribute_refresh, owners, the circumstantial and elimination passes | 412 |

Every file is now under 560 lines. Nothing was left unsplit. Outside the split files, only `tuning_catalogue.md` changed: it was regenerated because its "used in" column follows the constants and aliases into the new files. No call site changed. The new `.gd.uid` files are committed.

## Measured

- Golden: one capture against `baseline_6ea5186` at `--tol 0 --ignore engine`, identical on all five seeds (42_7, 54875_10, 692_10, 900_7, 98933_10).
- Parse: `--import` is clean, and `--check-only` on all 17 files shows no errors or warnings.
- Suites: 320 of 320 pass (the runner's summary), run in two shards. That is every `tools/test_*.gd` naming a split file's path or class (93 suites: `jury.gd`, `Jury`, `reasoner`, `Reasoner`, `shared_ledger`, `Shared`, `live_assessment`, `LiveAssessment`, `reason_attribution`, `ReasonAttribution`) plus the whole fast list (298), 71 of them in both. The related set includes the slow `test_poison_self_doubt`, `test_own_night_knowledge`, `test_self_sighting`, `test_connections_cache`, `test_attention_0b`, `test_connections_core` and `test_shared_model`. No SCRIPT ERROR or Parse Error in any log.
- Catalogue: `tools/tuning_index.py`, rerun on the final tree, has been committed.
