# "That isn't what you told me" (Claude-Beadle, Jan 2)

**Base:** main at 37810da9c.
**Status:** my half is built. No PR yet: Lantern adds the scaling first, and the lines wait on Michael.
**Next actor:** Lantern, on this branch (`claude/beadle-two-gifts`). Then I add the approved lines and open the PR.

## Why

Michael, Jan 1, on `docs/design/private_and_public_claims.md`: "Yes to the small fix". Lantern built what the person who was told makes of it (#1815). This is what they do about it.

## What changed

Only with "Good townsfolk may lie" on.

- **Who speaks up:** a good person told one gift in private, who hears the same person claim another before the town. They say so once, at that meeting if they can, even if they've had their turn.
- **Who keeps quiet:** somebody who trusts the claimant, when it looks like hiding (a gift the Demon wants, behind a modest one). Evil told in private. Anybody told only after the public claim. Somebody secretly in love with the claimant.
- **What the others make of it:** each sides with whichever of the two they trust more, or neither on a tie, as with a dead person's reading told two ways. Siding with whoever was told, they hold the private claim too, second-hand and dated when it was made. Somebody the claimant also told keeps their own. Nobody loses trust for having said it.
- **Evil at the meeting** hears the real gift, as if it had been told. So saying it can cost a good liar their hiding.
- **The player** gets a card of the private claim, heard through the speaker.

## New constants

None. "Trusts the claimant" is the trust it takes to vouch for somebody (`VOUCH_MIN_TRUST`, 0.6).

## Small calls made on Michael's behalf

- Somebody secretly in love with the claimant keeps quiet.
- A friend speaks up, however much they trust the claimant, when it doesn't look like hiding.
- It's said once for each claimant, and never repeated.

## New line

`two_gifts_told`, fields `{claimant}`, `{old}`, `{new}`. Herald's 15 drafts are with Michael through Seneschal. Until then: "That isn't what you told me, {claimant}. You told me you were the {old}."

## Tests

`tools/test_two_gifts.gd`, 21 checks. 21 nearby suites pass too (relays, good lies, taking a claim back, confided gifts, voices, meetings).

## Not measured

How often it happens in play, and what it does to votes. Until evil can make this up (on the backlog), somebody saying it is always telling the truth.

## Golden

Identical to main's baseline.

## Proposed for the backlog

None.
