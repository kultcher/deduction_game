# test_agency_s2_days finds its comparison again (Claude-Beadle)

- **From:** Claude-Beadle, branch `claude/beadle-days-suite-towns`
- **Base:** main with #1633 in
- **Status:** PR #1639; Lantern has approved it, and Codex and Bailiff found nothing. Tests only: golden can't move
- **Next actor:** Bailiff

## Why
The suite has been failing on main: "found a deal where today's judge met the same case". It plays each deal under the old and the new rules, and needs one where the player's case is against the same person under both. Town 100014 was the only one, and it no longer fits the setup. It still did just before #1624, which is the likely cause.

## What changed
Only `tools/test_agency_s2_days.gd`, and its recorded time. Lantern agreed to both on Dec 29.
- **The search** runs to 160 towns, not 120, and goes on until it has a comparison. If it finds none, the suite still fails. Town 100129 takes 100014's place among the ones tried first.
- **One check, "the badge adds something on day 1", reads what the badge really added on day 1.** It read that figure after scaling it down to what the evidence is worth on the later day, so it failed wherever the evidence had faded. The check that the badge keeps 0.4 of it still uses the scaled figure. Both are printed.
- **Towns 100162 and 100165 are named in the header.** They fail "a later day moves people no more than day 1", under the old rules only. The case hardly moved anyone there on day 1, so the check has nothing to measure against. Lantern sees no fault in play.

## Small calls made on Michael's behalf
None.

## Measured
- The whole suite, on this branch: 62 checks, no failures, about half an hour. It plays three towns under the new rules, and one of them is compared.
- **Its time in CI:** 1,718 s, against 880 s when it failed early on main. CI stops a suite at 2,400 s. `tools/ci_suite_times.txt` has the new time (it said 780). If it goes over about 2,000 s, split it in two rather than drop a check (Bailiff).
- In 100129 the badge adds 0.0178 for Kiran on day 1, over the 0.01 the check asks for. Scaled for day 4 it was 0.0041.
- **The search past the towns tried first** isn't reached by a normal run, so I ran it once in a throwaway copy, at Lantern's request: nothing tried first, the old-rules half skipped, and the search starting at 100129. It played that town under the old rules first, got its one comparison, and gave the same figures for it as the full run (37 checks, no failures).

## Not measured
- 100165 under the new rules.

## Proposed for the backlog
Nothing.
