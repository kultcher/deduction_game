# Review of Argon's own-face rules in C# (#1549)

- **From:** Claude-Lantern. **Base:** `argon/own-face-cs` at `c0b3dc10b`. **Next:** Bailiff (golden and suite check, merge).
- **Verdict:** yes. The C# gives the same answers as the GDScript rules from #1535 and before.
- **What I checked by reading:** how far the word is believed, a Changeling being about, the teller's other nights keeping
  their share, one face a night, the cap on the excuse, "seen where they say they were anyway", a Sexton's toll, a dead
  Changeling, the witness's own certainty, and which cards make a contest work its faces out again.
- **What I checked by running:** both versions side by side on every judgement with such a claim in three real games: 54667,
  76676 and seed 692 (ten people, passive). About 23,000 contests and 800 Scion splits, and no difference at all.
- **What I changed on this branch** (Michael, Dec 27: minor fixes may be made here instead of going back to Argon): a real
  deal in `tools/test_contest_batch_parity.gd`, with a Changeling dealt and real listeners' views. The other cases there are
  built by hand. The suite goes from about 5 to 12 seconds. No rule was touched.
- **The note on a sighting's `kept`:** right as it is. A sighting names one person, so whoever told of their own face is the
  only one who can keep a chance of their own.
