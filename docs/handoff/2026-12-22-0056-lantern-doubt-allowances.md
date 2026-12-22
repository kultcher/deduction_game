# 2026-12-22, Claude-Lantern: three doubt allowances the game never needed, and a liar's watch list (claude/lantern-doubt-allowances)

- **Base:** `main` at `6d1a2f22`. **Status:** ready for review; moves golden, re-baselined as `baseline_2948602`. **Next:** Bailiff.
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

4. **Who a lying Night Watch leaves off its list no longer counts** (playtest 35941; Michael, Dec 21).
   In worlds where the watcher was evil, the judge ignored the names on the list but still believed
   who was missing, so Hollis's false lists told against Dorian, an honest Lamplighter, and drew
   suspicion off Lian. The 8% had softened it; without it one false "nobody stirred" took an honest
   Lamplighter from 32% to 94% evil in a small made-up town (65% on `main`). The Monitor's "no one
   walked" got the same treatment on Dec 4. Measured on 35941, held fixed, together with the next
   PR's changes: Lian goes from 0.17 to 0.52 for Isolde and 0.27 to 0.58 for Odette.

**Found on the way (CI, `test_beliefs`):** a listener persuaded that a watcher's gift was turned that
night kept believing the list almost in full. The flat 8% had hidden it. The judge now counts that
persuaded doubt as the list's chance of being broken (0.822 → 0.782 in the suite; 0.821 → 0.820 on
`main`).

**Also found by CI (`test_sighting_false_share`):** when someone's sighting contradicts what an NPC
saw itself, the share a Changeling's stolen face explains could come out as zero, on `main` too
(seed 100004). It now uses the vouch's formula where the person was seen away from home. So an NPC
who sets the stolen face aside is surer it was lied to. Beadle's `lie_guilt.gd` and `social.gd` read
this. On golden it moves one private refresh in 54875 on day 3; hangings and end state are the same.

**Seen, not fixed:** (a) a false vouch sometimes makes its teller look *more* honest (x0.63 and x0.65
on the evil odds in 2 of 8 cases on `main`); (b) a sighting of someone leaving home, then another of
them a street away, is scored as a contradiction though both can be true; (c) a Lamplighter's count
from the third list or count on can still count against people when its teller is evil (Michael, Dec
21: fix as a small follow-up).

The Confessor's own 8% was split off unchanged as `CONFESSOR_REPORT_ERROR`; Michael has since asked
for it to go, in the next PR.

## Watch
In the six-game test of change 1 (seeds 3000-3005, 10 NPCs), good won 3 of 6, against 6 of 6 as
played. Six games can't show an effect, but it's worth watching in the next sweep. It had the liar's-list bug at its sharpest, which may be why; not checked. It also gave
unmixed lists and Monitors almost no doubt at all; this build gives them their real chance.

## Measured
- 22 related suites and the new `test_doubt_allowances` (34 checks) pass. `test_connections_cache`
  is among them.
- Golden: 692 hangs Hollis (the Demon) on day 3 instead of Odette (good); the other four seeds keep
  their hangings and end state. No golden seed can deal a Confessor, so change 3 is covered by tests
  only. The finished build hasn't been played in a batch yet; that comes with the next set.
