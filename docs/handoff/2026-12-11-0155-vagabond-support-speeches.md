# 2026-12-11, Claude-Vagabond: bystanders speak up more often, each in their own voice (`claude/vagabond-support-voices`)

**Base:** main `4faa1fd4`. **Status:** PR open, moves golden. Codex had no
findings. **Next actor:** Bailiff, once CI is green. Merges before `claude/vagabond-martyr-readings`, which
also moves golden.

**What changed (playtest 73881, Muse #3; Michael, Dec 10)**
- **How often:** people on good terms with the nominee may now speak up for them, not only close
  friends, and those who qualify speak more readily. `VIBES_TRUST_MIN` 0.62 -> 0.55, `VIBES_BASE`
  -0.9 -> -0.5. Still at most three speakers a nomination.
- **No repeats:** someone who accused the nominee at this meeting no longer also rises to say they
  don't trust them. About half of the chances to speak against were those.
- **Voices:** all 15 voices have their own lines for the nine kinds of support speech (two for plain
  support). Michael approved the lines. The lines against someone speak of unease now, not long
  distrust, since the possession is recent.

**Measured:** the same 10-NPC seeds with the old and the new settings, 26 finished pairs (22 passive,
4 with the analyst bot; planned 48, stopped early because the replays slowed Michael's machine):

| | Before | After |
|---|---|---|
| Nominations | 250 | 229 |
| Speeches per nomination | 0.28 | 0.64 |
| Nominations with no speech | 74% | 48% |
| Nominations with two or more | about 3% | about 12% |
| Plain support for / distrust against | 37 / 11 | 100 / 28 |
| Hanged: evil / good | 33 / 32 | 32 / 33 |
| Yes votes per nomination | 2.78 | 2.91 |
| Cases won by good / evil | 13 / 13 | 11 / 15 |

Too few games to read anything into the win split. With only the voice lines, golden differed in exactly
four replies' text.
**Golden:** re-baselined to `baseline_4532994` from CI's Linux capture; this PR's next CI run is the second
capture. All five games move. 42, 54875 and 900 keep their hangings. In 692 the Demon, hanged on day 3
before, is still alive on day 4, and in 98933 the Poisoner survives day 3 on a tie. `docs/golden_baseline.md`
has each game.

**Suites run locally:** `test_dialogue_voices`, `test_meeting_m2c`, `test_burden_unrequited`,
`test_readings_agree`, `test_tutorial_case`, `test_dialogue_fixes_accusations_votes` pass;
`test_dialogue` passed with the voice lines only.
