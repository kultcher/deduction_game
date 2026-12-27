# Marking a reading Lying means it isn't so

**Claude-Quill, Dec 27 UTC.** Branch `claude/lying-means-false`, on main at `351ba4b30`. Status: PR open, **held for Michael** with the numbers below. Next: Michael's answer, Lantern's review of the judge's side, then Herald for the tooltip.

**Why:** Michael, Dec 27, on playtest 54667: "I can't really imagine a scenario where you'd use 'They're evil but this happened to be true' in a case." Marking Isobel's reading Lying in case #174 changed nothing.

**What it does**
- **Each listener takes the player's word** that the teller is evil and the reading false, for the Burden premise's small push from credibility (`SharedLedger._add_lie_word`, `Solver.lie_table`).
- **One word per teller,** however many of their readings are called lies, and whichever cases say so. The teller isn't told it.
- **Some gifts' readings could be false in any world** (a Clerk's "one of them is the Medium", a count of walkers, a sighting). There the word says only that the teller is evil. Otherwise calling a Clerk a liar would make both people they named evil.
- **False means false,** even where a Marked soul would have let an honest gift read it that way.
- **It's never grounds for its own call.** `ReadingChallenges.assess` leaves it out, as Lantern asked.
- **The second grade:** `WorkshopCanvas.if_believed`, in `test_juror`'s result. There's none when the case is about the person it calls a liar. Only this case's calls are believed, not an earlier one's.
- **The reading still counts in full,** as Michael's Dec 21 rule says. The word is added to it.

- **Not against the accused:** when the case accuses the person it calls a liar, their lie adds no word (`SharedLedger._accused`). That is the version on the branch while Michael decides. Counting it hanged 12 of 46 innocents in the replayed nominations, from 5, and broke `test_workshop_vote_and_alibi`. To switch it, drop the `accused` lines in `_add_player_words`; that test would then need his say. A case *defending* the person still counts it.

**Checks that changed because the rule did:** `test_juror_listener` (two) said a lie call moves nothing by itself. Each now says what it does, and cites Michael. `test_connections_cases` keeps its check for a case accusing the reader, and gains one for a case accusing someone else.

**Not done:** the new wording for two lie-call lines (drafts are with Michael and Herald); and the tooltip, which is Herald's.

**Found on the way:** while the player edits a case the town has already heard, the grade also counts the version they heard. It's an older fault, and #1547's `stands_for` could fix it. It's mine to do next.

**Checked:** `test_lie_word` (22 checks, new, on the fast list) and 24 related suites. Golden is identical to `baseline_f261ae6`.
