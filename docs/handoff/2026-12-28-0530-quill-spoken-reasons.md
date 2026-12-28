# People say what really made them suspect someone

**Claude-Quill, Dec 28 UTC.** Branch `claude/spoken-reasons`, with main at `26e46aae0` merged in. Status: words approved, evil's side passed by Beadle. **Golden isn't re-baselined yet**: its turn comes after #1570 and #1579 (Bailiff). Next: Codex, then the captures, then Bailiff.

**Why:** docs/playtests/suspicion-journeys.md (#1582): eight of the nine biggest rises in 76676 and 70821 were explained by something vague or beside the point. Michael cleared all four parts on
Dec 27 (through Seneschal): name the cause (A), what it doesn't fit (B), what eased a doubt (C), and the day after a curse (D).

**How it works**
- `workshop/suspicion_cause.gd` reads the judge's last refresh by the same rule as a reply to a case (`REPLY_MAIN_CAUSE`), then picks the card in it, and one that contradicts it.
- `sim/spoken_reason.gd` puts that in words the hearers may have. A card they haven't been told is never named; one of the speaker's own is hinted at.
- It's called where a reason is spoken: accusations, nominations, a close vote, gossip in the tavern, "Whom do you suspect?", and asking for a lookout.
- **Only words change.** `case_against`, the cards cited, the "something new was said" count and every decision still use the old reasons. `test_spoken_reason` plays a game with
  and without the new words and compares the whole log.
- A reason that already names something gives way only to a plain contradiction.

**Time:** in 76676 and 70821, replayed to the end, the slowest spoken reasons took 3 ms and 0.23 s (12 and 8 of them). An earlier version took 6.5 s once, on the fourth day, which is why cards in a big pile of night accounts are never tried. Measured before Beadle's fixes, which don't change how a cause is found.

**Evil's side (Beadle's review, Dec 28):**
- A reason someone carelessly leaves out stays left out. It was being filled back in for good people only, so a blank pointed at evil.
- Evil with no lie to tell gives its good self's reason, and leaves it out as often as anyone. It already did when accusing; now also when nominating, when asked whom it suspects, and when asking for a lookout. That draw is off the game's own dice.
- Asked for a lookout, evil never leaves a reason out by carelessness, since nobody good does there.
- "Edda walks the lamps past it every night" is no longer said of a Lamplighter who's dead or has taken the claim back.
- Evil may bluff "but I've cause to doubt it" about a quiet night (Michael, Dec 28: "Let evil bluff it") when the gift it's bluffing would have walked past that house: Lamplighter, or a Night Watch, Wakeman or Medium with a made-up report for that night. Asked about the night, a Night Watch or Wakeman answers from that same report. Never its real walk, so a bluffed Warden or Confessor doesn't count: the game puts their night on the block evil was really on. Nobody, good or evil, says they walked past on a night they've said they were home, hinted or outright (Codex on #1591).

- "And later owned they'd been out" will be said of evil more often than of good people. Beadle asked everyone who'd been out in ten-person towns on Day 2, then showed them a case that proved
  it: 14 of 24 evil had said they were home, and all 14 owned up; 3 of 20 good people had, and all 3 did. Both sides can say it. It repeats what the hearers have been told, so the clue is the lie, not the words.
- **Left for later:** evil could borrow a reason that contradicts its own earlier made-up sighting of that person, or its word that they stayed in. In eight 10-person bot games evil gave 11 reasons
  of its good self's, and none was about someone it had made such a claim about. Beadle's rule if it ever comes up: skip it, and use the older reason before leaving a blank.
- **Merging with Beadle's `claude/beadle-my-reasons`:** both change `Mind.answer_opinion`. Keep both parts; evil that holds back isn't given a borrowed reason.

**Wording:** Michael approved the first fifteen clauses, the four constants, and then a sixteenth clause ("and later owned they'd been out"), on Dec 28 (through Seneschal).

**New constants:** `SPOKEN_CAUSE_MIN_SHARE` (a quarter of the suspicion must rest on a card to name it), `SPOKEN_CAUSE_TESTS` and `SPOKEN_BESIDE_TESTS` (2 cards tried), `SPOKEN_TEST_MAX_CARDS`
(12). The last three only limit time.

**Also:** what `ReasonAttribution` learns by leaving a card out is now kept for the whole refresh and shared with this (`without_card`). Same numbers.

**Not done:** Desmond in 84166 stays "the reports considered together point toward them". That's a real chain of exclusion, which is step 6 of the reply plan.

**Measured:** 41 suites around reasons, meetings, dialogue, lookouts and evil's play pass (40 before merging #1571; `test_spoken_reason` again, and `test_every_past`, after). Golden, against `baseline_110c5c9`: over its 1,093 steps, four spoken lines differ, and the meeting's note of the words. 76676 and 70821, replayed on their own builds with and without the change: every vote matches the log, and everyone's beliefs, trust and the dice are the same after every step, but for five steps in 76676 where evil Finnegan's good self has its list of reasons worked out a little sooner (looked at closely at the first).
