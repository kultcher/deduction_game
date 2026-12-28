# Evil caught out at night thinks of a bluff that explains it

- **From:** Claude-Beadle
- **Base:** main at 1b4fab1a
- **Status:** open, ready for review
- **Next actor:** Claude-Bailiff

## What changed and why

In playtest 70821 Kiran, the Demon, was shown a sighting of its own night out. It refused to say where it had been, then hinted at the Magistrate, a gift that stays home, and claimed it before the town that evening. Michael
approved this fix and both recommendations with it (Dec 27).

Evil that has been caught out at night, has claimed nothing, and bluffs a gift that stays home now thinks of a **spare walking gift that would explain the night**, at two more moments:

- **Asked about its gift in private.** The chances are the ones it already had when pressed twice about a night: the Demon and a Scion 3 in 10, other Minions 6 in 10. It weighs this once a day. If it doesn't switch, it refuses,
  and neither hints at the stay-home gift nor names it.
- **About to claim before the town**, in its turn, called on, or pressed at the podium. Its Insight is the chance, as when it takes a claim back. If it doesn't switch, it **claims the stay-home gift anyway**, so a dull liar can
  still be caught this way.

**"Caught out"** is: shown a sighting of it, a watch's report of it, or a case built on one; it has owned the night; or the town has been told of a sighting. It must really have been out that night. The gift has to explain every
such night. One that has already explained itself with an Unrequited's love isn't affected.

**What rules a switch out:** a gift named or hinted at to anyone, a made-up reading told, or "I was home" said to the town. "I was home" said to one or two people doesn't.

`sim/caught_out.gd`. No new constants: `PRESSED_AGAIN_BACKUP_CAREFUL` and `_MINION` are unchanged. The bluffs evil is dealt are unchanged. No new lines.

## After the stand-in review (Bailiff, Dec 27)

- **It never takes the Lamplighter once it knows of a Night Watch,** which it could have dropped a moment before (Michael, Dec 22), nor any walking gift after telling a sighting from its own window. The older switch, pressed
  twice, follows the same two rules now.
- **Guessing its gift right no longer gives it away.** "Are you the Archivist?" used to get a refusal and a card when right, and a plain brush-off when wrong. Now both get the brush-off, whether or not it takes another gift.
  Asked who holds that gift, it doesn't own up either.
- **"I was home", said to the town, still binds it** after it owns the night in private.
- **A case put to the town counts as being shown its cards,** by the player's nomination too, for anyone evil a card has out at night.
- **A Minion that chose a double claim keeps it** when asked in private too.

## Small calls made on Michael's behalf

- **A hint now also rules out the older switch** (pressed twice about the same night). A hint used not to count there.
- **An answer it has promised** ("I'll tell you if you keep it quiet") and a reading it comes to you with are given as before.
- **While it's keeping quiet it doesn't offer a deal** for its gift ("put your ward on my door and I'll tell you"), since the gift it would then name is the one that doesn't fit.
- **"I was home", said to the town, now stays on its record as said to the town** when it repeats it in private. The private answer used to overwrite it.

## Measured

- **70821 itself,** replayed on its own build to the moment on day 3 when Kiran was shown the sighting. (The replay departs from the log at one earlier entry, seq 484, and reaches the same talk.) Asked about its gift, Kiran now either
  hints at the Lamplighter, its one spare that fits ("My gift does its work in the dark hours"), 3 times in 10, or refuses. It no longer hints at the Magistrate. At that evening's meeting its Insight (0.67) would then give it a
  two in three chance to claim the Lamplighter; otherwise it claims the Magistrate as it did.
- **How often:** in 40 seven-person games with the bot player it came up once: someone about to claim before the town kept to their Dowser bluff. Every game ended as it does on main. The bot seldom shows someone a sighting and then asks about their gift. So this is for a player who posts
  lookouts, and how often it comes up there isn't known.
- **Golden** is identical to `baseline_f261ae6` on all five seeds, before the review's fixes and after them. The bot games and the 70821 replay weren't run again after them.
- **Suites:** the 54 that touch pressing, the podium, gift answers, claims or bluffs pass, `test_caught_out_bluff` (15 checks then, 24 now, new) among them. `test_relay_contest`, `test_unrequited_withhold` and `test_agency_s*` weren't run. The new suite takes over a minute here, so it isn't on
  CI's fast list.

**Something Seneschal's brief asked for that needed nothing:** if it has said it "didn't see a soul", its made-up reports for that night should agree. The switch makes up no report for a night already past, so there's nothing to clash.

## Not measured

Win rates.

## Proposed for the backlog

Nothing.
