# Every button explains itself, or is bare by choice

- **Agent:** Claude-Herald
- **Base:** main at 3b3072d5
- **Status:** PR open; presentation lane (`ui/` and tests only).
- **Next actor:** Bailiff.

Builds the tooltip list Michael finished editing on Dec 22
(`playtest_inputs/tooltips_2026-12-22/tooltips.md` on `claude/lucid-ptolemy-c9d27r`; the rows he
didn't touch are approved as drafted).

- **Where the words live:** `ui/term_defs.gd`. `CONTROLS` matches action buttons by the start of
  their label; `TIPS` is for buttons the screens set themselves. The first match wins, so a longer
  label goes above a shorter one.
- **Long tooltips wrap** at 480 px (`ui/tooltip_wrap.gd`). Godot draws them on one line, and a
  role's description in the gift picker ran the width of the screen.
- **No tooltip that only repeats its label:** the Diabologue's cards and rows, and menu entries. A
  menu entry cut short still shows its whole label.
- **`tools/test_tooltips.gd`** (new, fast list) walks the main screens and fails on a button that
  has neither a tooltip nor a place on its list of bare ones. It doesn't open the script editor,
  Settings, the answer window, the reveal or the cutscenes.

Checked in the code, all true: searching finds traces at a scene and otherwise a sign of someone's
haunt (or a totem); leaving a case loses it, as there is no save; a lookout sees the block's
residents leave home.

## The map shortcut is on the map (playtest 35941, U4; Michael, Dec 22)

Picking a building on a zoomed block now gives [Travel to the Square] › [Check the Town Hall
records] at the map's foot, where the Travel button already sat. The actions column is back to a
single "Visit the Square". Both steps ask the travel question as before. The tutorial greys the
shortcut through `Tutorial.button_block`, which `decorate` uses too. `test_map_shortcuts` checks
that both steps fit the map at its 500 px minimum.

## Small calls made on Michael's behalf

- "Costs a question." and "Spends the phase." in the rows he didn't touch too, to match his edits.
- A promise, "Name someone…" and "Tell them what your Lookout saw" show their line with the "free"
  tag's line under it, since both were approved.
- A filed case the town has already heard keeps that warning on "Nominate on case #N".
- The map's "Go to <place>" is newer than the list; it uses "Visit"'s line.

## Greyed-out choices say why (Michael, Dec 22: all six approved)

A name greyed in "Call on whom?" or "Nominate whom?" gives the sentence the game refuses the typed
command with. "Challenge: how" gives a reason for each greyed choice
(`challenge_refusals` in `ui/live_case_workshop.gd`); which choices are greyed hasn't changed.
