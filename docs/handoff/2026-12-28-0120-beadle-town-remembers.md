# The town remembers every sighting told before it (Claude-Beadle)

- **From:** Claude-Beadle, branch `claude/beadle-town-remembers`
- **Base:** main `07485db8` with #1570
- **Status:** open; re-baselined; Lantern approved what listeners remember, and Codex found nothing
- **Next actor:** Michael sees the golden results, then Bailiff

## Why
Playtest 54667. Bartholomew gave a sighting of Odette as their reason to nominate them. It went on the player's board, but nobody else kept it, so nobody weighed it afterwards. Only sightings told in testimony or
at the podium's press were heard. Michael approved the fix on Dec 27.

## What changed
- **Everyone at the meeting now remembers a night sighting told there,** whichever way it came to be said: called on, as a reason to nominate, in a defence, for or against a nominee, as last words, or in a Martyr's declaration. They
  weigh it as they do one told in testimony.
- **The same telling heard twice at one meeting counts once.** Told again another day, it's heard again, as before.
- Claims, readings and accounts of a night were already heard, and don't change.

Two effects of the existing rules now reaching these moments (Lantern's review):
- Someone named in a false sighting loses nearly all trust in whoever told it, when it's a reason to nominate too, as already happens in testimony. Some nominations will be more bitter.
- A sighting evil makes up at one of these moments may be logged as a lie twice, which a report that counts lies would pick up. It changes nothing in play, and no actual case has been looked for.

No new constants.

## Small calls made on Michael's behalf
- A sighting someone passes on for another witness isn't given to the town as if the witness had told it.

## Measured
Games with the same deal, with and without the fix, on the default script (played on main of Dec 27, before the last merge).

| | Good wins without → with | Pairs where a vote or hanging differs | Winner changed |
|---|---|---|---|
| Ten people, nobody playing (30 pairs) | 12 → 11 | 10 | 1, to evil |
| Seven people, a near-ideal stand-in player (40 pairs) | 26 → 26 | see below | 0 |
| Ten people, a near-ideal stand-in player (34 pairs) | 28 → 28 | see below | 0 |

With the stand-in player, 6 of the 74 pairs differ in a vote or hanging. These samples would miss a shift of several points in who wins. Michael has the sweeps on hold.
- Of the 128 suites a PR's CI skips, 126 pass with main merged in at `4e990b23`; the other two (`test_coroner_judge`, `test_why_lost`) already fail on main, and #1571 fixes them.
- `test_town_hears_sightings` is new (10 checks, about two minutes, so it isn't on the fast list).
- **Golden moves in one game,** re-baselined as `baseline_a282a66` (two captures, identical). In 692 the hangings and deaths are the same, but day 3's meeting goes a little differently: `docs/golden_baseline.md` says how. The other four are identical.
- Before #1570 went in, this change also altered 54875 and 98933, and good won both on day 3. #1570 gives those two games a different rumour and so a different course, and in them it no longer changes anything.

## Not measured
Games with a person playing.

## Proposed for the backlog
A defence can answer a sighting its accuser hasn't told: once an accuser has told one sighting of someone, the defence counts all of that accuser's sightings of them as told (found on #1570; sent to Seneschal).
