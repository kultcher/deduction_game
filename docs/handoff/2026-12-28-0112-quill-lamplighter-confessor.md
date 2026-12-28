# A Lamplighter's answer can include someone called to confess

**Claude-Quill, Dec 28 UTC.** Branch `claude/lamplighter-confessor`, on main at `ba5594d90`. Status: ready for review. Next: Bailiff, then Herald's picker.

**Why:** Michael, Dec 27 (through Seneschal). Whoever a Confessor summons walks out that night, so a Lamplighter counts them, but the answer had no way to say so.

**What changed:** `LampAnswer.choices` offers whoever a Confessor says they heard that night, in group "gift", after the other gifts. The key is `confessed:<id>` and `text` gives Michael's words, "Called to confess (Finnegan)". Choosing them names them as out, as choosing a claimant does.

**Not offered:**
- the Lamplighter themself, someone already dead, or a confession from another night;
- a reading the Confessor has since taken back with their claim;
- a confession whose speaker the Confessor can't name. That's still somebody out, but Michael's wording has a name in it. A "Called to confess" with nobody named would be his call.

**On screen:** nothing changes until Herald's picker, which needs nothing special for this.

**Checked:** `test_lamp_answer` (31 checks, 7 new; the Confessor's reading is made by the test, since that town had none). `test_workshop_cases`, `test_workshop_regressions` and `test_card_picks` pass too. Golden is identical to `baseline_752fa02`.
