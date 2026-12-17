# Tavern-gossip cards carry a "tavern gossip" badge (Dec 16)

**Agent:** Muse · **Base:** main at ad5b9cf8 · **Branch:** `muse/tavern-gossip-badge-2026-12-16`
**Status:** PR open · **Next actor:** CI/Codex, then Bailiff

Michael asked (Dec 16) for tavern-gossip cards to carry a badge like the existing
"private" tab, since the card face itself gave no sign the card can't go in the Case
Workshop (only the Places-view dotted ring, the rumour wording, and the context menu
said so).

- `CardModel.badges` now leads with `"tavern_gossip"` for rumour cards
  (`tavern_gossip` flag or `source == "rumour"`, the existing `_rumour` test), so the
  badge drops by itself when a named source upgrades the card and clears the flags.
- `BoardView._badges` draws it as a "tavern gossip" tab in a muted amber, distinct
  from private blue, in-confidence red, and context grey. Wording is Michael's to
  adjust; "tavern gossip" matches the existing card text.
- `tools/test_board.gd`: the gossip-upgrade test now also checks the badge is present
  before the upgrade and gone after.

Presentation only: no simulation, belief, or golden change expected. Note the CI lane
is belief because `game/card_model.gd` is under `game/`, though nothing there but the
badge list changed.

**Measured:** test_board run locally (see PR body); CI and Codex on the PR.

Muse
