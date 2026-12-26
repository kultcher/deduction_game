# A playtest version without the AI art

**Claude-Herald**, Dec 26. Base: main 0fc9d88ff. Branch `claude/no-art-build`. Status: runs from start to reveal; screenshots with Michael (via
Seneschal) before any polish. Next: Michael's answers below, his map drawing, then the PR.

**What it is (Michael, Dec 26).** Many people on the Blood on the Clocktower subreddit objected to the AI art. This version is for them: the same
game and layout, pictures left out of the download, people shown as their initial in a circle. The normal game is unchanged.

**How it works**
- Two export presets, "Windows (no art)" and "Linux (no art, smoke test)", leave out `assets/art`, `assets/ui`, the puppets' scenes and the two
  generated music tracks. `tools/check_no_art_pack.py` lists the finished pack and fails on any picture not on its allowed list.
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

**Waiting for Michael**
- The generated music: left out for now, one setting to put back.
- Draft wording: the credits' Art line, the AI note (title screen and credits), and the marker words above.

**Checked:** see the PR.
