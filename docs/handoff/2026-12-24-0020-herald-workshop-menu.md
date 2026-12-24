# The Workshop without its "Answer / inspect" window

- **Agent:** Claude-Herald
- **Base:** main at dc47cc2d, with main merged in before the PR
- **Status:** ready for review. Presentation only: no change to how a case is judged.
- **Next actor:** Bailiff for review; Michael for the draft wording below.

## What changed (Michael, Dec 23)

- **The window and its menu entry are gone,** with the code behind them. So are the "Answer", "Details" and
  "Inspect" buttons that opened it. The choices on the cards are as they were.
- **What only the window could do is on the right-click menu:** changing what a circumstantial card holds,
  opening a Trace Chain or Whereabouts card in its tool, doubting a report instead, removing a
  contradiction, and naming who was with the Augur on a Hot reading.
- **Double-click** opens the tool for circumstantial, Trace Chain and Whereabouts cards, and starts a link
  on any other card.
- **Shortcuts:** a "?" along the bottom lists them, the Diabologue's Workshop page has the same list, and
  the right-click entries show theirs. They're gone from the Fullscreen tooltip.
- **Tooltips carry what else the window said:** why a challenge choice is greyed, and who a Whereabouts card
  fits and why.

## Small calls made on Michael's behalf

- Cards made in a tool keep a corner button, now "Open", so the tool can be found without knowing the
  double-click.
- Double-clicking a card's Link button leaves the link started, instead of refusing to link it to itself.

## No longer shown

- "No supporting claim" for an outing put down to a gift. "Unexplained" does the same job.

## Wording

- **Approved (Michael, Dec 23):** every new line in this PR but the two below.
- **The gift explanations are kept,** in the card's tooltip (Michael, Dec 23): what a Warden's guard does and
  doesn't prove, and so on. Seven are the old text, checked against today's rules.
- **Drafts for Michael:** the Martyr's and the Confessor's. The old lines had the Martyr choosing someone and
  the Confessor visiting; now they declare and summon.

## Measured

- `test_workshop_menu` (new, on the fast list): 40 checks. The nine suites that used the window now use the
  cards and the menu, and they and eleven other Workshop suites pass.
- Looked at a render at 1920x1080. It caught the "?" list opening at full height, now fixed and tested.
