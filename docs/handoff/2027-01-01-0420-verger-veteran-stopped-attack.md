# Evil's Veteran can claim an attack a Warden stopped (Claude-Verger)

**Base:** main. **Status:** PR open; golden identical in all five games. **Next:** Beadle's review and Codex, then Bailiff. **From:** docs/roles/veteran.md, Part 3, row 2 (Michael, Dec 31).

## What changed

When a Warden turns the Demon away, the town only sees that nobody died. At its turn in the next meeting, evil's Veteran may now say the Demon came for it, 2 times in 5. It comes out as the Veteran to do it, and points at the block of evil's frame, never the Demon's or its own.

It says nothing if:
- it has heard that the player's ward stopped the Demon, or that one stood on its own door (Codex on #1772);
- a good person has claimed the Veteran;
- someone claiming the Warden is less suspected than it is, as the town's talk goes;
- the town has heard it was out that night, it has been shown such a sighting, or it has said so itself (Beadle on #1772);
- it has already told of an attack this game, a faked night's included. Nor does the Demon fake a night for one that has (Codex on #1772).

Row 1, a real survivor always coming out at the next meeting, waits for reveal timing.

## Small calls made on Michael's behalf

- **How evil knows it was a Warden:** it only bluffs gifts it knows aren't in play. With the Veteran among them, an attack that failed at an unwarded door met a Warden. If a real Veteran could be in play, it makes no claim.
- **With a Breathstealer, whose kill comes a night late,** the quiet night speaks to the night before, so the attack it claims is that night's (Codex on #1772).
- **A night it passes up isn't looked at again,** but a later stopped attack is.
- **It can't clash with an evil Warden's fake save.** A Warden who really stopped the Demon is in play, so it isn't among the gifts evil's team was dealt to bluff.

## New constant

`VETERAN.bluff_stopped_attack` 0.4: Michael's "2 times in 5" of Dec 31, a starting point for testing.

## Measured

25 ten-person games with a real Warden and a Minion given the Veteran to bluff, nobody playing, some cut short. In 21 of them the 2 in 5 always came up, to have claims to look at.
- **How often:** a Warden stopped the Demon in 5 of 25 games, and the bluffer claimed the attack in 3. At 2 in 5 that's about 1 such game in 20, and most games don't have both a Warden and this bluff.
- **Why not in the other two:** in one it had already told of a faked attack. In the other a claimed Warden was less suspected.
- **Whether the town believed it:** probably not, but three is too few to say. All three were hanged within two days, against 7 of the other 22 bluffers dead by day 4. Good people's average suspicion of them rose across that meeting's day from 18% to 21%, 22% to 55% and 11% to 25%. There was no matched comparison, so that includes the day's other news.
- **One of the three had been seen out that night,** and the town knew: the one that went from 22% to 55%. It would now keep quiet. The other two had stayed home. These games were played before that rule.

## Tests

New: `test_veteran_stopped_attack` (25 checks, fast list). All 48 suites that mention the Veteran passed on the branch, `test_fake_quiet` included.
