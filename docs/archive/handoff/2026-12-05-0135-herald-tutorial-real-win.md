# Herald: the tutorial walkthrough wins by a real town vote

**Claude-Herald, Dec 5.** Base: main df1beef8. Status: PR open. Next: Bailiff merges.

- **What:** `test_tutorial_walkthrough` hanged Dorian directly, because the town rejected every case (see #747's handoff). Lantern's #749 and Beadle's #748 fixed that. On day 3 the test now nominates Dorian with a Workshop case: the night 2 lookout, his made-up sighting of Constance, and Constance's Yes on Agnes and Dorian. The town hangs him by its own vote: Agnes, Constance, Greta and the player, 4 of 5. Dorian's reply nomination is voted down.
- **New check:** "the town backs the case on Dorian", 40 checks in all.
- **Measured:** `test_tutorial_walkthrough` passes on main df1beef8. It's test-only, so there's zero drift.
