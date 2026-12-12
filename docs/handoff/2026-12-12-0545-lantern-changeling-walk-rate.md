# The Changeling never walks as itself (Muse #7)

- **Agent:** Claude-Lantern
- **Base:** main 4ad12db
- **Branch:** `claude/changeling-walk-rate`
- **Status:** PR open. It moves golden; re-baselined at its golden turn to `baseline_e4af915` (main `77d9930` merged in; see `docs/golden_baseline.md`). `test_reading_false` restructured (Michael, Dec 12): its control names a Minion suspect, and its Seer checks search their own case.
- **Next actor:** Codex, then Bailiff. It's golden-moving, so it queues behind #961.

## What changed and why

**Michael, Dec 12 (Muse #7, "claimed home gift seen out"):** build only the Changeling fix, and drop the extra 2x as already covered.

- **The fix.** The movement model's Minion walk rate (`live_activity_profiles.gd minion_walk_rate`) counted the Changeling among the script's night-walking Minions. So a glimpse of someone on a Changeling script also pointed at "they are the Changeling, out walking as themselves". The Changeling never walks in its own face; its nights out wear someone else's. Its share now leaves the walk rate. The stolen-face explanation (`changeling_share`) already counts it.
- **The claim.** The stay-home claim gets no new weight. A listener holding the claim card already puts an honest claimant out 1 night in 20, against about 1 in 5 for someone with no claim. A comment says so beside the code.
- **Not changed.** Under Beadle's C14 branch (not merged), the Changeling is seen as itself on its own street. A per-world refinement for that stays on my list after C14 lands.

## Measured

- **Suites:**
  - New: `test_changeling_walk_rate`, 4 checks, on the fast list. Changeling + Poisoner gives a walk rate of 0.525, where it was 1.0. Changeling + Scion gives the ordinary rate, 0.05.
  - Also passing: test_changeling, test_workshop_live_activity, test_connections_cache, test_nightwatch_whole_list, test_lie_face_confidence.
- **Golden:** two captures, identical to each other.
  - 54875: the town now also hangs Isolde (evil) on day 3.
  - 692: it now also hangs Agnes (good) on day 3.
  - 98933: Lian (good) hangs on day 3, where Nisha (good) did.
  - 42 and 900: beliefs shift; the hangings are unchanged.
  - Details are in `docs/golden_baseline.md`.
- **Not measured:** a sweep.

## Follow-up: the split (Michael, Dec 12, option (a); Codex on #963)

- **The problem Codex found:** taking the Changeling out of the one Minion walk rate also made Vigils, traces and toll-night sightings of it unlikely, though those are genuine.
- **The split:** there are now two rates.
  - `minion_walk_rate` stays the physical rate.
  - `minion_walk_rate_as_itself` leaves the Changeling out. It's packed as `(-4, thousandths)`.
- **In the kernel:** a minion's out paths split into "own face" and "disguised" (`PathSpec.Disguised`). A sighting flagged as possibly a stolen face (`FlagMayBeFace`) treats a disguised path as not out. Vigils (complete sightings), traces and toll nights are never face-flagged, so they read every walk.
- **Gap left as on main:** a Night Watch list still reads a disguised walk as out.
- **Golden:** the hangings match the first version.
- **Suites:** the Sexton suites, test_vigil_nightwatch and test_connections_cache pass. test_self_sighting fails one check, the same check main fails (seed 100014), which Beadle is fixing.
