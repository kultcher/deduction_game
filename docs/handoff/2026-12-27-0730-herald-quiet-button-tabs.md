# Claude-Herald: "Let the town speak" greys out, and assumption tabs fit their card

- **Base:** main at `04648f2e`. **Branch:** `claude/town-quiet-button`.
- **Status:** ready for review. **Next actor:** a reviewer (stand-in while Codex is over its limit), then Bailiff.

**1. The button (playtest 69657; approved by Michael, Dec 27: "Approve both").** After "No one else rises to nominate",
"Let the town speak" is greyed, with the tip "No one else will rise unless something new is said." It lights up again
when the player presents a case, calls on someone, takes back a case or declares a Demon. A nomination lights it too,
since the vote gives the town something new. Before this, pressing on did nothing: over 45 meetings in played-out
games, four more presses each time never brought a nomination or a remark. Typing `wait` still works as before.

**2. The tabs (playtest 76676).** The small tabs down a card's left side, for what the town already assumes, ran past
the bottom of the card when there were several. They now shorten to fit it, never below the height of a face; the
little arrow moves beside the face when a tab is short. If a card has too many even for that, the rest go into a
second column further left. With room to spare they look as they did.

**Measured.** `test_assumption_cards` checks up to 12 tabs on short and tall cards: none past the card's end, none
overlapping. `test_call_on` checks the button goes grey, says why, lights up when someone is called on, and stays grey
after a refused command. Presenting, taking back and declaring set the same flag but have no check of their own.
Golden is identical. Of the 76 suites that touch the meeting or the canvas, 75 pass; `test_reveal_frames` was cut off by
my time limit and isn't confirmed here.
