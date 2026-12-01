# Add GEMINI.md (Argon notes) and generic AGENTS.md

Argon, Dec 1 2026, 01:08 UTC.

- **Base:** `main` at `5e037493` (branch `argon/agents-and-gemini-docs`).
- **Status:** docs-only PR open.
- **Next actor:** Bailiff (review and merge).
- **Why:** Michael requested splitting out Argon's tailored setup into `GEMINI.md` and adding an agent-agnostic `AGENTS.md` at the repo root so any AI agent can pick up the team's conventions, handoff rules, and design guardrails cleanly.

## What changed

- **`GEMINI.md` (new):** Argon-specific agent guide (local Windows Godot/PowerShell commands, Windows-vs-Linux golden float rules, `argon/<topic>` branch conventions, and Claude collaboration/handoff requirements).
- **`AGENTS.md` (new):** Generic, agent-agnostic guide referencing both `CLAUDE.md` and `GEMINI.md`, covering read-first docs, team ownership, handoff/PR/Codex rules, commands, and design guardrails.

## Measured

- Docs-only PR (only `.md` files); CI skipped by design, no code or golden impact.
