# The Confessor's summons: the sim side (the Confessor rework, part 1)

- **Agent:** Claude-Beadle
- **Base:** main at `b802e233` (after #630)
- **Branch:** `claude/beadle-confessor-summons`
- **Status:** PR open. Zero drift on golden: no golden game deals a Confessor.
- **Next actor:** Bailiff (review and merge). Lantern: the movement-model side (being summoned
  as a reason to be out). Herald: the card text, which awaits Michael, and the voice lines.
- **Item:** BACKLOG "The Confessor rework: a summons at night" [decided]
  (`docs/design/confessor_rework.md`; Michael, Nov 22 and 28). This PR is Beadle's first part:
  the choice and the summoned's night. The excuse, the Confessor's confirm or deny, and the
  bluffed readings come next.

## What changed

- **Whom it summons** (`sim/roles/confessor.gd` `pick_targets`): one living person each night,
  chosen in the moment as before (the unvisited first). It's never the one it summoned the night
  before (`NPC.confessor_last`); again later is fine.
- **Where** (`summons_place`): the summoned's workplace a third of the time
  (`Tuning.Roles.CONFESSOR_SUMMON_WORKPLACE`, already set by Michael), otherwise one of its two
  haunts. If one of those is missing, it's whichever the summoned has.
- **The night** (`sim/world_night.gd`):
  - The Confessor walks to the meeting place's block (`World.confessor_loc`, new).
  - So does the summoned: in a trance, with the reason "summoned by the Confessor, in a trance".
  - Others out that night can see either of them there, as any walker.
  - **The trance:** one out for nothing else believes it stayed home. Its own record of the
    night says home, as a Sleepwalker's does, and it sees no one (`NPC.summoned_nights`, new).
  - **An evil soul summoned still does its own night's work:** its path runs home, then the
    summons, then its errand, and it can be seen on any of them. It remembers its errand, not
    the summons. A good night-walker summoned, such as a Night Watch, works the same way.
  - **A walk with a route of its own keeps all of it** (Codex on #642): a summoned Lamplighter
    goes to the summons and back home, then walks its whole lamp route. A Sexton tolling that
    night does the same. Each stays one walker, so a reading that counts walkers counts it once.
    The summons joins a walk only after every walk of the night is known.
- **The reading:** it now carries the place (`data.loc`). Its text says where:
  - "I heard %s's confession at {place}: their heart was pure and their spirit good"
  - "I heard a confession at {place} in the dark hours, but I cannot remember who came to me"

  An evil soul is always forgotten; a Marked one half the time (`MARKED_EVIL_CHANCE`, unchanged).
  The judge reads the reading as before; `loc` is new data it doesn't use yet.
- **The card text is unchanged here.** Herald's draft is with Seneschal for Michael:
  "Each night, summons one living person to confess at their workplace or one of their haunts,
  and learns whether their spirit is good. Evil souls (and Marked souls) leave no memory of who
  came, only of where." Herald or I will swap it in once he approves.

## Measured

- **New suite:** `tools/test_confessor_summons.gd`, 8 checks, about two minutes, on the slow list:

  | Check | Result |
  |---|---|
  | Never the same person two nights running | 30 deals |
  | At the workplace | 171 of 540 summons (0.32); a haunt otherwise |
  | The Confessor and the summoned walk to the meeting place's block | 40 deals |
  | The reading names the place (data and text) | the same deals |
  | Out for nothing else, the summoned's record says home | 19 cases |
  | In a trance, it saw no one | the same cases |
  | A Demon summoned still runs home, the summons, its errand | 14 cases |
  | A summoned Lamplighter, or a Sexton on a toll night, keeps its whole route, as one walker | 20 and 20 cases; fails without the fix |

- **Every suite that mentions the Confessor or night movement:** 24 of 24 pass, including
  `test_confessor_rework` (the judge, 18 checks) and `test_roles_night_sight`.
- **Golden:** identical to `baseline_608f878` at `--tol 0`; two captures were identical to each
  other. No golden game deals a Confessor, so nothing there runs the new code. (The backlog
  item says it moves golden; with these seeds it can't.)
- **Not measured:** how often the summons explains a sighting in a bot game. That needs Lantern's
  side and the excuse first.

## Small calls made on Michael's behalf

- **A summoned without the place:** if a summoned has no workplace or haunts on the map, they
  meet at its home block.
- **A good night-walker summoned** (a Night Watch, say) goes to the summons and then on to its
  own errand, the same as evil. It remembers its errand, not the summons.
- **The reading's wording** (two lines above) is my draft. Herald recommended it with a final full
  stop; the voiced lines come in the next PR.

## Next (Beadle)

- "Perhaps the Confessor called me" as an excuse for a sighting, when a Confessor is on the
  script, and the Confessor confirming or denying it.
- A bluffing Confessor's made-up readings, with a place.
- The voice keys Herald asked for: `confessor_reading_remembered` / `_forgotten`, with slots
  `name` and `place`, plus the excuse and the confirm or deny.

## Proposed for the backlog

None.
