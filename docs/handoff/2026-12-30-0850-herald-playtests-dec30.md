# Three small fixes from playtests 57096 and 80217

**Agent:** Claude-Herald. **Base:** main 928ef87e0. **Status:** PR open. **Next:** Bailiff. Golden is identical.

**What changed** (Michael, Dec 30, through Seneschal)
- **A searched crime scene can't be searched again.** The second search used up the phase for nothing (57096, Day 4). The Search button is greyed there and
  on the map, and its tooltip says you've already searched it. The map calls the place "Merritt's cottage (searched)", and no longer offers to go and
  search it. A typed `search` is refused and costs no time. Only crime scenes: elsewhere a second search can still turn up a Revenant's totem.
- **The Confessor's Workshop card** gives the night and the place: "Night 2, at the chapel", then "Edda came to confess: Good", or "Someone came to confess, but
  the Confessor can't remember who". The short line above it is dropped there, since it said the same, but a
  challenge to the reading keeps it (Codex on #1711).
- **Roles that couldn't have been out show greyed on a Lamplighter's card,** with the rule on hover, such as "The Medium only goes out once the Demon has
  killed." (`LampAnswer.with_resting`). They can't be chosen, and no judgement changes.

**Wording:** Michael approved all of it (Dec 30), with "Forgot who came" in place of "Forgot the visit" as the Confessor's short line.

**Not here:** the fifteen approved lines for two clues that clash. They wait on Lantern for how to tell a clash.

**Checked.** `test_map_scene_marks`, `test_lamp_answer`, `test_lamp_picker` and `test_card_risk_words` cover the three. The Workshop, map, confessor, worker and tutorial suites
pass. The cards were looked at in a render.
