# Why you lost: the reasoning

**Claude-Quill, Dec 27 UTC.** Branch `claude/why-you-lost`, on main with #1529. Status: PR open. Next: Codex, then Bailiff; then Herald (the score sheet and Past Cases) and Vicar (`docs/design/scoring.md`, section 6).

**What it does** (`game/why_lost.gd`; plan, values and wording approved by Michael, Dec 26). When the town falls, the average listener weighs everything on the player's own board and gives each person's chance of being the
Demon, among those alive at the last meeting. The first of these that fits is the reason:
1. **Knew:** the last locked guess, or a case put to the town, named the Demon. A case only filed doesn't count (Michael).
2. **Unclear:** nobody had a 60% chance (Michael).
3. **Missed:** the Demon stood out. Up to three cards that pointed there most.
4. **Wrong evil:** someone evil stood out, but not the Demon.
5. **Misled:** an innocent stood out, and wouldn't have without what was really false. The false card that told the most, as a lie or a broken gift.
6. **Luck:** an innocent stood out, and no one false card was to blame.

It always says it's an estimate. A card is shown only if it moved the chance by at least 5 points (Michael). A win shows nothing. Nothing shows on screen until Herald's part lands.

**How a card's weight is found:** the average of what it says alone and what's undone without it. Three readings that agree each look worthless if only taken out in turn. A card is taken out of what's *weighed*, not off the board:
one the player had cited in public was still heard from that case, so the plan's first numbers were too low for just the cards that mattered. For that, `CardPicks.board_odds` is now two steps (`board_heard`, `board_weighed`); its
answer is the same.

**Time:** it comes in steps for the reveal's worker, since the solver can only do one thing at a time.

**Small calls made on Michael's behalf**
- "X is evil", put to the town, counts as having the Demon, unless the last locked guess was someone else. "X is suspicious" doesn't, nor a case shown only in private or taken back.
- Only the version of a case that still stands counts: a revision put to the town replaces it, and taking it back takes back every version (Codex).
- A guess naming only a Demon the town hanged before a Scion rose doesn't count.
- Anything stated counts as false if the game knows it was: readings (one the reader never had is a lie, whoever put it in their mouth), a Medium's messages, night sightings, "I was home" and "they stayed in", night duties ("I kept watch"), seeing one's own face, and claims to a gift or a Burden. A good soul's lie counts too. Opinions, hints and refusals state nothing, and where people were by day isn't checked.
- A lie that happened to point at the Demon isn't shown as something they missed.
- A working gift fooled by a Red Herring or a Marked soul isn't a lie or a broken gift, so it counts as luck. A gift is broken only if its holder was poisoned or Delusional when it read.
- When the Demon stood out but no one card moved it by 5 points, the line stops at "Your board pointed to Merritt, the Demon."

**Measured:** 50 lost bot games (36 with seven people, seeds 2001 to 2100; 14 with ten, from 1001 to 1017 and 3001 to 3024). Every one got an answer.

| What the board pointed to, setting aside whether the player already knew | 7 people | 10 people |
|---|---|---|
| The Demon | 17 | 7 |
| An innocent, because of a lie | 6 | 1 |
| An innocent, because of a broken gift | 1 | 1 |
| An innocent, by bad luck | 2 | 1 |
| Someone evil, but not the Demon | 4 | 3 |
| Nobody | 6 | 1 |

- The bot's final guess named the Demon in 33 of the 50, more often than a person might, so this isn't the split players will see.
- **This corrects the plan.** It said lies explained only about half the games where the board pointed the wrong way. Weighed properly, and with made-up sightings counted, a false card explains 9 of the 12 where an innocent stood out.
- Time in this container, with other games running: with seven people typically 1.4 s, at most 17 s; with ten typically 10 s, at most 47 s. No step took more than about 2 s.
- The games were played before main's safety lies (#1512) merged, which are off by default. The twelve where an innocent stood out were played again on the final code. Two changed: 2042 had said luck, and it was a reading evil invented for the dead (Codex's finding); 2028 had said a broken gift, and it was a working Seer fooled by its Red Herring (the stand-in review's).

**From review (Codex, Bailiff):** a reading its reader never had used to pass as true; every kind of card was then checked against what the game holds as true. Over 33 more bot games (28 of seven people, 5 of ten), no honest reading was called false, and the only lies found among good people's cards were five "I was home" claims, each by someone whose role or Burden takes them out at night. When nobody stood out, the list of what was never found is now only what no card of the player's says. The case summary's own list, which it used, also holds what they'd already been told.

**Checked:** `test_why_lost` (66 checks; about 30 s, so it's not on the fast list). Card-pick, score and tuning suites pass. Golden is identical to `baseline_f261ae6`.

**Not checked:** a real lost playtest. The logs of 38229, 58715 and 73956 aren't in the repo, and their builds are older than this judge. The first few real losses should be read against what it says.

**After the recheck (Dec 27):** three rare ways it could misjudge a statement, all around the Revenant's curse. Someone freed from it forgets what they saw while turned, so it now checks the game's own log too, and their true sightings aren't called lies. "I kept watch" is a lie from a Night Watch who was turned that night, and "I was hearing a confession" is one from anyone but a good Confessor.
