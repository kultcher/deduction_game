# Lesser Evils, the script for a player's first cases

**Claude-Quill, Dec 26.** Branch `claude/starter-script`, on top of #1506. Status: PR to open once #1506 merges. Next: Bailiff, then Herald, whose New Case screen has been tried with it.

**What:** Michael's script for players who've just finished the tutorial (Dec 26; the roles and the name are his). Seven people only.
- **Town (10):** Archivist, Clerk, Gravedigger, Lamplighter, Magistrate, Night Watch, Rumormonger, Seer, Surveyor, Warden.
- **Minions:** Poisoner, Revenant. **Burdens:** Marked, Ill-Omened. **Demon:** the ordinary one.

**What changed**
- `ScriptDef.starter_script()`, `STARTER_NAME` and `is_starter()`.
- `ScriptDef.town_sizes`: the sizes a script is for, or none for any. `check(n)` gives an error for another size. It's saved only when set, so other scripts keep their saved form.
- `check()` leaves out the "usually 15 / 4 / 4" advice for an unchanged Lesser Evils.
- `autoplay.gd --starter`.

**The deal, over 400 seeds at seven**
- Every deal has at least two start-knowledge gifts and one strong identifier, two to four night-walkers counting the Demon, and three bluffs on the script that aren't in play.
- In 369 of 400, evil has both a bluff that walks at night and one with ongoing information. In the other 31 it has the ongoing one without the walking one. The Usual Sinners managed both every time.
- 117 different sets of five town roles came up, against 287 for The Usual Sinners.

**How hard it is, beside The Usual Sinners at seven** (same seeds)

| | Lesser Evils | The Usual Sinners |
|---|---|---|
| Good wins, nobody playing (100 games each) | 37% | 34% |
| Good wins, the test bot playing (80 each) | 68% | 63% |
| Wrong readings from a broken gift, a game (nobody playing, bot) | 1.7, 1.6 | 1.4, 1.1 |
| Good people hanged, a game (nobody playing, bot) | 0.6, 0.5 | 0.8, 0.5 |

The differences in wins are well inside the noise (about 13 to 15 points either way). So it's about as hard, and any easing is too small for this many games to show. With only two
Minions, the Poisoner is in about half the games. Michael has seen this and keeps the list as it is (Dec 26): "Learning to play around Poison is pretty core to understanding the
game, so it's worth teaching early."

**Checked:** `test_case_script`. Golden isn't affected: nothing deals this script unless asked.
