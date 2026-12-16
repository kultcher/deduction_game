# The Changeling: loose ends and gotchas

A brief for whoever finishes the Changeling (BACKLOG Priority 5, and the face rule in Priority 3).
Written by Claude-Beadle on Dec 16 at Michael's request, from main at dff9f4e9. Design:
[changeling.md](../design/changeling.md), [two_frames.md](../design/two_frames.md),
[storyteller.md](../design/storyteller.md), [changeling_declaration.md](../design/changeling_declaration.md).
Owners: Beadle (NPC behaviour), Lantern (the judge and beliefs), Quill (evidence and the Test
juror), Herald (wording).

## What it is now

A Minion, dealt in normal games (`sim/roles/changeling.gd`, `status = "ready"`). Each night it walks
every block wearing one stolen face (`World._changeling_tour`, `sim/world_night.gd`).
- **Whose face:** `pick_face()` takes evil's Demon frame while it lives, then the scapegoat, then the
  living good soul the town suspects most. It never wears a teammate, a proven innocent while
  another face is free, or a frame the town already suspects heavily (the brakes, `EvilFrames.braked`).
- **On its own block** it walks in its own face and puts on the stolen one as it leaves its street,
  so neighbours can see it leave home (Michael, Dec 12, part 3, the decided weakness; C14, #971).
- **On a Sexton's bell night** it walks in its own face.
- **What sees through the face:** a Vigil and the Monitor see the real walker, and so do traces.
- The faces it wore each night are kept in `evil_plan["faces_worn"]` and shown on the reveal
  (#992). Nothing in the simulation reads them.

## Loose ends

| Item | State |
|---|---|
| The weakness: walks as itself on its own block | **Decided and built** (Michael, Dec 12, part 3; #963, #971). The "talked with" variant is dropped. |
| Night Watch same-face tell ("I saw Isolde out twice", then "One of those wasn't really Isolde. A Changeling, I'd wager.") | **Built** (#957), read literally (Michael, Dec 12). Only with the Changeling on the script. The line is unvoiced: one fallback string, no per-voice lines yet (Herald). |
| Storyteller's phantom Changeling: a broken Night Watch doubles a face when the real Changeling is dead | **Built** (#958). An evil lean uses it 35% of the time, neutral about 10%, a good lean never. Away from the kill block only; on it, the Demon frame wins. |
| The bluff | **Built** (#966). The Changeling keeps whatever gift it's dealt. When evil's bluff pool holds exactly one gift that walks at night, the Demon takes it about 65% of the time (`DEMON_LONE_WALK_BLUFF`). |
| Faces on the reveal, night by night | **Built** (#992). |
| A witness asking who wore a proven innocent's face | **Built** (#912, `sim/borrowed_face.gd`). The line carries no fact and moves no belief, by design. |
| Wearing the Demon's face on purpose (the face rule, Priority 3) | **Held** (Michael, Dec 15). Two frames already makes the Demon frame its first choice (a good soul evil wants taken for the Demon). Wearing the *real* Demon's face is still skipped (`is_evil()`), and needs a rule for when it pays and a logged reason. |
| Does the town connect a proven-good soul's night sighting to the Changeling? (playtest 73881) | **Built** (Michael, Dec 10; #911, "one stolen face a night"). When someone publicly proven innocent was glimpsed, that glimpse was probably the face, so the others seen that night keep a smaller chance of being it ([belief_model.md](../belief_model.md), "One stolen face a night"). Code: `face_innocents`, `face_used` and `face_left` in `workshop/live_activity_profiles.gd`, applied to the judge in `workshop/live_activity_pack.gd`; tested by `test_changeling` `_one_face`. Don't rebuild it; tune it with Lantern. |
| The solver risk: how the judge weighs night sightings under Changeling scripts | **Open, Michael's caution.** Don't change how the judge prices a glimpse without measuring, or walking Demons gain too much cover. |
| The player's declaration (Changeling present or absent), merged with the Demon type into one "working assumptions" mechanic | **On hold since Dec 6.** Lantern leads, Herald does the UI, Quill grades cases (changeling_declaration.md §10). |

## Gotchas

- **Every stolen-face glimpse carries `really`.** `_night_sightings` writes `really = <the Changeling>`
  on both the belief and the log entry. Evil reads it so it never treats its own Changeling as the
  person whose face it wore. Three readers depend on that:
  - `gather_night_intel`, which skips the walker note;
  - the failed-attack Warden guess in `sim/evil.gd` ("likely the Warden");
  - `known_threat`.

  A new path that makes a night glimpse without `really` brings back the PR 896 bug: evil suspects
  its own Changeling of being the Warden.
- **Use `night_face_of(id, block)` and pass the block.** With no block it returns the stolen face
  even on the Changeling's own block, so the decided weakness silently disappears. The stolen
  face's owner sees nothing where it is worn, but can see the Changeling leave home on its own block
  (Codex on #971).
- **The judge's side is Lantern's and is subtle.**
  - `LiveActivity.cs` treats a minion's walk as disguised except for its own-face share (`itselfShare`).
  - `live_activity_base.gd` `changeling_share` and `face_chance` price "that glimpse was the face".
    `face_off` turns them off on a toll night.
  - `face_eligible` decides which cards a face could explain. Vigil lists, admissions, guard claims
    and quoted cards are excluded.
  - `RoleConstraints.cs` `FlagSameFace` handles the Night Watch "twice" list: a repeat there may be
    shared Delusion doubt rather than a Changeling (Codex on #957).

  Change any of these and a reading can fall apart or an alibi can harden. Ask Lantern.
- **Lies about oneself, softened by the face** (`sim/lie_guilt.gd`, LieGuilt). A listener told it
  was out on a night it spent at home lets the stolen face excuse the teller unless a roll on its
  Confidence and its distrust of the teller says otherwise (Michael, Dec 6). The same roll prices a
  catch in `sim/social.gd`.
  - It applies only with `"changeling" in case_script.minions`.
  - A Night Watch claim applies it only when the listener is on the list.

  Keep the script check. Without it the excuse leaks into games with no Changeling.
- **The denial excuse** (`sim/confront.gd`, D20): an NPC seen out can say "Something wore my face".
  Evil uses it as a lie when the sighting was true, and the lie is logged. It's offered only on a
  Changeling script.
- **The Minion–Demon guard (#1045).** A Minion's case reply never names its own Demon as the one who
  stands out (`_standout_exclusions` in `sim/dialogue_presentations.gd`). The Changeling is a Minion,
  so this covers it. Don't route a new Changeling line around it. A Demon naming its own Minion is
  fine (Michael, Dec 15).
- **Other roles mention it:**
  - the Monitor's bluff may invent a Changeling;
  - the Gravedigger's mistaken Minion stops naming the Changeling from day 3 (`CHANGELING_IMPLAUSIBLE_FROM_DAY`);
  - Storyteller deals count the Changeling's tour (`sim/storyteller_deal.gd`).

  Renaming or reshaping the role touches all of them.
- **Its own errand is kept.** If it already walks that night (an Unrequited visit, a secret errand),
  the tour joins that walk rather than replacing it.
- **Tests that guard it.** Most are in `tools/ci_fast_suites.txt`:
  - `test_changeling`, `test_changeling_walk_rate`, `test_nightwatch_same_face`,
    `test_storyteller_phantom_changeling`, `test_lie_face_confidence`, `test_evil_frames`;
  - `test_reveal_frames` and `test_nightwatch_bluff_teammates` run on main only.

  About 30 suites mention the Changeling. Grep `tools/test_*.gd` before changing a shared rule.
- **Fixture seeds.** Several older suites hard-code `new_case(seed)`. New suites should find a deal
  with `FixtureSeeds.search_deal` (`tools/fixture_seeds.gd`), as `test_storyteller_phantom_changeling`
  does, so that deal changes don't silently stop dealing a Changeling.
- **7-NPC towns rarely exercise it.** Measure Changeling changes in 10-NPC games or sweeps.
- **Golden.** Three of the five golden seeds mention the Changeling (54875, 900 and 98933), so a
  change to faces, sightings or the judge's face model will likely move golden. Re-baseline in the
  same PR.
