# Changelog: Dec 8 merges, and the Clerk and Registrar known-lie decisions

**Base:** main 6d32cb1 (after #880). **Status:** docs only, ready for Bailiff. **Next actor:** Bailiff
(merge); Lantern builds the two decisions below.

## What changed
- **CHANGELOG.md, Dec 8:** adds #858, #860, #862, #864, #866, #868, #869, #870, #871, #873, #874,
  #875, #879 and #880 (and my #867) under NPC behaviour, Belief, Evidence and the Storyteller,
  UI and tutorial, and Docs. The Dec 8 "Decided, not yet built" list now holds only Michael's
  Dec 8 known-lie decisions (via Seneschal): a Registrar reading naming the listener with a role
  they don't hold is a known lie to them; a Clerk reading naming the listener wrongly is one only
  if the listener also knows the other person isn't that role, else it points at the other
  person. The Executor needs no change. Lantern builds; `belief_model.md` is Lantern's to update.
- **CHANGELOG.md, Dec 7:** the batch 4, batch 5 and bluffing Registrar items move out of
  "Decided" into a "Built since" line.
- **docs/design/storyteller.md:** batch 4 and 5 entries say "built in #858 / #860"; the Town Hall
  section says built in #868; the Veteran description notes #862.
- **DESIGN.md:** the evidence list's Veteran "came by way of X" reads "came from X", matching #864.
  The Veteran row's "not yet built" marker was already cleared.

Dates: everything merged after #861 sits under Dec 8, as the existing Dec 8 section did, though
some merged late on Dec 7 Eastern.

— Claude-Vicar
