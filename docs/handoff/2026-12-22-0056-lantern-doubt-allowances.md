# 2026-12-22, Claude-Lantern: three doubt allowances the game never needed (claude/lantern-doubt-allowances)

- **Base:** `main` at `6d1a2f22`. **Status:** ready for review; moves golden, re-baselined as `baseline_eb2f725`. **Next:** Bailiff.
- **Asked by:** Michael, Dec 21 (through Seneschal), from the night-walk measurements in
  `docs/design/nothing_explains_it.md`.

## What changed
1. **A Night Watch list or Monitor report has no flat 8% error.** It's doubted only as far as its
   watcher may have been poisoned or Delusional. For the Night Watch the 8% had been added on top of
   that chance. Lists the judge doesn't weigh as a whole (a third list, the listener's own) and
   Monitor reports relied on the 8% as their only doubt, so they now carry the watcher's real
   chance (`SourceDoubt.unmixed_error`).
2. **"I was home" for walkers only.** A good person out who said "home", or refused to say, is a
   1-in-5 lie only for a claimed walker or someone with no claim; with a stay-at-home claim it's 1 in
   50. The older rates stay for the Unrequited, a lie since excused, and a Sexton on the night they
   tolled.
3. **The Confessor's summons fades as an excuse.** While anyone alive that night has claimed or
   reported as the Confessor it counts in full; otherwise by how many of that night's living
   haven't claimed another gift. Michael's note is beside it: "we may need to revisit this when we
   add good NPCs that can lie". The "lie about me" check (`sim/lie_guilt.gd`) reads the same rule.

**Found on the way (CI, `test_beliefs`):** a listener persuaded that a watcher's gift was turned that
night kept believing the list almost in full. The flat 8% had hidden it. The judge now counts that
persuaded doubt as the list's chance of being broken (0.822 → 0.782 in the suite; 0.821 → 0.820 on
`main`).

The Confessor's own 8% was split off unchanged as `CONFESSOR_REPORT_ERROR`; Michael has since asked
for it to go, in the next PR.

## Watch
In the six-game test of change 1 (seeds 3000-3005, 10 NPCs), good won 3 of 6, against 6 of 6 as
played. Six games can't show an effect, but it's worth watching in the next sweep. That arm also gave
unmixed lists and Monitors almost no doubt at all; this build gives them their real chance.

## Measured
- 22 related suites and the new `test_doubt_allowances` (34 checks) pass. `test_connections_cache`
  is among them.
- Golden: 692 hangs Hollis (the Demon) on day 3 instead of Odette (good); the other four seeds keep
  their hangings and end state. No golden seed can deal a Confessor, so change 3 is covered by tests
  only. The finished build hasn't been played in a batch yet; that comes with the next set.
