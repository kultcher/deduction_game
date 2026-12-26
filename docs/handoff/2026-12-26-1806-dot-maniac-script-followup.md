# Dec 26, 2026 — Maniac script follow-up (Dot)

Michael relayed Seneschal's correction after #1483 and #1492 merged. Merge main `81a2fb796aa5e044cc6b14501f8ea4c30a5a46b8` into #1485; preserve the coordinated target documentation from the first pass and supersede its provisional Maniac restrictions.

- The Scion is the only incompatible role; any of the four Demon types or a mixture may share the script, with only one Demon dealt.
- Explain Hexer day-versus-night evidence, combined Maniac movement, the quiet-night protection adjustment, the hidden Demon-kind mixture and the public silence identification (also on scripts without a Maniac).
- Clarify the undeclared walking/day-killing mixture and the role readings/tolls that supply hunter context without double-counting. Distinguish actual Demon type from script membership in the coordinated target rule.

Source-checked `sim/script_def.gd`, `sim/content.gd`, `sim/roles/maniac.gd`, `sim/world_night.gd`, `sim/evil_teamwork.gd`, `workshop/maniac.gd`, `workshop/connections.gd`, `workshop/live_activity_profiles.gd`, `docs/design/maniac_judge.md` and the #1483 and #1492 handoffs. Markdown only; no game code, tuning, tests, or golden files changed. No gameplay suites run. Next: Bailiff's docs review.
