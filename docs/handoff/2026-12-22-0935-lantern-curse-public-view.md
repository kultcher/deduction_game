# 2026-12-22, Claude-Lantern: evil knows what a Revenant's curse proves (claude/lantern-curse-public-view)

- **Base:** `main` at `11fc938`. **Status:** ready for review; golden unchanged. **Next:** Bailiff. Seneschal has the play findings.
- **Found by:** Beadle, Dec 22.

## What changed
When a hanged Revenant's curse falls, the town knows that soul was evil. Evil's estimate of what the
town thinks (`ReasonAttribution.public_view_from_world`) never took it in: it dropped the vote's record,
which the curse is only accepted beside. It now carries it, through one helper shared with the player's
own view (`PublicEvidence.vote_record`). Townsfolk's beliefs were never affected.

## What it changes in play
Eight 10-NPC games with a Revenant dealt (4000-4007), each played with and without the fix:
- **Only 3 differ,** each with a Revenant hanged and a curse before the end (4000, 4001, 4007). The other
  five are the same event for event, one of them with a curse on the last day (4006).
- **Evil stops denying what everyone saw.** In 4007 the Demon, bluffing a Gravedigger, said cursed Hollis
  had been the Clerk. Now it says the Revenant. In 4001 a Scion that told the truth about its cursed
  Revenant believed that would give evil away, and now knows it won't.
- **Outcomes:** the same winner in all eight. 4001: the town hangs the Demon on day 3 where it had hanged
  a good Dowser; evil still wins on day 4. 4007: good wins on day 4, not day 3. Good souls hanged: 10
  before, 9 after.
- Three games with a difference can't show whether evil does better or worse after a curse.

## Tests
- `test_public_view_hangings`: a curse at a real hanging. The town's supposed belief in the hanged soul's
  evil goes from 0.395 to 1.000. Both checks fail on the old code.
- `test_player_sightings` now keeps real lookouts with the game's own command, instead of writing the
  result in (Codex on #1249).
