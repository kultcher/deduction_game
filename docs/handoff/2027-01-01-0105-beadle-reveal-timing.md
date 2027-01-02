# When each gift comes out (Claude-Beadle)

**Base:** main at 1d6da5c65. **Status:** approved for merge by Michael (Dec 31); reviewed. Golden moves in all five games: `baseline_1570ded` (`docs/golden_baseline.md` says what changed in each). **Next actor:** Bailiff.

## Why

`docs/design/reveal_timing.md` (Michael, Dec 29): nearly every gift came out on one of two timings. Each now has its own, and more reason to tell one person in private while it stays hidden.

## What changed

- **Each gift has a usual day** (`sim/reveal_timing.gd`), a day sooner in a seven-person town, and a little sooner for the dull and the easily rattled. Gifts that wait for something (the Coroner,
  Sexton, Chronicler, Gravedigger, Medium, Magistrate, Psychologist) aren't volunteered before they have something to tell. The Warden, Martyr and Veteran stay hidden as long as they can. Pressure
  and a nomination wear all of that away.
- **A key reading hurries a gift out:** a Seer's "yes", two on one person more so, an Augur's Hot, and so on. A Clerk whose pair has settled itself always comes out.
- **A quiet Day 1 pushes harder** (Michael, Dec 30 and 31): when the first meeting goes quiet with fewer than three gifts claimed, most of what holds people back for its being early falls away. Not for a gift that can't have read yet (a Confessor, Diviner, Augur or Monitor),
  nor for evil bluffing one: a gift that hasn't fired isn't volunteered (Michael's rule 6; added Jan 1, through Seneschal).
- **The need to tell one person** grows each day a gift stays hidden: 0.15, 0.2, then 0.3. It replaces a push on Day 1 alone.
- **The player counts as that person** (Michael, Dec 31). Naming their gift to the player ends the need; a hint doesn't. Asked outright for their gift, the need can bring someone as far as naming it,
  never as far as their readings. Pressing, confronting and guessing get no readier. The need passing isn't taken for lost trust.
- **Secrecy** (Michael, Dec 31: "A high-priority role should lean toward asking the player for secrecy"). Ready to name a gift the Demon wants, someone may ask for a promise first. Without one they
  keep it back for the day, unless pressed.
- **The Demon goes for a claimed Coroner before the person it chose,** if it has named them and has read nothing yet.
- **Evil keeps to all of it with the gift it bluffs.**

## New constants

**Michael's approval** (Dec 31, in Seneschal's chat, after the figures below): "Approve reveal timing", to a question that listed: the push to tell someone applies to the player too; secrecy at 0.5, as
tested; Day 1 stays at about 2.3 public claims; and the remaining timing values as built to his role table. The individual numbers behind that last point weren't put to him one by one. They're exactly
the ones measured.

All new, in `Tuning.Reveal`:

| Constant | Value | What it does |
|---|---|---|
| `USUAL_DAY` | Surveyor, Gainsayer 0.5; Archivist 0.75; Clerk 1.25; Rumormonger, Monitor 2; Confessor, Diviner, Gravedigger, Lamplighter, Night Watch, Registrar 3; Chronicler, Coroner, Magistrate, Psychologist, Sexton 3; Seer, Augur, Medium 3.5; Warden 4; Martyr, Veteran 6 | The day someone of middling temper is as likely as not to have claimed |
| `WAITS` | Coroner, Sexton, Chronicler, Gravedigger, Medium, Magistrate, Psychologist | Not volunteered before they have something to tell |
| `ONCE_FIRED` | Coroner 0.7; Chronicler, Sexton, Magistrate, Psychologist 0.3 | How ready they are once they have |
| `LATE` | Warden, Martyr, Veteran | Hidden as long as they can be |
| `ON_THE_DAY` | -0.2 | How ready someone is on the usual day: 3 in 10 each time they're asked |
| `EARLY_SLOPE` | 0.8 | How much less ready for each day before it |
| `WAIT` | 0.9 | How far having nothing to tell holds someone back |
| `KEY_READING` | 0.8 | What a key reading adds: about a day |
| `CLERK_CONFIRMED` | 3.0 | A Clerk whose pair is settled always comes out |
| `PATIENCE` | 0.5 | How much Insight and Composure count before the day |
| `COST_PER_DAY`, `COST_MAX` | 0.4, 0.4 | What coming out costs when accused, for each day still to go, and at most |
| `CONFIDE_FIRST_DAY`, `CONFIDE_PER_DAY`, `CONFIDE_MAX` | 0.15, 0.1, 0.3 | The need to tell one person: 0.15, 0.2, then 0.3 (Michael, Dec 31) |
| `SECRECY` | 0.5 | How often someone asks for a promise first, with a gift the Demon wants most (Michael, Dec 31) |
| `SILENCE_OTHERS`, `SILENCE_LATE` | 0.5, 0.15 | How much of a quiet meeting's push reaches gifts that keep reading, and those that wait or hide |
| `QUIET_CLAIMS` | 2 | The Day 1 push applies with up to this many claimed (Michael, Dec 31) |
| `QUIET_EASES` | 0.8 | How much of the holding back it takes away |
| `SURE_SHARE` | 0.67 | The share of votes that makes a hanging one the town was sure of |

Removed, as the new timing replaces them: `Roles.CHRONICLER_PRE_FIRE_HIDE` (-1.2), `SEXTON.claim_wait` (2.5) and `claim_after_toll` (1.4), and the old Day 1 push, `Social.SHARE_ROLE_CONFIDE_BONUS` (0.15)
and `CONFIDE_MAX_PER_GAME` (2). No other value changes.

## Small calls made on Michael's behalf

- Somebody about to refuse outright asks for a promise up to twice as often with a gift the Demon wants, under today's cap.
- Somebody who barely trusts the player doesn't ask for a promise.
- The tutorial never asks for secrecy.
- **Confiding warms a friendship on any day.** Someone's first private telling of their gift to a neighbour warms the two of them a little, whenever it comes. It used to be Day 1 only, for two people a
  game at most. It follows from the need to tell growing each day. It doesn't depend on what the player knows (Michael, Dec 31, through Seneschal), though having told the player does end the need.
- The Dowser keeps the old timing until its future is settled.

## Measured

Matched deals, the same ones on main and with this.

| Nobody playing, 40 deals each | Ten, main | Ten, new | Seven, main | Seven, new |
|---|---|---|---|---|
| Public claims on Day 1, per town | 3.3 | 2.3 | 2.7 | 2.4 |
| Good / evil hanged | 48 / 70 | 53 / 62 | 27 / 36 | 37 / 33 |
| Day of first hanging | 2.3 | 2.5 | 2.9 | 2.9 |
| Days per game | 4.8 | 5.0 | 3.8 | 3.8 |
| Demon caught | 16 | 13 | 16 | 14 |
| Good who died without claiming in public | 31 | 54 | 26 | 38 |
| ...who had told a good person still alive | 9 | 22 | 12 | 14 |

| The bot playing, 30 deals each | Ten, main | Ten, new | Seven, main | Seven, new |
|---|---|---|---|---|
| Told the player in private by Day 3, per town | 1.5 | 2.1 | 1.4 | 1.8 |
| Asked for secrecy, in all | 6 | 11 | 2 | 11 |
| Good / evil hanged | 24 / 61 | 32 / 52 | 17 / 34 | 10 / 39 |
| Good won | 20 | 18 | 17 | 22 |

- **The rise in good hangings at seven people with nobody playing holds up** (12 towns more, 4 fewer). Most of it is people who first claimed the day they were hanged. With the bot playing it isn't there.
- The wins, and the ten-person hangings, are within chance.

## Not measured

- Added after the games, which weren't rerun: a quiet Day 1 no longer hurries a gift that can't have read yet. In the games with nobody playing, no Confessor, Diviner, Augur or Monitor came out on Day 1, good or bluffed.
- What happens when a player refuses or breaks a promise: the bot always promises.

## Tests

- `test_reveal_timing` (86 checks), on the fast list.
- `test_evil_frames`: its deal's Demon frame is now a Seer who has claimed and outlived a kill night, whom the Demon spares harder (Michael, Dec 13). The check allows for that.
- `test_fake_quiet` and `test_relay_contest` (run on main and nightly only) rested on deals the new timing changed. The first now looks through more deals and skips any whose cast rules it out. The second no longer depends on what someone had already heard,
- `test_agency_s2_days` (main and nightly only) rested on towns the new timing changed too: it now uses 100093, 100104 and 100055, found among deals 100001 to 100480. Each listener now takes in what the meeting has said before the case is measured (Lantern, Jan 1). Two other deals, 100441 and 100462, fail "never backward": a case's badge lifts what speaks for the accused as well as what speaks against them. That isn't this change; the question is with Michael, and the suite's header lists them.
- `test_back_walking_claim` (main and nightly only) found a town where the Demon had told the neighbour in private that it was the Lamplighter, so the neighbour rightly allowed that it had passed both places. It now looks for a neighbour who hasn't heard that. The game was right.
- More that run on main and nightly only, found by Bailiff and the complete run. None was a fault in the game:
  - `test_playtest_84166`: its frozen town still holds the count of day-1 confidences that this PR removed. `FrozenTown.RETIRED` names that field and says why it went; the check is as strict as before for any other. What the town concludes hasn't changed.
  - `test_dead_invention`: in the town it found, the dead person had told a teammate their gift, who passed it on, so evil rightly wouldn't invent another. It now looks for one whose gift evil hasn't heard of by any route.
  - `test_agency_s1_new_vs_held`: in 100003 the case rests on a Clerk's reading that speaks for its target, so it lowers suspicion. The check now compares how far each listener moves, whichever way, in the same words as Quill's #1771 (Lantern agreed both).
  - `test_watch_bluff_split`: nobody had accused the Demon in the town it found, so its teammate had nothing to cover. One accusation is now injected.
  - `test_cite_what_moved`: it measured a clue from the chances as dealt, where the game measures from where the clues start, after the deaths so far. The game is right (Lantern). The same words as Quill's #1771.
  or on evil happening to find an answer.
- 83 related suites: 81 passed on the merged branch, and those two pass as changed.
- `test_coroner_judge` asks its question over 30 fixed deals in place of ten, since fewer listeners had heard enough by day 2 (Lantern told).
- Suites that checked the old timing now check the new one: `test_conversation_gifts`, `test_coroner`, `test_npc_chatter`, `test_podium_reading`, `test_roles_dead`, `test_roles_official`,
  `test_roles_registry`.

## Proposed for the backlog

Nothing.
