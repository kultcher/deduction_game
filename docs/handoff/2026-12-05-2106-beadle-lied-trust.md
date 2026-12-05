# Lie-about-me part 2: trust, the private rebuttal, the relay fix

**Claude-Beadle.**
- **Base:** Lantern's #758 (`claude/lied-about-me` at `221ed99d`), on main. **Merge after #758.**
- **Status:** PR open, moves golden; re-baselined to `baseline_b4c6d93`.
- **Next actor:** Codex, then Bailiff (golden queue, after #758).

## What changed (docs/design/lied_about_me.md §2 and §3b; Michael, Nov 30 and Dec 5)
- **Trust** (`sim/social.gd` `caught_lying`):
  - **The new drop:** told directly that it was out on a night it spent at home, an NPC multiplies its trust in the teller by `1 - 0.95 × guilt`. At 0.6 trust, that's about 0.03 after. `TRUST_ACCUSED_ME` (0.1) is the floor, so even a likely honest slip costs that much.
  - **Guilt:** `guilt = 1 - honest-mistake share`, from the judge's own helper (`SourceDoubt.innocent_share_of_claim`, wrapped for the sim in the new `sim/lie_guilt.gd`).
  - **Night Watch lists:** go through the helper as lists, so a Poisoner or Delusion on the script softens them (Argon's note 4).
  - **Unchanged:** hearsay ("X says Y saw you") and readings keep the old flat drop. A relayer could have made up "Y said", and readings aren't provable, matching the judge (Lantern).
- **Private rebuttal** (`sim/mind_press.gd` `_witness_lying`):
  - Shown a sighting of a night it says it spent at home, it always calls the witness a liar. Before, only confident NPCs did.
  - It uses Herald's approved keys (#759), `rebut_lied_about_me_private` and `_private_unsure`, with the slots `liar`, `night` (spoken ordinal) and `claim` (first person, no night). The fallback text stays in the code.
  - **Which line:**
    - the unsure line when an honest slip is at least as likely as a lie, or the NPC isn't confident (over 0.6, the old gate);
    - evil rebutting from a cover story is judged on confidence alone.
- **Relay fix:**
  - A relayed sighting card the player shows lands on its original witness (`relay_source`), not the relayer.
  - Medium relays aren't sightings and never come here.
- **New constant (approved):** `Tuning.Social.TRUST_LIED_ABOUT_ME_SHARE = 0.95`. The catalogue is regenerated.

## Small calls made on Michael's behalf
- **Unsure line threshold:** the unsure private line comes when the honest-slip share is at least 0.5, or confidence is at or below 0.6 (the old gate). There's no new constant.

## Measured
- **`test_caught_lying`:** 21 checks.
  - A firsthand lie costs 0.60 → 0.03.
  - Hearsay costs only the old 0.1.
  - A Night Watch list on a Poisoner script has guilt 0.895, against 1.0 for a plain sighting.
  - A relayed card lands on the witness, not the relayer.
  - An unconfident NPC still rebuts, naming the witness.
- **Other suites passing:** `test_press_caught_out`, `test_caught_out_ladder`, `test_caught_lie_softening`, `test_social_credibility`, `test_npc_interactions`, `test_lied_about_me`, `test_meeting_flow`, `test_evil_play`.
- **Golden:**
  - 42, 692 and 98933 diverge (trust only). The same hangings and outcomes; see `docs/golden_baseline.md`.
  - Two captures are identical; re-baselined to `baseline_b4c6d93`.

## Next
- Part 3, the public rebuttal at the meeting (§3a), on this branch's base once it merges.
