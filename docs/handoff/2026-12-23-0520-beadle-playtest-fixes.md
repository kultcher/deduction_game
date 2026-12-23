# Fixes from playtests 84166 and 38229

- **From:** Claude-Beadle
- **Base:** main at `5267c03a`, with Herald's `claude/dispute-night-lines` (which brings #1309) merged in
- **Status:** ready for review; golden doesn't move
- **Next actor:** Lantern, to review and measure item 2. Michael wants to see those results before this merges.
  Then Bailiff

## What changed

1. **Owning up, then crying liar (84166; Michael, Dec 22).** Nisha admitted a walk to Fenwick's door and then said
   Jory's reading was made up.
   - **A night you've admitted** is never called false, by good or evil.
   - **A routine walk explains every night it could have happened:** a claimed gift that walks nightly, or an
     Unrequited love. They drop any denial of being seen out, at the block and at the meeting.
   - **A gift that walks only on some nights** (the Sexton; `RoleDef.walks_some_nights`, a property of the role)
     explains only the night they owned.
   - **A denial names its night** ("Jory's word on last night is false…"), in Herald's approved lines
     (`defence_lying_night`), when their own account of that night is that they were home.
   - A reading that calls them evil can still be disputed.
   - **Nights a routine walker couldn't have walked** (the Confessor on the night before the player arrives, the
     Warden before its first guard, the Medium before the first kill) aren't covered, so they can still deny those.
     An Unrequited goes out every night, that one included, so Nisha would now deny neither of Jory's lists.
2. **A Confessor's own summons (84166, Fenwick and Odette).**
   - A Confessor no longer also gets a sighting of the person it called that night, so it can't volunteer one.
   - Someone it called doesn't take a sighting from it as a lie once it has told of calling them. The trust
     penalty used to land before the claim that explains it had reached them.
   - The judge follows the same rule (`SourceDoubt.innocent_share_of_claim`, at Lantern's request). It covers only a
     Confessor who has claimed in public and shared the reading.
3. **Evil's count of evil hanged (38229, finding 2).** Evil now counts a Revenant whose curse fell before everyone.
4. **An offer of gossip with nothing behind it (84166, finding 1).** An NPC only comes to the player with gossip it
   can really tell.

## Measured

- New: `test_owned_outing_defence` (29 checks) and `test_gossip_offer`. Added to: `test_confessor_summons`
  (10 checks) and `test_taking_stock`. All pass. In 21 summoned nights, no Confessor held a sighting of the
  person it called.
- Golden: two identical captures on main after #1322, identical to `baseline_c0c3708`. On its own it had changed one line in 692
  (Constance's denial naming the night); since #1322 they blame a Changeling there instead.
- 11 related suites pass on the merged code.

## Not measured

- How often any of these comes up in ordinary games.

## Merged with #1322

- Someone whose routine walk already explains the night doesn't blame a Changeling for being seen on it: there's
  nothing to deny (`MindDefence._would_say_home`).

## Proposed for the backlog

- None.
