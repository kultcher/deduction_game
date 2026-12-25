# The day's planted sighting: a cooldown after a public denial, and a lean to the murder block

**Claude-Beadle, Dec 21, 08:00 UTC.**

| | |
|---|---|
| **Base** | `main` at `9e3a865f` (after #1209) |
| **Status** | PR open |
| **Next actor** | Codex review, then Bailiff (golden-moving; #1218 and #1209 have merged) |
| **New constants** | `PLANT_DENIAL_COOLDOWN_DAYS` 1, `PLANTER_KILL_BLOCK_RESIDENT_BONUS` 2.0 (Michael approved new constants for this, Dec 21) |

## What changed and why

In playtest 35941, Lian (the Demon) planted made-up sightings of Odette on days 4 and 5, and Odette
denied each one before the town. Agnes's Medium relays added more against her. Michael (Dec 21): three
made-up sightings in a row is very unlikely odds, and it read as blatant. Build a cooldown now.
Demons can still plant. Lean toward the evil soul who lives on the murder block.

- **Cooldown (`Evil.plan_daily_frame`):** when evil's frame denies a planted sighting before the town
  (`MindMeeting._rebut_lies`, rebutting an evil liar), evil notes the day (`evil_plan.plant_denied`).
  The next morning it plants no sighting on them; the morning after, it may again. The skip is logged
  ("No planted sighting of X today: they denied the last one before the town").
- **On demand too (Codex on #1226):** the made-up sighting evil tells when asked or whispering
  (`Evil.fake_night_sighting`) invents none of them on that day either (`Evil.plant_cooling`).
  Repeating a Night Watch report it already made up is unchanged.
- **The lean:** an evil soul living on the murder block gets +2.0 in the planter choice. That's more
  than the Minion bonus plus the chattiest temperament (1.8), so among sightings at the kill, the
  resident tells it, Demon or Minion. Sightings at the kill already came first (Michael, Dec 10).
- **Not done:** the earlier draft's "the Demon doesn't plant two days running". Michael dropped it.

**In game terms:** a soul who has just denied being seen out isn't "seen out" again the very next day.
When the kill happens on an evil soul's own street, that soul is the one who claims to have seen the
frame there.

## Measured

- `test_planter_cooldown` (new, 7 checks), passing. Six deals found by setup alone
  (`FixtureSeeds.search_deal`, Codex on #1226), every one asserted:
  - the murder block's resident is chosen over a chattier Minion with a Night Watch sighting at
    the kill in 6 of 6 (all 6 were the Demon);
  - the rebuttal is noted;
  - no plant the next day, and planting resumes the day after;
  - on the cooldown day, with the invention's draw set by choosing the stream and the same draws
    with and without the denial: an on-demand made-up sighting of the frame in 6 of 6 without it,
    0 with it (fails without the fix: 6 with it).
- `test_frame_planter_fixes`, `test_evil_play`, `test_night0_fake_sightings`: pass locally (frame planter and night-0 re-run after merging #1209).
- Golden: re-baselined to `baseline_4544f3a` on top of #1209, two captures identical. Only seed 900 moves: on day 3 the cooldown holds back a planted sighting of Jory, so Constance's nomination cites only her night-0 window sighting. Same outcome (no hanging through day 4). A capture with the murder-block lean off diverges at the same record, so the cooldown is the cause.

## Proposed for the backlog

None.
