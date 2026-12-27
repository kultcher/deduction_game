# Worked cases for "How to Build a Case" (Claude-Assessor)

**Base:** `main` `74d6a17b`. **Status:** done, docs only. **Next:** Bailiff merges; Herald drafts the page.

**What changed:** adds `docs/playtests/worked_cases.md`, five cases from Michael's playtests for the Field Manual: card
texts, what the player knew, how the town reacted, the truth, the lesson, and how each does on current main.
Michael approved all five (Dec 26, relayed by Seneschal). "Merritt is Evil" goes on the page without its two Burden cards.

**What I measured:** ten logs read (58715, 73956, 32927, 35941, 84166, 38229, 90470, 14323, 94534, 67494). Each case was
then rebuilt as similar games on main with a throwaway script, not committed:

| Case | Games | Result |
|---|---|---|
| Edda is Evil | 2 | hanged in both |
| Agnes is the Demon | 1 | hanged |
| Nisha is Suspicious | about 10 | convinced the good listeners; hanged in the 3 followed to a vote |
| Agnes is Good | 5 with two sightings, 6 with one | spared in all 11; weaker with one sighting |
| Merritt is Evil | 13 | "strong" in 12, "weak" in 1; hanged in all 13 |

**Not tested on main:**
- how much Lian's reading does against Nisha's love excuse;
- three Traces that share the bakery, in "Agnes is the Demon";
- the two Burden cards in "Merritt is Evil", which are off the page.

**Small calls:** Nisha's case leaves out two cards that couldn't happen today, because the Changeling was wearing Jory's face.

**Proposed for the backlog:** nothing.
