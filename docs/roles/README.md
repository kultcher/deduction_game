# Role reference

One file per role: how it should work, how it works in the code today, and where the two differ. Asked
for by Michael (Dec 22, 2026), because role behaviour and interactions are hard to keep in mind.

Start with [general_rules.md](general_rules.md), which every role builds on.

**How each file is laid out** (Michael approved this layout, Dec 22):
1. **How it should work,** from a person's point of view. These are Michael's rulings, dated.
2. **How it works today,** checked against a named commit. `sim/tuning.gd` stays the source of truth for
   values.
3. **Where they differ.** A mismatch is listed, never quietly settled.

| Role | Status |
|---|---|
| [General rules](general_rules.md) | Michael's first comments are in (Dec 22); mostly checked by Beadle, Quill and Lantern |
| [Seer](seer.md) | Michael's comments are in (Dec 22); checked by Beadle, Quill and Lantern |
| [Dowser](dowser.md) | Read by Michael, no notes (Dec 22); checked by Beadle, Quill and Lantern |
| [Surveyor](surveyor.md) | Read by Michael, no notes (Dec 22); checked by Beadle, Quill and Lantern |
| [Poisoner](poisoner.md) | Michael's comments are in (Dec 23); checked by Beadle |
| [Augur](augur.md) | Michael's comments are in (Dec 23); the judge checked by Lantern, evil's side unchecked |
| [Confessor](confessor.md) | Read by Michael, both open questions settled (Dec 25); checked by Lantern and Beadle |
| [Registrar](registrar.md) | Michael's comments are in (Dec 26); unchecked by the leads |
| [Coroner](coroner.md) | Built (Dec 26), replacing the Executor. Experimental, and on no default script |
| [Clerk](clerk.md) | Michael's comments are in (Dec 26); unchecked by the leads |
| [Archivist](archivist.md) | Michael's comments are in (Dec 27); unchecked by the leads |
| [Rumormonger](rumormonger.md) | Michael's comments are in (Dec 28); unchecked by the leads |
| [Chronicler](chronicler.md) | Michael's comments are in (Dec 28); unchecked by the leads |
| [Lamplighter](lamplighter.md) | Michael's comments are in (Dec 28); unchecked by the leads |
| [Monitor](monitor.md) | Michael's comments are in (Dec 28); unchecked by the leads |
| [Gravedigger](gravedigger.md) | Michael's comments are in (Dec 28); unchecked by the leads |
| [Medium](medium.md) | Michael's comments are in (Dec 29); unchecked by the leads |
| [Night Watch](nightwatch.md) | The new version (#1642). Michael's comments are in (Dec 29); unchecked by the leads |
| [Magistrate](magistrate.md) | Michael's comments are in (Dec 29); unchecked by the leads |
| [Psychologist](psychologist.md) | Michael's comments are in (Dec 31); unchecked by the leads |
| [Warden](warden.md) | Michael's comments are in (Dec 31); unchecked by the leads |
| [Martyr](martyr.md) | Michael's comments are in (Dec 31); unchecked by the leads |
| [Sexton](sexton.md) | Michael's comments are in (Dec 31); unchecked by the leads |
| [Veteran](veteran.md) | Michael's comments are in (Dec 31); unchecked by the leads |
| [Diviner](diviner.md) | Replacing the Dowser and taking its name (Michael, Dec 31); not built yet. Unchecked by the leads |
| [Changeling](changeling.md) | Michael's comments are in (Jan 1); unchecked by the leads |
| [Revenant](revenant.md) | Michael's comments are in (Jan 1); unchecked by the leads |
| [Scion](scion.md) | Michael's comments are in (Jan 1); unchecked by the leads |
| [Demon](demon.md) | Michael's comments are in (Jan 1); unchecked by the leads |
| [Maniac](maniac.md) (experimental) | Michael's comments are in (Jan 1); unchecked by the leads |
| [Vindictus](vindictus.md) (experimental) | Draft, waiting for Michael's comments (Jan 1); unchecked by the leads |

**When each role reveals its gift** is in [reveal_timing.md](../design/reveal_timing.md) (Michael, Dec 29).

Every good gift now has its file, except the Hearthwitch, which is benched. The Storyteller's
choices for every role are in [storyteller.md](../design/storyteller.md).
