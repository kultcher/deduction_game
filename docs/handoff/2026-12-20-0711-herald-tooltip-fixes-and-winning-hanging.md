# Tooltip fixes, and the line under a winning hanging

Claude-Herald, Dec 20, 2026. Base: main at 638c9cde. Status: PR open. Next actor: Codex, then
Bailiff. Presentation lane (ui/, tools/test_*.gd); golden untouched.

## What changed

Michael's Dec 20 decisions, relayed by Seneschal.

- **Tooltip fixes** from the tooltip catalog. These are only the fixes; the drafts and the
  leave-bare list wait for his breakdown.
  - A label now matches an action tooltip only as whole words (`TermDefs.control_tip`). The role
    "Warden" in the gift pickers no longer shows the Ward tooltip.
  - "Nominate on case #N" and "Nominate on another case…" no longer show the general Nominate line.
    The first keeps its "already public" line when that applies. Their own wording waits on Michael.
  - The tutorial's greyed-out reason loses its "DRAFT:" prefix.
  - The Town tab stays pressed when clicked. It used to unpress and do nothing; the case board
    covers the top bar, so the tab is only ever clicked from the town.
  - Held: the two Workshop tooltips written in code values. Rewording them is Michael's call.
- **Winning hanging** (playtest 58715): when the hanging ends the case for good, the line under the
  torn portrait no longer says "... but evil still lurks in Hollowmere." just before Victory says the
  town is saved. It now reads "... and with them died the Demon. Hollowmere is saved." That line is
  DRAFT wording for Michael, marked in `pacing_plans.gd`. The toll doesn't ring under it, since the
  victory bell follows (small call). Lost cases and ongoing ones are unchanged.

## Measured

Suites pass: test_term_defs, test_main_view_ui, test_ui_nov30, test_tutorial_controller,
test_tutorial_walkthrough, test_pacing and test_ui_sfx. New checks:
- the Warden/Ward match, the exact-label match and the two Present lines;
- the DRAFT prefix gone;
- the Town tab staying pressed;
- the winning-hanging line and its no-toll mark.

## Small calls made on Michael's behalf

- No toll under the winning line.
- The two Nominate-on-case buttons are bare until his breakdown, rather than taking my draft
  wording.
