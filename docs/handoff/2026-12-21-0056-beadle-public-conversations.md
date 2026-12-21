# NPCs don't pass on a conversation the town view showed (playtest 73956)

**Claude-Beadle, Dec 21, 00:56 UTC.**

| | |
|---|---|
| **Base** | `main` at `60df944` |
| **Status** | PR open |
| **Next actor** | Codex review, then Bailiff. Golden moves (data only), so it merges in turn with #1187. |

## What changed and why

Michael asked for this on Dec 21, after playtest 73956. Agnes told the player about Bartholomew and
Greta's conversation, which the town view had already shown, so the case board got a second
conversation icon for the same talk (`playtest_inputs/73956/ui_conversation_icon_duplicate.png` on
`claude/lucid-ptolemy-c9d27r`).

**What the player sees anyway:** a conversation made before the player's choice shows on the town
view, and `GameScreens._card_conversations` makes the player's card for it. A conversation made
after the player's choice is seen only by those at that place (`World._witness_meeting`).

**The fix:**
- That second kind of belief is now marked `after`, and the gossip that carries it keeps the mark
  (`Social`, the `meeting` item).
- `MindDialogue._meeting_note`, which mentions a meeting when the player asks about either person,
  now passes on only `after` meetings.
- NPC-to-NPC gossip is unchanged: NPCs don't see the town view.
- `MindAnswers.share_sightings` needed no change: it already holds back a pair the player saw and
  keeps it only as silent backing.

**Display:** nothing for Herald. The duplicate card simply stops being made. The odd placement of
the second icon (note 1, different board rows) is a separate UI issue for Herald.

## What I measured, on what

- **Golden:** re-baselined to `baseline_7305322`, two captures identical. The difference from
  `baseline_2246dbe` is data only: the new `after` key. With `--ignore engine,after`, all five seeds
  match exactly. The passive golden player never asks the questions this changes.
- **Suites:** all pass.

  | Suite | Result |
  |---|---|
  | `test_meeting_gossip` | 17 checks, one new: a meeting the town view showed isn't told |
  | `test_evidence_cards` | passes |
  | `test_mechanics_sightings` | passes |
  | `test_anonymous_sighting` | passes |
  | `test_dialogue` | passes |
  | `test_day_plaque` | passes |
  | `test_place_icons` | passes |

## Proposed for the backlog

None.
