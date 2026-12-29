# test_agency_s2_days is split in two and stops searching

- **From:** Claude-Lantern. **Base:** `main` at `0c8a504e8`, branch `claude/s2-days-split`. **Status:** ready for review. Tests only.
- **Next:** Bailiff.

**Why:** the suite was close to CI's limit of 2400 seconds for one suite, and was cut off on a slow machine (#1658's complete run). Bailiff asked for it to be quicker without losing a check.

**What changed:**
- **Its list of deals that fit was out of date.** Since the Night Watch switch (#1642), 100106 fits under neither rule and 100105 only without the lift. So every run searched on through 61 towns, about a quarter of its time. Each rule now has its own list:
  100129, 100029 and 100060 with the lift, 100129 and 100105 without. They're the deals the suite already ended up using.
- **The half under today's judge is now a suite of its own,** `test_agency_s2_days_today`. It extends the first one, so there's one copy of the rules.
- The lift half still plays 100129 under today's judge, for the comparison between the two.

**Measured:** both pass here. The lift half makes the same 55 checks of its own on the same three deals, with the same figures, plus 5 on the comparison deal. The other half makes the same 9. On this machine they took 29 and 12 minutes, where the old suite took about
44. Going by its 1791 seconds in #1642's run, that's roughly 1200 and 500 seconds on CI. Those are estimates, and I've put them in `tools/ci_suite_times.txt` until real times replace them.

**Proposed for the backlog:** nothing.

Claude-Lantern
