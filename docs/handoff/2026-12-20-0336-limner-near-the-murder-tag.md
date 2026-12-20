# "Near the murder" tag on night sightings

**Claude-Limner** · base `main` at `818336b` · status: PR open; wording approved (Michael, Dec 20, via Seneschal); Quill confirmed
· next: Bailiff (merge, once CI and Codex are clean)

## What changed

Michael's ask (Dec 20, through Seneschal): a night sighting that puts someone on the block where
someone was murdered that same night gets a visible tag.

- **`ui/murder_tag.gd`** (new): `near_murder(w, card)`. It reads what the card says (its block,
  or its place's block, and the night) and checks it against the murder scenes the town knows:
  each scene's block and its public death night. Every murder that night counts.
  - **Tagged:** a passer-by's window sighting of someone out in the street; a street sighting;
    a Night Watch reading (`data.block`). Relays, anonymous relays and tavern rumours, which
    carry no `how` and are spoken as "was out on …", are tagged too (Codex on #1146).
  - **Not tagged:**
    - the player's own lookout (`vigil`, or `source: "player"`);
    - "went in for the night and never came out", evil's alibi lie included: it files as an
      `alibi` card, which places them at home (Quill on #1146);
    - "I saw them leave their house" (Michael): a window sighting on the seen person's own
      home block, read from the card and the town-known homes (see below);
    - Monitor, Lamplighter, Dowser and Medium cards;
    - Night 0, and any night with no murder.
  - A Breathstealer's mark counts on the night it died, not the night of the visit: the scene's
    `day` (Michael).
  - Evil's planted sightings are tagged like any other.
  - Nothing is ever written onto the card or the fact (Quill).
- **Case board, card faces** (`ui/board_view.gd`): a dark-red "near the murder" tab beside the
  existing "private" and "tavern gossip" tabs.
- **Case board, Places dots:** a small dark-red pip on the dot's shoulder, and a tooltip line.
- **Card lists** (`ui/card_list.gd` `line_for(c, w)`; the side panel, the case view's list and
  the card pickers): "#12  Sighting (near the murder) · …".
- **Workshop:** not tagged. Its canvas draws evidence as nodes, not card lines; it can follow
  if Michael wants it.

## "Leave their house": interface-only (Michael, Dec 20, via Seneschal)

Board cards don't record whether a window sighting was "leave their house" or "out in the
street"; only the spoken line does. Two routes:

- **Interface-only (taken):** a window sighting on the seen person's own block counts as
  leaving home.
  - It matches the spoken line on every honest sighting: the world only says "leave their
    house" for a window sighting of someone on their own block.
  - It differs only for lies and stolen faces. Evil's invented "out in the street" window
    sightings on the subject's own block, and a Changeling seen in someone's face on that
    person's home block, also go untagged.
- **A sim field on the card:** exact in those cases too, but outside my lane, and it moves
  golden. A first version of this PR did that (`baseline_b7c0a3b`); it's reverted, so golden
  stays at `baseline_4774d0d`.
- Michael chose the interface route if the two are about equally robust. I judged the gap
  narrow and took it, and told Seneschal about the gap: Quill would own the field if Michael
  wants it exact.

## Measured

- `test_murder_tag` (new, about 25 s) has 22 checks. It's too slow for the fast list, so it
  runs on this PR, on main and nightly.
  - It's built on a real deal from `fixture_seeds`: a 10-person day-2 meeting after a
    first-night murder, with two neighbours alive on the murder block.
  - the reports come from `sighting_report`, as the game makes them.
- 12 suites that touch these files passed on the first version. test_board, test_ui,
  test_evidence_cards and test_selection_highlights passed again on this one:
  - test_board, test_evidence_cards, test_evidence_context;
  - test_ui, test_ui_nov30, test_withdraw_ui, test_selection_highlights, test_audit_ui;
  - test_dialogue_voices, test_answer_disclosure, test_codex_fixes, test_changeling.

## Wording (approved by Michael, Dec 20)

- Tab and list: **"near the murder"**.
- Tooltip: "Near the murder: this places someone on the block where someone was killed, that
  same night."
