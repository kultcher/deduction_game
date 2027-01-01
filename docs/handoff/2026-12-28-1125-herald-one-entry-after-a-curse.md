# Past Cases lists a game once after a Revenant's curse

- **Agent:** Claude-Herald
- **Base:** main at 48c34636e
- **Status:** ready for review. **Next actor:** Bailiff.

**What was wrong (Steward, Dec 28, A3; confirmed by reproducing it).** Past Cases reads old logs and
skips a game it has already kept itself. It told them apart partly by the player's votes for and against
good and evil people. The kept entry counts someone by the side they were on at the vote; the log's by
the side they ended on. When a good soul lived through a vote and the Revenant's curse later turned
them, the two differed, and the game was listed twice.

**What changed**
- `ui/archive/log_import.gd`: `same_attempt` compares votes to hang and votes to spare, whichever side the
  nominee was on. Everything else it compared is as before: seed, ending, day, everyone's role and death,
  and nominations.
- `without_doubles`, used by `ui/archive/archive_screen.gd`: a double already in a player's folder is no
  longer shown or counted in the record. **No saved file is deleted or changed.** One the player starred
  still shows.

**Tests.** Eight new checks in `test_case_archive`, on a Lesser Evils town with a Revenant dealt; the turn
is made with the curse's own function. Three fail with the old comparison.

**Left as it is:** an old log's entry still counts a turned soul's votes by the side they ended on, as its
comment says.
