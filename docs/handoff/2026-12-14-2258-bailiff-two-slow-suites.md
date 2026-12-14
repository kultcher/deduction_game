# 2026-12-14, Claude-Bailiff: convert test_known_lie_role and test_delayed_demon_credit (claude/nice-mayer-naok85)

**Base:** 8e8ab96 (main after #1031). **Status:** PR open; tests only.
**Next actor:** Beadle or Quill reviews coverage (Michael asked for the owning lead's review); then
Bailiff merges when CI and Codex are green.

## What changed and why

Michael (Dec 14, via Seneschal) asked me to convert the two longest suites to the Dec 13 test
rule after the F11 audit found they set the slowest CI shard: test_known_lie_role took 593–1117 s
and test_delayed_demon_credit 157–727 s across recent runs. Both searched for an *outcome* by
playing whole games: up to 120 ten-NPC games to day 3 looking for a Gravedigger reading of a
hanged good soul, and up to 60 games to day 4 looking for a Warden who believes in a save.

Both now find a deal by its **setup alone** (`FixtureSeeds.search_deal`, at most 16 deals, seven
NPCs) and fix only the inputs the scenario needs through the **scripted-case route**
(`sim/scripted_case.gd`, the tutorial's production route, already used by
test_breathstealer_demon and test_own_gift_doubt). The game decides everything else.

- **test_known_lie_role:**
  - **Setup:** a good Gravedigger with no burden on its gift, a plain Demon and no Martyr.
  - **Scripted inputs:** day 1's one nomination of a good soul B, with just enough yes votes to
    hang B. B has no burden and isn't the Clerk. The night-1 kill and poison go to a third soul.
  - **What the game decides:** the Gravedigger's own night-1 gift reads B. The test checks that
    the reading is right, then runs the original four `LieGuilt.reading_false` checks unchanged.
- **test_delayed_demon_credit:**
  - **Setup:** a Breathstealer deal with a good Warden that has no burden, isn't the night-0 mark,
    and has no Brute or Poisoner in play.
  - **Scripted inputs:** the night-1 visit to a ward, the Warden's night-1 guard on that door, no
    guard on nights 0 and 2, and no nominations.
  - **What the game decides:** the real night resolution. The test checks that the Warden
    believes in the night-1 save, with night 2 quiet, then runs the original checks unchanged.

Small calls made in writing them:
- Seven NPCs instead of ten: the checks are about one listener's judgement, and the ten-NPC town
  took 57 s just to reach day 3.
- B isn't the Clerk. The checks have a Clerk's reading name B's role, and a second soul telling a
  Clerk's reading of the Clerk is a known lie for that reason alone. Two of nine search starts hit
  that before the filter.

## What I measured (local, Linux container)

| Suite | Before (CI) | After (local) | Alternate search starts | Fault check |
|---|---|---|---|---|
| test_known_lie_role | 593–1117 s | 6 s | 9 of 9 pass (+0, +77, +300, +1000, +5000, +9000, +12345, +20000, +40000) | No hanging (votes "fail") → the first check fails |
| test_delayed_demon_credit | 157–727 s | 13 s | 9 of 9 pass (+0, +77, +200, +400, +1000, +5000, +9000, +20000, +40000) | No guard on night 1 → the save check fails |

Before the setup filters, one start (+20000) found a Marked B, and a Marked soul reads as evil. The
Gravedigger's reading was wrong, so the suite failed loudly instead of passing on a bad case.

## Not changed

- **The CI lists.** test_known_lie_role stays main-only, by standing decision. Both now run in
  well under 15 s, so either could join a PR list if its owner wants; that's for Beadle or Quill
  to say.

## Follow-up commit

- **Weights.** `tools/ci_suite_times.txt` now carries this PR's Linux CI times: test_known_lie_role
  4.0 s (was 1093.1), test_delayed_demon_credit 6.1 s (was 397.7).
- **Beadle's nit.** The hanged soul is no longer in its own list of yes voters.
