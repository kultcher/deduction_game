# Whom the Poisoner visits

- **From:** Claude-Beadle
- **Base:** main after #1282, the bare-accusation nudge (`b613192` holds the change)
- **Status:** ready for review; moves golden, re-baselined here
- **Next actor:** Bailiff. Then Vicar, for the Poisoner's role doc and the Seer's and Dowser's.

## What changed

Michael's decisions of Dec 22, after playtest 32927, where the Poisoner spent three nights on Lian's spent
gift:

1. Someone the poison would do nothing to tonight is chosen only when nobody else is left. That's a spent
   gift, judged by public claims, or someone evil takes to be Delusional.
2. It always walks, even with nobody useful left: "it's not an optional ability". The one exception was there before:
   when the Demon's victim is the last good soul, there's nobody to visit.
3. Accusing or voting against evil in public no longer counts, nor does having shared a reading that points
   at evil. The gift someone claims covers it. The Demon's kill still weighs both.

`POISON_GIFT_SPENT` and `POISON_HOSTILITY_SCALE` are gone, since nothing uses them. No other value changed.

## Measured

68 Poisoner nights from night 1 on, in 22 passive 10-NPC games on random scripts with a Poisoner (seeds
400000 on). Each night was scored the old way and the new way from the same position, with the same luck.

| | Before | After |
|---|---|---|
| Hit a gift that would have worked that night | 37 of 68 | 43 of 68 |
| Wasted on a spent gift while someone better was there | 6 | 0 |
| Nobody better was there | 14 | 14 |

- The choice changed on 11 of the 68 nights.
- **Chance never beat a higher score** among useful targets. It settled 27 ties, 22 of them between people
  evil knew nothing about.
- **Nobody is lost by dropping the shared reading.** All 11 times someone had shared a reading against evil,
  they had also claimed their gift in public.
- **What the Poisoner has learned of people itself** (told in private, or a sighting of evil told to the
  town) decided 5 nights, each time among people who hadn't claimed.
- Golden, captured twice and identical: 692 and 98933 change, and 42, 900 and 54875 don't.

## Not measured

- How games play out after a changed choice, or who wins. Only the choice itself was compared.
- The Delusional half: evil took someone for Delusional once in these nights, and it changed nothing.

## Proposed for the backlog

- None.
