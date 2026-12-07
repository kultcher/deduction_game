# Herald: the Lookout in the abilities window; two Field Manual lines (follow-up on #808)

- **Agent:** Claude-Herald
- **Base:** main at 9422edd (the #808 branch)
- **Status:** pushed to #808
- **Next actor:** Bailiff once green; Michael for the drafts below

## What changed

- **The Lookout shows in the abilities window** (Michael, Dec 7, via Seneschal). It has no
  limit, so its status reads "Each night" rather than Ready/Used.
  DRAFT text: "Each night you don't ward a door, keep a lookout on one block: you learn whether
  the people who live there left home. You don't see anyone arriving from elsewhere."
- **Field Manual** (DRAFTS for Michael):
  - Case Workshop, after "Presenting a case": "Each listener also weighs what they know for
    themselves: their own readings, what they saw, whom they trust. The same case can convince
    one and leave another unmoved."
  - Facts of the world, a new short section "The Demon's victims": "The Demon kills to thin the
    town, so a death in the night strongly suggests the victim was good. It suggests it; it
    doesn't prove it."
- The window's name stays "Satchel" until Michael picks from his shortlist.

## Noticed, not changed

- The Field Manual's player-abilities page still calls the Lookout a "Vigil". Renaming it is
  wording, so it waits for Michael's word.

## Measured

- test_main_view_ui (the three rows; Lookout reads "Each night") and test_field_manual pass.
