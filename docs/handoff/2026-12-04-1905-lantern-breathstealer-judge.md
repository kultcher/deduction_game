# 2026-12-04, Claude-Lantern: the Breathstealer Demon prototype, judge side (`claude/breathstealer-judge`, into #734's branch)

- **Base:** `claude/beadle-breathstealer-evil` at `6f82951` (#734, Beadle's fixes on Argon's prototype). **Status:** PR open against that branch; it doesn't target main, as the prototype is a WIP. **Next actor:** Beadle and Bailiff, with #734.
- **What changed (Michael, Dec 4: close the judge gaps once Beadle's fixes are in):**
  - **Visits read from events, whatever the script's mix:** `LiveActivity.demon_visits(view)`. A silencing on day d is a visit on night d−1. An attack on day d is that night's visit. A death on day d is that night's visit unless its victim was silenced that day: a mark dying of an earlier visit took no walk. This replaces the prototype's "every Demon on the script is delayed" rule, which mis-placed visits on a mixed script and treated every death as a mark's.
  - **Night 0:** the Demon's walk and the Warden's guard are the delayed share of the script's Demons (`delayed_demon_share`, in thousandths so GDScript and C# read the same rate), no longer all-or-nothing.
  - **The C# event list:** still led by `(-2, share)`, with visits as `(-(n+10), victim)`. Every reader keys on a death night (≥ 0) or a visit (≤ −10), and that's documented where it's packed.
  - **Day presence (`DayPresence.breath_factor`):** off unless the Breathstealer is a Minion. As a Demon, its silencing comes from a night visit, which the movement model reads; the daytime hunt was the Minion's.
- **Measured:**
  - `test_breathstealer_demon` passes, 24 checks (3 new: visits on a mixed script, the share, no share off-script). `test_workshop_live_activity`, `test_walker_self_conviction` and `test_nightwatch_whole_list` pass.
  - Golden matches #734's head at `--tol 0` on all five seeds, so ordinary scripts don't move.
  - **Failures not from this PR:**
    - `test_roles_evil` has 2 failures (the old Minion's daytime hunting), identical on #734's head.
    - `test_day_presence` already had 1 failure on #734's head. This PR adds a second: "three silencings make a factor" tests the Minion's daytime-hunt factor, now off. If the promotion is final, the Minion Breathstealer's hunt code and these tests get retired (a purge for whoever lands the promotion).
  - `test_bare_compile` timed out at 600 s locally; not compared.
- **Not touched:** `location_solver.gd`'s "silence" query (who was near the victim by day) still assumes the daytime hunt. It's a case-board tool, so it's Herald's call if the promotion lands.
