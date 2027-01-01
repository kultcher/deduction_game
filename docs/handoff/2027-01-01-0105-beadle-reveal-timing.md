# When each gift comes out (Claude-Beadle)

**Base:** main at 82fb8f60a. **Status:** approved for merge by Michael (Dec 31); ready for review. Golden moves and isn't re-baselined yet: it waits for its slot. **Next actor:** Bailiff.

## Why

`docs/design/reveal_timing.md` (Michael, Dec 29): nearly every gift came out on one of two timings. Each now has its own, and more reason to tell one person in private while it stays hidden.

## What changed

- **Each gift has a usual day** (`sim/reveal_timing.gd`), a day sooner in a seven-person town, and a little sooner for the dull and the easily rattled. Gifts that wait for something (the Coroner,
  Sexton, Chronicler, Gravedigger, Medium, Magistrate, Psychologist) aren't volunteered before they have something to tell. The Warden, Martyr and Veteran stay hidden as long as they can. Pressure
  and a nomination wear all of that away.
- **A key reading hurries a gift out:** a Seer's "yes", two on one person more so, an Augur's Hot, and so on. A Clerk whose pair has settled itself always comes out.
- **A quiet Day 1 pushes harder** (Michael, Dec 30 and 31): when the first meeting goes quiet with fewer than three gifts claimed, most of what holds people back for its being early falls away.
- **The need to tell one person** grows each day a gift stays hidden: 0.15, 0.2, then 0.3. It replaces a push on Day 1 alone.
- **The player counts as that person** (Michael, Dec 31). Naming their gift to the player ends the need; a hint doesn't. Asked outright for their gift, the need can bring someone as far as naming it,
  never as far as their readings. Pressing, confronting and guessing get no readier. The need passing isn't taken for lost trust.
- **Secrecy** (Michael, Dec 31: "A high-priority role should lean toward asking the player for secrecy"). Ready to name a gift the Demon wants, someone may ask for a promise first. Without one they
  keep it back for the day, unless pressed.
- **The Demon goes for a claimed Coroner before the person it chose,** if it has named them and has read nothing yet.
- **Evil keeps to all of it with the gift it bluffs.**

## New constants

All in `Tuning.Reveal`, approved by Michael on Dec 31 after the figures below.

## Small calls made on Michael's behalf

- Somebody about to refuse outright asks for a promise up to twice as often with a gift the Demon wants, under today's cap.
- Somebody who barely trusts the player doesn't ask for a promise.
- The tutorial never asks for secrecy.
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

What happens when a player refuses or breaks a promise: the bot always promises.

## Tests

- `test_reveal_timing` (81 checks), on the fast list.
- `test_coroner_judge` asks its question over 30 fixed deals in place of ten, since fewer listeners had heard enough by day 2 (Lantern told).
- Suites that checked the old timing now check the new one: `test_conversation_gifts`, `test_coroner`, `test_npc_chatter`, `test_podium_reading`, `test_roles_dead`, `test_roles_official`,
  `test_roles_registry`.

## Proposed for the backlog

Nothing.
