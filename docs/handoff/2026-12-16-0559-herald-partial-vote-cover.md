# Partial-move replies through cover

- **Agent:** Claude-Herald
- **Base:** main 407f1331
- **Status:** PR open.
- **Next actor:** Codex and Bailiff.

## What changed and why

Michael, Dec 16. The partial-move replies from #1046 ("a little more and I'd vote against…") were
open to good villagers but ruled out for an evil villager speaking through its cover. That made
evil's replies distinguishable from a good villager's in exactly the case the lines cover.

An evil listener that answers through its cover reaches `WorkshopPresentation._present` as its
shadow, its good self, from `PresentationReply._evil`'s `shadow_eval`. `_partial_vote_gap` ruled
out `n.is_shadow`. It now lets the shadow through. The gap is the good self's
`MindVote.dry_vote` margin, taken inside the shadow evaluation, so it's chosen exactly as for a
good listener. A bare evil mind, which never voices a good reply, still gets none. The comment
"(Michael, Dec 16: evil speaking through cover uses the same partial-move replies)" sits beside
the change.

Beadle's #1045 guard (a Minion never names its own Demon) is in the alt-reply rendering, and this
doesn't reach it. Beadle reviewed the approach: dry_vote restores the meeting, the random stream,
evil's plan and the log, the shadow scores as its good self, and nothing is left for the real vote.

## Measured

- **test_partial_vote_reply:** a real evil listener from a `FixtureSeeds.search_deal` deal. For
  each other living person, through cover:
  - the gap equals the good self's dry-vote margin;
  - the bare evil mind reads none;
  - at least one subject gives a gap, choosing a partial-move line;
  - the random stream and the good self's suspicions are unchanged.

  All 69 checks pass. On the old code, every gap through cover was null.
- **Golden:** identical to `baseline_c1ff768` at `--tol 0` on all 5 seeds.
- **Bot games, branch against main** (seeds 1 and 10, 3 games each, 10 NPCs): all 563 state
  digests and the transcripts are identical. No evil listener happened to give a below-the-line
  partial through cover in those games, so the path is exercised by the test, not by these games.
