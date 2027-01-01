# Writing the tutorial's steps

The guided first case runs a list of steps, in order. The steps live in
`ui/tutorial_steps.gd` (`STEPS`), and each step is a dictionary.
- **The narrator's words** live in `ui/tutorial_text.gd`, one line per step id: `COACH` for the
  narrator panel, `REASON` for a greyed-out button or a refused command. Edit the wording there;
  the step list only says what happens.
- The engine is `ui/tutorial.gd`.
- The case itself is Beadle's (`sim/tutorial_case.gd`): who claims, lies, dies and votes how.
- The beats it follows are in `docs/design/tutorial_beats.md`.

**To try it:** More ▸ Replay tutorial, or `main.start_tutorial()` from code. Edit the file,
then start it again. The title screen offers it too, below How to play (Michael, Dec 6), marked recommended until it has been
finished or skipped (`[tutorial] seen` in `user://settings.cfg`; delete it to see that again).

## A step's fields

Every field is optional. A step with none just passes.

| Field | What it does | Example |
|---|---|---|
| `id` | A name, so `goto()` and the debug step list can jump here. | `"d1_morning"` |
| `coach` | Text in the movable, scrollable narrator panel (◀ / ▶ / ▶▶ for earlier notes). Skip tutorial sits in the top bar beside More ▾. Absent: the step id's line in `tutorial_text.gd`. A step with neither keeps the last note up. | `"Talk to Agnes or Hollis."` |
| `spotlight` | Draws a softly animated yellow-orange highlight box round one area (below). | `"map"` |
| `highlight` | Outlines the action buttons whose labels start with these words. | `["Wait"]` |
| `allow` | Only these commands may run (by how they start); others are refused, with `reason`. | `["go", "talk agnes"]` |
| `forbid` | These commands are refused; everything else is allowed. | `["records"]` |
| `require_case` | For `nominate`, requires a filed case naming this npc id (`raw` is refused). | `"hollis"` |
| `unlock_commands` | Re-enables matching `OFF_COMMANDS` prefixes for this step. | `["search"]` |
| `unlock_buttons` | Re-enables matching `OFF_BUTTONS` prefixes for this step. | `["Search here"]` |
| `board_gate` | Locks down Case Board / Workshop controls for a guided board step (`"read"`, `"add_hollis_n1"`, `"open_drawer"`, `"workshop_premise"`, `"workshop_link"`, `"workshop_badge"`, `"workshop_file"`, `"tab_statements"`). | `"workshop_premise"` |
| `panel_pos` | `"bottom"` On the Case Board, places the un-dragged narrator panel at the bottom edge (it also drops there if it would overlap a spotlight). In town the panel sits at the bottom right of the map, beside the profile, and slides only to clear a spotlight or the buttons (Michael, Dec 26). | `"bottom"` |
| `dismiss` | Shows a button (`"End tutorial"` or `dismiss_label`) that hides the panel without ending the tutorial or its checkpoint. Its title bar stays, with a button to bring it back. | `true` |
| `after_speech` | The note waits until whoever is talking has finished; the last note stays up until then. | `true` |
| hints | Not a field: a step with an entry in `HINTS` (`tutorial_text.gd`) offers those on buttons once its note is read. Day 3 has three. | |
| `buttons` | Only action buttons starting with these labels stay enabled; others grey out, with `reason` as the tooltip. | `["Wait", "Talk to Agnes"]` |
| `grey` | Action buttons starting with these labels grey out; the rest stay as they are. | `["Check the Town Hall"]` |
| `popup_buttons` | Only picker submenu buttons starting with these labels stay enabled; others grey out with `reason`. | `["about their gift"]` |
| `reason` | The one line shown on a greyed-out button or a refused command. Absent: the step id's line in `tutorial_text.gd`'s `REASON`. | `"Talk to Agnes first."` |
| `until` | When the step is done (below). | `{"phase": C.AFTERNOON}` |
| `on_start` | A function in `ui/tutorial_steps.gd`, run as the step begins: `func name(main)`. | `"open_board"` |
| `on_end` | The same, run as the step ends. | `"open_board"` |
| `checkpoint` | A wrong move later returns here: the case restarts and replays up to this point. | `true` |
| `reset_when` | What counts as the wrong move. | `{"hanged_other_than": ["dorian"]}` |

Some buttons and commands always work, whatever the step allows:
- **Buttons:** Continue, Leave conversation, Done and the other "move along" buttons.
- **Commands:** help, log, cast, the board and roles.
- **Waving off an approach** (the "Wave them off" button, `decline`), which would otherwise stand
  in a forced step's way.

Some are off for the whole tutorial, whatever the step: the ward, Clemency and searching a place
(`OFF_COMMANDS` and `OFF_BUTTONS` in `ui/tutorial_steps.gd`, with `OFF_REASON` from the text
file). The daily guess is off too.

### The spotlight

`spotlight` draws a softly animated yellow-orange box round one area (static under Reduced
motion). Nothing is blocked: the player can still click anywhere. The box can be:
- **an element of the screen:** the names below, such as `"map"` or `"button:Roles"`;
- **a box you define:** `{"rect": [x, y, w, h]}`, in fractions of the screen. For example,
  `{"rect": [0.0, 0.6, 0.2, 0.4]}` is the bottom-left fifth.

If the element isn't on screen, nothing is outlined (`SPOTLIGHT_COLOR` in `ui/tutorial.gd`).

### When a step ends (`until`)

| Key | Done when… |
|---|---|
| `{"ack": true}` | the player presses Continue in the narrator panel |
| `state` | the game's state is `"day"`, `"talk"`, `"meeting"`, `"nomination"`, `"night"` or `"over"` |
| `day`, `phase` | it's that day or phase (`C.MORNING`, `C.AFTERNOON`, `C.EVENING`) |
| `loc` | the player is at that place (`"tavern"`) |
| `talk_with` | the player is talking to that person (`"agnes"`) |
| `nominee` | the meeting's active nomination is on this person (`"nisha"`) |
| `cmd` | the last command started with this (`"gossip"`) |
| `case_on` | a case of the player's names this person (`"hollis"`), filed in the Workshop |
| `votes` | at least this many votes have finished in the current meeting (`2`) |
| `pending_request` | `pending_request.kind` matches (`"lookout"`), or `""` for none |
| `reading_closed` | the Town Hall / gossip / trace reading overlay was closed |
| `case_board` | `case_view.visible` matches `true` or `false` |
| `case_board_view` | `case_view` is visible and showing this section (`"statements"`) |
| `workshop_staged` | the named evidence set (`"hollis_n1"`) is staged in the Case Workshop |
| `workshop_fraction` | the Case Workshop drawer is open at least this fraction (`0.48`) or fullscreen |
| `workshop_premise` | a non-draft premise matching `{target, type}` exists in the Case Workshop |
| `workshop_linked` | the named evidence set (`"hollis_n1"`) is linked to the `Hollis is evil` premise |

Several keys must all hold. With no `until`, the step passes at once. The exception is `ack`: a step
with `ack` ends only on the panel's Continue, or, when it also has `reading_closed`, on whichever
comes first (`d2_records`).

### Screen elements (`spotlight`)

- **Named parts of the screen:**
  - `map`;
  - `actions` (the action buttons);
  - `log`;
  - `cast` (the townsfolk list);
  - `profile`;
  - `day` (the day and phase plaque);
  - `conversation`, `meeting` and `case_board`;
  - `case_board_tabs` (the Case Board's section buttons), and `case_board_tab:<view>` for one of
    them (`"case_board_tab:statements"`);
  - `board_cards:hollis_n1` (the Day 2 evidence cards on the board);
  - `workshop_pullout` (the Case Workshop's drawer handle), `workshop_premise` (the "Hollis is
    evil" premise card), `workshop_evidence:hollis_n1` (those cards in the Workshop) and
    `workshop_file_button`.
- **`button:<label start>`:** any visible button whose label starts with that text, such as
  `"button:Roles"` or `"button:Case board"`.
- **Any other name:** a node by name in the main scene, such as `"TravelButton"`.

A name that isn't on screen outlines nothing, so it never breaks a step.

## From code

| Call | Does |
|---|---|
| `main.start_tutorial()` | Deals the tutorial case and starts at the first step. |
| `tutorial.goto("d2_morning")` | Jumps to a step by id. |
| `tutorial.toggle_navigator()` | The debug step list (F9 in a debug build): every step, and a click jumps there. |
| `tutorial.skip()` | Ends the tutorial; everything is allowed again. |
| `tutorial.current()` | The step the player is on (`current().id`). |
| `tutorial.reset_to_checkpoint()` | Restarts the case at the checkpoint, as a wrong hanging does. The narrator then says the checkpoint's `<id>_reset` line from the text file, if there is one, or its `<id>_unhanged_reset` line if evil won with nobody hanged since the checkpoint. |

## Notes

- **Placeholders:** every line in `ui/tutorial_text.gd` is a placeholder marked `DRAFT`, for
  Michael's one wording pass.
- **Coverage:** every beat in `tutorial_beats.md` §2, days 1 to 3, with the day 3 reset.
  `tools/test_tutorial_walkthrough.gd` plays it all through.
- **Not built yet** (Michael, Nov 30), on request only:
  - commands played for the player;
  - opening a Field Manual page from a step;
  - pauses;
  - text placed beside elements.
