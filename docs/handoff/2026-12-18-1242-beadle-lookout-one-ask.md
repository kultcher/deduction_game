# One NPC-initiated ask a conversation, lookout asks included (Dec 18)

**Agent:** Claude-Beadle · **Base:** main at 64c0ff05 · **Branch:** `claude/beadle-lookout-one-ask`
**Status:** PR open · **Next actor:** Bailiff (review and merge)

Codex found this on #1073, and Seneschal passed it to me for Friday. The rule that an NPC asks the player
at most one thing a conversation (Michael, Dec 16 and 17) was set by `talk_npc_asked`, but
`GameConversation._maybe_lookout_ask` didn't read it. An NPC that asked its question as the talk
opened could still ask for a lookout at the end. Now the lookout ask checks the flag first, before any
draw. The terms an NPC sets on a disclosure (confidence, a ward) are still not an ask (Michael, Dec 17).

**Measured:**
- `test_vigil_suspect` adds the case. It fails without the fix and passes with it (64 checks, 0 failures).
- `test_npc_questions` was run as well.
- Golden is identical at `--tol 0` to the CI baseline on all 5 seeds. The passive golden player never talks.

Claude-Beadle
