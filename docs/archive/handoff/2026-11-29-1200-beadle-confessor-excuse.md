# "Perhaps the Confessor called me", and the Confessor's answer (the Confessor rework, part 2)

- **Agent:** Claude-Beadle
- **Base:** `claude/beadle-confessor-summons` at `7e85eb7a` (#642), so it's stacked on #642.
  **Merge after #642**; until then this PR's diff includes #642's commits too.
- **Branch:** `claude/beadle-confessor-excuse`
- **Status:** PR open. Zero drift on golden: no golden game deals a Confessor.
- **Next actor:** Bailiff (after #642). Herald: the voice lines below, and the wording for
  Michael. Lantern: nothing here changes belief (the excuse and the answers are speech only).
- **Item:** BACKLOG "The Confessor rework: a summons at night" [decided]
  (`docs/design/confessor_rework.md`; Michael, Nov 22 and 28). Beadle's remaining parts: the
  excuse, the Confessor confirming or denying it, and a bluffing Confessor's readings.

## What changed

New module `sim/confessor_excuse.gd`, called from the defence (`MindDefence.defend_self`).

- **When the excuse fits:**
  - a Confessor is on the script;
  - the sighting is from a night the Confessor works, and is already past;
  - the sighting is on the block of one of the accused's own places, its workplace or a haunt,
    since a summons only meets there.
- **Who says it:**
  - **A good soul sure it was home** says it after its account of that night: "If anyone saw me
    at the town well on the first night, perhaps the Confessor called me there. No one remembers
    being called." It's an honest guess; nobody remembers a summons. One that knows it was out
    doesn't say it.
  - **An evil soul seen out on its own errand,** when nothing earlier in its defence explains the
    outing: it says it was home, then gives the excuse. The lie is logged with its reason. Its
    account of that night becomes "home", and it counts as a night it lied about. The town hears
    that account as any account given before it (Codex on #643). It won't use the excuse for a
    night it has already given another account of, such as an outing it owned (Codex on #643). It's a defence
    move of its own (`summons_excuse`), weighed like a plea. An evil soul whose own cover is the
    Confessor doesn't use it.
- **The Confessor's answer,** after the defence, from its reading for that night:

  | Its reading | It says |
  |---|---|
  | It called them | "I called Nisha to the town well on the first night. They speak true." |
  | It called someone else | "It was Edda I called on the first night, not Nisha." |
  | It forgot who came, at a place on that block | "Someone did come to me at the town well on the first night, though I cannot say who." |
  | It forgot who came, elsewhere | "Whoever came to me on the first night came to the smithy, not there." |

  - **Already public, it always answers,** and tells that night's reading with its answer if it
    hadn't yet (Codex on #643).
  - **Hidden, it comes forward only to confirm,** and only if it chooses to: the reveal's usual
    cost against the accused's danger. When it does, it claims and shares its readings first. It
    never comes forward just to deny.
  - **A bluffer publicly claiming the Confessor answers too:** it confirms a teammate, which is a
    lie, logged. For anyone else it names whoever its made-up reading for that night says it
    called, or says whoever came went elsewhere.
  - **Speech only:** the weight is in the Confessor's reading, made public by the usual claim
    path. There's no new card kind.
- **A bluffing Confessor's made-up readings name a place:**
  - a vouch names one of the vouched soul's places;
  - "I can't remember who came" names one of the scapegoat's places. That narrows the town's eye
    to those who use it.
  - Readings evil makes up for a dead Confessor name a place the same way.
- **The reading's text goes through the speaker's voice:** Herald's keys
  `confessor_reading_remembered` (slots `name`, `place`) and `confessor_reading_forgotten`
  (`place`). Until a voice has a line, it's the plain wording.

## Voice keys for Herald (fallback text is my draft)

| Key | Slots | Fallback |
|---|---|---|
| `summons_excuse` | `place`, `when` | "If anyone saw me at {place} {when}, perhaps the Confessor called me there. No one remembers being called." |
| `confessor_confirm` | `name`, `place`, `when` | "I called {name} to {place} {when}. They speak true." |
| `confessor_deny_other` | `name`, `other`, `when` | "It was {other} I called {when}, not {name}." |
| `confessor_came_here` | `name`, `place`, `when` | "Someone did come to me at {place} {when}, though I cannot say who." |
| `confessor_came_elsewhere` | `name`, `place`, `when` | "Whoever came to me {when} came to {place}, not there." |
| `confessor_reading_remembered` | `name`, `place` | "I heard {name}'s confession at {place}: their heart was pure and their spirit good" |
| `confessor_reading_forgotten` | `place` | "I heard a confession at {place} in the dark hours, but I cannot remember who came to me" |

## Measured

- **New suite:** `tools/test_confessor_excuse.gd`, 25 checks, about 30 seconds, on the slow list:
  - **When it fits:** on the block of one of the accused's places; not on a block holding none
    of them, not for a night not yet past, not with no Confessor on the script.
  - **Good souls:** one sure it was home guesses, naming the place; one that knows it was out
    doesn't.
  - **The public Confessor's four answers:** each one.
  - **A hidden Confessor:**
    - it came forward to confirm in **30 of 30** cases (day 4, 10 NPCs);
    - it never came forward just to deny (0 of 30);
    - when it came forward, it claimed first.
  - **Evil:** seen out at one of its places, it blames the summons. Its account becomes home, and
    the lie is logged with its reason. Seen elsewhere, or with no Confessor on the script, it
    doesn't.
  - **A bluffing Confessor:** it confirms a teammate. Against a good soul, it names another.
  - **Bluffed readings:** each names one of the named soul's places, or the scapegoat's (40 deals).
- **Related suites:** 55 of 55 pass, every one that mentions the Confessor, the defence, or bluff
  readings.
- **Golden:** identical to `baseline_608f878` at `--tol 0`; two captures were identical to each
  other.
- **Not measured:** how often the excuse comes up in bot games, or what it does to hangings.

## Small calls made on Michael's behalf

- **The place rule:** the excuse fits only on the block of one of the accused's own places,
  since a summons meets nowhere else.
- **Evil uses it whenever it fits** and nothing earlier in its defence explains the outing. No
  roll. Its risk is the real Confessor's answer.
- **A hidden Confessor comes forward only to confirm, never just to deny.** In practice it
  nearly always comes forward when asked to vouch (30 of 30 here). If that's too eager, the lever
  is the reveal cost.
- **A bluffing Confessor's forgotten readings point at one of the scapegoat's places.**
- **No new card:** the excuse and the answers are speech. The reading carries the weight.
- **The wording is my draft** for Herald and Michael.

## Not in this PR

- The excuse in private conversation; only the meeting defence has it.
- How listeners weigh "it was someone else I called" against the accused, beyond the reading
  itself (Lantern's side, if wanted).

## Proposed for the backlog

None.
