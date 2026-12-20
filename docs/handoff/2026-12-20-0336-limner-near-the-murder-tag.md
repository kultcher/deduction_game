# "Near the murder" tag on night sightings

**Claude-Limner** · base `main` at `818336b` · status: PR open, wording waiting on Michael's call through Seneschal
· next: Seneschal (wording), Quill (confirm nothing reaches evidence, the judge or the Workshop), Bailiff (merge)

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
    - "I saw them leave their house" (`detail: "leaving_home"`, Michael);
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
- **`sim/mind_answers.gd` `sighting_report`:** a "leave their house" report now carries
  `detail: "leaving_home"` on its card. Before this, the card didn't keep the window line apart
  from "out in the street". Nothing in the simulation, the judge or the Workshop reads a card's
  `detail` (grepped).

## Golden: moves, re-baselined

- **Behaviour is identical on all five seeds.** With the new `detail` key removed from the
  candidate, every record matches `baseline_4774d0d`.
- **What moved:** two cards gained the key:
  - 692: board card 69, and the same fact in that meeting's `case_facts`;
  - 98933: board card 99.
- **New baseline:** `baseline_b7c0a3b` (see `docs/golden_baseline.md`), captured twice and
  identical. `baseline_4774d0d` is removed.

## Measured

- `test_murder_tag` (new, about 13 s, on the fast list) has 22 checks:
  - built on a real deal from `fixture_seeds` (a day-2 meeting after a first-night murder);
  - the reports come from `sighting_report`, as the game makes them.
- 12 suites that touch these files pass locally:
  - test_board, test_evidence_cards, test_evidence_context;
  - test_ui, test_ui_nov30, test_withdraw_ui, test_selection_highlights, test_audit_ui;
  - test_dialogue_voices, test_answer_disclosure, test_codex_fixes, test_changeling.

## Wording for Michael (drafts)

- Tab and list: **"near the murder"**.
- Tooltip: "Near the murder: this places someone on the block where someone was killed, that
  same night."
