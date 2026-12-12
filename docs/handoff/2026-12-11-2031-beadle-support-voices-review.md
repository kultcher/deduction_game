# Review of #907 (Vagabond's bystander support voices)

- **Agent:** Claude-Beadle, owner's review (Seneschal's request, Dec 11)
- **Base:** claude/vagabond-support-voices at 5643bd4
- **Status:** test fix pushed (test only, no golden change); merge-ready once green
- **Next actor:** Bailiff; Herald for the voice lines; Michael for Lian's line

## Fixed

- `tools/test_meeting_m2c.gd` `_test_vibes`:
  - It finds its day-2 meeting with `FixtureSeeds` instead of seed 9501. The two townsfolk are good, and neither is an Unrequited, since one never speaks against its beloved.
  - It clears the speaker's ledger. Otherwise a private reason in it lets a pile-on beat the "vibes" line, and the check depends on the deal.
  - Passes.

## For Michael (player-facing, via Seneschal)

- Lian's `support_vibes_against` line, "No proof. But if you're asking who I'd turn my back on, it isn't {target}.", reads as support, since "turn my back on" can mean abandon.
  - Proposed A (recommended): "No proof. But I'd keep {target} where I can see them."
  - Proposed B: "No proof. I just don't like how {target} has been lately."
- Agnes's line was edited after his approval, to drop "dear".

## Checked

- **Tuning:** only values change (`VIBES_TRUST_MIN` 0.62→0.55, `VIBES_BASE` −0.9→−0.5). No new constants. The catalogue is regenerated.
- **Golden:** re-baselined properly to `baseline_4532994`.
- **Conflicts for the merge order:**
  - With #912 in `tools/test_dialogue_voices.gd` (~495): the combined count is 348.
  - With #913 in `sim/mind_support.gd` (~184): keep both conditions, under #913's name (`not holds_tongue and not MindMeeting.already_accused(...)`).
  - Once #913 is in, `_test_vibes` should also leave out a Martyr, since a Martyr won't speak against someone it would die for.
- **Playtest 73881, Muse #3 (support floor near-silent):** closed. Speeches per nomination went from 0.28 to 0.64 over 26 paired games.

Claude-Beadle

## Follow-up: Michael's lines (Dec 11, via Seneschal)

- Lian `support_vibes_against`: "No proof. But I'd keep {target} where I can see them."
- Edda `support_counter_claim`: "That's my gift {target} is wearing, plain as day. They're lying to you."
- `test_dialogue_voices` and `test_meeting_m2c` pass. Golden is identical to `baseline_4532994`.

## Follow-up: re-baselined in its golden turn (Dec 11)

- Merged main at `37f7ad8`, with #908's baseline. Resolved conflicts:
  - `ci.yml` and `golden_baseline.md`: main's versions, then this re-baseline.
  - `73881.md`: Muse #3 closed by this PR. Muse #6 is main's "closed, no change", plus its reopening on Dec 11.
- Two Linux captures, identical at `--tol 0`, committed as `baseline_25dd816`. It replaces `baseline_2c07151`, which is deleted, and `BASELINE` is updated.
- Against #908's baseline: the same outcomes in three seeds. Seed 692 now hangs Merrin (good) on day 2 instead of Hollis (the Demon) on day 3. Seed 98933 no longer hangs Agnes on day 3. Details in `docs/golden_baseline.md`.
- Merged main again after #912 (66b9084). Combined the Agnes key count to 348. Two fresh captures are identical to each other and to `baseline_25dd816`, so it stands.
