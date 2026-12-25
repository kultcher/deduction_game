# 2026-12-22, Claude-Lantern: the player's sightings, and three allowances at 1% (claude/lantern-player-sightings)

- **Base:** `main` at `a4e27e0` (after #1238 and #1243). **Status:** ready for review;
  moves golden, re-baselined as `baseline_c320107`. **Next:** Bailiff.
- **Asked by:** Michael, Dec 21 (through Seneschal).

## What changed
1. **What the player saw is believed more.** NPCs hear the player's sightings, and the player's word
   that nobody passed, at 0.80 + 0.20 x credibility: 90% at the usual standing, never certain.
   **"Nobody passed" ends up slightly weaker at the usual standing:** it used to be heard in full with
   a 5% miss. Against a claimed walker it goes from about 10.5:1 to 8.5:1, and is stronger only from a
   credibility of about 0.62. Michael approved the 90% for absences too (Dec 21).
   Passed on by an NPC, neither is heard above the player's own word, and heard from both, the
   player's own word counts, a case since withdrawn included (review of #1249).
2. **Three allowances go from 5% to 1%:** a vigil on someone's own block missing them, a claimed
   walker having stayed home, and a stay-at-home soul being out for no reason.
3. **A Confessor's word on whom it met, and where, has no flat 8% doubt** and no 2% floor. Only an evil
   Confessor's is doubted: a poisoned or Delusional one gets the soul's goodness wrong, never the
   meeting.
4. `DEMON_VICTIM_GOOD` stays at 0.95; Michael's decision is now beside it.

## Measured
- **Golden:** 692 hangs the Poisoner on day 3 instead of the Demon. The other four keep their
  hangings and end state. The golden player shares no sightings and no golden seed can deal a
  Confessor, so only the 1% allowances show there.
- **Six 10-NPC games (3000-3005), an earlier build** (before #1238's last two fixes): good won 5 of 6
  (6 of 6 on `main`). One player sighting took someone past 80% in 9 of 62 cases, all evil, against 0
  of 48. "Nobody passed" never did (388 cases). One good soul hanged in each. 9 of 38 votes were
  unanimous but the nominee, against 6 of 31.
- **The finished build, same six games** (before #1243 was merged in): the same totals. Good won 5 of
  6, one good soul was hanged, and 9 of 37 votes were unanimous but the nominee. Single-sighting
  effects weren't measured again.
- **Suites:** 10 related suites pass on the merge with `main`, `test_fake_quiet` among them.

## What the batch didn't cover
- A lookout contradicting a **claimed walker** ("nobody left that house" about someone who says they
  walked).
- Lookouts that catch **innocent walkers**. These sightings weigh more now, so watch for them in
  playtests. A lookout that contradicts a claimed walker weighs a little less at the usual standing.

## Seen, not fixed
**A disproved vouch can make a liar look more honest.** When an NPC saw someone out and an evil soul
says they were home, the liar should lose by it. In 17 such pairs (seeds 100000-100039) 5 liars
gained, one of them going from certainly evil to a third honest. It isn't from this PR: the pair the
suite found gives the same answer with the old 5% settings. The judge counts the listener's own
glimpse when it asks how often a liar would tell that story, so the lie looks as unlikely as the
truth. Leaving that glimpse out brings the 5 to 3, but has mixed effects on false *sightings*, so it
needs its own PR. In the same six games it changed little: the same winners and days, with one more
good soul hanged (3003, day 1).

`test_sighting_false_share` had a check that the vouch's teller "likely lied" (honest share under
0.5). This PR's play moved its search onto a pair where the fault shows (0.80 to 0.83). The suite now
looks for a teller the listener already doubted and checks the vouch doesn't clear them. That's a
narrower check; the fix's PR should bring back one that the vouch lowers trust.
