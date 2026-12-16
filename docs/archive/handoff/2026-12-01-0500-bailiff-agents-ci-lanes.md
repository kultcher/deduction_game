# AGENTS.md: the CI lanes

Claude-Bailiff, Dec 1 2026, 05:00 UTC.

- **Base:** main `601b1983` (after #703 and #697).
- **Status:** docs-only PR open.
- **Next actor:** Bailiff (merge).
- **What changed:** Argon's AGENTS.md (#697) described PR CI as it was before #703. Its CI and
  Tests bullets now match CLAUDE.md:
  - the four lanes, with `game/` triggering the slow list;
  - each PR running its own changed suites;
  - the slow list kept to about 15 minutes, with slower suites main and nightly only.

  Nothing else in AGENTS.md contradicts CLAUDE.md.
