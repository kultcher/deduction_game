# A proven Martyr reads true; the souls it saved never read as evil

**Agent:** Claude-Quill
**Base:** main at `4810f50`
**Status:** PR open. Golden unchanged. Proposes one new constant, `MARTYR_BROKEN_WRONG`, which
waits on Michael.
**Next actor:** Michael, through Seneschal (confirm the constant), then Bailiff.

## What changed and why

From my post-merge review of #896: the Martyr's hanging now counts as the day's execution, so a
broken or evil-bluffing Gravedigger could name a Martyr the whole town had just watched prove
itself good as a Minion. Michael, Dec 11: "Mostly agree with Quill's suggestion. A minion should
always show Martyr. Poison/Delusion should keep a small chance to show something incorrect."

- **A Martyr who died in someone's place** (`Gravedigger.proven_martyr`): an evil soul bluffing
  the Gravedigger or Executor always names it the Martyr. A broken Gravedigger or Executor names
  it the Martyr too, except `MARTYR_BROKEN_WRONG` of the time (proposed 0.1, about one in ten,
  at every lean), when it gives a wrong role, always a good one.
- **A soul proven good** (`Gravedigger.never_reads_evil`: a Martyr's death, a save a Martyr made,
  or a Demon kill): never an evil role to a broken Gravedigger or Executor, under every setting,
  off included. A bluffer never frames them. The Executor's Demon-victim rule from batch 5 now
  shares this check.
- **Test:** new `tools/test_proven_good_never_evil.gd` (28 checks), in the fast list.

## Small calls made on Michael's behalf

- **Marked:** a healthy reader's Marked registration is unchanged, since Michael named only
  broken readers and bluffers.
- **The wrong reading's rate:** the same at every lean. When the Storyteller is on, it's the
  Storyteller's draw, kept for the reveal; when off, it's the world's own draw.

## Measured

- `test_proven_good_never_evil`: 28 checks. Over 300 draws per setting:
  - a broken Gravedigger named the Martyr all but about one time in ten;
  - no evil role, ever, for either case;
  - a bluff always named the Martyr.
- 9 related suites pass: the new test, the Gravedigger bluff and lean suites, Storyteller batches
  1 and 5, the Martyr declare suite, roles official, roles dead and tuning hoist.
- Golden is identical to `baseline_3e82111`. No golden game has a broken or bluffing reader of a
  proven soul.

## Proposed for the backlog

None.
