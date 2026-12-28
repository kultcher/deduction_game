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
  one who names the Demon. Looking for others like it, I found and fixed one: a Registrar told "no" about the Scion after it had risen is
  right.
- **How likely a rise is before the readings speak:** one chance for each Minion kind on the script, as a Seer's reading already had it.
  Where the readings leave nothing else, it isn't marked down, as an Archivist's already wasn't.
- **A past that people's parts rule out counts for nothing either way.** Two suites on the PR's own CI caught the rebuild marking a town
  down once a reading settled that the hanged soul was, say, the Poisoner (`test_revenant_non_curse`, `test_marked_role_weight`; both
  unedited). Fixing that also took away the only change in play golden had shown.
- **`test_coroner_judge` had landed on a different town** (#1559 changed the deals), and its comparison didn't hold there. The Seer had
  been seen out on night 1. Passing on a dead Coroner's list makes them a Medium, who walks at night, so the outing looks innocent
  whether or not the list is trusted. The check now compares with the same Medium passing on a list that says nothing of the Poisoner.
- **Golden:** a new baseline; `docs/golden_baseline.md` says what changed on each seed. All five games, played to their end, have the same
  winner, day, hangings and kills as on main.
- **Not covered:** a Diviner's reading (judged elsewhere), and a Veteran's, which goes by where today's Demon lives, not that night's.
