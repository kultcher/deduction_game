# "A Lie About Me That I Know Is False" (Nov 30)

A joint design brief from **Claude-Lantern** (beliefs and the judge) and **Claude-Beadle** (trust and behaviour), based on `main` `4c2310c`, with implementation notes from **Argon**. Nothing is built yet.

Every part scales by **`guilt = 1 - innocent_share`**, using one shared helper.

## Decisions (Michael, Nov 30)
- **Approved constants:** `Tuning.Social.TRUST_LIED_ABOUT_ME_SHARE = 0.95`, `Tuning.Meeting.LIED_NOMINATE_TOWN_MIN = 0.35`.
- **Decay:** none.
- **Reaction through the player:** not scaled (showing a card from the board fires on the card's original witness at full strength).
- **Planting (Part 7):** **on hold until measured** after Parts 1–5 land.

---

## Decision (Michael, Dec 7)
- **The listener's response becomes a roll based on its Confidence and its trust in the
  teller,** not hard cut-offs.
- **The curve (approved, Dec 7):** chance = Confidence × 2 × (1 − trust in the teller), rolled
  once per lie, with no new constants. At neutral trust it equals the listener's Confidence; a
  fully trusted teller is never called a liar.

## 1. When It Fires, and the Honest-Mistake Share (Lantern)

Verified in both the sim and the judge (no fix needed):
- **Night Watch:** the only gift whose "who" poison or Delusion changes.
- **Lamplighter:** a broken count is a wrong number and names no one.
- **Warden:** its gift names no one else.
- **Ordinary sightings:** poison does not touch them.

| Claim about me | Innocent share | Fires? |
|---|---|---|
| A sighting of me out on a night I know I was home (anyone's, including a Lamplighter's or Warden's) | the Confessor's summons share that night (`0` without a Confessor) | **yes** |
| A Night Watch list naming me | summons + the card's broken share (poison or Delusion on the script) | **yes** |
| A Lamplighter count | — | **never** (names no one; hidden roles explain odd counts) |
| A Monitor "a R walked" | — | **never** (names a role) |
| A Confessor placing me at the meeting place | — | **never** (a summons is exactly that) |
| A reading calling me evil, or naming my role | — | **never, for now** (role constraints already weigh Marked, Red Herring, curse, and broken gifts) |

- **Built (#758, Dec 5):** the judge already counts the lie once, so the multiplication below is **not** built (Michael, Dec 5: the existing single count is the intended strength).
  - **Where the count comes from:** the movement model weighs the liar's sighting against the listener's own home night, honest share included (the Confessor summons, and the broken branch for a Night Watch list).
  - **Measured, seed 4242 (7 NPCs):** the liar's evil chance goes from 30.9% to 99.74% (odds about ×1 ÷ OWN_ERR). Suspicion goes from 0.015 to 0.694.
  - **Measured, seed 100000:** from 21.6% to 90.6% (odds ×38). Suspicion goes from 0.000 to 0.622.
  - **Why it varied (found Dec 6):** not the outsider balance. The judge weighed the heard sighting by the trust the listener took it in with, and read the rest as "this may mean nothing" in every world, the honest teller's included. Across twelve deals the lie's odds ran from ×5 (taken in at 60%) to ×2,000 (taken in at 100%).
- **Built (Dec 6, Michael):** a sighting in `knowledge.evil` is heard at full weight (`known_lie`), and a later doubt about its teller doesn't fade it. It was certainly said; whether its teller is honest is what the contest weighs. Still one count.
  - **Measured on the same twelve deals:** the liar's evil chance now ends at 99.76% to 100% on every deal (it was 23% to 99.94%). The listener's suspicion of the liar ends at about 0.69 (0.41 on the deal where the liar started at 2.5%); before, 0.14 to 0.70.
  - **A Night Watch list** that names the listener keeps its reading reliability for now.
  - **Why the multiplication is left out:** it counted the lie twice (100.0000%, odds ×488,000).
  - **`knowledge.evil`:** built in `SharedLedger.lied_about_me` (prepare holds every heard card and `own_home`; the bridge doesn't). It serves as knowledge for the cache keys, the Jury guard (a known lie at an evil chance of 0.99 or more is hard proof) and behaviour.
- **Shared helper:** `SourceDoubt.innocent_share_of_claim(view, card, self_id, listener = {})` returns a share in `[0, 1]`, or `-1` for "not provable". Behaviour calls it too.
- **The judge:**
  - `knowledge.evil = [{person, innocent_share, night, card}]` is built in `game/workshop_bridge.gd` from `own_home` against firsthand cards. It is knowledge, not ledger evidence, and goes into the `Connections` and `CaseEval` cache keys.
  - `CaseEval._class_fits` and its C# mirror (`RoleConstraints` / `CaseEvalKernel`, alongside `knowledge.good`, with parity) multiply each world where that person is good by `innocent_share` (floored by memory doubt; see Argon's notes below). `Jury` treats it as hard proof so the NPC's confidence does not resist.
- **In game terms:**
  - Lied about with no honest explanation possible, the NPC is ~99.8% sure the teller is evil (the remaining 0.2% is doubt in its own memory).
  - Suspicion takes the full jump (~+0.6 on its own), and the liar counts as evil in every case the victim judges afterwards.
  - A poisoned Night Watch, or a Confessor summons night, softens this in proportion.
- **Through the player:** when the player shows Agnes Bart's card, it fires on **Bart**, with no extra scaling. The card is a real receipt from the board.
- **Out of scope:** evil inventing "Bart said…".

---

## 2. Trust (Beadle)
- **Rule:** in `sim/social.gd` `caught_lying`, `trust *= 1 - SHARE * guilt`, with the old `TRUST_ACCUSED_ME` (`0.1`) kept as the floor.
- **In game terms:** lied about outright, the NPC loses nearly all its trust in the liar (`0.6 -> ~0.03`). An honest slip gets the old small drop.
- **New constant (approved):** `Tuning.Social.TRUST_LIED_ABOUT_ME_SHARE = 0.95`.

---

## 2b. Readings Proven False (Beadle, with Lantern's helper; Michael, Dec 6)

- **When:** a good NPC is told a reading firsthand that names it (`Gifts.subjects`), and its own
  judge, with the reading left out, finds the reading false with probability `p_false ≥
  LIE_PROVEN_MIN` (0.9), **and** what it knows made it so: the odds of false must be at least
  `LIE_PROVEN_LIFT` (3) times a blank view's (`p_false_prior`: the people, the script and its own
  self, no cards, deaths or events; Lantern). A Seer's "yes" on it and one other soul is false
  about 8 times in 9 on the base rate alone, so it is no proof; a pair with the Demon's victim, or
  a Martyr naming it alive, is (Michael, Dec 6: option (c), after 0.95 was tried on the PR).
  `LieGuilt.reading_false` asks the listener's own plan
  (`SourceDoubt.reading_false_share`, Lantern's #771); it returns nothing for a Night Watch list
  (the sighting path), an evil listener, or a world with no judge.
- **How much:** `guilt = p_false × (1 − honest_share)`, where `honest_share` is the judge's chance
  the teller is good all the same (a broken gift, a Marked name). Trust reacts as in part 2:
  `× (1 − TRUST_LIED_ABOUT_ME_SHARE × guilt)`, the old flat loss as the floor.
- **Memory:** a `lied_about_me` entry of kind `reading`. Gossip (part 4) offers only the opinion
  ("claimed a reading about me that I know is false"), never an alibi. The nomination gate (part
  5) applies unchanged.
- **Hearsay, or no judge:** the old rule stands: an evil-asserting reading that names it alone
  costs the flat loss.
- **Not in scope** (BACKLOG, `[open]`): lies about other people, and a public rebuttal of a false
  reading (needs Herald's lines). Suspicion of the teller is Lantern's, proposed separately.

## 3. Rebuttals (Beadle, using Lantern's model)

### (a) In public, at once
- At the meeting where the claim is told, the victim answers, e.g.: *"Lian says I was out on the second night. I was home, and she knows it."*
- Its home alibi for that night goes public.
- **Files:** `sim/mind_meeting.gd`.
- **New Herald voice key:** `rebut_lied_about_me`, with slots `liar`, `night`, and `claim` (Herald drafts the lines; wording is Michael's).

### (b) In private, when the player shows a card
- The NPC always rebuts; its confidence only sets the tone. It takes the full trust drop and suspicion.
- **Bug fix included:** a relayed card targets its original witness (`relay_source`), not the relayer.
- **Files:** `sim/mind_press.gd`.

### (c) The flip side, and how others read a clash
- An evil NPC rebuts only as its good self would, so outrage is never a tell.
- **For a bystander:** "A saw B out; B says A lied" is the judge's ordinary contest: B's rebuttal is B's own "home" for that night against A's sighting.
  - Under the contested-night rule (meta-rate brief, item 1b), that alibi counts on that night and is weighed by everything else the bystander knows (suspicion, track records, Lamplighter count, Night Watch, other sighters).
  - No automatic trust drop and no certainty, since only the victim knows.
  - A false "liar!" from evil reads like a true one at first, and loses once evidence comes in.

---

## 4. Gossip (Beadle)
- The victim tells the NPCs it trusts privately, using existing kinds: its `alibi` for that night plus an `opinion` citing the lie.
- Usual hearsay weight × listener's trust in the victim applies. Stays circumstantial on the board (Beadle to confirm with Quill whether it needs its own card).
- **Files:** `sim/social.gd`. No new constant.

---

## 5. Nomination (Beadle, using Lantern's town view)
- A reason to nominate, not a sure one; the normal threshold still applies.
- **Same-day gate:** the victim nominates the liar the same day only if the town already leans against them.
  - The town's view of the liar comes from the judge's public view (`ReasonAttribution.public_view_from_world`, no private knowledge).
  - Otherwise the victim argues its case and nominates from the next meeting on.
- **Files:** `sim/mind_meeting.gd` `_good_nomination_impl`.
- **New constant (approved):** `Tuning.Meeting.LIED_NOMINATE_TOWN_MIN = 0.35`, the town's mean view of the liar needed for a same-day nomination.
- **Verification:** a sweep checks that the victim isn't the lone yes and that there's no nomination spree.

---

## 6. Decay: None (Approved)
A firsthand lie is the one thing an NPC knows for sure. The town's view of it still moves normally.

---

## 7. Planting: HOLD, Measure First (Michael)

**Do not build this part yet.**

- **Michael's view:** planted sightings are a useful tool for evil. Once both sides can rebut, a plant on someone who was home becomes one word against another. The true victim knows the planter is evil, but can't prove it on words alone, so planting may still pay.
- **What to measure (after Parts 1–5 land):** in bot and passive games, compare plants on good NPCs who were at home against plants on scapegoats who were really out:
  - how often each plant gets rebutted;
  - the planter's suspicion afterwards (across the town and in the victim's eyes);
  - how often the planter is then nominated or hanged;
  - evil's win rate with and without planting on someone at home.
- **Beadle's proposal (for reference only):** prefer (1) a scapegoat who really was out, (2) one the town distrusts, (3) a listener who rarely talks to the target; plant on a good NPC who was home only when desperate (teammate on the block, or behind from day 4 / day 3 in a 7-NPC town, reusing `VIGIL_SUSPECT_BUS_DAY`). Files: `sim/evil.gd` `plan_daily_frame`.

---

## Build Order and Checks

Every part moves golden, so it is one PR per part, each re-baselined:
1. Judge helper (`SourceDoubt.innocent_share_of_claim`) and `knowledge.evil` (Lantern reviews).
2. Trust and private rebuttal (3b) (Beadle reviews).
3. Public rebuttal (3a) (Beadle reviews).
4. Gossip (Beadle reviews).
5. Nomination gate (Beadle reviews).
6. Planting: on hold, measure first.

**Suites:** `test_social_credibility`, `test_npc_interactions`, `test_meeting_flow`, `test_evil_play`, plus a new `test_lied_about_me` covering every row of the table and the 99.8% case.

---

## Implementation Notes & Edge Cases (Argon, Nov 30)

Code-level safeguards identified from inspecting `game/workshop_bridge.gd`, `workshop/case_eval.gd`, `workshop/source_doubt.gd`, `sim/social.gd`, and `sim/mind_press.gd`:

1. **Memory-doubt floor (`0.0` vs `0.2%`):**
   - For an ordinary sighting with no Confessor on the script, `innocent_share` is `0.0`. Multiplying good worlds by raw `0.0` in `_class_fits` would hard-zero them (100% certainty), which can make later valid cases return `impossible: true` if anything contradicts it.
   - **Safeguard:** floor the world-weight multiplier with `own_home`'s memory-doubt rate (`Tuning.Workshop.OWN_ERR`, `0.002`), e.g. `eff_share = maxf(innocent_share, Tuning.Workshop.OWN_ERR)` (or `innocent_share + (1.0 - innocent_share) * OWN_ERR`), while keeping raw `guilt = 1.0 - innocent_share` for trust/behaviour.

2. **`fits_before` vs `fits`, Jury high-prior handling, and Revenant curse timing:**
   - Applying `knowledge.evil` inside `CaseEval._class_fits` (alongside `knowledge.good`) applies it to both `fits_before` (prior) and `fits` (posterior).
   - That is right for future cases about other suspects and for belief refreshes (`people[liar].posterior ≈ 0.998`), **but** when the player later presents a case *about the liar* to the victim, `prior ≈ 0.998` and `posterior ≈ 0.998` yields `LR ≈ 1.0` ("none"). Verify `Jury` treats high-prior `knowledge.evil` as already convinced (mirroring how it handles `knowledge.good`).
   - **Revenant curse (`alignment_epoch`):** evaluate the liar's alignment at the **time of the lie** (`observed_at` / `statement_time`), matching `knowledge.good` in `workshop/case_eval.gd:129-139`. Otherwise a good NPC turned evil by the Revenant who later lies would wrongly corrupt their original alignment.

3. **Relayed cards: Medium forgery vs gossip relay, and `source`/`relay_source` inversion:**
   - **Medium forgery:** an evil Medium can invent a dead NPC's sighting or Night Watch reading (`fake_medium_reading`). Pinning `knowledge.evil` (99.8% certainty) or a 95% trust wipe onto the dead witness when the Medium may have forged the relay would be wrong. `innocent_share_of_claim` should return `-1` for Medium-relayed cards (or `knowledge.evil` must stay strictly firsthand).
   - **Field-name trap:** on relayed *sighting* board cards (`sim/mind_press.gd:418`), `relay_source` holds the original witness and `source` holds the relayer — whereas on Medium-relayed *report* cards, `source` holds the dead reader and `relay_source` holds the Medium. Use a small explicit helper in PR 2 so the two shapes are never inverted.

4. **`sim/social.gd` `caught_lying` Night Watch recursion:**
   - At `sim/social.gd:639-641`, a Night Watch `"reading"` currently recurses into `caught_lying(..., "sighting", {"day": ...})`, which erases the fact that it came from a Night Watch list.
   - If left unchanged, `caught_lying` would treat a Night Watch list as an ordinary sighting (`broken_share = 0`) and apply the full 95% trust drop even on Poisoner/Delusional scripts. Pass the card/role into `innocent_share_of_claim` before computing `guilt`.

5. **Deduplicating multiple copies / nights in `knowledge.evil`:**
   - If two people share the same sighting card, or the player shows a card the NPC already heard, deduplicate `knowledge.evil` by `(person, night)` (or keep the minimum `innocent_share` per liar per night) so duplicate receipts never multiply `innocent_share` twice (`innocent_share²`).

6. **Evil `shadow` (cover mind) vs real mind:**
   - `workshop_bridge.gd:207` builds `own_home` from `n.history`. Ensure `knowledge.evil` is never built on an evil NPC's real mind from fake cover history, and that evil's public rebuttal in Part 3c checks its cover's claimed home (not `knowledge.evil`) so evil can bluff-rebut without corrupting its own real beliefs.
