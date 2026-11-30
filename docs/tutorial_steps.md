# Writing the tutorial's steps

The guided first case runs a list of steps, in order. The steps live in
`ui/tutorial_steps.gd` (`STEPS`), and each step is a dictionary.
- The engine is `ui/tutorial.gd`.
- The case itself is Beadle's (`sim/tutorial_case.gd`): who claims, lies, dies and votes how.
- The beats it follows are in `docs/design/tutorial_beats.md`.

**To try it:** More ▸ Replay tutorial, or `main.start_tutorial()` from code. Edit the file,
then start it again.

## A step's fields

Every field is optional. A step with none just passes.

| Field | What it does | Example |
|---|---|---|
| `id` | A name, so `goto()` and the debug step list can jump here. | `"d1_morning"` |
| `coach` | Text in the narrator panel at the top. The panel also carries Skip tutorial. | `"Talk to Agnes or Hollis."` |
| `spotlight` | Dims the whole screen except one box, to draw the eye (below). | `"map"` |
| `highlight` | Outlines the action buttons whose labels start with these words. | `["Wait"]` |
| `allow` | Only these commands may run (by how they start); others are refused, with `reason`. | `["go", "talk agnes"]` |
| `forbid` | These commands are refused; everything else is allowed. | `["records"]` |
| `buttons` | Only action buttons starting with these labels stay enabled; others grey out, with `reason` as the tooltip. | `["Wait", "Talk to Agnes"]` |
| `reason` | The one line shown on a greyed-out button or a refused command. | `"Talk to Agnes first."` |
| `until` | When the step is done (below). | `{"phase": C.AFTERNOON}` |
| `on_start` | A function in `ui/tutorial_steps.gd`, run as the step begins: `func name(main)`. | `"open_board"` |
| `on_end` | The same, run as the step ends. | `"open_board"` |
| `checkpoint` | A wrong move later returns here: the case restarts and replays up to this point. | `true` |
| `reset_when` | What counts as the wrong move. | `{"hanged_other_than": ["dorian"]}` |

Some buttons and commands always work, whatever the step allows:
- **Buttons:** Continue, Leave conversation, Done and the other "move along" buttons.
- **Commands:** help, log, cast, the board and roles.

### The spotlight

`spotlight` dims the screen round one box. Nothing is blocked: the player can still click
anywhere. The box can be:
- **an element of the screen:** the names below, such as `"map"` or `"button:Roles"`;
- **a box you define:** `{"rect": [x, y, w, h]}`, in fractions of the screen. For example,
  `{"rect": [0.0, 0.6, 0.2, 0.4]}` is the bottom-left fifth.

If the element isn't on screen, nothing is dimmed. The darkness is `SPOTLIGHT_DIM` in
`ui/tutorial.gd` (black at 0.6).

### When a step ends (`until`)

| Key | Done when… |
|---|---|
| `{"ack": true}` | the player presses Continue in the narrator panel |
| `state` | the game's state is `"day"`, `"talk"`, `"meeting"`, `"nomination"`, `"night"` or `"over"` |
| `day`, `phase` | it's that day or phase (`C.MORNING`, `C.AFTERNOON`, `C.EVENING`) |
| `loc` | the player is at that place (`"tavern"`) |
| `talk_with` | the player is talking to that person (`"agnes"`) |
| `cmd` | the last command started with this (`"gossip"`) |

Several keys must all hold. With no `until`, the step passes at once.

### Screen elements (`spotlight`)

- **Named parts of the screen:**
  - `map`;
  - `actions` (the action buttons);
  - `log`;
  - `cast` (the townsfolk list);
  - `profile`;
  - `day` (the day and phase plaque);
  - `conversation`, `meeting` and `case_board`.
- **`button:<label start>`:** any visible button whose label starts with that text, such as
  `"button:Roles"` or `"button:Case board"`.
- **Any other name:** a node by name in the main scene, such as `"TravelButton"`.

A name that isn't on screen dims nothing, so it never breaks a step.

## From code

| Call | Does |
|---|---|
| `main.start_tutorial()` | Deals the tutorial case and starts at the first step. |
| `tutorial.goto("d2_morning")` | Jumps to a step by id. |
| `tutorial.toggle_navigator()` | The debug step list (F9 in a debug build): every step, and a click jumps there. |
| `tutorial.skip()` | Ends the tutorial; everything is allowed again. |
| `tutorial.current()` | The step the player is on (`current().id`). |
| `tutorial.reset_to_checkpoint()` | Restarts the case at the checkpoint, as a wrong hanging does. |

## Notes

- **Placeholders:** the text in `ui/tutorial_steps.gd` is a placeholder marked `DRAFT`.
- **Coverage:** the starter list covers day 1 and the day 3 checkpoint. Day 2 is one
  placeholder step.
- **Not built yet** (Michael, Nov 30), on request only:
  - commands played for the player;
  - opening a Field Manual page from a step;
  - pauses;
  - text placed beside elements.
