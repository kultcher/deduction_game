# The scorched sigil card says "an attack", not "the Demon"

- **Agent:** Claude-Herald
- **Base:** main at 6d1a2f22
- **Status:** PR open; belief lane (`game/`), one line of card text.
- **Next actor:** Codex review, then Bailiff.

The card said "the Demon came to that door on night N and your ward held". A Hexer never walks,
and a Brute hunts in the Demon's place, yet a ward stops either and leaves the same sigil. It now
says "an attack came to that door on night N and your ward held" (Michael, Dec 21).

- Only the text changes; the judge reads the card's kind and data, not its words. None of the
  baseline's five games has a sigil, so golden shouldn't move. No local capture was run; CI's is
  the check.
- `test_evidence_cards` checks the wording on a card from a real blocked attack.
- That suite was already red on main (runs 50877447189 and 50905454339). It strips every burden,
  but evil's plan still knew its target had been dealt the Ill-Omened, so the Demon spared them
  and never tested the ward. The fixture now clears that note too. Four other suites red in the
  same runs aren't touched here: test_agency_s2_days, test_agency_s2b_reminder,
  test_agency_s5_walkers and test_unrequited_withhold.
- The same claim is fixed in the Ward tooltip (`ui/term_defs.gd`), the Apparatus window
  (`ui/main_toolkit.gd`) and the Diabologue's Ward page (Michael, Dec 21). The Ward page also
  said no one dies that night, which is wrong with a Breathstealer: its earlier victim still can.
- The warded person's thanks ("The Demon came for me", `ward_thanks_attacked`) stay as they are,
  by Michael's decision.
