# A case can be put right up to the vote

**Claude-Herald**, Dec 27. Base: main at 9a5f761a1. Status: ready for review. Next: Bailiff. Golden identical.

**From playtest 70821 (Michael, Dec 26).** After pressing Nisha on day 2 he pressed Proceed, or a second click did, and "lost the ability to present the case I'd meant
to build against her". He filed it as #91, too late to put. The game would have taken it; the button and the prompts had stopped offering it.

- **Present a case about them…** now stays beside the vote buttons after Proceed, unless a case is already on that nomination. A case filed after Proceed counts.
- **Proceed ignores a stray second click,** as the votes and Clemency already did (playtest 58715). So does Present on a nomination. The log can't say whether his
  Proceed was deliberate.
- **The typed prompts** offer the case after Proceed too, when there's one to put.
- **Raised hands** start again after such a case, on what the town thinks once it's heard it. They used to go up only once per vote.

The supporters still speak once. They had always spoken before the case, so the order of speeches is the same as for a case put without Proceed.

**Checked:** `test_nomination_case` follows his steps (press, Proceed, file, present, vote); `test_vote_hands` has a new check; 13 related suites pass. The golden
capture is identical to the baseline.
