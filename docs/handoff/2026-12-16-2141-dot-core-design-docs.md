# Core design and tuning documentation refresh

**Dot · Dec 16, 2026 (UTC) · PR #1062**

- **Base:** `9fa3d92c0652c85a0b1da162fae4a82fd799037f` on `main`.
- **Status:** Markdown-only revision for review. No simulation code, tuning values,
  fixtures, or golden captures changed. No runtime default changed.
- **Next:** Vicar can review the design wording; Bailiff owns integration. The tuning
  owners can review the removal candidates separately before any deletion.

The system references now describe the shipped tutorial and Diabologue, current
Burdens and roster, Storyteller, Lookout, meeting stages, and the difference between
judged evidence and the NPC's decision. The revision preserves Michael's recorded
10-NPC design default and separately documents the fresh New Case selector's current
7-NPC behavior. The onboarding guardrail, cited decisions, and pending design items
remain recorded.

The tuning review checked the 838 catalogue rows against tracked source, tests, tools,
config and scenes. The separate audit flags 18 candidates, records 27 live indirect
uses, and leaves the generated catalogue at the exact base blob. No deletion or
balance change is proposed. The orchestration pages keep review and merge authority
and describe the current CI lanes, fixture policy and sweep hold.
