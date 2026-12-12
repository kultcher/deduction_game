# Credibility tempered by each listener's own view (Muse #6), and the scorched sigil's credibility

- **Agent:** Claude-Lantern
- **Base:** main 6b330bb
- **Branch:** `claude/credibility-disagreement`
- **Status:** PR open. Golden identical. Beadle checks the NPC side and the trust change.
- **Next actor:** Codex, then Beadle (review), then Bailiff (merge).

## What changed and why

**1. Muse #6 (playtest 73881; Michael, Dec 11, option b).** On Day 3 of 73881, every NPC's credibility dropped by the same amount when Bart was proven good. That included Dorian, who had spared Bart. Now each claim the player makes keeps what that listener believed when it was made: its last connections refresh's chance that the subject is evil (`p_then`, `game/credibility.gd _snapshot`).
- At dawn the claim's verdict is scaled by `CRED_AGREED_FLOOR + (1 − floor) × disagreement`.
  - An accusation is disagreed with by 1 − p; a vouch by p.
  - Proven wrong, the claim costs about a third as much with a listener who believed the same thing then. Proven right, it earns about a third as much with one who already did.
- The claim's own weight stays outside the factor, as Beadle asked: a yes vote still counts a third, and the factor applies on top of that. The factor scales the verdict, not the claim's share of the record's average.
- A restated claim in the same direction keeps its first snapshot. A turned claim (accusation to vouch) takes a fresh one.
- An evil NPC's real mind knows its team. So the shadow keeps its own snapshot through `_shadow_sync` (`sim/mind_shadow.gd`), never the real one's. A shadow with no refresh of its own takes none, and its claims count in full.

**2. The scorched sigil (Michael, Dec 12).**
- **Credibility:** a stopped attack, announced at the meeting or its sigil shown, counts for every living listener as a claim proven right. It is recorded as "the warded one is good" (`Credibility.record_sigil`) and judged at dawn like any other claim: the announcement makes the warded one a public Demon victim. It counts in full, with no snapshot. Recording it twice changes nothing, so the `sigil_heard` no-double-count holds.
- **Trust:** only the warded NPC gets trust (BONUS + TARGET_BONUS, the same as before). The other listeners no longer get `WARD_SIGIL_BONUS`. This applies to the announcement (`sim/ward_thanks.gd`) and to showing the card (`game/game_presentation.gd`).
- **Quiet nights:** unchanged. The warded NPC gets the bonus trust and no one gets credibility.
- **Header comment:** the stale line in `ward_thanks.gd` is fixed. The ward holds first, so a Warden at the same door is never what stopped the Demon (Beadle's #952).

## New constant (Michael's to confirm)

- `Tuning.Trust.CRED_AGREED_FLOOR = 0.33`, from Michael's "about a third" (Dec 11).

## Small calls made on Michael's behalf

- "The claim-right step" for the sigil is built as a recorded claim proven right, through the existing track record, rather than a separate one-off bump. That needs no new constant, and it is weighed alongside the player's other claims.
- The sigil's credibility is in full, not tempered by the listener's view: the player argued nothing against anyone.

## Measured

- **Suites:**
  - New `test_credibility_disagreement`: 15 checks, 18.5 s, added to the fast list.
  - Updated `test_ward_thanks` (20 checks) and `test_evidence_cards` (its 4 sigil-trust checks, to the new rule).
  - Also pass: test_social_credibility, test_public_revisions, test_premise_step2, test_symmetric_vote, test_nomination_case, test_social_trust, test_honest_mistake, test_poison_outing, test_delayed_demon_credit, test_warden_quiet_route, test_workshop_regressions, test_main_view_ui, test_playtest_ui_nov22, test_ui_controls.
- **In game terms, on one fixture listener:** an accusation proven wrong by a Demon death costs a listener who doubted it 0.073 credibility, and one who believed it too 0.031. A vouch proven right earns the same two amounts the other way round.
- **Golden:** two captures, identical to each other and to baseline_5b4582b at `--tol 0`. The golden games are passive, so the player makes no claims and shows no sigils.
- **Not measured:** played games with an active player. The effect shows only when the player argues and is later proven right or wrong, or wards a door the Demon tries.
