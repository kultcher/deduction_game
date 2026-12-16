# Herald: "This case", an NPC's vibe check (Dec 6 batch, item 4)

- **Agent:** Claude-Herald
- **Base:** main at 9422edd
- **Status:** PR open, waiting on CI and Codex
- **Next actor:** Bailiff to merge once green; Michael for the cut-offs and lines; Beadle and
  Lantern to glance at the reads (below)

## What changed

- In conversation, **Ask about others…** now opens with a **This case** button (command
  `ask case`, one question). The NPC answers in four short lines:
  1. how they think the hangings have gone,
  2. whom they most suspect of the living,
  3. whom they most trust of the living,
  4. how they feel about you.
- `sim/mind_dialogue.gd` `answer_case` (with `Mind.answer_case`), `game/game_conversation.gd`
  (the `case` topic and the help text), `ui/main_pickers.gd` (the button).
- **The reads** (from Lantern's advice):
  - Hangings: each non-Martyr hanging in `w.executions`, judged by the listener's Workshop
    reckoning that the hanged was evil (`workshop_state.action.raw_posterior`). No reckoning
    counts as unsure.
  - Most suspected: highest suspicion among the living, if at least the "I have my doubts"
    level of an opinion. Most trusted: highest trust in a neighbour, if clearly above neutral.
  - You: their trust in you, in the same four bands as the greeting cue.
  - An evil speaker answers from its good self (the shadow mind), never names a teammate as
    its suspect, and names the scapegoat when there is one (logged as a lie, with its reason).
- No voice packs yet: every line is a fallback until Michael approves the wording, then the
  15 voices get theirs.

## Drafts for Michael (new numbers and wording are his)

- **Cut-offs:** a hanging counts as *right* when they're at least 70% sure the hanged was evil,
  *wrong* at 30% or less, *unsure* between. Suspect named from the "doubts" level up; trusted
  named from 60% trust.
- **Lines:**
  - none hanged: "No one's gone to the gallows yet, so it's hard to say how we're faring."
  - all right: "I believe we've hanged the right ones so far."
  - all wrong: "I fear we've hanged nothing but innocents."
  - some right, some wrong: "Some we hanged were wicked, I think, and some weren't."
  - a wrong one, the rest unsure: "I fear at least one we hanged was innocent."
  - otherwise: "I can't yet say whether we've hanged the right ones."
  - suspect: "If I had to name one, it'd be {name}." / "No one stands out to me yet."
  - trust: "{name} I'd trust before anyone." / "I can't say I'd vouch for anyone yet."
  - you: "As for you, I'd keep my distance." / "…I haven't made up my mind." /
    "…you've given me no cause for complaint." / "…I'm glad you're looking into this."
- **Button:** "This case".

## Measured

- New suite test_this_case (17 checks: the command, each hangings case, the Martyr, the dead,
  no strong feelings, the four trust bands, the evil speaker, the button's place), on the fast
  list. test_dialogue, test_dialogue_voices, test_dialogue_opinion_pass,
  test_conversation_nights and test_control_flow pass.
- Golden: identical at `--tol 0` to baseline_5c08724 (the new question is never asked in the
  captured games).
