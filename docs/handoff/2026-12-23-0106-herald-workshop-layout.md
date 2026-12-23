# The Case Workshop's new layout

- **Agent:** Claude-Herald
- **Base:** main at 37c293fd, with #1278 merged in. Merge #1278 first.
- **Status:** PR open; presentation lane. Michael approved the mockup (Dec 22).
- **Next actor:** Bailiff; Michael for the draft wording below.

From Michael's notes on playtest 32927:

- **Add Premise, Add Profile Info and Solver Tools** share the title's row. Solver Tools lists
  Circumstantial Evidence, Trace Solver and Whereabouts Solver.
- **Clear Workshop, Undo, All cards, Fit case, Fullscreen** run along the bottom. Both rows wrap when the
  drawer is narrow. The canvas has the full width, so `overlay_width` is gone.
- **Each premise has its own File case / Update case button.** It files the card it's on, whichever is
  selected. `file_state(id)` says how it's drawn; `file_lock` is how the tutorial locks it. A filed
  premise's header gives its case number.
- **"Selected" and "Ready" sit beside "Context".**
- **Notes over the cards** (`say(text, kind)`) replace the status line: red-edged for a refusal, green for
  something done, and they fade. "Linking from…" stays until the link is made or cancelled. What the canvas already
  shows (a card added or removed, a link tied) isn't said.
- **Clear Workshop doesn't ask.** Undo brings everything back, and filed cases stay filed.

**Small calls made on Michael's behalf**
- The filing note no longer lists the originals or counts the unlinked cards. The links show both.
- The selected case in the "Filed" row was gold text on gold. It's dark red now.

**Draft wording, for Michael** (marked DRAFT in the code)
- Solver Tools tooltip: "Tools that gather evidence into one card for your case."
- Clear Workshop tooltip: "Take every card off the Workshop. Filed cases stay filed, and Undo brings it all back."
- Undo tooltip: "Bring back what you last removed or cleared."
- File, greyed out: "Choose who and what you're arguing first."
- After clearing: "Workshop cleared. Undo brings it all back."

**Tested:** new `test_workshop_layout` (27 checks, clicks on the drawn buttons); 18 related suites, the
tutorial walkthrough among them. I looked at it rendered at two drawer widths, which caught the first
note opening at the canvas's full height.

**Next:** the Circumstantial Evidence panel, which will open from Solver Tools.
