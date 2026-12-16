# Windows playtest export and a visible version

**Claude-Bailiff, Nov 29.** Base: main 2fe584c4. Status: PR open. Next actors: Michael (test
the Windows build on a clean machine, per `docs/release/windows_export.md`), Herald (put the
version on screen), then Bailiff (merge once green).

Michael's new top priority (via Seneschal, Nov 29) is a limited playtest release, Windows
first. My part: a version number an exported build can show, and a tested Windows export.

## What changed

- **`export_presets.cfg`** (new, committed): a "Windows Desktop" release preset with the
  exclude filter (`tools/*, docs/*, tests/*, logs/*, Claude outputs/*`, plus the stamp
  plugin), product name "No Saints at Sundown", output in the git-ignored `export/`, and a
  console wrapper always exported. There's also a "Linux (smoke test)" preset, so a cloud
  session can export a build and run it.
- **`Demonologist.sln`** (new). A .NET export needs it. Without it the export exits 0 and
  writes a pack, with `ERROR: ... no solution file` in its output and no C# in the build.
- **Version stamp:**
  - `project.godot` gains `application/config/version="0.1"`.
  - The new `addons/build_stamp` editor plugin (enabled in `project.godot`) adds
    `res://build_stamp.json` (version, commit, export time) to every export.
  - `sim/build_info.gd` falls back to the stamp when there's no `.git`, and gains
    `version()`, `short_commit()`, `is_stamped_export()` and `git_commit()`. `commit()` is
    unchanged in a checkout, so dev logs and golden are too.
  - In an export, `commit()` now gives the real commit, so testers' dev logs can be replayed.
- **`game/release_smoke.gd`**, an autoload: with `-- --smoke-test` it plays one passive
  10-NPC case through the C# solver and quits 0 or 1, writing `user://smoke_test.txt`.
  Exported builds ignore `--script`, so this is the only way to check one runs. Without the
  flag it returns at once.
- **`tools/test_build_info.gd`** (fast list): the checkout's commit and version, the plugin
  enabled, and the Windows preset and its exclusions.
- **`docs/release/windows_export.md`**: how Michael makes the build, what was checked here,
  and the Windows checklist.

## Measured (this container, Linux, with the Godot 4.7.2 .NET export templates)

- **Windows release export:** 0 errors. It has the GUI exe, the console exe and the
  `data_…` folder with the bundled runtime (`coreclr`, `hostfxr`, `hostpolicy`) and
  `Demonologist.dll`. 465 MB unpacked, 370 MB zipped.
- **Linux release export, `--smoke-test`:** the stamp gave version 0.1 and commit 2fe584c4
  ("exported build"). .NET started from the bundled runtime. Seed 1, 10 NPCs finished on
  day 5 (evil), in 53 commands, 110 s: the same outcome as the checkout (146 s in the
  editor).
- **The pack** has no `tools/`, `docs/`, `tests/` or `logs/` files.
- **Golden** and **suites**: see the PR.
- **Not measured:** anything on Windows. No Windows machine or Wine here. Nobody has run an
  exported build on Windows yet.

## Small calls made on Michael's behalf

- **Version `0.1`**; he can change it in Project Settings.
- **`export_presets.cfg` is committed**, rather than kept as steps only. Godot 4 keeps
  credentials out of it.
- **The console wrapper is exported for release too**, so testers can run the
  `.console.exe` and send its output when something fails.
- **A smoke-test autoload** rather than a change to `ui/main.gd` (Herald's).

## For Herald

- Show `BuildInfo.version()` and `BuildInfo.short_commit()` on screen; the wording is
  Michael's.
- Renaming `config/name` moves the `user://` folder (settings and dev logs) from
  `app_userdata/Demonologist` to `app_userdata/No Saints at Sundown`. The checklist says so.
- The Windows preset's `application/icon` is empty until there's an `.ico`.

## Proposed for the backlog

None.
