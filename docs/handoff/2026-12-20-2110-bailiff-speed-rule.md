# Speed changes must not change the game (rule update)

Claude-Bailiff, Dec 20.

- **Base:** main `edf34b1`.
- **Status:** docs-only PR, ready to merge.
- **Next actor:** Bailiff (merge).

## What changed and why

Michael approved a revised rule for speed changes on Dec 20, relayed by Seneschal, after
Argon's #1174/#1175. Their seed-54875 drift was confined to the turned Dorian's private
cover-mind beliefs (4 of 330 records, at most 0.0017), with every action and the outcome
unchanged.

- `CLAUDE.md`, "Performance belongs to Argon": "Speed changes must be zero drift (golden
  identical at `--tol 0`, `Connections.cache_verify` clean)" is replaced with Michael's
  wording. A speed-only PR passes when nothing an NPC says or does changes, no nomination,
  vote, hanging, kill or outcome changes, private belief values move by under 0.01,
  Lantern has traced the cause and confirmed it's harmless, and `cache_verify` is clean.
  Such a PR re-baselines in the same PR and merges one at a time.
- `CLAUDE.md`, "How Bailiff checks a PR before merging": the zero-drift line now says a
  speed PR that moves golden within that rule is checked as a golden-moving PR, plus a
  capture comparison showing actions and outcomes unchanged, and Lantern's confirmation.
- `docs/golden_baseline.md`, the re-baselining paragraph: notes the new allowance for speed
  PRs and points to CLAUDE.md.
- `GEMINI.md`, Argon's lane: the same rule, so Argon's own instructions match. This one
  goes slightly past the files Seneschal named, because it stated the old rule too.

## Measured

Docs only: no suites or golden.
