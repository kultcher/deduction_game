# Evil passes on only what it could have heard (the access check)

- **Agent:** Claude-Beadle
- **Base:** main at `6a926caa` (after #622, seeding)
- **Branch:** `claude/beadle-evil-access`
- **Status:** PR open. Golden unchanged (two captures identical to each other and to
  `baseline_8910713` at `--tol 0`).
- **Next actor:** Bailiff (review and merge). Beadle moves on to the playtest 94541 fixes.
- **Item:** BACKLOG "Passing information on: hidden sources and deliberate seeding" [decided],
  the last piece: the access check on evil's 25% surfacing. Michael set the 25% on Nov 28; the
  access rule is my proposal, which Seneschal slotted in. No new constant.

## What changed

- **Evil keeps what it was told of a gift.** When a good NPC tells an evil one a reading, or claims
  a gift to it, the evil NPC records it in its intel (`Evil.note_heard`): the reading or claim,
  who told it, who first said it and who heard it. Intel is already pooled with the team at evil
  meetings, so teammates learn of it too.
- **It passes such things on only if it could have heard them** (`Evil.plausibly_heard`). Asked
  "have you heard of a <gift>?", an evil NPC (on its 25% roll) offers a reading or a claim only if:
  - it heard it itself; or
  - since then, it has talked with the teammate who heard it, the one who told it, or the one
    who first said it.
  
  A teammate who only learned of it at an evil meeting, and hasn't since talked with any of
  those people, keeps it to itself: saying it would give away that the team pools what it hears.
- **Before this,** evil's 25% drew on hearsay, which an evil NPC doesn't keep (what it hears goes
  to intel), so in practice it had nothing to pass on.
- **`NPC.talked_with`:** each NPC records the last day it talked with each other NPC (pairs and
  evil meetings alike), set in `World._make_pair`.
- **Still never** a reading pointing at its Demon (test_hidden_sources).

## Measured

- **New:** `tools/test_evil_access.gd`, 6 checks (4 at first), on the slow CI list. Over 60 deals:
  - the evil NPC who heard a reading may pass it on;
  - a teammate who only pooled it keeps it, unless it heard that reading itself;
  - once it has talked with the teammate who heard it, it may pass it on;
  - a claim made to an evil NPC is one it may pass on.
  
  The checks fail without the change.
- **Codex on #632:** a reading an evil NPC heard unnamed, then from its reader, stayed unnamed.
  Its own named hearing now names it. A teammate's named hearing, pooled, still doesn't: passing
  the name on would show the team pools what it hears. New check (5 in all), which fails without
  the fix. Golden still unchanged.
- **Codex on #632, second round:** an NPC turned evil by the Revenant's curse lost what it had
  heard while good: it keeps its hearsay, but evil read only intel. It now draws on its own
  hearsay too (it heard those itself), with no double count against its intel. New check
  (6 in all), which fails without the fix.
- **test_hidden_sources:** its evil-rate check planted the reading straight into the evil NPC's
  hearsay. It now tells it the ordinary way. 22 of 80 asked passed it on (0.28, against 0.25).
  28 checks pass.
- **Also pass:** test_seeding, test_social, test_evil_play, test_shadow, test_roles_evil,
  test_mechanics_relays, test_peer_role_gossip, test_npc_interactions.
- **Golden:** unchanged. The bot rarely asks "have you heard of a <gift>?" of an evil NPC.
- **Not measured:** how often this comes up in a played game.

## Small calls made on Michael's behalf

- **"Could have heard it"** counts any conversation with the hearer, the teller or the reader on or
  after the day it was heard, not only one about that gift.
- **Claims count too,** not only readings: a gift claimed to an evil NPC is something it heard.

## Proposed for the backlog

None.
