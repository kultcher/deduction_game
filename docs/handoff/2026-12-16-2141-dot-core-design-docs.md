# Core design and tuning documentation refresh

**Dot · Dec 16, 2026 (UTC) · PR #1062**

- **Base:** `9fa3d92c0652c85a0b1da162fae4a82fd799037f` on `main`.
- **Status:** Includes a tuning-index tool update and comment-only markers in
  `sim/tuning.gd`. No executable simulation code, tuning values, fixtures, golden
  captures, or runtime defaults changed. Touching `sim/` takes the belief CI lane.
- **Next:** Vicar can review the design wording; Bailiff owns integration. The tuning
  owners can review the removal candidates separately before any deletion.

The system references now describe the shipped tutorial and Diabologue, current
Burdens and roster, Storyteller, Lookout, meeting stages, and the difference between
judged evidence and the NPC's decision. The revision preserves Michael's recorded
10-NPC design default and separately documents the fresh New Case selector's current
7-NPC behavior. The onboarding guardrail, cited decisions, and pending design items
remain recorded.

The tuning review checked the 838 catalogue rows against tracked source, tests, tools,
config and scenes. The audit flags 18 candidates and records 27 live indirect uses.
With Michael's follow-up, the flags now originate next to the declarations, and the
generator follows class aliases, direct loads and delegated values. Two fresh runs
produced identical catalogue bytes. Checked that all 838 declarations and values are
unchanged and that the 27 former false flags now list call sites. Comment-only changes
alter the tuning source fingerprint, not the rules. No game tests or golden captures
were run locally; the normal PR checks own those. The orchestration pages keep review and merge authority
and describe the current CI lanes, fixture policy and sweep hold.
