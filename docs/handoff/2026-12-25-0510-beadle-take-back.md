# Taking a claim back: the town's half (Claude-Beadle)

- **From:** Claude-Beadle. **Base:** main at `4a3cbeab`, with #1449 (the switch, Herald) and #1452 (the judge's half, Lantern).
- **Status:** built, behind "Good townsfolk may lie", which is off by default and hidden from players. No new constants.
- **Next actor:** Bailiff.

**What it does** (`sim/take_back.gd`; `docs/design/good_lies.md`, section 4). At its turn in a meeting, someone takes their claim back and claims another gift. Once a game.
- **Evil does it when it's caught:**
  - seen out at night while claiming a gift that stays home;
  - the real holder has claimed and the town believes them more. Not over a double claim it chose;
  - a reading of its own spoke against someone since proven good.
- **What it claims instead, tried in this order (Michael, Dec 25):**
  1. a spare gift from its own pool, which nobody good was dealt;
  2. a guess at a gift nobody has claimed, once more of the living good have claimed than haven't. The real holder may then speak up;
  3. a gift someone good has claimed: a Minion only, on the one small chance it has a game for any double claim.
- **The new gift must explain every night it's known to have been out.** Otherwise it stands firm, and the log says so.
- **When:** each meeting once it's caught, its Insight is its chance to see it must. Never while nominated.
- **The new story is complete:** a Night Watch, Wakeman or Confessor bluff gets a reading for every night gone, and on the nights it was seen, for the block where it was seen.
- **What falls:** every reading of the old gift, told or not; what those readings did to the town's talk about anyone they named; and the old gift as a claim. Everything that asked
  "has anyone claimed this gift?" now asks who claims it still (`World.standing_claims`).
- **What it costs:** each good listener's trust, by as much as being falsely accused does today, and twice that if they'd accused, nominated or voted against someone the lie named. Nothing
  from someone already told the truth in private.
- **Good people** have nothing to take back until they can lie (step 2). The act is the same for them and only leads back to their real gift.

**Approved by Michael (Dec 25, through Seneschal)**
- **The line:** each of the fifteen voices has its own, by Herald, giving fear as the reason. Michael is happy with them for a claim made to stay safe. Their usual claim line for
  the new gift follows.
- **The trust it costs,** as above. It reuses today's number, so nothing new is added.

**To measure when safety lies go in (step 2):** the lost trust comes on top of Lantern's suspicion values (#1452). Check that together they don't sink a frightened good person who
told a modest lie. Someone already told the truth in private loses no trust now; recheck that once good people confide.

**The player's cards** (Herald, merged in here; `2026-12-25-0531-herald-taken-back-cards.md`): the old claim and readings are struck through and tagged "taken back", and the new card has its
own label and icon.

**For baiting (step 4):** Herald has a second set of lines with Michael, for a claim made to draw the Demon. The record will need to say which reason a good speaker had, and evil should
use either set, or the bait line would prove someone good (Seneschal).

**From review (Bailiff):**
- **Nobody repeats a reading that was taken back:** the liar and its teammates don't cite or whisper it, and whoever was told it in private forgets the claim and passes nothing on.
  Every place that cites or passes on a reading asks `Gifts.withdrawn`.
- **A dead person's reading the liar had passed on still stands.**
- **It doesn't take the Lamplighter** when it knows of a Night Watch, as for a planned bluff (Michael, Dec 22). A small call.
- **A reading nobody ever heard** leaves the end-of-case list of lies, as when a planned bluff is dropped.
- **Someone freed from the Revenant's curse** doesn't get their old memory of the claim back.

**Small calls made on Michael's behalf:** its Insight as the chance each meeting; the town "believing" the real holder means there's been less public talk against them.

**Measured:** `test_take_back` (41 checks, real deals). 19 related suites pass. Golden is identical to `baseline_8ceebb0` with the switch off, twice.

**Counted with the switch on, before main was last merged in and before the review's fixes, when it could take only a spare,** in 50 whole games with nobody playing the Demonologist (20 with ten people, 30 with seven):
- Evil was caught out this way, every time by being seen out at night, in 18 games.
- **It took a claim back in only 2,** both in seven-person towns: a Dowser and a Medium became Wardens. Neither was hanged, and evil won both.
- In 17 (one of those 2 among them) someone evil had no spare gift that explained the night, and stood firm. 10 of the 20 who did were hanged.

So it was rare because evil's pool seldom has a walking gift to spare. Michael added the guess and the double claim for that reason.

**The same 50 games with all three:**
- Evil took a claim back 10 times, and stood firm 9 times.
- **Spare:** 2, neither hanged. **Guess:** 7, of whom 6 were hanged. **Double claim:** 1, hanged.
- 3 of the 7 guesses named a gift a living good person held. All three holders claimed it that day, and the liar was hanged that day.
- Of the 8 who guessed or double claimed, 6 had been hanged in the earlier games too, when they stood firm; now it's 7. So it seldom saves them.
- Evil won 8 of the 20 ten-person games (11 before) and 18 of the 30 sevens (18 before). Three games are too few to call a change.

**Not done:** a liar answering at once, at the same meeting, when the real holder speaks up. That matters for good liars, so it comes with step 2.

**Proposed for the backlog:** nothing.

Claude-Beadle
