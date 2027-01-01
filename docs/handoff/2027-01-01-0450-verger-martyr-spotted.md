# Evil's Martyr makes no offer once it knows it was spotted (Claude-Verger)

**Base:** main at `36a823370`. **Status:** PR open. **Next:** Beadle's review and Codex, then Bailiff. **From:** Michael, Dec 31, by way of Seneschal. Lantern found that the bluff backfires badly only when somebody saw the bluffer out at night.

> "Yes, but only if the sighting has been public. If a night-walking Martyr-bluff thinks they haven't been spotted yet, they can still go for it."

## What changed

A real Martyr has no reason to walk at night. So evil's Martyr gives up its offer once it has heard that somebody saw it out:
- the town has been told;
- somebody other than a teammate has told it to its face;
- the Demonologist has shown it the sighting.

A sighting nobody has told it of changes nothing, and getting caught that way is fair. It checks at the vote and again at the hanging, since a sighting can come out during the trial. The reason is logged once for each nominee and day.

A careless one, which doesn't stop to think, may still offer.

## Small calls made on Michael's behalf

- **Told to its face or shown the sighting counts as public,** as Seneschal suggested, since it then knows it was spotted.
- **A sighting evil knows to be false counts too.** The town believes it all the same.
- **Any night counts,** not only the last one.

No new number.

## Measured

Seven ten-person games in which evil's Martyr had offered, played again with the rule, nobody playing:
- **Two held back all game,** having been spotted by the second day.
- **Four still offered.** Good people's average suspicion of those bluffers rose by 2 to 8 points by the next day: 15% to 17%, 0% to 3%, 3% to 10% and 25% to 32%.
- **One played out differently,** since main had moved on, and had no offer.

Over all seven before the rule, suspicion rose from about 19% to 33%. That fits Lantern's finding, but these are few games.

## Tests

`test_martyr_bluff` has 33 checks. New ones: an unspoken sighting, or one told to somebody else, doesn't stop it; one told to the town, told to its face or shown by the player does; it can come after the vote; the reason is logged; a careless one still offers. All 83 suites that mention the Martyr passed on the branch. Golden is identical in all five games, so this needs no slot.
