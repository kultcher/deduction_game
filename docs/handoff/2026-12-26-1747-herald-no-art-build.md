# A playtest version without the AI art

**Claude-Herald**, Dec 26. Base: main 0fc9d88ff. Branch `claude/no-art-build`. Status: ready for review. Next: Bailiff
reviews; Michael exports and opens the Windows build, and draws the map later.

**What it is (Michael, Dec 26).** Many people on the Blood on the Clocktower subreddit objected to the AI art. This version is for them: the same
game and layout, pictures left out of the download, people shown as their initial in a circle. The normal game is unchanged.

**How it works**
- Two export presets, "Windows (no art)" and "Linux (no art, smoke test)", leave out `assets/art`, `assets/ui`, the puppets' scenes and the two
  generated music tracks. `tools/check_no_art_pack.py` lists the finished pack and fails on any picture not on its allowed list,
  or on the generated music (out by Michael's decision, Dec 26).
- `ui/stand_in.gd` draws what replaces a missing picture: initials, words for map markers, flat plaques and checkboxes. `UITheme.tex` asks it only when
  a file isn't there, so the normal build never uses it.
- The pitchfork's preload and the map scene's reference to the painted map are gone: either one stopped the game loading without the art. `test_no_art`
  fails if a script or scene comes to need a picture again.
- Michael's map goes in `assets/plain/town_map.png`. See `docs/release/windows_export.md`.

**Where a word replaces a picture that carried meaning**
- Map: "Free", "Busy", "Gossip", "Records", and "?" or "Done" on a crime scene.
- Townsfolk list: a claimed or guessed role is named at the end of the status line. Workplaces and haunts are two letters (Ba, Sm, Ta), with the full
  name on hover, in the profile too.
- Case board: a Dowser's or Diviner's reading shows "Dow" or "Div" in its circle.
- Title screen: the game's name in type.

**Michael's answers (Dec 26, via Seneschal):** the look is fine, no polish needed. The wording is approved with his edits: the note says nothing of the
music, because what's left is human-made. The map words stand.

**Known and left alone:** at night a person at home covers their cottage's own initial; lamp light shows where there are no lamps; "?" on a crime
scene is small on the whole-town map.

**Checked**
- Golden identical at `--tol 0` on all 5 seeds, captured before merging main at 81a2fb796. CI runs it again on the merged code.
- 31 suites covering the changed screens pass on this branch.
- With the picture files really deleted: the tutorial and Trace Solver suites pass, and the main screens, Settings, Trace Solver, tutorial start,
  night wheel and reveal were looked at on screen.
- The exported Linux build played two whole 10-NPC cases (seeds 1 and 7) headless, and its title screen was opened.
- The pack check passes on both no-art builds, and fails on the normal build and on a picture planted elsewhere.

**Not checked:** the Windows build hasn't been opened on Windows.
