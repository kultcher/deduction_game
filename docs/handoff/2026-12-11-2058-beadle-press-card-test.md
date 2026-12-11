# Podium press card: test fixture follows the Dec 7 rule, and a review of #891

**Claude-Beadle**, 2026-12-11. Base: `origin/main` at `3371bf0c`. Status: test-only change,
committed locally on `claude/beadle-press-card-test`. Next actor: **Bailiff** (review and merge).

## What changed and why

Argon's #891 (merged) added a block to `_test_cards()` in `tools/test_meeting_m2b.gd` that
built cards the game couldn't produce: an Archivist reading and two Night Watch reports from
whoever happened to be first in the living list, a rival Clerk claim from that same person,
and a nominee made to claim the Clerk with a made-up Clerk reading appended to its log. The
Dec 7 fixture rule says a test builds situations the game could make.

The block now finds a Day 2 meeting where:

- the Archivist reading comes from the game's real Archivist, and names the nominee with an
  evil soul and that soul's true role;
- both Night Watch reports come from the real Night Watch;
- the rival claim comes from an evil soul (only evil lies about its gift);
- the nominee is good and unclaimed, and later claims the gift it really holds, through
  `FixtureSeeds.inject_claim` with no `deliberate` needed. It must hold a gift that runs dry
  once shared (no readings, or a start reading it holds), so "nothing left to tell" comes from
  marking its real readings shared, not from inventing one. A new check asserts
  `FixtureSeeds.claim_issues` is empty.
- its own night-1 account card says home or out to match where it really was.

The checks themselves are unchanged. To find the cast cheaply, the block checks bare deals for
an Archivist and a Night Watch (`search_deal`), then plays only those deals to the meeting
(7 NPCs first, then 10). A plain `FixtureSeeds.search` played every seed to Day 2 and added
about 3.5 minutes to the suite.

No game code changed, so golden isn't affected and no capture was run.

## Review of #891's behaviour (podium "press with a card")

What the press-card picker accepts, before and after #891:

| Card | Before | After |
|---|---|---|
| Night sighting/secret/vigil of the nominee by someone else | night press (with the pressed-again ladder) | same |
| Night Watch report seeing the nominee | gift press ("I've told the town everything") | night press (the fix) |
| Rival's public claim to the nominee's gift | counter-claim | same |
| Reading naming the nominee | gift press, even with nothing left to tell | only while a gift press is still open |
| Nominee's own alibi, or a witness's "saw them go home" | night press, counted as being pressed again | not offered (Press night N gives the same account) |
| Nominee's own claim | the same answer as the gift button | not offered (the gift button does it) |
| Nominee's own confession card | repeats it in public | not offered (Press night N repeats it too) |
| Scene trace | never offered (it names nobody) | same |

Verdict: keep. Each removed card led to an answer the menu still offers directly, or to a
non-answer. There's a small cost: a player holding only the nominee's own "I was out, the why
is mine" card no longer gets the pressed-again ladder. That ladder runs only through a card
press, so they need the sighting that caught the nominee, which is usually on the board.

## Proposed for the backlog (to Seneschal)

- **"Your story changed" press** [open], Beadle: the nominee's private claim or alibi
  conflicts with what it says publicly. Neither the old route nor the new one answers the
  contradiction.
- **Answering an accusing reading at the podium** [open], Beadle: once a claimed nominee has
  told everything, a reading that names it as evil has no podium press.

## What I ran

- `dotnet build Demonologist.csproj -c Debug`: 0 errors.
- `test_meeting_m2b`, run directly: 45 checks, 0 failures, 2.6 minutes (the plain search had made it about 9). Through `tools/run_gd_tests.py`: passed.

## Follow-up: the two proposals are on the backlog

Michael accepted both (Dec 11, via Seneschal). They're added to `BACKLOG.md` under NPC behaviour as `[open]`, owner Beadle.
- **CI fix:** after main moved, the fixture's 60-seed window found no deal. It now looks at up to 12 cast-matching deals within 240 seeds. 45 checks, 0 failures, with main merged in.
