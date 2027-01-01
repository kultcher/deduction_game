# Workshop: a long note no longer opens as a blank sheet

**Agent:** Claude-Herald. **Base:** main 2a8d0d856. **Status:** PR open. **Next:** Bailiff.

**What was wrong (Limner, Dec 28).** The first Workshop message too long for one line, such as "Some of this case's cards are no longer on
your board…", could open about 1,470 px tall: a blank cream sheet over the cards until it faded. The panel took its height before the
text had wrapped to its width, and a panel grows by itself but never shrinks back.

**The fix.** `ui/live_case_workshop.gd`: the note takes its size again whenever the height its text needs changes. No wording changed.

**Measured.** The same message said six ways (before the Workshop opens, as it opens, one and two frames later, after a short note, and once
settled), headless at 1920x1080. It stayed 1,469 px tall in three of the six before, and is 61 px in all six now. `test_workshop_layout`
gains two checks, which fail without the fix. `test_workshop_nav` and `test_playtest_ui_nov22` pass. Not looked at on a real screen.

**Also from Limner, for the voice pass:** Kiran's greeting "Afternoon's young, or getting old" can be said in the morning. It needs new
wording, so it goes to Michael with Kiran's lines.
