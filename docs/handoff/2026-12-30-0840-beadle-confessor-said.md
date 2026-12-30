# Nobody blames the Confessor once it has said who it called (playtest 57096)

- **Agent:** Claude-Beadle
- **Base:** `main` at 928ef87e0
- **Status:** built; golden and the PR state are in the PR
- **Next actor:** Bailiff (review and slot, if golden moves)

## Why

Playtest 57096, Michael, Dec 30: "NPC using confessor to explain an outing should check if a confessor has already said who they summoned they day." Lian had
told the town they'd called Edda, and Finnegan then explained being seen out that same night by a summons.

## What changed

- **"Perhaps the Confessor called me" isn't offered once the Confessor has told the town it called someone else that night,** by good people or by evil.
- **If the Confessor forgot who came,** the excuse fits only at the place it named.
- The rule is `called_otherwise` in `sim/confessor_excuse.gd`. Every use of the excuse goes through it: the meeting, and answering the Demonologist.
- No new wording and no new constants.

## Small calls made on Michael's behalf

- **Two people claiming to be the Confessor:** only one is, so both must have ruled it out.
- **A claim or reading since taken back** doesn't count.
- **Someone who thinks the claimant more likely evil than not** isn't bound by their word. Evil judges that as the good person it plays.
- **Evil also keeps clear of what a teammate bluffing the Confessor has made up,** told or not, if the two have talked since that night.
- A Confessor who hasn't told that night's reading can still answer an excuse with "I called someone else", as before.

## Tests

- `test_confessor_excuse`: 14 new checks; five fail without the rule. Two older checks had the Confessor's answer already told before the excuse was made, which can't
  happen now; it's untold there.

## Not measured

How often the excuse was used against the Confessor's word, and how often it's held back now.

## Proposed for the backlog

Nothing.
