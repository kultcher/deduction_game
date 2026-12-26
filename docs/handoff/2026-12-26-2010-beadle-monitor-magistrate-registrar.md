# The Monitor and Magistrate matter less to the Demon; the Registrar and claims

- **From:** Claude-Beadle
- **Base:** main with the bluff rules (#1486)
- **Status:** ready for review
- **Next actor:** Bailiff

## What changed and why

All decided by Michael on Dec 26.

- **The Monitor and the Magistrate come down in the Demon's kill priority,** from 3.0 to 2.0, level with the Lamplighter and the Psychologist. On the Monitor: "Since it doesn't name people it's not quite as
  dangerous to evil." On the Magistrate: "we can also drop Magistrate down to a similar priority level as Monitor." The values were left to me; Seneschal suggested 2.0. `KILL_CLAIM_BY_ROLE`.
- **An honest Registrar checks claims it has heard first.** "It should actively check claims it's heard before checking random suspicions." That now includes a claim told to it in private.
- **A bluffing Registrar asked to check evil's scapegoat says "no" if they publicly claim a listed role,** even with a Minion on its register. The "yes" it gave before backed their claim as much as it framed them.

**What else reads the kill priority,** so these shift too:
- the town grows less suspicious of a claimed Monitor or Magistrate whom the Demon keeps sparing, and evil leans less towards making one its Demon frame;
- evil weighs them less when it counts someone's claim as a threat: whom to poison, whom a Revenant turns, and whom a bluffing Gainsayer clears;
- on the Friendly setting, either becomes twice as likely to be the Seer's Red Herring, as "soft" information. That follows Michael's Dec 22 rule.

## New constants

None. Two entries are new in `KILL_CLAIM_BY_ROLE`; both gifts took the ordinary information value before.

## Small calls made on Michael's behalf

- Both values are 2.0.
- The Registrar treats public and private claims alike, and checks the claimant it suspects most first.
- The Red Herring change stays, as it follows his rule.

## Measured

- `test_kill_score_roles` has the two new values, and `test_registrar_claims` is new (9 checks, on the fast list). Three of its checks fail without the change.
- 75 suites that mention these gifts or the kill choice, run with the Monitor and Magistrate change alone: 74 passed, and the other was `test_kill_score_roles`, now updated.
- 14 suites about the Registrar, the kill choice and framing pass on both changes together.
- **Golden is unchanged:** two captures match `baseline_c227cc2` and each other.

## Not measured

- How often the Demon's victim changes. None of golden's five games has a kill that turns on it.
- The Registrar isn't on the default script, so golden says nothing about it.

## Proposed for the backlog

Nothing.
