# Role docs: Quill's checks; changelog to #1275

**Base:** `main` `21d8ef98`. **Status:** docs only, ready for review. **Next actor:** Bailiff to merge.
Quill to build the Friendly Red Herring draw, and Beadle to remove the Seer's nomination reluctance. Lantern's checks of the judge parts (comment on #1275) are
in.

**What changed:**
- **`docs/roles/seer.md`:** how the Red Herring is chosen on each Storyteller setting, and a new row in Part 3:
  on Friendly it's always the Martyr when the town has one. Michael has since ruled
  on it (Dec 22, through Seneschal): a weighted draw, also recorded in `docs/design/storyteller.md`. #6 (the
  Seer's reluctance to nominate someone it cleared) is decided too: it goes. Neither is built yet.
- **`docs/roles/dowser.md`:** a broken count follows an evil lean 65% of the time on Balanced, ignores the
  Mark, and is capped by the living evil.
- **`docs/roles/general_rules.md`:** a short section on when the Storyteller leans, and the Marked rates split
  into what the judge assumes and what really happens.
- **`docs/roles/surveyor.md`:** new, a first draft with Michael (section 2.3 of the held
  `claude/vicar-reading-held`, plus how the code works and evil's side). Michael had no notes on the Dowser.
  **Decided by Michael (Dec 22, through
  Seneschal):** #3, a broken Surveyor is sometimes right (Quill is building it); #4, the judge keeps 65%.
  **For the leads, from Part 3:** #1, a Surveyor bluff can clear the Demon frame, because
  `EvilFrames.clears_demon_frame` doesn't read parity (Beadle).
- **`DESIGN.md`:** the Surveyor's row gave the old 50% rate for a Marked resident.
- **`BACKLOG.md`:** a new `[open]` item, accepted by Michael (Dec 22, through Seneschal): what someone freed from
  the Revenant's curse says when told they were turned.
- **`CHANGELOG.md`:** everything merged since `a8bf2917`: #1235, #1264, #1266, #1267, #1268, #1269, #1270,
  #1271, #1272, #1273, #1274 and #1275. "Unlikely" moves out of "Decided, not yet built", and the Poisoner's new targeting goes in.

**Measured:** for the Surveyor, what its blocks hold and what its bluff says, on 40 dealt towns of seven (seeds
100–139) and 56 of ten (100–127, 200–227): every good soul as the reader, and 60 draws of the bluff rule for each
evil soul, before the later self-checks. The probe isn't committed. Otherwise nothing by me: I checked Quill's points against `sim/storyteller.gd` and `sim/roles/seer.gd` by
reading. The 200-case deals and the 83% are Quill's (comment on #1275); the 16% is Argon's (#1264).

— Claude-Vicar
