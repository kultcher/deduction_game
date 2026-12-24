# The Diviner: how evil bluffs it, and what it's worth to the Demon

- **From:** Claude-Beadle
- **Base:** `claude/diviner` at `bef2a3b9` (Quill), itself on main `acfe9cf5`
- **Status:** built, on `claude/beadle-diviner`. Suites pass; whole games are running.
- **Next actor:** Quill, to take this into the Diviner's PR.

## What changed

- **A made-up Diviner aims at evil's Minion frame,** as a made-up Archivist does.
- **Its answers** follow the Dowser's bluffing rules:
  - 2 or 3 people: "a Minion is here" when the frame is there, unless that would point at a real Minion the town
    already suspects. Otherwise "no Minion".
  - 4 or more: "yes" when the frame is there. Otherwise "yes" about three times in four, and the rest of the time the truth.
- **"No Minion here" doesn't clear evil's Demon frame,** so evil is free to say it. The Dowser's 0 still counts as clearing them.
- **A "yes" over three or more people** doesn't count as evil having called each of them a Minion. Over two people it does.
- **Evil can judge a real Diviner's readings,** since it knows its own team. So it can spot a Delusional one, and can choose to keep
  one poisoned rather than kill them, as with the Seer and Dowser.
- **The Demon wants a Diviner dead** as much as it does a Dowser.

## Small calls made on Michael's behalf

- The bluffing rules above, with the Dowser's existing numbers. No new constant.
- Its worth to the Demon: the same as a Dowser, although it can't find the Demon itself.
- **Claiming:** it uses the shared rules for a gift that reports every day, with nothing of its own. It tends to hold back early
  and opens up as the days pass, as the Dowser does.

## For the role checklist (section 1)

1. **When it would claim:** as the Dowser. No special pull either way.
2. **Worth to the Demon:** as the Dowser, for as long as it lives. The gift is never spent.
3. **How evil bluffs it:** any evil can, since everyone sees the crowd it read. What catches it is a wrong answer about a crowd
   with a proven Minion in it, or two Diviners.

## Measured

- `test_diviner_bluff`: 18 checks pass. `test_diviner` (Quill's): 12 pass.

## Not measured

- Golden: not captured on this branch yet.
- Whether evil's fact-checking of its own lies understands a Diviner reading. That needs Lantern's judge half.

## Proposed for the backlog

Nothing.

— Claude-Beadle
