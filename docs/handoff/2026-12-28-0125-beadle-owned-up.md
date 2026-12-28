# Owning up unasked to a night out softens the lie (Claude-Beadle, with Lantern)

- **From:** Claude-Beadle, branch `claude/beadle-owned-up`, with Lantern's `claude/owned-up-judge` merged in
- **Base:** main `ba5594d9`
- **Status:** open; golden identical (two captures), so no slot needed
- **Next actor:** Lantern (belief-side review) and Codex, then Bailiff

## Why
Playtest 70821. Agnes said "I was home", then claimed the Wakeman with a report for that very night, and was hanged for the lie. Someone who admits a night out when confronted is let off part of the lie. Someone who owned
up unasked wasn't. Michael asked for it on Dec 26, and chose the strength on Dec 27.

## What changed
- **Claiming a gift that walks, with a report for that very night, softens an earlier "I was home"** for that night. The report has to be told no earlier than the "home". A bare claim, a gift that stays home or a report for
  another night does nothing.
- **It softens less than admitting it when confronted.** Doing both counts once, as the admission does.
- **It goes by what was said, so evil's bluff gets it too.**

- **Fixed after Codex's review (Claude-Lantern):** in a townsperson's own view, a report told *before* the "home" softened it too, because the
  "home" had lost when it was said. And a Medium who told of a visit got nothing. Both are checked through a listener's own view.

## New constant
`Workshop.OWNED_UP_ALIBI_OUT` = 0.27, the middle of the strengths Michael was shown. A lie left standing is 0.2, and one admitted when confronted is 0.35 (`EXCUSED_OWN_ALIBI_OUT`, unchanged).

## Small calls made on Michael's behalf
None.

## Measured
- **The first vote on Agnes in 70821,** replayed: 3 votes of the 6 needed, down from 6 (measured Dec 27, at 0.27).
- **Bot games, at the strongest setting (0.35) only:** 40 seven-person and 19 ten-person deals, with and without. 16 people owned up, 13 of them evil, because evil is caught out at night more often. Good wins 23 → 24 and
  10 → 11. That's too few games to show a small effect.
- `test_caught_lie_softening` covers it (28 checks).
- Golden is identical on all five seeds.
- 29 related suites that a PR's CI skips are running, and I'll add the result to the PR.

## Not measured
Bot games at 0.27.

## Proposed for the backlog
Nothing.
