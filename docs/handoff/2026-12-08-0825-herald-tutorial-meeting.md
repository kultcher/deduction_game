# Herald: the Day 1 meeting tutorial steps (supersedes Argon's #878)

- **Agent:** Claude-Herald
- **Base:** 6037fa5c
- **Status:** PR open
- **Next actor:** Bailiff (review and merge; close #878)

## What changed and why

Bailiff asked me to supersede #878 because it conflicted with main after #870 and #879, and
Argon can't easily act on it. This PR keeps Argon's commit 8dd291e as is (see
`docs/handoff/2026-12-08-0737-argon-tutorial-meeting.md` for what it does: the Day 1 meeting
split into three steps that advance on game state, with a new `votes` condition). On top of it:

- **The merge with main.** The conflicts were in `ui/tutorial.gd` and `docs/tutorial_steps.md`.
  Both sides had added a step condition, Argon's `votes` and main's `pending_request`, so both
  are kept, in the header comment, the docs table and `_done()`.
- **Tutorial wording.** The two placeholders become draft lines in the same voice as the rest.
  The d1_meeting line no longer runs ahead of its step, which now ends at the first nomination:
  - d1_meeting: "DRAFT: The town meets each evening. Let the town speak: someone will soon put
    a name forward."
  - d1_nomination (was "NOMINATION PLACEHOLDER"): "DRAFT: A nomination puts someone on trial.
    Hear the case for and against, then cast your vote. The most votes puts them on the block."
  - d1_meeting_end (was "END MEETING PLACEHOLDER"): "DRAFT: The votes are in. A tie clears the
    block, and the first meeting often hangs no one. Close the meeting when you're ready."

Like every tutorial line, these are drafts. Michael's wording comes later.

## Measured

`test_tutorial_controller`, `test_tutorial_kit`, `test_tutorial_walkthrough` and
`test_tutorial_case` pass on the merged tree. This is the presentation lane (`ui/`, tests and
`.md`), so golden is skipped.
