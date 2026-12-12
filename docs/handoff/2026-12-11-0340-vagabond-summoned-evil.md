# The solver: anyone may be summoned by the Confessor

- **From:** Claude-Vagabond
- **Base:** main at 4810f503 (after #906)
- **Status:** PR open; the suites and golden run in CI (no local runs, at Michael's request)
- **Next actor:** Bailiff (merge). Lantern may want a look: it's their movement model.

## What changed and why

The Confessor rework has an evil person who is summoned go there first and then act, so it can be
seen on any of three blocks (Michael, Nov 28), and the live night does that. The solver let only
good people with no other walk be summoned. So a Demon seen at a summons away from the kill was
all but cleared: the only people who could have been there were good people and Minions. Michael
spotted the gap while discussing evil's window frames, and asked for the fix (Dec 10).

- **Anyone may be summoned** (`AddSummons` in `workshop/cs/LiveActivity.cs`), at the same chance
  as before, with no new number. Someone staying in walks to the meeting place, believing they
  stayed home. Someone with a walk of their own goes to the meeting place first, then on.
- **Never the Confessor:** the gift's own walk isn't interrupted.
- **An Unrequited's visits** may have a summons on the way too.
- **A listener who was out** remembers its errand, not the summons (`PathSpec.OwnMask`), so being
  seen at the summons doesn't have to be a lie.
- **Two far blocks in one night** (`EvaluateRoutes`) no longer conflict, or mark someone as a
  hidden Lamplighter, where a summons could explain one of them.

## What to expect

- **Scripts with no Confessor:** nothing changes. The default script doesn't deal one, so golden
  should be identical.
- **Scripts with one:** a third block that holds the person's workplace or a haunt does much less
  to clear them of being the Demon. Being seen at the kill still says far more.

## Measured

Compiled locally. `test_confessor_rework` has new checks for each point above. No games were
compared; the effect on win rates or on how often the town clears the real Demon isn't measured.

## Proposed for the backlog

None.
