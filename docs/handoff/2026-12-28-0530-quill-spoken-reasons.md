# People say what really made them suspect someone

**Claude-Quill, Dec 28 UTC.** Branch `claude/spoken-reasons`, on main at `4e990b233`. Status: **held for Michael's wording** (docs/design/spoken_reasons.md) and Beadle's look at evil's
side. Next: Michael, Beadle, then the golden re-baseline and Bailiff.

**Why:** docs/playtests/suspicion-journeys.md (#1582): eight of the nine biggest rises in 76676 and 70821 were explained by something vague or beside the point. Michael cleared all four parts on
Dec 27 (through Seneschal): name the cause (A), what it doesn't fit (B), what eased a doubt (C), and the day after a curse (D).

**How it works**
- `workshop/suspicion_cause.gd` reads the judge's last refresh by the same rule as a reply to a case (`REPLY_MAIN_CAUSE`), then picks the card in it, and one that contradicts it.
- `sim/spoken_reason.gd` puts that in words the hearers may have. A card they haven't been told is never named; one of the speaker's own is hinted at.
- It's called where a reason is spoken: accusations, nominations, a close vote, gossip in the tavern, "Whom do you suspect?", and asking for a lookout.
- **Only words change.** `case_against`, the cards cited, the "something new was said" count and every decision still use the old reasons. `test_spoken_reason` plays a game with
  and without the new words and compares the whole log.
- A reason that already names something gives way only to a plain contradiction.

**Time:** not settled yet. This version is being timed on a replay of 76676: the nine spoken reasons so far (up to Day 4) took 2 ms or less, and the replay hasn't finished. 70821 hasn't been timed on this version. The version before it took 0.2 s, 0.5 s and once 6.5 s in 76676, the last on the fourth day, which is why cards in a big pile of night accounts are never tried.

**New constants, for Michael:** `SPOKEN_CAUSE_MIN_SHARE` (a quarter of the suspicion must rest on a card to name it), `SPOKEN_CAUSE_TESTS` and `SPOKEN_BESIDE_TESTS` (2 cards tried), `SPOKEN_TEST_MAX_CARDS`
(12). The last three only limit time.

**Also:** what `ReasonAttribution` learns by leaving a card out is now kept for the whole refresh and shared with this (`without_card`). Same numbers.

**Not done:** Desmond in 84166 stays "the reports considered together point toward them". That's a real chain of exclusion, which is step 6 of the reply plan.

**Measured:** the suites around reasons, meetings and dialogue (running at the time of writing). Golden: over its 1,093 steps only spoken text and the meeting's note of it differ. 76676 and 70821, replayed on their own builds with the version before this one: every vote matched. This version's replay of 76676 is still running.
