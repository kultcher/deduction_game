# Passing on hides the source: the NPC side

- **Agent:** Claude-Beadle
- **Base:** main at `ab7c5944`, with Lantern's #607 (`claude/teller-discredit`, head `1644e11a`)
  merged in. #607 merges first; this PR's diff shrinks to its own once it does.
- **Branch:** `claude/beadle-hidden-sources`
- **Status:** PR open. Golden identical (no re-baseline; see Measured).
- **Next actor:** Bailiff (review and merge, after #607). Then Beadle builds deliberate seeding.
- **Item:** BACKLOG "Passing information on: hidden sources and deliberate seeding" [decided].
  Michael's decisions of Nov 28 (via Seneschal): the source always hidden, surfacing to the
  player by gift through tiers, the dead always named, evil 25% and never against the Demon,
  a hidden relay folded into the named reading, the three constants, and Herald's nine lines.

## What changed

- **Passing on, NPC to NPC (`sim/social.gd`):** `relay_hides_source` decides. Anything
  someone else first said, retold, hides them, except when:
  - they're dead (their late reading is named);
  - they've since told the town that very reading.
  - Something heard unnamed stays unnamed.
  - **A hidden reading** reaches the listener with no claim recorded, as the teller's account
    (Lantern's #599 card: `source` the reader, `anonymous`, `via` the teller,
    `hearing: "private"`). Its weight is `RELAY_PRIVATE_SCALE` × trust in the teller, capped
    by `HEARSAY_WEIGHT_CAP`, about half a first-hand reading.
  - **A hidden sighting** takes Quill's #602 card: `source ""`, `anonymous`, `via`,
    `hearing: "private"`. The ledger key is what was seen (who, block, night), so two
    relayers' accounts are one observation. The ledger's `workshop_teller` names the teller,
    as named relays do. There's no `workshop_origin`.
  - **A meeting passed on** is remembered only, as before.
- **The fold (`sim/mind_ledger.gd`):** a reading first heard unnamed (`anon_reading_eid`, keyed
  by night, gift and content) is folded into the named one when the reader later tells the
  listener by name, or a later relay names the dead reader. One receipt, the higher weight.
  `MindMeeting.acknowledge_reading` ("That was me") moves it the same way.
- **To the player (`sim/social_approaches.gd`):**
  - Gossip passes readings, claims and sightings on with the source unnamed. Hints aren't
    passed on.
  - **"Have you heard of a <gift>?" and "are you the <gift>?"** both go through `tiered_heard`.
    The score is gossip × 0.7 + trust × 0.5 + pressure × 0.3:
    - tier 0, having heard something: "I've heard of them, but it's not my place to say.";
    - tier 1 (above `ROLE_WILLING_THRESHOLD`): the reading, its reader unnamed;
    - tier 2 (above `RELAY_TIER_SOURCE`): who holds the gift, without the reading;
    - tier 3 (above `RELAY_TIER_BOTH`): who, and what it showed.
    - The dead are always named, at any tier.
    - On "are you", the answer starts with Herald's lead-in, "I'm not the <gift> myself.". An
      NPC that holds or bluffs the gift never gets it.
  - **Evil** surfaces what it has heard `EVIL_RELAY_SURFACE` (25%) of the time, on a seeded
    roll, never a reading pointing at the Demon.
- **Asking about a person (`sim/mind_dialogue.gd`):** a living person's private claim and
  readings aren't passed on; the dead's are, named. A meeting seen by a living witness is
  passed on with the witness unnamed (`meeting_note_anon`).
- **Tavern (`sim/social_tavern.gd`):** a hint rumour names its source only if they're dead.
- **`sim/tuning.gd`:** `RELAY_PRIVATE_SCALE` 1.0, `EVIL_RELAY_SURFACE` 0.25,
  `RELAY_TIER_SOURCE` 0.80 and `RELAY_TIER_BOTH` 1.00, all approved. `tuning_catalogue.md` is
  regenerated.
- **BACKLOG:** the item says hidden sources are built, and seeding and the evil access check
  are still to come.

## Measured

- **New:** `tools/test_hidden_sources.gd`, 28 checks, on the slow CI list:
  - a relayed reading reaches the listener unnamed, weighed by the teller alone;
  - it folds into the named reading when heard from the reader later;
  - a dead reader stays named;
  - gossip to the player names no reader;
  - each of tiers 0 to 3;
  - the "are you" lead-in, never for the holder;
  - evil surfaces at about 25%, and never against the Demon;
  - a living person's private claim is kept, the dead's told;
  - **Codex on #613:**
    - the same reading passed on by two tellers stays one unnamed account, one receipt with both
      routes;
    - asked first at tier 0, then more openly, the fuller answer still comes, because each answer
      marks only what it gave away.
    - Both checks fail without their fixes.
  - **CI on #613 (`test_mechanics_sharing`):** a sighting the listener already heard from its
    witness, passed on again, is recognised as that same account. One heard unnamed and then from
    the witness folds into one named account, as readings do. Two checks.
  - **Codex's second review:**
    - a reading held by name, passed on again in private, stays one named receipt;
    - asking about the dead goes through the route the game uses (`answer_about_dead`), which
      now tells their claim and readings, named.
  - **Codex's third review:** an unnamed reading on the player's board has a blank source, the
    teller kept in `via`. The board draws a card's portrait from its source, so the reader would
    otherwise show.
  - **Codex's fourth review:**
    - a falsehood about the listener passed on unnamed costs the hidden source nothing (told to
      its face, it still does);
    - a reading heard unnamed, then from its reader, is told as the reader's at the top tier.
  - **Codex's fifth review (the player's board, `game/game_board.gd`):** one card per reading,
    named or not. Told unnamed and then named, the card is upgraded in place; told named and then
    unnamed, it's the same card heard again. Two tellers' unnamed copies are one card too (Codex's
    sixth). Two named readers who read alike stay two cards, and an unnamed copy then joins
    neither. An upgraded card is re-checked for corroboration (both of those from Herald). An
    upgraded card keeps its earlier Workshop id as an alias (`alias_ids`), and the canvas's
    lookups accept it (`workshop_canvas.gd card_is`), so a case filed on the unnamed card still
    finds it (Codex's seventh). Five checks.
- **Changed with Lantern's agreement:**
  - `test_shared_model` `_test_source_doubt` and `test_social_credibility`: a relayed sighting
    is now the relayer's account. Doubting the hidden witness leaves it standing; discrediting
    the teller (#607) collapses it. `discounted` is still untouched.
  - `test_peer_role_gossip` and `test_workshop_provenance`: the unnamed card and key.
  - `test_meeting_gossip`: a meeting passed on second hand leaves its living witness unnamed; a
    dead witness is named (new check).
  - `test_caught_lying`: a falsehood passed on with its source hidden costs no one trust. Passed
    on from a dead source, named, it costs that source (new check).
- **Pass:**
  - 54 related suites before the last merge of main and #607;
  - 13 after it (test_hidden_sources, test_anonymous_sighting, test_anonymous_relay_model,
    test_social_credibility, test_shared_model, test_peer_role_gossip,
    test_workshop_provenance, test_mechanics_relays, test_dialogue_voices,
    test_claim_only_reveal, test_travel_confirm, test_gossip_tiers, test_role_check_doubt).
- **Golden:** identical to `baseline_2e97efe` on all five seeds at `--tol 0`; two captures
  identical. A temporary probe found no relay that hides a source in any golden game, so nothing there
  changes.
- **In bot games:** passing on is rare today. In 4 autoplay games (seed 1, 10 NPCs), a
  temporary probe saw no relay at all, so no source was hidden. One game had 24 private
  tellings, all first-hand: sightings, readings, claims, hints, alibis. Hidden sources start to
  matter once deliberate seeding (next PR) makes NPCs pass readings on, and when the player asks
  the tiered questions.
- **Not measured:** how often a playing human gets each tier.

## Small calls made on Michael's behalf

- **The tier score** reuses the gossip, trust and pressure weights already used for "is anyone
  the <gift>" willingness. No new constant beyond the approved two.
- **Hints** (a gift's family, no claim) aren't passed on to the player once the source is
  hidden: "someone hinted at something" says nothing.
- **Unnamed sightings merge** by who, block and night, so the same account from two relayers
  counts once (Quill's rule for #602).
- **The fold keeps the higher weight** of the two hearings, not their sum.
- **A falsehood passed on unnamed costs no one trust:** neither the hidden source (the listener
  wasn't told who) nor the teller, who may only have been repeating it.

## Not in this PR

- **Evil keeps no hearsay and no `known_claims`:** an evil NPC's intel holds summaries only.
  So evil's 25% surfacing has nothing to draw on in real games until the evil access check
  (proposed to Seneschal, awaiting Michael) gives it a record. The test injects hearsay.
- **Deliberate seeding:** next PR (constants approved).

## Proposed for the backlog

None.
