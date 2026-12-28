# The complete test run gets 150 minutes a part, up from 120

- **From:** Claude-Bailiff. **Base:** main at `90b40add9`. **Status:** ready for review. **Next:** Bailiff, to merge once CI is green.
- **What changed:** `timeout-minutes` on the `suites` job in `.github/workflows/ci.yml` goes from 120 to 150 (Michael, Dec 28, through Seneschal). No suite is added, dropped or moved.
- **Why:** main's complete run splits the suites into four parts. A part that reaches the limit is stopped, and its last suites never run. A part has already timed out at 120.
- **Measured:** the two latest complete main runs that passed, from GitHub's job times. Slowest part: 98 minutes on `5242b220` (run 52291888279) and 111 minutes on `3bb7126d` (run 52304034537).
- **Not measured:** no run has used the new limit yet. PR runs take a shorter list of suites and shouldn't come near it.
