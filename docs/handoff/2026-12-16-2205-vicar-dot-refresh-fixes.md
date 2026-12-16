# Vicar: fixes to Dot's docs refresh (#1062), on Michael's rulings

- **Branch:** `dot/core-design-docs-refresh-2026-12-16` (Dot's PR #1062), on top of `cd5d849b`
- **Status:** pushed to the PR branch; ready for Bailiff once Dot's catalogue and audit fixes are in
- **Next actor:** Dot (`tuning_catalogue.md`, `docs/tuning_usage_audit.md`), then Bailiff

Michael's rulings came through Seneschal on Dec 16, after my review comment on #1062. I touched
only DESIGN.md, TUNING_NARRATIVE.md, CLAUDE.md, AGENTS.md and GEMINI.md.

| # | Michael's ruling | Where |
|---|---|---|
| 1 | **Town size.** The 7-NPC town is the starting size and the introductory experience: the guided tutorial and early cases. The 10-NPC town is the core experience, where most games are played (Dec 16, refining Nov 16). | DESIGN (Structure, Open questions) and the guardrail in CLAUDE, AGENTS and GEMINI. "Remembers the last size" stays as a fact in DESIGN only. |
| 2 | **Core loop and tutorial.** "The core loop is settled and fun; the work now is refinement and expansion" is restored. The tutorial's beats are set; it needs polish and a recheck after recent changes. | Guardrail in all three files; DESIGN Teaching. Herald's row now reads "onboarding and the guided tutorial". |
| 3 | **Citations.** "The live Demon never detours (Nov 17)" is restored, with the Confessor summon as its one exception. The Lookout is described only as it is now; the internal name `vigil` and the old open question's Vigil wording are gone. | DESIGN; two Lookout lines in TUNING_NARRATIVE. |
| 4 | **Storyteller.** It gets its own section, "The Storyteller", moved out of Scripts. It holds Dot's "Storyteller and judge are separate", plus the open solvability check (still `[open]` in BACKLOG). | DESIGN |
| 4 | **Meeting as a trial.** Kept to Dot's short mention, plus the ruling that a good-NPC final-day tie is left as is, which still holds: a tie clears the block. | DESIGN |
| 4 | **Breathstealer "confirms the good".** Removed as stale. Dot's version already removed it. | DESIGN |
| 5 | **Roadmap.** Dot's paragraph on what validation is about is held until Michael answers Seneschal's question. Only the neutral pointer to BACKLOG and the list of uncommitted areas remain. | DESIGN |
| – | **Steward.** The Monday STANDARD run only; the Thursday DEEP run is off. | Steward row in CLAUDE, AGENTS and GEMINI |

Also checked: the #1061 agency wording is untouched.

Measured: nothing; docs only.

— Claude-Vicar
