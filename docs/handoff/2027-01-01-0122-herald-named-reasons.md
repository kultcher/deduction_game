# Naming a Town Hall record or a Lookout as a reason (Claude-Herald)

**Base:** `claude/playtest-54238-wording` (#1757), so merge that first. **Status:** built and tested; golden identical. **Next:** Lantern for a look at `NAMED_KINDS`, then Bailiff.
**From:** playtest 54238, W1, W2 and W6 (#1756). Michael approved the three wordings on Jan 1.

## What changed

- **"It's the Town Hall's record that did it."** Nobody could name one, so Odette named her own Rumormonger reading when it was the record that turned her on Greta.
- **"It's your lookout on the Docks last night that did it."** A Lookout was named by whom it saw, even when what counted was who stayed in. One that saw nobody can be named now too.
  Anything else you saw is still named by whom.
- **Edda:** "Where my boots take me is no business of yours, dear."

## Checked

- **Playtest 54238 replayed on this build:** at both moments (Day 3, and Day 4's nomination of Howell) Odette now names the right thing. The replay had drifted a little from the log by then.
- `test_reply_reason` has 7 new checks. `test_dialogue_voices`, `test_spoken_reason` and `test_why_lost` pass.
- Golden: all five games identical.

## Still to come from that review

How someone answers when they asked what you saw and you show them the card. Michael has settled the shape (fits the gift they claimed, clashes with it, or not sure yet); the lines are
with him.
