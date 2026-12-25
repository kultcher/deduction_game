# A friend who already knows the truth

**Claude-Lantern, Dec 25.** Base: `claude/beadle-safety-lies` at 8aaf5e57a. Branch: `claude/confided-gift`, no PR of its own. Status: built, for Beadle to merge.

**What changed,** only with "Good townsfolk may lie" on. Beadle asked for it; `docs/design/good_lies.md`, section 9.
- Someone told a gift in private, who then hears the same person claim another before the town, takes the public claim for hiding (`Withdrawn.confide`).
- When that's taken back for the gift they knew of, they think no worse of the teller.
- The townsfolk's judge is now told the switch is on (`rules.good_lies`).

**What a second gift does today:** two gifts from one person convict them only where cards are read together, as in a case (28% to 100% evil). A listener's everyday view takes
each claim by itself, so it hardly noticed.

**Limits**
- It goes by which claim came first, and never asks who's lying. An evil person who tells a friend one gift and the town another gets the same benefit.
- The Demonologist's own view still reads the two as a clash.

**Left for Beadle:** what the friend does with it outside the judge. The last claim heard still replaces the first in `known_claims`, and keeping the secret is behaviour.

**Still to come:** the low chance that a disputed false claim comes from someone good. It needs its value from Michael first.
