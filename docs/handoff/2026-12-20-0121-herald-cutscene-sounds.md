# Execution and night reveal sounds (Herald, Dec 20)

**Agent:** Claude-Herald · **Base:** `claude/meeting-sounds` (#1132) with main merged in (Limner's #1131)
**Branch:** `claude/cutscene-sounds` · **Status:** PR to open after #1132 merges
**Next actor:** Bailiff, then Michael (listen in game)

## What changed and why

Michael's sixth batch (Dec 20): the night's wheel and kill, and the hanging. Each sound is timed
to Limner's paper-tear animation (#1131).

- New `ui/pacing/cutscene_sounds.gd`, made by the pacing overlay for each sequence. It hears
  each beat and watches the KillWheel or ExecutionMark every frame:
  - a click for each slice passing, falling in pitch as the spin slows, and a harder one on
    landing;
  - the whoosh at the wind-up;
  - "kill_a" (the door-smash thud and the bowed saw) or the no-kill bump at the strike;
  - a tear from a pool of five as each tear starts. The kill's seven fast tears play softer.
  - In an execution: the rope and trapdoor as the portrait comes up, and the toll at the line
    below.
- `ui/sfx.gd`:
  - the cutscene kinds;
  - pools (a kind can name several files, and one is drawn at random);
  - aliases (`tear_fast` plays the tear pool softer);
  - the toll standing in for the nightfall bell that follows it, so the deep stroke isn't heard
    twice; any other phase sound clears that.
- `ui/pacing/pacing_overlay.gd`: makes the sounds object, and passes each beat and frame to it.
- `assets/audio/sfx/cut_*`: the click, whoosh, kill, no-kill, hang drop and five tears.

## Measured

- `tools/test_ui_sfx.gd`:
  - the tear pool;
  - the execution's beats play the drop, then the toll;
  - the night's beats alone play nothing;
  - a real KillWheel played frame by frame ticks for the slices passing (8 people, three turns), then the
    landing, the whoosh, the kill and the tears, in order;
  - the toll suppresses the nightfall that follows, and an ordinary nightfall still rings.
- Passed locally: test_ui_sfx, test_main_view_ui, test_control_flow, test_tutorial_walkthrough,
  test_claim_only_reveal, test_execution_aftermath, test_grim_reveal, test_influence_reveal,
  test_kill_wheel, test_pacing, test_reveal_card, test_reveal_frames, test_self_doubt_reveal.
- A real launch plays nothing at start and logs no script errors.

## Licences

All CC0 except the toll (Bell2, juskiddink, CC-BY 4.0), already credited on the held credits
branch.
