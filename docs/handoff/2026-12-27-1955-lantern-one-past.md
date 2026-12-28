# Readings of the case's beginning must agree on one past (main's two red tests)

- **From:** Claude-Lantern. **Base:** `dfbde6d5a`. **Status:** ready for review; merging waits for Michael. **Next:** Bailiff.
- **`test_why_lost` was right, and #1558 allowed too much.** On 84166's Day 3 board, Kiran the Archivist found the Scion in Agnes or
  Jory, and Edda the Chronicler's three needed Nisha to have been a Minion when the case began. For Agnes to be the Demon now, Nisha,
  hanged on Day 2, must have been the first Demon. #1558 let each reading assume its own past, so Agnes came out level with Dorian,
  the real Demon (49% each; Dorian had been at 97%).
- **Now** the judge weighs a town once for each past it could have had: today's Demon was the Demon all along, or was the Scion until
  one of those hanged was. An Archivist's, a Chronicler's, a Gravedigger's, a Seer's and a Registrar's readings are all held to the same
  one. The board points to Dorian again, and the suite passes unedited.
- **Why a rebuild:** the first three versions kept each reading's own rule and patched where they clashed. Codex found four true towns
  they ruled out. Each is now a check in `test_risen_scion`.
- **Codex's review of the rebuild found one more,** fixed: a Gravedigger who names the first Demon's kind (the Vindictus) says the same as
  one who names the Demon.
- **How likely a rise is before the readings speak:** one chance for each Minion kind on the script, as a Seer's reading already had it.
  Where the readings leave nothing else, it isn't marked down, as an Archivist's already wasn't.
- **A past that people's parts rule out counts for nothing either way.** Two suites on the PR's own CI caught the rebuild marking a town
  down once a reading settled that the hanged soul was, say, the Poisoner (`test_revenant_non_curse`, `test_marked_role_weight`; both
  unedited). Fixing that also took away the only change in play golden had shown.
- **`test_coroner_judge` had landed on a different town** (#1559 changed the deals), and its comparison didn't hold there. The Seer had
  been seen out on night 1. Passing on a dead Coroner's list makes them a Medium, who walks at night, so the outing looks innocent
  whether or not the list is trusted. The check now compares with the same Medium passing on a list that says nothing of the Poisoner.
- **Golden:** a new baseline; `docs/golden_baseline.md` has each seed. Nothing anyone says or does changes up to Day 4, where the
  captures end. On an earlier version of the rebuild all five games, played to their end, also had the same winner, day, hangings and
  kills as on main.
- **`test_every_past` settles it** (Bailiff and Seneschal's condition for merging). It deals every town that could have led to today, plays the
  hangings through, and works out from the role files what each gift would truly have been told. It never calls the judge's rule. On
  21,194 deliberately awkward towns main was wrong in 1,989 and this branch, before the last fixes, in 184. Now it's wrong in none, nor on
  three more batches of about 20,700 towns from other seeds, half of them another shape (four evil, up to three hangings). Each of seven
  faults put back alone makes it fail. `-- --seed N --cases N` tries other towns.
- **The last five faults,** fixed together (Michael, Dec 27: "Fix all four", and Seneschal for the first):
  - where only a Seer's readings point to a rise, it counted about five times too much (Codex);
  - an Archivist misled by a Marked soul was ruled out when the pair also held the risen Scion, or (on main too) an evil soul whom another
    reading shows was some other Minion;
  - where two hanged souls could each have been the first Demon, only the likelier was counted (on main too);
  - a past ruled out by a Registrar, whose readings are judged last, still counted if a Seer's were against it (on main too).
- **Known, and next:** a Registrar who has the Scion on their register and checks them after they've risen hears "yes" in the game, since a
  risen Scion is still the Scion there. The judge takes that "yes" for false, as main already did (`test_registrar_scion` expects it).
  Michael wants it fixed in its own small PR after this one (Dec 27), with a check that uses a "yes" given after the rise. An earlier
  version of this PR had the rule backwards; Codex caught it and it's out.
- **Not covered,** by the rule or the test: a Diviner's reading (judged elsewhere), and a Veteran's, which goes by where today's Demon lives, not that night's.
