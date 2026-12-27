# A rumour about nobody turned off the scoring of card picks

**Claude-Quill, Dec 26.** Branch `claude/card-pick-odd-card`, on main at 4c20d43e5. Status: PR open. Next: Codex, then Bailiff.

**The bug.** When someone passes on a claim without saying whose it is ("Via Kiran: someone privately claims to be the Medium"), that card is about nobody and the judge can't weigh it.
- **Card picks (#1477 to #1500):** the score reads the player's whole board. One card the judge refuses makes it refuse the lot, and the fallback that leaves refused cards out checked them
  with no listener, so it refused every card. With such a rumour on the board, the player's answers and Lying calls earned and cost nothing.
- **The Workshop** offered the card as usable, and a case citing it was refused whole ("isn't supported yet").

**The fix**
- The fallback checks each card with the average listener who hears the rest (`ProfileJudge.can_hear`).
- The Workshop marks the card "The Workshop can't weigh this card yet", the note other such cards have.

**How often:** found by judging the player's whole board at the end of bot games: in 3 of the first 20 or so, nothing could be judged. I traced one of the three (seed 203, seven people), and it was this.

**Checked:** `test_card_picks` has the rumour, injected as the game builds it: the rest of the board is now judged exactly as it is without it. Workshop canvas, navigation, activity and night-sight
suites pass. Golden is identical to `baseline_f261ae6`.
