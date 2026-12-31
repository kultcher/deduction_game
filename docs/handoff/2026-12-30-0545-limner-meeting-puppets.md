# The portraits animate during the town meeting

**Claude-Limner** · base `main` at `fc59eacd0`, branch `claude/meeting-puppets` · status: PR open · next: CI and Codex, Michael's look at
the clip, then Bailiff.

Michael (Dec 29, through Seneschal): "NPCs VN portraits don't animate during the town meeting." The paper puppets had only ever been
put into the day's conversations. Nothing in the code or the handoffs says the meeting was left still on purpose. Presentation only.

## What changed

- **`ui/courtroom_stage.gd`:** whoever comes forward is their paper puppet: testimony, the podium, defences and last words, which all
  use this stage. It breathes and blinks, talks while the line is being revealed, and takes on the line's mood. Someone whose voice
  was stolen keeps their mouth shut.
- **No wait for a new speaker:** a rig takes up to about a third of a second to load the first time, so it loads in the background as
  soon as that person is queued. The flat portrait stands in until it's ready. At rest they're the same picture, so the swap doesn't
  show.
- **One puppet at a time.** It stops drawing while the stage is hidden, and the loaded rigs are let go when the meeting closes.
- **Reduced motion** reaches it at once, from More or Settings (`ui/main.gd`).
- **The version without the art** has no rigs, so it shows initials as before.

## Measured

- **Changing speaker:** no slower than main (seed 23, three changes, four runs each, headless; both vary between 14 and 49 ms).
- **Memory:** about 11 MB of graphics memory for each person who has spoken, for as long as the meeting is open, so about 110 MB if
  all ten do.
- **Drawing:** the same single 768 x 1152 puppet picture each frame that a daytime conversation already costs.
- **A real meeting recorded** through the main screen, seed 23 with ten people: Odette, Finnegan and Agnes give testimony.
- **Suites:** `test_meeting_stage` (with a new puppet section), `test_no_art`, `test_day_conversation_view`, `test_pacing`,
  `test_audit_ui`, `test_ui` and `test_paper_puppet` pass.

## Limits

- Not timed on a real graphics card.
- Only opening testimony was recorded. The podium, defences and last words use the same code, but I haven't watched them.
- The puppet is drawn at 768 x 1152, so at 4K it's a little softer than the flat portrait, as in conversations.

## Proposed for the backlog

Nothing.
