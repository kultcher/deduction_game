# Dec 11, Claude-Vagabond: evil looks again at a lie before telling it (claude/vagabond-lie-recheck)

**Base:** main `4810f503`. **Status:** open. Golden is expected to move, and this re-baselines
when its turn comes, after the PRs ahead of it. **Next actor:** CI and Codex, then Vagabond for
the baseline, then Bailiff.

Michael, Dec 10: evil made up a lie and then stuck with it when new public information
undermined it. The check on made-up readings ran only when the reading was made, at night.

## What changed

- **A second look before the first telling** (`Evil.recheck_lies`). An evil member checks its
  untold lies again wherever it might tell one: its meeting turn, going public, the podium, a
  support speech, gossip, an approach, the gift and night questions, and a neighbour asking in
  private. Nothing happens unless a reading, death, hanging, silencing, ward or curse has become
  public since the last check.
- **It also notices a pointless lie** on that second look: one that accuses only people since
  proven innocent (saved by a Martyr, or killed by the Demon).
- **The same Insight roll, once per problem.** A liar who misses it tells the lie, and isn't
  given another chance each time something comes out. One who notices never slips on it later.
- **An unheard lie is changed in place.** The reveal lists the version it will tell, with the
  original motive and why it changed. If there's no better lie, it's kept quiet.
- **A heard lie can't be changed**, only kept quiet from then on. The same goes for one the liar
  hinted at for an accusation, or a night it has said it was out.
- **Frame memory** (`Evil._keep_frame`) lets go of anyone since proven innocent.

No new numbers: it uses the existing notice chance and margin.

## Small calls made on Michael's behalf

- A lie that's only pointless is never kept quiet. With nothing better, it's told as it is.
- Asked by the player for readings it's keeping quiet, the liar uses the existing "I'll keep to
  myself" line, and never asks for a promise or a ward in return.
- Kept-quiet readings are judged again when the record moves, so one can come out later.
- The reveal's note for a pointless lie is a draft for Michael: "its first version pointed only
  at people since proven innocent, so it told this one instead".

## Tested

`tools/test_fabrication_check.gd`: five new cases (changed in place and listed on the reveal, a
slip stays a slip, a heard lie only goes quiet, commitment by a hint or a route, and no one left
to frame). Nothing was run locally; CI is the check. How often it happens in full games wasn't
measured.
