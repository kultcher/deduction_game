# The Clerk's pair: a lead for the Demon, and a careful Clerk tells the pair first (Claude-Beadle)

- **Base:** `main` at `6cf23cac`.
- **Status:** ready for review; Michael approved the three values (Dec 29). Golden moves: `baseline_1f099d4`.
- **Next actor:** Bailiff.

## Why

Michael's two rows for the Clerk (Dec 26; `docs/roles/clerk.md`, Part 3): "Once the Demon has heard a Clerk's pair, each of the two who could be a gift it wants dead is worth a bit more to it", and "A cautious or sharp Clerk holds back in public when the
role named is one that hides, and speaks to the pair first. A careless one tells the town."

## What changed

- **The Demon's lead.** Once evil has heard the reading, each of the two who could hold the named gift is worth a quarter of what claiming that gift would be, or half once the other is ruled out. It stops when a good person claims the gift or the Clerk takes
  the reading back.
- **A careful Clerk.** One with more than middling Privacy or Insight, whose reading names a gift that hides, is slower to tell the town while either of the pair hasn't been told. It's likelier to fall into talk with them, and tells them when it does.

## New constants (approved by Michael, Dec 29)

| Constant | Value | Effect |
|---|---|---|
| `Evil.KILL_CLERK_PAIR_SHARE` | 0.5 | How much each of the pair is worth to the Demon, as a share of claiming the gift; half of it while either could be the one |
| `Roles.CLERK.pair_first_claim` | 1.6 | How much slower the most careful Clerk is to tell the town |
| `Roles.CLERK.pair_first_talk` | 2.0 | How much likelier it is to fall into talk with its pair |

## Small calls made on Michael's behalf

- "A role that hides" is a gift that protects, or one that learns something every night.
- "Cautious or sharp" is above the middle on Privacy or Insight, and more so the further above.
- The holding back stops once those of the pair still alive have been told, the gift is claimed, or four or fewer are left.
- An evil Clerk is slowed the same way, so its timing gives nothing away.

## Measured

47 ten-person games with nobody playing the Demonologist (30 careful Clerks, 17 careless), each naming a gift that hides, to the third day's meeting.
- **Told the town on day 1:** 4 careful Clerks of 30, against 13 before. Careless ones: 13 of 17, as before.
- **Told one of the pair in private:** 12 careful Clerks, against 8.
- **The named gift's real holder killed:** 8 of 30, as before.
- **The lead** came up on 14 nights of 94, in 10 games. The Demon's first choice on those nights was one of the pair 7 times, against 4 without it, and 9 at double strength.
- **Golden:** two of the five games change. In 900 the Demon spares the Dowser for the Psychologist, and good wins on day 3. In 98933 a careful Clerk holds its reading back, and nobody is hanged on days 2 or 3. `docs/golden_baseline.md` has each in full.

## Tests

- `test_clerk_pair` (17 checks) is new; 5 of them fail with the values at zero.
- `test_coroner_judge`: a Coroner's list is measured against one that says nothing of the Poisoner, as a list alone explains a Coroner's night out.
- `test_influence_cases` searches further for its setup.
- `test_agency_s2_days`: three towns that cover every late day and the comparison (100029, 100056, 100058). The one Lantern had found stopped fitting, and the suite searched on past CI's limit on a slow machine. Its checks are as they were.
- `test_cite_what_moved` (Lantern's change): a reason taken together is worth what its own card did, as the game ranks it, not what a clue already given above it did. The Clerk turned up the first such case, in 100000.
- `test_own_night_knowledge`: an evil Medium's invented sighting of the listener is now built at a real deal's meeting (`FixtureSeeds.told_relay`). Searched for as it happened,
  it no longer came up in 60 seeds, as the Demon chooses some victims differently. It was the one suite failing in the complete run on `538a3f205` (52593684216), golden aside.

## After review (Codex on #1692)

- **A pair heard with no name attached counts too.** When somebody passes a Clerk's reading on in private and hides whose it was, the Demon still knows both names and the gift, so it gets the same lead. It had been ignored.
- **It must have heard that very reading,** not just any reading from that Clerk.
- Golden is identical with this in. `test_clerk_pair` has checks for both.

## Not measured

Who wins, and games the player leads.

## Proposed for the backlog

Nothing.
