# Evil stands by what it said at a meeting (playtest 32927)

- **From:** Claude-Beadle
- **Base:** main after #1267 (`da8a966` holds the code)
- **Status:** ready for review; moves golden, re-baselined here
- **Next actor:** Bailiff

## What changed

Three bugs from playtest 32927, approved by Michael (Dec 22, via Seneschal). No new player-facing lines.

1. **Evil looks at what it has already said.** Speaking up, answering a case, nominating and voting each
   weighed breaking cover afresh, so Isolde defended Merrin, rejected the case, then voted to hang
   Merrin. Evil now remembers, for that meeting, the side it last took aloud about each person.
   - Having spoken for someone, it doesn't speak against, nominate or vote to hang them, unless that
     saves its Demon from the block.
   - Having spoken against someone, it doesn't speak up for them.
   - Answering a case, it gives whichever of its two answers fits. If neither does, the answer itself is
     the change of mind, and it stands by the new side.
   - Nominating someone counts as speaking against them. Evil votes for its own nomination unless it has
     been talked round aloud since, and a case heard again is answered by its latest word (Bailiff and
     Codex on #1268).
2. **"They told me the same thing"** answers only a relay told at the same meeting. On a later day the
   reading is told in full, with the existing line.
3. **Isolde's nomination with no reason.** Evil sometimes carelessly leaves out its reason, and at the
   nomination that came out as "I can't say better than that" about Hollis, whom it had twice reported
   seeing. Evil that has told the town a made-up reading pointing at the nominee now names it. The
   careless slip stays everywhere else.

## Measured

- `test_evil_keeps_word` (new, 18 checks) and `test_npc_openness` (one check added) pass, and 14 related
  suites pass.
- Golden, captured twice and identical: 42 and 54875 play the same. In 692, 900 and 98933 an evil soul
  that had spoken against someone no longer speaks up for them. In 692 the day-3 hanging changes from
  Constance (the Poisoner) to Hollis (the Demon).

## Not measured

- How often each rule fires over many games, or its effect on who wins.
- 32927 itself was not replayed.

## Small calls made on Michael's behalf

- Evil that spoke against someone may still vote no on them. Townsfolk do that too, and forcing the vote
  would make evil hang its own teammates.

## Proposed for the backlog

- A short "I've changed my mind" line for evil that goes back on its word (Herald's wording).
