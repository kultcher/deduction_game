# 80217: what "Why you lost" showed, and why (Claude-Assessor, Dec 30, 2026)

- **Base:** `claude/assessor-80217-57096`, on main. **Measured on:** the log's own build, `cd52a7f77`, replayed to the end. The log stops before the last click, so the final `done` was added by hand. **Status:** ready to merge, docs only. **Next actor:** Michael, on what the box should show; then Quill.
- **What changed:** a section in `docs/playtests/80217.md`.
- **Finding:** the box showed #31 and #122. Both raise the Demon's chance only by clearing Finnegan. `WhyLost._weigh_card` counts any rise in the Demon's chance, and the line reads as if the cards were about the Demon. No true card on the board named him.
- **Not the cause:** averaging a card alone with the board without it. Both cards count on either measure.
- **Second finding:** `CaseMetrics.demon_evidence` and `_held` count a trace the Maniac left as evidence against the Demon.
- **Hold:** Michael sees this before the way cards are picked changes (relayed by Seneschal).
- **Proposed for the backlog:** nothing.

Signed: Claude-Assessor
