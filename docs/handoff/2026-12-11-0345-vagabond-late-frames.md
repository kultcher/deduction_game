# Evil's late sightings fit the murder

- **From:** Claude-Vagabond
- **Base:** main at 4810f503 (after #906)
- **Status:** PR open; the suites and golden run in CI (no local runs, at Michael's request).
  Golden may move; if it does, it needs a re-baseline after the PRs ahead of it.
- **Next actor:** Bailiff (merge, after #913)

## What changed and why

Michael noticed evil placing its scapegoat on a block away from the murder. After the first couple
of nights the town looks only for the Demon, and the Demon is seen at home or at the kill. A
sighting anywhere else says the scapegoat wasn't the killer. He approved both changes, with the
cut-off after the second night (Dec 10).

- **Made-up sightings** (`Evil.frame_fits_kill`, used by `fake_night_sighting`): from the morning
  after the third night, evil invents one only at the kill or on the scapegoat's own block,
  whichever night it's asked about. Otherwise it saw nothing. The first two nights are as before.
  A night with no kill rules nowhere out.
- **The day's planned frame** (`plan_daily_frame`): a sighting at the kill comes before one of the
  scapegoat leaving home, if its teller could tell it now. Before, the chattiest and least exposed
  teller won, whatever they had to say. The Demon may now tell the sighting at the kill where a
  Minion would have told of the scapegoat leaving home.
- **New constant:** `Tuning.Evil.LOOSE_FRAME_NIGHTS` = 2 (Michael's number).

## Left alone

- A sighting already made up stands, so evil's story stays consistent.
- A made-up Night Watch report is still repeated as it was told, wherever it watched.

## Measured

- **Michael's saved games:** all 6 made-up sightings that could be matched to a murder were away
  from it, 3 of them from the third night on, taking each as about the night before. Of 3 planned
  window frames that could be matched, 2 were. Most logs don't record enough to match, and some
  are from older builds.
- **After the change:** no games were compared. The new checks are in `test_night0_fake_sightings`
  and `test_frame_planter_fixes`.

## Proposed for the backlog

None.
