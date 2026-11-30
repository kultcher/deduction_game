# The tutorial's scripted case, part 1: the deal and the nights

- **Agent:** Claude-Beadle
- **Base:** main at `a672d69`
- **Branch:** `claude/beadle-tutorial-hooks`
- **Status:** PR open. Zero drift on golden (identical to `baseline_f88ce3b`).
- **Next actor:** Bailiff. Then Herald, who can start the case from the tutorial controller.
- **Item:** `docs/design/tutorial_beats.md` §4 (Herald) and `docs/design/tutorial.md` (Vicar),
  both approved by Michael on Nov 29: the scripted NPC hooks. This is part 1. Part 2 covers the
  meetings (claims, nominations, the day 1 tie, the day 2 hanging), Hollis busy on day 2,
  Constance's private Seer claim and Greta's approach.

## What changed

- **`sim/scripted_case.gd` (new):** a scripted case held in `w.scripted`. It fixes what it names
  instead of rolling it. For every ordinary case the dictionary is empty and nothing changes.
  - **The deal:** cast, homes, roles, the bluff list, who bluffs what, the scapegoat, no
    burdens, and the Seer's Red Herring.
  - **Each night:** the Demon's kill, the Poisoner's target, the Night Watch's block, and the
    Warden's guard ("none" keeps him home).
  - **Readings:** a good gift's reading, laid over the generated one and worded as the gift words
    it. Evil's made-up readings are told as written, each with its logged reason.
  - **The random stream:** the usual draws still happen, so nothing else in the case shifts.
- **`sim/tutorial_case.gd` (new):** the tutorial's case as data. `case_script()` holds the eight
  town roles, including the Lamplighter, which isn't in play. Homes are chosen so each Vigil and
  watch sees only what the case needs (see the file's header).
- **`Game.new_case(seed, size, script, scripted = {})`:** the scripted case goes in here.

## Measured

- **New suite:** `tools/test_tutorial_case.gd`, 20 checks, on the fast list:
  - the deal;
  - **night 0:** Agnes's reading, Constance's false No, Hollis poisoning Constance and making up
    his Clerk lie, and Nisha's empty watch;
  - **night 1:** Bartholomew killed while he stays home, Greta poisoned, the Market Vigil seeing
    only Hollis, Nisha seeing Hollis on Chapel Hill, and Constance's true No;
  - an ordinary case carries no script.
- **Related suites:** 6 of 6 pass: `test_case_script`, `test_roles_registry`, `test_evil_play`,
  `test_roles_evil`, `test_new_case_memory` and `test_npc_interactions`.
- **Golden:** identical to `baseline_f88ce3b` at `--tol 0`.

## Small calls made on Michael's behalf

- **Homes:**
  - the Market: Hollis and Agnes;
  - the Docks: Dorian and Bartholomew;
  - the Square: Nisha;
  - Chapel Hill: Constance and Greta.
- **Bartholomew guards no one on night 1,** so he's home when he's killed.
- **The scapegoat is Nisha,** the witness evil means to discredit.
- **The Lookout asks** are in the data (Agnes about Hollis on day 1, and about Constance on day
  2). They take effect once #662 merges.

## Proposed for the backlog

None.
