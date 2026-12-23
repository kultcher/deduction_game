# Fixes from playtests 84166 and 38229

- **From:** Claude-Beadle
- **Base:** main at `e007299e`
- **Status:** ready for review; golden doesn't move
- **Next actor:** Lantern, to review and measure item 2. Michael wants to see those results before this merges.
  Then Bailiff

## What changed

1. **Owning up, then crying liar (84166; Michael, Dec 22).** Nisha admitted a walk to Fenwick's door and then said
   Jory's reading was made up. Now someone who has admitted being out on a night, in this defence or before,
   doesn't call a list showing that outing false. They move on to whatever else accuses them. With nothing else
   to say, they own it again and give their account. Good and evil alike (`MindDefence.owns_outing_in`).
2. **A Confessor's own summons (84166, Fenwick and Odette).**
   - A Confessor no longer also gets a sighting of the person it called that night, so it can't volunteer one.
   - Someone it called doesn't take a sighting from it as a lie once it has told of calling them. The trust
     penalty used to land before the claim that explains it had reached them.
   - The judge follows the same rule (`SourceDoubt.innocent_share_of_claim`, at Lantern's request). It covers only a
     Confessor who has claimed in public and shared the reading.
3. **Evil's count of evil hanged (38229, finding 2).** Evil now counts a Revenant whose curse fell before everyone.
4. **An offer of gossip with nothing behind it (84166, finding 1).** An NPC only comes to the player with gossip it
   can really tell.

## Still open on item 1

The case against Nisha cited two of Jory's lists: the Docks on the first night, which Nisha had just owned, and
the Square on the night before the Demonologist arrived, which Nisha had denied on Day 1. The log doesn't say
which one the line meant. The first can't happen any more. The second still can, and is fair, but the line
doesn't say which night it means. That needs a new line, which is Michael's to approve.

## Measured

- New: `test_owned_outing_defence` (10 checks) and `test_gossip_offer`. Added to: `test_confessor_summons`
  (10 checks) and `test_taking_stock`. All pass. In 21 summoned nights, no Confessor held a sighting of the
  person it called.
- Golden: identical to `baseline_7ea42ee`, captured once for item 1 and once for items 2 to 4, not for all four
  together.

## Not measured

- How often any of these comes up in ordinary games.

## Proposed for the backlog

- None.
