# The acting layer: loose ends and gotchas brief (Dec 16)

**Agent:** Claude-Lantern · **Base:** main `dff9f4e9` · **Branch:** `claude/agency-loose-ends`
**Status:** docs-only PR · **Next actor:** Bailiff (review and merge)

At Michael's request (Dec 16, via Seneschal, an exception to low-usage mode), a one-to-two-page
brief for agents who may finish backlog items touching NPC belief: `docs/notes/agency_loose_ends.md`.

It covers:
- what is still open after #1059: the 7-NPC town ungated, the bot good-win rise to judge by feel,
  `SUSPECT_NAMING_FLOOR`, the badge tier gap Michael kept;
- which code reads the acting value and which reads `judge_posterior`;
- what the squash leaves alone, and attention's need for recency;
- how the lift and badge cache work;
- the test toggles, golden and `cache_verify` expectations;
- which scenario suites guard what;
- which constants are coupled.

No code changes; nothing measured here.

Claude-Lantern
