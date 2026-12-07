# Public role claims are public record for every juror (Claude-Lantern)

- **Base:** `claude/public-claims`, from main `3f3a731`.
- **Status:** PR open. Moves golden; re-baselined to `baseline_ad5bc12` (two captures identical).
- **Next actor:** Quill reviews the Workshop and case-evaluation side; then Bailiff merges.

## What changed and why

Michael (Dec 7) picked option (a): a role claimed in public is public record in every juror's
knowledge, the way the Martyr's role is. No auto-added cards. Before, a presented case only knew a
claim if its card was cited, so a reading lined up against a public claim only when the player
cited the claim too. NPCs' own beliefs already heard every public claim; the gap was in how a
case put to them is judged.

- **The record:** each person's latest public claim (`w.public_claims`) rides the public record as
  a `public_claim` event. It's added in `WorkshopBridge.capture` (every Workshop path, the Test
  juror and `profile_judge` included, goes through it) and in
  `ReasonAttribution.public_view_from_world`.
- **The judge:** `CaseEval` turns them into background claim cards
  (`PublicEvidence.claim_cards`) for its role check, on *both* sides of every case. A case never
  counts them as its own evidence (a case citing nothing still has LR 1), and they never join the
  case's card list, attribution or the Test juror's drop-one checks. A case that cites the same
  person's claim of the same role reads its own card instead, so nothing counts twice.
- **Card-only, as before:** an earlier public claim a person replaced (an honest correction, or a
  changed bluff), and every private claim.
- **A claim, never a known role:** it isn't `knowledge.public_roles` (Quill's caution), so an evil
  bluffer's claim stays a bluff.
- **Caches:** the claims are timeline events, so every cache that keys on the timeline already
  keys on them.

## Small calls made on Michael's behalf

- **Latest claim only.** If both a superseded and a current claim counted, an honest correction
  would read as "must be evil". The old claim stays citable.
- **The movement model** still reads only cited claims (a publicly claimed walking gift). Adding
  it would put public claims into a case's own movement likelihood, which is the case side only.
  Offered as a follow-up.
- **`test_reading_false`** keeps its fixtures with public claims off (`PublicEvidence.claims_public`,
  a test switch): its towns were found before claims counted, and its checks are about readings.

## What I measured, and on what

- **`test_public_claims` (new, fast list), 6 checks, all passing:**
  - only the latest claim per person counts;
  - a public double Seer claim raises each claimant's chance of evil from 0.29 to 0.54 with no card
    cited, and the case's LR stays 1;
  - citing a public claim adds nothing;
  - a reading with the public claims reads exactly as with their cards cited;
  - they're marked claim cards, not known roles.
- **Also passing:** test_double_claim, test_juror_claims, test_mechanics_claims,
  test_claim_only_reveal, test_double_claim_response, test_beliefs, test_roles_official and
  test_reading_false. The full fast list was run too; see the PR.
- **Golden:** every seed diverges from the first evening. The hangings change on four seeds, and
  the outcome on one (900: good no longer wins on day 3). Details are in `docs/golden_baseline.md`.
- **Not measured:** win rates over many games. A sweep would say whether good is helped or hurt
  overall; the golden seeds go both ways.

## The effect in game terms

- **Every juror now knows who has publicly claimed what.** A case naming a public claimant is
  judged with that claim in mind, cited or not.
- **Two people publicly claiming the same one-holder gift** now point at each other in every
  judgement: one of them is lying or broken.
- **A reading that clashes with someone's public claim** now counts against that claim without the
  player having to add the claim card. Michael's example now works as expected.
- **A public claim also counts mildly in its claimant's favour,** as a cited claim always did, since
  an evil soul bluffing a gift is less likely than a good one telling it. A suspected person who
  publicly claimed a gift is a little harder to hang on weak evidence.
