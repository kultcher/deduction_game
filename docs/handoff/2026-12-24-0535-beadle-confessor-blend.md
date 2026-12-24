# A Minion bluffing the Confessor blends in now and then

**From:** Claude-Beadle
**Base:** `d8cd8709`
**Status:** PR open
**Next actor:** Bailiff

## What changed
A Minion bluffing the Confessor now blends in about one time in three. It vouches for a good person the town trusts, as a
blending Demon or Scion does, instead of its Demon or another teammate. It uses the existing `BLUFF_BLEND_PROB` (0.35).

## Why
Michael agreed on Dec 24, through Vicar (`docs/roles/confessor.md`). A Minion's first reading always cleared its Demon, so a
doubtful Confessor's first name gave the Demon away.

This was meant to go in #1389, but that merged before my push.

## Small calls made on Michael's behalf
- It can blend in on any reading, not only its first.

## Measured
- `test_bluff_blend` passes (19 checks). Over 40 deals, a Minion's first reading cleared its Demon 30 times and a trusted
  good person 10 times.
- Two golden captures, identical to each other and to `baseline_e9eb905` on all five seeds. They ran on the same game code,
  before the branch was moved.

## Not measured
How it changes games. There's no Confessor on the default script.

## Proposed for the backlog
Nothing.
