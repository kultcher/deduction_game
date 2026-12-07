# Public role claims are public record for a presented case (Claude-Lantern)

- **Base:** `claude/public-claims`, with main `0aa091b` (#817) merged in.
- **Status:** PR open (#814). Zero drift: two captures are identical to each other and to
  `baseline_fb9179f` on all five seeds. No re-baseline.
- **Next actor:** Quill takes a second look at the scoping; then Bailiff merges.

## What changed and why

Michael (Dec 7) picked option (a): a role claimed in public is public record, with no cards added
automatically. Then, after the first build moved the town, he scoped it: "the intent was just to
lower player busywork". So the town's public claims count only where **a case is put to a juror**:
- the player's Workshop and Test juror: the canvas's snapshots, marked `presented`;
- a case presented to an NPC: `Jury.evaluate`, through `PublicEvidence.presented(view)`.

An NPC's own refresh (the connections model), reason attribution and the sim's public view are as
on main. NPCs already hear every public claim through their ledgers.

- **The record:** `WorkshopBridge.capture` puts each person's latest public claim beside the public
  events (`public_claim_events`), and `LiveAssessment.prepare` carries them beside the view's
  timeline. They join the timeline only for a presented case, so every cache keyed on the
  timeline tells the two apart.
- **The judge:** `CaseEval` turns them into background claim cards (`PublicEvidence.claim_cards`)
  for its role check, on both sides of the case. A case never counts them as its own evidence (a
  case citing nothing still has LR 1). A case citing the same person's claim, or their reading of
  that gift, reads its own cards instead. Classes split on the claims' burden rules.
- **Movement (Michael, Dec 7):** on a presented case the movement model reads them as it reads
  cited claims, so a public claimant of a gift that stays home is weighed as such when seen out.
- **A claim, never a known role:** it isn't `knowledge.public_roles` (Quill's caution).

## Small calls made on Michael's behalf

- **Latest claim only.** If both a superseded and a current claim counted, an honest correction
  would read as "must be evil". The old claim stays citable.

## What I measured, and on what

- **`test_public_claims` (new, fast list), 16 checks, all passing:**
  - only the latest claim per person counts;
  - a public double Seer claim raises each claimant's chance of evil from 0.29 to 0.54 with no
    card cited, and the case's LR stays 1;
  - citing a public claim adds nothing, and leaves the prior and LR as uncited (Codex);
  - a cited reading and its teller's public claim are one assertion (Quill);
  - the public claims read exactly as their cited cards would;
  - they're marked claim cards, not known roles;
  - in a real game, a listener's own view carries them beside its timeline, a presented snapshot
    reads them, and `PublicEvidence.presented` is idempotent.
- **Also passing:** test_tutorial_walkthrough (it failed under the first, unscoped build: Greta
  kept her Gravedigger reading and the town didn't back the case on Dorian), test_double_claim,
  test_double_claim_response, test_juror_claims, test_mechanics_claims, test_public_view_hangings,
  test_reading_false (unchanged from main), test_workshop_public_evidence and test_workshop_why.
- **Golden:** identical to `baseline_fb9179f` at `--tol 0`. Golden plays a passive player, who
  presents nothing, so this is expected.
- **The scoped build, paired against main `0aa091b`** (passive player, seeds 1–20):
  - **Town play:** all 40 games (20 on each town size) are identical to main, record for record.
    So hangings, wins and disclosures don't change.
  - **A case put to a juror:** on the evening of day 3, each good listener judged each other
    person on a case citing nothing, with and without the public claims. 7 NPCs: 189
    judgements, none moved by 0.10 (average change -0.002). 10 NPCs: 474, none moved by 0.10
    (largest 0.04). A lone public claim only nudges its claimant a little toward good. The big
    swings come from a double-claimed gift (0.29 to 0.54 in test_public_claims), and only 1 game
    in 20 had one by day 3.
  - **Not measured:** the active bot (it presents cases). Too slow for 20 games per town (a
    10-NPC game took over 25 minutes).
- **Codex's later findings, fixed:** a presented view turns the role check on; the Test juror's
  scoring and the meeting's Why readout read the claims (Quill); a quoted claim card leaves the
  public claim in place; classes split on the baseline's and the case's burden rules separately
  (`CaseEvalKernel`, behind a marker that appears only with public claims).
- **The first, unscoped build** (paired passive runs, seeds 1–20, against the old main): on the
  10-NPC town good won 9 against 11 and 23 good people were hanged against 19. On the 7-NPC town
  there was no difference worth naming. That's why Michael scoped it.

## The effect in game terms

- **A case the player presents is judged with everyone's public claims in mind,** cited or not. Two
  people publicly claiming the same one-holder gift point at each other in that judgement, and a
  reading that clashes with a public claim counts against it without the player adding the claim
  card. Michael's example now works as expected.
- **A presented case naming a public claimant of a stay-home gift** who was seen out at night weighs
  that against them, as if the claim had been cited.
- **The town's own beliefs, votes and disclosures don't change.**
