# Windows playtest export

How to build the Windows playtest release, what has been checked, and what only a real
Windows machine can check. Claude-Bailiff, Nov 29 (from the limited-playtest priority, Michael
via Seneschal).

## What's in the repository

- **`export_presets.cfg`**, with two presets:
  - **"Windows Desktop"**, the release. It writes `export/windows/NoSaintsAtSundown.exe`, a
    `.console.exe` beside it, `NoSaintsAtSundown.pck` and a `data_Demonologist_windows_x86_64`
    folder. `export/` is git-ignored. It excludes `tools/*, docs/*, tests/*, logs/*,
    Claude outputs/*` and the stamp plugin. It also leaves out the old
    expression portraits, which the game can't show while `ui/vn_portraits.gd` has them switched off.
  - **"Linux (smoke test)"**: the same thing for Linux, so a cloud session can export a build
    and run it.
  - Godot 4 keeps signing passwords out of this file (in `.godot/export_credentials.cfg`), so
    it's safe to commit.
- **`Demonologist.sln`.** A .NET export needs a solution file, and the repository had none.
  Without it, the export *reports success and still writes a pack*, but the C# solver is left
  out and the game can't run a case. If you already had a local `.sln`, this one replaces it.
- **The version stamp:**
  - `application/config/version` in `project.godot` is `0.1`.
  - The `addons/build_stamp` editor plugin adds `res://build_stamp.json` (version, commit,
    export time) to every export, from the editor or the command line.
  - `sim/build_info.gd` reads git in a checkout, as before, and the stamp in an export. So an
    exported build knows its commit, and testers' dev logs name the code they ran on (an
    Assessor can replay them).
  - `BuildInfo.version()` and `BuildInfo.short_commit()` are what the screen shows. Herald
    places them.
- **`--smoke-test`** (`game/release_smoke.gd`, an autoload that does nothing without the
  flag). An exported build ignores `--script`, so this is how to check one. It plays one
  10-NPC case with a passive player through the C# solver, prints a summary, writes
  `smoke_test.txt` beside the dev logs and exits 0 on success.

## The .NET runtime

Godot's .NET export always publishes self-contained. The runtime (`coreclr.dll`,
`hostfxr.dll`, `hostpolicy.dll` and the framework assemblies) goes into the `data_…` folder,
so **testers don't install .NET**. They need the whole folder: the `.exe`, the `.pck` and
the `data_…` folder side by side. Zip the folder, not the `.exe`.

## Making the build (Michael, on Windows)

One-time setup:

1. In the Godot 4.7.2 **.NET** editor: Editor → Manage Export Templates → Download and
   Install (4.7.2.stable.mono).
2. Pull main. Delete any stray `out.png.import` at the root (from the Nov 28 audit).

Each release:

1. Open the project and let it import. Check that Project → Project Settings → Plugins
   shows **Build stamp** enabled.
2. Build the C# once with the hammer button (or `dotnet build Demonologist.csproj -c Debug`).
3. Project → Export → **Windows Desktop** → Export Project, Release, into
   `export/windows/NoSaintsAtSundown.exe`. Or from a terminal:

   ```bash
   godot --headless --path . --export-release "Windows Desktop" export/windows/NoSaintsAtSundown.exe
   ```

4. Check the export's output for `ERROR` lines. A "no solution file" error means the C# was
   left out, even though the export said it succeeded.
5. Zip `export/windows/` and send the zip. It's about 370 MB zipped; art is nearly all of it.
6. **Font licences (Herald, Nov 29).** The three display fonts in `fonts/` ship with their
   licence files, and the presets' `include_filter` packs `fonts/*.txt` into the `.pck`. Testers
   can't see what's inside the pack, so also copy the licences beside the `.exe` before zipping:
   `fonts/berenika/OFL.txt` and `FONTLOG.txt`, `fonts/pirata_one/OFL.txt`
   and `fonts/almendra/OFL.txt`, into `export/windows/licenses/`. The OFL asks for its
   licence to travel with the fonts. All three are under the SIL Open Font License. (Almendra
   replaced Dumbledor on Dec 19, Michael: Dumbledor's GemFonts terms barred use in a product;
   Pirata One replaced Elementary Gothic Bookhand for headlines the same day.)

## The version without the AI art (Michael, Dec 26)

For players who object to the AI art. Same game and layout, with the pictures left out of the download altogether.

```bash
godot --headless --path . --export-release "Windows (no art)" export/no_art_windows/NoSaintsAtSundown.exe
python3 tools/check_no_art_pack.py export/no_art_windows/NoSaintsAtSundown.pck
```

- **Never send a build the check hasn't passed.** It lists the finished pack and fails on any picture that isn't in its `ALLOWED` list, wherever
  the picture is kept, so new art can't slip in. "Linux (no art, smoke test)" is the same build for a cloud session.
- **What's left out** is the end of both presets' `exclude_filter`: `assets/art`, `assets/ui`, the puppets' scenes and the two generated music
  tracks.
- **The music:** both "Whispers in the Town Square" tracks were generated, so they're out (Michael, Dec 26). The playlist runs on the other five, and
  the credits drop their line. No sound effect was generated (Michael, Dec 26). If generated voices are ever added, leave those out too.
- **What stands in** is in `ui/stand_in.gd`, drawn from the game's own font: people are their initial in a circle, and the map's markers are words.
- **Michael's map drawing** goes in `assets/plain/town_map.png` (1536 x 1024, the same layout as the painted map). The game uses it in this version
  only, in place of the flat shapes, and stops drawing its own building shapes over it. The cottages, people, names and markers still go on top.
- **Never call it "AI-free":** the code was written with AI help.

## What was checked here (Linux cloud session, Nov 29, main 2fe584c4 plus this PR)

| Check | Result |
|---|---|
| Windows export, release, headless | succeeds, 0 errors; `.exe` (GUI), `.console.exe` and `data_…` with `coreclr.dll`, `hostfxr.dll`, `hostpolicy.dll`, `Demonologist.dll`, 187 files |
| Exe metadata | product name "No Saints at Sundown" |
| Pack contents | no `tools/`, `docs/`, `tests/` or `logs/` files; `build_stamp.json` present |
| Linux export, release, run with `--smoke-test` | the stamp reads version 0.1 and the commit; .NET starts from the bundled runtime; a seed-1, 10-NPC case **finished** (day 5, evil), the same outcome as the checkout |
| Linux export, release, run normally | loads the main scene and its art without errors |
| Without `Demonologist.sln` | export "succeeds" with `ERROR: ... no solution file`; the C# is missing |

**Not checked here:** whether the Windows build runs at all. Nothing can run a Windows `.exe`
in this session, and nobody has run a real exported build on Windows yet. That's the biggest
risk.

## What Michael must test on a clean Windows machine

Ideally a machine (or a fresh Windows user account) with no Godot and no .NET SDK installed.

1. Unzip anywhere, including a path with spaces (e.g. `C:\Users\You\Desktop\No Saints`).
2. **Smoke test** from a Command Prompt in that folder:

   ```bat
   NoSaintsAtSundown.console.exe --headless -- --smoke-test
   ```

   It takes about two minutes. It should end `SMOKE TEST PASSED`, with `C# solver loaded:
   true` and `exported build` on the first line. If the window closes or nothing prints,
   that's the result to report: copy everything it printed.
3. **Play** by double-clicking `NoSaintsAtSundown.exe`:
   - The window opens and shows the title.
   - The version and commit show wherever Herald puts them.
   - Start a case and play into the first night. The NPCs talk and the meeting runs, which
     proves the solver works with a real player.
   - Music plays.
   - Fullscreen works and the window scales.
4. **Windows SmartScreen** will warn, since the exe is unsigned ("Windows protected your
   PC" → More info → Run anyway). Testers will see this too. Signing is a later decision.
5. **Files the game writes**: settings and dev logs go to
   `%APPDATA%\Godot\app_userdata\<project name>\`, with logs in `logs\`. Check that they
   appear there; that's what testers send back. When the project's name changes to "No Saints
   at Sundown", this folder changes too (see below).
6. If anything fails, run `NoSaintsAtSundown.console.exe` instead of the `.exe`. It shows the
   same game with a console window that prints the errors.

## Open small decisions (Michael)

- **The version number**: `0.1` for now. Change `application/config/version` in
  Project Settings; the stamp picks it up.
- **Where testers' files go**: by default the folder is named after the project, so
  Herald's rename moves it to `app_userdata\No Saints at Sundown\`. Ticking
  `application/config/use_custom_user_dir` would make it `%APPDATA%\No Saints at Sundown\`,
  which is easier to tell testers.
- **The icon** (settled, Michael, Dec 31): the Demon's mask on the setting sun, `assets/ui/app_icon.ico` for the exe and
  `app_icon.png` for the window. The versions without the art are marked `no_art` in their presets, which turns the icon
  off (`config/icon.no_art` in `project.godot`), so their exe keeps the plain blue square it had.
