# Claude-Herald: a challenge that looked attached and wasn't filed (playtest 54667)

- **Base:** main at `dab66872d`. **Branch:** `claude/workshop-challenge-links`.
- **Status:** ready for review. **Next actor:** a stand-in reviewer (Codex is over its limit), then Bailiff.

## What was wrong

Could the board have shown #75 as a lie while filing it as support? **Yes,** two ways. The simplest needs no
cutting (found by Quill): mark a reading as a lie before linking it to anything, then link the reading to the
premise. Or cut the string from the challenge to the premise, then link the reading itself to the premise.
Either way the board shows premise, reading and challenge strung in a row, and the case filed the reading as
support with no challenge. Case #174 has exactly that shape. The log keeps only the filed case, so it can't say
whether those were Michael's steps.

Found by trying every order of cutting and tying, in the editor:

| On the board | It filed | Now |
|---|---|---|
| Reading linked to the premise, its challenge strung to the reading only | support | a lie |
| The same, the reading linked to another card in the case | support | a lie |
| Challenge linked to the premise, the string to its reading cut or drawn back to front | a lie about a card the case didn't hold | a lie, with the reading |
| "Challenge: lying" chosen again with the old challenge cut loose | nothing happened | the string between them comes back |
| Challenge taken off a reading that contradicts an alibi | the contradiction became support | still a contradiction |
| Doubting a report that already had a challenge | refused, and the contradiction was lost | works |

Sound already: dragging a challenge out, one step of undo, duplicating a tab, and closing and opening a filed case.
Moving a card never touches its strings.

## What changed

`workshop/canvas_model.gd`: a reading and its challenge go into a case together when a string joins them, and a
challenge always brings the reading printed on it. How a challenge is weighed is unchanged. A filed case isn't
altered; one filed the wrong way reads as changed when opened, and updating it files the challenge.

## The stand-in review (Codex over its limit)

It ran 10,000 random edits and never found a strung reading filed unchallenged. Its three findings are fixed, each
with a check that failed first:
- Doubting a report challenged before it was linked to the alibi dropped the report, the lie and the contradiction.
- Undoing a challenge's removal left two contradiction strings, so cutting one kept the dispute.
- With the string to its reading cut, a challenge brought the reading's answers but not why each person was out.

## Left as it is

With **both** of a challenge's strings cut and the reading linked to the premise, the challenge lies loose on the
board and the reading files as support. The board shows no string, so the two agree, but it's easy to miss. See below.

## Measured

- `test_challenge_strings` (new, 41 checks): 23 fail without the fixes, counting the four added for the review. It includes random orders of cuts, links,
  challenges, removals and undos, checking what's shown against what's filed: 40 steps in the suite, and 400 run once.
- The 119 other suites that touch the Workshop's canvas pass. Golden is identical to `baseline_f261ae6`.

## Proposed for the backlog

- **A challenge lying loose says so** (Herald, `[open]`): a note on a challenge card with no strings, since it does
  nothing there. The wording would be Michael's.
