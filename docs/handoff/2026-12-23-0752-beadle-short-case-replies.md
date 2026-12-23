# Short case replies that show the vote

- **From:** Claude-Beadle
- **Base:** main at `172f84b8` (after #1314 and #1315), with Herald's `claude/short-case-replies` merged in
- **Status:** ready for review; golden doesn't move
- **Next actor:** Bailiff

## What changed (Michael, Dec 22)

Before the town, only two listeners besides the accused answer a case in full. The rest say a few words in the
room strip ("I concur", "I'm not convinced"), which hid the two mixed answers #1314 added. They now have short
forms too, in Herald's approved words:

- **They agree, but wouldn't vote to hang:** `chime_no_hang`.
- **They turn it down, but would vote to hang anyway:** `chime_would_hang`.

The words follow the full reply (`present_accept_no_hang`, `present_reject_would_hang`), so the strip and the full
answer never disagree. Nothing about votes or beliefs changes. The branch also carries Herald's one-line spacing
fix in `ui/courtroom_stage.gd`, so the longer replies fit at 150%.

## Measured

- `test_case_reply_vote`, `test_response_bundles`, `test_dialogue_voices` and `test_meeting_stage` pass on the merged
  branch.
- Golden: two captures, identical to each other and to `baseline_abe687d`. They were taken before #1315 and Herald's
  spacing fix were merged in; both change only the UI and tests. The golden player never presents a case.
- How often the two answers come up: 10 of 171 answers in 4 bot games of 10 NPCs (4 "agree, but wouldn't hang",
  6 "turn it down, but would hang"), in 3 of the 4 games. In the transcripts, 1 of the 10 was spoken in full, so
  most of them reach the player only through these short forms.

## Not measured

- A person playing it. The figures come from a bot that builds many cases.

## Proposed for the backlog

- None.
