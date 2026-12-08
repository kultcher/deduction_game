# Workshop and NPC reasoning status doc (Muse)

- **Base:** `main` at `fab62b4a`, branch `muse/systems-status-doc-2026-12-08`.
- **Status:** Docs-only PR open. No behaviour changed.
- **Next actor:** Codex review, then Bailiff merges.

## What changed and why

Michael asked for a running doc covering the Workshop and NPC reasoning systems he finds
hard to keep track of, so “did we change this already?” has one current answer.

- Added `docs/workshop_reasoning_status.md`, checked against the code at the base above.
  It covers which premises matter, NPC attention/memory/salience, card answers, what the
  solver assumes versus what must be explicit, and interlinked premises. It also records
  adjacent distinctions that are easy to confuse: voiced versus scoped stance, rapport
  versus credibility, stored cases versus held cards, and context versus evidence.
- The doc has an update rule and change log. A PR that changes one of those systems is to
  update the status text and add a dated old → new entry in the same PR.
- Added that rule, and a pointer to the doc, to `AGENTS.md`, `CLAUDE.md`, and `GEMINI.md`.

Small calls made on Michael's behalf:

- Named the file `docs/workshop_reasoning_status.md`.
- Recorded the slated interlinked-premise helper text as not built at the verified base,
  beyond the existing “given <premise>” link label.

## Measured

- Read the current premise menu and mechanics in `ui/live_case_workshop.gd`,
  `sim/tuning.gd`, `workshop/shared_ledger.gd`, `workshop/connections.gd`,
  `workshop/reasoner.gd`, `sim/recency.gd`, `workshop/case_eval.gd`,
  `workshop/public_evidence.gd`, `workshop/canvas_model.gd`, and the Dec 7 public-claims
  handoff.
- Docs-only change: no suites run and no golden check, per the docs lane.
