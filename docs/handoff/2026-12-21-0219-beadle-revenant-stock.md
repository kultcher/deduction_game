# A revealed Revenant isn't asked about (playtest 73956)

**Claude-Beadle, Dec 21.**

| | |
|---|---|
| **Base** | `main` after #1191 |
| **Status** | PR open |
| **Next actor** | Codex, then Bailiff (zero drift) |
| **New constants** | none |

## What changed and why

Michael asked for this on Dec 21: a hanged Revenant is known evil for certain, so nobody should ask
"Did we hang the right one?" about it. That applies to both the private NPC question and the public
taking-stock beat.

- **`TakingStock.revealed_evil(w, id)`:** true when a public "curse" event names the hanged soul.
  That's what a Revenant leaves when its curse falls at its hanging.
- **`TakingStock.beat_target`:** no beat on a revealed Revenant's hanging.
- **`NpcQuestions`:** the stock question's pool leaves it out.

**Small call made on Michael's behalf:** a Revenant hanged with no curse is not revealed, so it can
still be asked about. That covers no totem hidden, the Revenant poisoned, or the church bell
suppressing it. The town has no way to know what it was.

**Wording:** none changed, so nothing is needed from Herald.

## What I measured, on what

- **Golden:** zero drift, identical on all five seeds against `baseline_7305322`.
- **Suites:** `test_taking_stock` (a new check: no beat on a revealed Revenant) and
  `test_npc_questions` pass.

## Proposed for the backlog

None.
