# Paper-tear deaths and the pitchfork (Limner)

- **Agent:** Claude-Limner
- **Base:** main at 967fd5c
- **Status:** PR open, presentation only (`ui/`, `assets/`, tests, the capture tool); golden should be identical
- **Next actor:** Bailiff (review and merge); Herald, FYI: `ui/pacing/pacing_overlay.gd` is touched (below)

Michael, directly (Dec 19-20): replace the X on a death with paper tearing, approved from the
mock-up (artifact linked in the PR), with the Demon's tear angles made more varied. Use his
pitchfork in place of the wheel's dagger, and change the wheel's rim from deep red so the
pitchfork stands out. Purge the old version's code.

## What changed

- **`ui/fx/paper_tear.gd` (new):** a portrait torn like paper. Every frame is a pure
  function of `t`, like the wheel.
  - **Execution:** three clean tears, top third left to right, bottom third right to left,
    then the middle left to right a little bigger. The strips drop almost straight down,
    bottom first.
  - **Demon kill:** seven jagged tears whose angles swing from tear to tear (now and then
    one rips against the rest), in fast succession with a shudder. The torn layer is tinted
    red, and the strips are flung apart, spinning.
  - **The torn edge:** a raised, grainy off-white core, widest on the lower lip, with a soft
    shadow, made in a small shader from the portrait's alpha and a noise texture. No art
    needed.
  - **Afterwards:** a faint torn outline of the portrait stays, as Michael asked to try.
    `leave_outline = false` leaves the space empty instead.
  - **Reduced motion:** the tears appear in turn without running, and the strips fade
    where they are.
  - **Seeding:** each person tears their own way, the same way every time (the seed comes
    from their id or portrait path). Presentation only.
- **`ui/fx/kill_wheel.gd`:**
  - **Pitchfork:** Michael's art, in `assets/art/decor/pitchfork.png` (trimmed to 900 px
    wide), replaces the drawn dagger, so the `Dagger` class and `dagger` field are now
    `Pitchfork` and `pitchfork`.
  - **Rim:** dark walnut instead of deep red, and the slices lean toward walnut too.
  - **On a kill:** the pitchfork stabs, then pulls back. The victim's face, drawn as one
    picture (their colour, the portrait, the circle and its gold ring), pops forward to 2.2×
    off its slice, so the tears read at the face's small in-game size. Then it tears, and
    the slice and pitchfork fade.
  - **Length:** a kill now runs about 6.5 s, up from 4.9.
- **`ui/fx/execution_mark.gd`:**
  - The portrait greys as before, then hides behind its torn copy (via `self_modulate`, so
    the mark, its child, still shows). The copy tears in three tears, with no smash or
    jolt.
  - `landed` fires when the first tear has run across.
  - A replaced mark shows the portrait again (`restore_portrait`).
  - Length: about 4.6 s, up from 0.95.
- **Purged, per Michael:**
  - `ui/fx/cross_mark.gd`;
  - the X smash and jolt code in the execution mark;
  - the dagger;
  - `pacing_overlay.gd`'s drawn-X fallbacks (`_CrossX`, `BLUE_X`, `RED_X`, and the
    `ResourceLoader.exists` branches). The overlay now preloads KillWheel and
    ExecutionMark directly.
  - The execution's small screen shake is gone too: the execution is meant to be clean
    and somber.
- **`tools/test_kill_wheel.gd`:** rewritten for the tear, pitchfork, timings and reduced
  motion; 44 checks.
- **`tools/kill_wheel_capture.gd`:** records the execution on the full portrait, as the
  cutscene shows it, instead of a circle.

## Measured

- Recorded both cutscenes with `tools/kill_wheel_capture.gd` at 1920×1080 (569 frames). The
  clips are linked in the PR.
- These suites pass locally: test_kill_wheel (44 checks), test_pacing, test_audit_ui,
  test_ui_sfx, test_main_view_ui, test_playtest_release and test_ui.
- Cost: one textured polygon and one small shader pass per strip, for a few seconds. The
  kill also builds its face picture once, a 256×256 image made on the CPU, as the wheel
  starts.

## Small calls made on Michael's behalf

- The victim's face pops forward to 2.2× before tearing on the wheel. Without it, the tear
  is about 130 px across at 1080p and the rips barely read.
- Walnut for the rim.
- The execution keeps its grey-out before the tear.
- Each person tears the same way every time, rather than differently on each death.
