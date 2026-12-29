# The Wakeman's rules replace the Night Watch

- **Agent:** Claude-Quill, with Claude-Lantern (the judge), Claude-Beadle (evil's side) and Claude-Herald (the words)
- **Base:** main at 1e0a9969
- **Status:** reviewed by Lantern, Beadle, Codex and Bailiff; approved by Michael ("Switch the Night Watch", Dec 28); golden re-baselined
- **Next actor:** Bailiff, once the complete run is clean

Michael, Dec 28: "Make the switch." The Wakeman replaces the Night Watch and takes its name. The old gift, which learned of everyone who passed, is gone.

## What changed in play

- **Each night a Night Watch learns one thing:** one person it saw out on the block, or one it didn't. It says nothing of anyone else. It's on The Usual Sinners, Lesser Evils, Dynamic and custom scripts, and it isn't experimental.
- **Its own face** (Michael, Dec 28: "let's keep 'own face' if it's the most interesting thing that could be seen that night"). A working Night Watch who meets a Changeling in its own face can have that as the night's one report, naming nobody. It comes before anything but someone evil out at the murder. Leaning evil, it's one sighting among the rest.
- **You can still ask it to watch a block.** An evil one that agrees tells of the block you asked for.
- **Evil's bluff** names one person too. Asked again about a night it has already told you of, it repeats the sighting, as a real one does.
- **Evil no longer avoids the Lamplighter bluff** beside a real Night Watch, since one name can't show its count wrong.
- **To the Demon** it's worth what a claimed Seer is (Michael: "Match the Seer").
- **Nobody is cleared by being left off a list,** and a broken one no longer shows a Changeling that isn't there.

## How it's built

- One role, `nightwatch`. A saved script that lists the Wakeman loads with the Night Watch (`ScriptDef.RENAMED_IDS`), once if it had both. Saved Case Notes keep their keys.
- A report is `{block, who, out}`, or `{block, own_face: true}` told with the `own_face` card.
- Frozen playtest towns are converted as they load (`tools/fixtures/frozen_town.gd`): a list becomes its first name, and an empty one becomes someone who lived there and stayed in. Filed cases and minds' memories cite a card by a mark made from its content, so the marks are carried over.

## Measured

**Evil bluffing the Night Watch** (40 ten-person Usual Sinners deals, nobody playing; the same people hold the same gifts under both rules, and evil's own picker chose the bluff in both; both sides have #1631):

| | Old | New |
|---|---|---|
| The one bluffing the Night Watch is hanged | 26 | 18 |
| Somebody good it said was out is hanged later | 20 | 24 |
| The Demon is hanged | 18 | 15 |
| Good wins | 15 | 13 |
| Errors or stuck games | 0 | 0 |

The bluffer surviving more often is the clearest difference: in 11 deals they were hanged only under the old rules, in 3 only under the new (about 1 in 17 by chance). The rest are small enough to be chance.

**A real Night Watch in town** (100 ten-person Usual Sinners deals, nobody playing, the same people holding the same gifts under both rules):

| | Old | New |
|---|---|---|
| Good wins | 41 | 40 |
| The Demon is hanged | 52 | 51 |
| Good people hanged, per game | 1.07 | 1.09 |
| Evil people hanged, per game | 1.58 | 1.61 |
| Length of a case, in days | 4.75 | 4.82 |
| The Night Watch is killed by the Demon | 70 | 74 |
| Errors or stuck games | 0 | 0 |

23 games went from a good win to an evil one and 22 the other way. The new Night Watch told of someone it saw out in 274 of 310 reports, and of its own face 6 times, in 4 games. A game day took about 15% less time, on a machine that was also running tests.

Both halves ran on main as it was on Dec 28 (2a8d0d856, which has #1631), with the new rules at 53f27f919. The rules of the switch haven't changed since, but main has.

## Playtest 84166: one report is set by hand

- **The game Michael wanted kept no longer corners evil by itself.** The old lists left Dorian out, which exposed the Demon's Lamplighter bluff. Re-read under the new rules, 1 of 5 good votes to hang Dorian on Day 3, where 4 are needed.
- **`test_playtest_84166` sets one of Jory's reports by hand** ("I didn't see Dorian out"; it would really name Nisha). Michael, Dec 28: "we can set it by hand. Just make sure that the fact that it's set that way doesn't get lost in a way that fools us later." No bar was loosened.
- **It shows the town reasons well when it has the evidence, not that a real game would supply it.** The suite says so every time it runs, and prints what happens without the hand-set report. It's in one place, `FrozenTown.JORY_84166_BY_HAND`. `test_why_lost` uses it too.

## Golden

Re-baselined to `baseline_bb678f6` (captured twice, identical), replacing `baseline_1a5f37c`. 42, 54875 and 98933 are identical. In 692 the real Night Watch's town gets other evil bluffs, and good Merritt is hanged on day 1. In 900 Kiran, bluffing the Night Watch, gets good Jory hanged on day 3 and isn't hanged. Details in `docs/golden_baseline.md`.

## Small calls made on Michael's behalf

- The own-face order above (from Seneschal's suggestion).
- The line for a held-back report ("the name I came away with") is the same on an own-face night. It's still true, and a different line would give it away.
- It keeps the Wakeman's "ongoing info" tag, which the old Night Watch didn't have. So a good one is a little slower to claim early on, as a Seer is, and the deal counts it as a gift that keeps learning.
- Pressing someone with "I didn't see you" works as any reading about them does: it asks for their gift, not their night.

## Who approved the words

- **The duty and "keeping the name back" lines** in every voice, the Wakeman's with "wake" turned to "watch" (first approved Dec 24): Michael approved all nine changed lines on Dec 28, through Seneschal and Herald. That's the eight "watch" duty lines and the guide's "Jory, the Night Watch, saw Nisha out too."
- **The three own-face texts** (Michael, Dec 28: "Approve the texts"): the board's "Docks: saw their own face", the card label "Saw their own face", and the report "I watched the Docks: I saw my own face out there". The spoken own-face lines are the ones he approved on Dec 22.
- **The tutorial:** no written line changes. Nisha's first report is now the ordinary "I watched the Docks: I didn't see Bartholomew out", in the Wakeman's approved wording (Dec 24). Choosing Bartholomew was my small call: they live there, and naming Desmond would clear the Demon.

## Tests

- **Renamed:** `test_wakeman` to `test_night_watch`, `test_wakeman_bluff` to `test_nightwatch_bluff`, `test_wakeman_judge` to `test_nightwatch_judge`, `test_nightwatch_whole_list` to `test_nightwatch_false_word`.
- **Removed with what they tested:** `test_nightwatch_same_face`, `test_storyteller_phantom_changeling`, `test_lamp_bluff_drop`.
- **Converted to one name a night, or given the setup they always needed:** about 90 suites.
- **Checks whose expectation changed:** 
  - A Night Watch that didn't see the nominee can be put to them at the podium, as any reading naming them can (`test_meeting_m2b`).
  - The Night Watch has the "ongoing info" tag (`test_case_script`).
  - An evil Night Watch with a report for the night never refuses to say where it was (`test_conversation_gifts`).
  - Evil may take the Lamplighter beside a Night Watch (`test_caught_out_bluff`, `test_take_back`).
  - One name and a Lamplighter's count place three walkers and leave the fourth open (`test_workshop`; before, all four).
  - In `test_case_pulls`, the card against case #118 is the player's lookout, and a second trace must count the same heard or unheard (it was "more than 0.05 each"; it's 0.03 with one name a night, which Lantern checked).
  - Evil Agnes agreeing twice may use either of the two "that moved nothing" answers (`test_unmoved_replies`).
  - `test_agency_s6_repeat` compares a next-day repeat with a first hearing that day when the case's evidence has grown overnight (Lantern).
  - `test_changeling` no longer checks that a false "I saw you" voids the watcher's night. The judge weighs it instead (`test_nightwatch_false_word`, `test_nightwatch_judge`).

## Found on the way

- **The Case Archive missed a claim** made the evening someone was hanged, after taking another back: a game read from its log didn't list the new bluff as used. Fixed in `ui/archive/log_import.gd` (`test_case_archive`).
- **A stolen face and a broken gift** both on the script: only the likelier excused a false "I saw you out". Now both count (Lantern).
- `DOUBT_FALSE_NW_GENERAL` is gone from `sim/tuning.gd`; nothing reads it now.

## Not done

- The Night Watch has no file under `docs/roles/` yet.
- **A Medium passing on an own-face report** gives the town only that the dead person was on that block. The stolen face stays each person's own word (Lantern; Codex on #1642).
- The judge still passes an always-empty "silent" list around; Lantern will take it out in a separate zero-drift PR.
