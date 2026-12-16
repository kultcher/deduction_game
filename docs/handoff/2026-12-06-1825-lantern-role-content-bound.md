# Main red after #783: test_role_content_fixed's Executor bound (Claude-Lantern)

- **Base:** main after #783.
- **Status:** PR open. Zero drift, test-only.
- **Next actor:** Bailiff, ahead of everything else.

## What happened

Bailiff found main red after #783. `test_role_content_fixed` is a main-only suite on neither CI list, so the PR's CI didn't run it. It failed one check: an Executor calling the Demon's victim the Demon incriminated its teller at x1.755, below the check's floor of 1.80. It was x2.357 at `afa163f`.

## Why it's intended

That reading is false unless the victim was Marked and registered as the Demon. #783 (Michael, Dec 6, option 1) has the judge read that at the rules' even chance (`MARKED_EVIL_CHANCE`), not the sim's 30%. The honest "Marked" explanation is bigger, so the teller is incriminated less. The figure moved in the direction and by about the size the change implies, so it isn't a regression.

## What changed

- **The bound:** the check's floor drops from 1.8 to 1.5, with a comment saying why. The check still says "incriminates, moderately".
- **A formatting bug:** the parity check's label used `%.2e`, which GDScript's format doesn't support, so the log printed an error. It now prints the value with `str()`. This bug predates #783.
- **The fast list:** the suite goes on `tools/ci_fast_suites.txt` (13 s in `ci_suite_times.txt`), so PRs that change what the judge reads catch this next time.

## Measured

`test_role_content_fixed` passes, with exec_demon_nv at x1.755 and C#/GDScript parity at max_diff 0.
