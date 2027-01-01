# Scion

**Status:** draft for Michael (Jan 1, 2027). Not checked by the leads yet. Written by Claude-Vicar.

- **Part 1 is how it should work:** Michael's rulings, dated. The sections marked *(proposed)* are mine.
- **Part 2 is how it works today,** read from the code (Jan 1), with figures from 32 test games.
- **Part 3 is where the two differ,** with my questions.

The rules every role shares are in [general_rules.md](general_rules.md). Evil roles use the same layout, with the town's side in place of evil's.

| | |
|---|---|
| **Side and kind** | Evil; a Minion, until it becomes the Demon |
| **In game** | "If the Demon is executed while five or more are alive, the Scion becomes the Demon." |
| **Walks at night** | Not until it becomes the Demon |
| **Code** | `sim/roles/scion.gd` (when it rises, and what it becomes); `World.execute` in `sim/world_meeting.gd`; `Evil.scion_fallback_active` and `teammate_value` in `sim/evil.gd` |
| **On a script** | On the default one, not on Lesser Evils. Never with the Maniac (Dec 24) |

---

# Part 1. How it should work

## Becoming the Demon

- **Only a hanging does it,** with five or more alive just before, the Demon included.
- **It becomes the same kind of Demon.** A Hexer's heir hexes too.
- **It fails** if the Scion is dead, poisoned, or held by the Sexton's bell. Then the case is won.
- **Nobody is told.** The case just goes on.

## What the town knows

**A hanging that doesn't end the case says one of two things:** the hanged person wasn't the Demon, or they were and a Scion took over. With fewer than five alive before the hanging, it can only be the first.

- **Everyone knows when a Scion is on the script,** so they always allow for it.
- **A reading is judged by who was the Demon when it was made** (Dec 27 and 28). A Seer's old "no" doesn't clear a Scion who rose later. An honest Veteran's attacker was the old Demon, not the new one.
- **A Registrar with the Scion on its register still hears "yes" after it has risen** (Dec 25 and 27).
- **A false "the Demon" from a Gravedigger happens only where a Scion could have risen** (Dec 28). Otherwise everyone would know it was wrong.

## Reading a game that goes on *(proposed)*

The town hanged Jory, whom many took for the Demon, and the case goes on:
- **Jory wasn't the Demon,** and it's still whoever it was;
- or **Jory was,** and someone who seemed like a Minion is the Demon now;
- or nobody can tell yet, which is the usual case until a Gravedigger reads Jory.

**What changes if a Scion rose:** the new Demon walks at night from now on. Someone who was never seen out may be seen out now.

## With other clues *(proposed)*

*The strengths are my guesses, to be checked against the real odds.*

| Together | Suggests |
|---|---|
| A Gravedigger reads the hanged person as the Demon, and the case goes on | **Strongly:** a Scion has risen. Otherwise the Gravedigger is broken or lying. |
| An Archivist names X or Y as the Scion, and then the Demon hangs | **Strongly:** X or Y is the Demon now. |
| The Scion is known to have hanged, and the next hanging doesn't end the case | **Strongly:** that person wasn't the Demon. |
| A Sexton says the bell held that day | **Strongly:** nobody rose. |
| Someone who never walked is seen out after a hanging | **Moderately:** they're the new Demon. |

## Evil's side

- **The Scion is careful, like the Demon.** It blends in, and never claims a gift that someone else holds on purpose.
- **While it could rise, evil guards it more than the Demon.** Losing the Demon isn't the end, and losing the Scion is.
- **Evil may vote to hang its own Demon** while a Scion could take over, and never otherwise.
- **If evil has heard that the bell is ringing,** it goes back to guarding the Demon.

---

# Part 2. How it works today

It matches Part 1, apart from what Part 3 asks.

## How often it rises

**32 ten-person games, nobody playing, a Scion always in town** (Jan 1):

| What happened | Games | Good won |
|---|---:|---:|
| The Demon was never hanged | 15 | 0 |
| The Demon hanged, and the Scion rose | 13 | 6 |
| The Scion was already dead when the Demon hanged | 4 | 4 |

- **It nearly always rises if it's alive.** Nothing stopped it in any of the 13. There were between 5 and 10 alive each time.
- **It rises early:** on day 2 or 3 in 10 of the 13.
- **Once it rose, good found it about half the time,** a day or two later.
- **So it turned 7 games that good would have won into losses.**
- **It was hanged first, as a Minion, in 5 of 32 games.** Good won 4 of those.

*An old sweep (Nov 5) found the same at a larger scale: it rose in 41% to 52% of ten-person games that had one, and good won 8 to 16 points less often with one in town. Much has changed since.*

## The values

`sim/tuning.gd` is the source of truth.

| Constant | Value | What it does |
|---|---|---|
| `Evil.TEAMMATE_VALUE_SCION_ACTIVE` | 1.45 | What the Scion's life is worth to evil while it could rise. Any other Minion's is 1.0 |
| `Evil.TEAMMATE_VALUE_DEMON_WITH_SCION` | 1.1 | What the Demon's is worth then. It's 2.0 otherwise |
| `Meeting.EVIL_VOTE_SCION_COVER_MULT` | 0.70 | How much less the Scion risks with its own vote to save a Demon it could replace |

The "five or more" is written into `sim/roles/scion.gd`, not in the tuning file.

**Tests:** `test_risen_scion`, `test_registrar_scion`, `test_every_past`.

---

# Part 3. Where they differ

**Questions for Michael:**

1. **Should anything show when a Scion rises?** Today nothing does. The case goes on, just as it would if you'd hanged the wrong person. *I'd keep it that way. Everyone knows a Scion is on the script, a Gravedigger can confirm that you hanged the Demon, and the new Demon has to start walking at night.*

2. **Is "five or more alive" right for ten people?** It never stopped a rise in these games, so in a ten-person town it means "catch the Demon twice". *I'd leave it. Killing the Scion first is a real way to beat it, and it won all four games where that happened. If it ever feels unfair, asking for six alive would be the gentlest change, though it would have changed only one of the 13 rises here.*
