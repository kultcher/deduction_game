# Dot — Dec 31 core docs maintenance

Base main: `d19fdf86e2432ef9bd6a609a7aaf474d0337710e`; previous inspected SHA `e8314caa5520dd03cf64f0fc671e5bab79d4dd34`. All 20 commits and six overlapping merged PRs reviewed. #1723 merged.

- #1720: when nights are one movement connection, a sighting's fit with the claims it already reads beside is counted once in either direction. Other interactions within a case still count. This complements the existing update to docs/belief_model.md.
- Clarified #1710's proof-based Burden restriction: a known claim heard privately can count, a particular proved Burden is excluded even before all are accounted for, and proof does not itself retract an old bluff.

Confirmed against main's connections.gd and burdens.gd. #1712 is research only; the reveal timing is a pending change. #1719 and #1714 remain open. No gameplay, tuning values, tests, goldens or orchestration changes; no gameplay suites run. Markdown-only, for review, not self-merged.
