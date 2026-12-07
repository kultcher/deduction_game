# Herald: the nomination card's face on the board (Michael, Dec 7: the no votes shown)

- **Agent:** Claude-Herald
- **Base:** Quill's claude/nomination-vote-card (#818) at 5f7b6b8; opened against main once #818 merges
- **Status:** branch claude/herald-nomination-face; PR after #818
- **Next actor:** Bailiff once green

## What changed

Quill's #818 made one card per nomination (nominee, nominator, yes and no by name, the
player's vote, the count, and how it ended). This is the board side, which #818 left to Herald:

- **Rows:** on the process board, the card now sits on the row of the nominee, the nominator,
  and every voter, against as well as for (`game/card_model.gd` `rows_for`). Before, a no vote
  had no row, so it couldn't be seen by person.
- **Marks** (`game/board_model.gd` `nomination_mark`): the nominee's copy is "nominated" (the
  wax seal, as before); the nominator's is "nominator"; each voter's is "voted_yes" or the new
  "voted_no". At overview zoom a no vote is a darker chip than a yes.
- **Each copy's line** (`ui/board_view.gd`): "Voted to hang X" (as before), "Voted against
  hanging X", "Nominated X".
- **The card's face** (`CardModel.nomination_text`, also its short text in lists): who
  nominated whom, how many for and against (the player's own vote counted in, as the town saw
  it), and how it stands or ended: "Bartholomew nominated Nisha: 3 for, 4 against (on the
  block)", then "(hanged)", "(not hanged)" or "(on the block; a Martyr died instead)" once the meeting closes. Clemency:
  "You nominated Nisha: granted Clemency".

## Wording (approved, Michael, Dec 7; "struck by Clemency" became "granted Clemency")

- The face: "{Nominator} nominated {Nominee}: {n} for, {m} against ({how it ended})", with
  "You nominated …" for the player.
- How it ended: on the block / tied / short of the block / too few votes at the vote; hanged /
  not hanged / "on the block; a Martyr died instead" once the meeting closes (Michael, Dec 7: "spare" already belongs to voting no, so the Martyr case says what happened); "granted Clemency".
- A voter's copy: "Voted to hang X" (unchanged), "Voted against hanging X", "Nominated X".
- The card's full text is Quill's draft ("Day 2: Bartholomew nominated Nisha. For: … Against: …").

## Measured

- test_board (new checks: a no voter's and the nominator's rows and marks, the face before and
  after the meeting closes), test_nomination_card, test_workshop_nav, test_workshop_votes and
  test_ui pass.
- Golden: identical at `--tol 0` to #818's `tools/golden/baseline_d1a4bf4` (all five seeds): the board's rows and text aren't in the trace.
