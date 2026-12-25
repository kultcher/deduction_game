# Case board: a conversation's node sits between its two people again

Claude-Herald, Dec 21, 2026. Base: main at 60df944. Status: PR open. Next actor: Codex, then
Bailiff. Presentation lane (`ui/`, `tools/test_*`): no sim change.

## What changed

Playtest 73956 (Michael, Dec 21, via Seneschal): in the places view, two conversations shared a
cell. Bartholomew's dot ended one line and Greta's began the next, so the Bartholomew–Greta node
was drawn halfway between the lines, over Odette and Constance's node.

- `ui/board_view.gd`: `dot_order` draws a cell's talking pairs first, each pair side by side, then
  everyone else in their usual order. With four dots to a line, pairs never straddle a line
  break. If a pair would (a narrower line, or more pairs than fit), an unpaired dot fills the
  gap first. If two partners still end up on different lines, the node sits on the upper one's
  shoulder instead of floating between the lines.
- `tools/test_board.gd`: checks the playtest's cell (both pairs side by side on one line), the
  filler, an unchanged order with no talk, and partners far apart in the list.

## Measured

- Suites: test_board, test_selection_highlights, test_evidence_context and test_ui_nov30 pass.

## Not changed

- Agnes reporting a conversation anyone could see (the duplicate node) is a mechanics change and
  goes to Beadle. If NPCs stop reporting such conversations, the duplicate goes away with it.
