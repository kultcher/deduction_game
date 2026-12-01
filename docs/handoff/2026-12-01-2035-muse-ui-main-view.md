# Main-view UI batch (items 1–4): map NPC clicks, Square gossip/Town Hall buttons, full-size profile panel

Muse, Dec 1 2026, 20:35 UTC.

- **Base:** main `0251fe98` (merge PR #710), branch `muse/ui-main-view-2026-12-01`.
- **Status:** implemented, tested, screenshot-verified. Ready for CI/Codex review. **This PR
  merges FIRST of the three UI PRs: main-view → nomination → workshop.** (The nomination
  PR touches `ui/main_actions.gd` + `game/game_meeting.gd`; the workshop PR touches
  `ui/live_case_workshop.gd` + `ui/workshop_canvas_view.gd`. This PR touches none of those
  files, so there is no overlap to rebase around — but the merge order still stands.)
- **Next actor:** CI/Codex, reviewing lead Herald, then Bailiff.

## What changed and why

Spec: `~/workspace/demonologist-ui-changes-investigation-2026-12-01.md`, items 1–4, plus the
"Decisions — settled 2026-12-01" section. All four items on their stated defaults.

1. **Map: NPC clicks select a profile on a zoomed-in block** (`ui/main.gd`,
   `_on_map_clicked`). The day gate's kind list drops `"npc"`, so an NPC click falls through
   to the existing 1022–1026 selection path (`_select_person`) whether or not the player has
   committed to the block. Buildings/location/scene/home stay gated exactly as today (Nov 29
   rule untouched), and idle NPCs stay hidden on zoomed blocks (no change to `can_see_ui` in
   `game/game_day_night.gd:42–48`).
2. **Gossip button** (`ui/main.gd`, `_sync_travel_button`). The visibility gate changes from
   `not g.moved and zb == ""` to `g.moved and g.w.loc_block(g.loc) == "square"`, keeping the
   evening / map-visible / no-conversation conditions. The button now shows whenever committed
   to the Square in the evening, even standing at the Town Hall or another Square spot (the
   `go tavern` step covers that).
3. **New Town Hall button** (`ui/main_layout.gd`, beside `gossip_button` in the same
   bottom-centre `map_stage` slot; `ui/main.gd`, `_sync_travel_button`). New `town_hall_button`
   (`TownHallButton`), pressed → `m._run_seq(["go town_hall", "records"])`. Visible when
   `g.state == "day"`, `g.moved`, on the Square, phase in `[C.MORNING, C.AFTERNOON]`; label
   `"Check the Town Hall Records (%d/3)" % g.w.town_hall_uses_left`, refreshed each frame like
   the Travel button's label; `disabled = (g.w.town_hall_uses_left <= 0)` — greyed at 0/3,
   never hidden, so the budget stays visible. Gossip (evening) and Town Hall
   (morning/afternoon) never share the slot. No changes to `game/game_day_night.gd` or
   `sim/world_base.gd`.
4. **Profile panel size** (`ui/profile_panel.gd`, `ui/main_layout.gd`). New `_hold_panel_size()`
   mirrors `_hold_page_size()`: once a person has been shown, the panel holds its measured
   filled size as its `custom_minimum_size` (monotonic `max()`, never shrinks). The layout
   floor in `main_layout.gd:209` goes from `Vector2(360, 0)` to `Vector2(580, 721)` — the
   measured filled size (see Measured) — so the first paint is already full-size. The empty
   state keeps its dropdown-only "Choose someone" look. Town-screen panel only: the hold is
   gated on `compact`, and the case-board instance (`ui/case_view.gd:286`) is untouched.

New test: `tools/test_main_view_ui.gd` (25 checks, added to `tools/ci_fast_suites.txt`
alphabetically). It instantiates `ui/main.tscn` like `test_travel_confirm.gd` and covers all
four items, including pressing the Town Hall button end-to-end (uses 3 → 2, phase advances).

## Decisions taken while implementing (not in the spec)

- **The default minimum is the whole measured filled size, (580, 721), width included.**
  The filled panel's combined minimum is 580 wide (guesses grid) vs the old 360 floor, so
  holding height only would still let clicking a person shove the map over by 220 px. The
  first paint now reserves the full footprint; the hold adapts it upward if content ever
  measures wider/taller.
- **`_hold_panel_size()` holds both components via `max()` and is gated on `compact`.**
  Same monotonic pattern as `_hold_page_size()`; the non-compact case-board instance never
  calls it.
- **Town Hall press uses exactly the spec'd `["go town_hall", "records"]` — with a known
  edge left as-is for Michael's call.** Pressing while already standing *at* the Town Hall
  errors "You're already here." (`game_day_night.gd` `go` when moved and `l == g.loc`) and
  `_run_seq` stops before `records`, so the button does nothing from that one spot. The
  gossip button has the identical pre-existing quirk at the tavern, and the action-panel
  button at the Town Hall still covers that spot. Fixing it (e.g. a `go` that tolerates
  already-there, or a conditional sequence) touches shared command behaviour, so it is
  flagged here, not fixed here. Proposed for the backlog: `go <current location>` succeeds
  as a no-op instead of erroring, so map buttons work from the building itself (owner:
  Herald).
- **The test's press check asserts the phase advance, not the location.** Consulting ends
  the phase, and `_end_phase` clears `g.loc`/`g.moved` for the next phase, so after a
  successful press the player is nowhere — the test checks `uses_left == 2` and
  `phase == AFTERNOON`.
- **Screenshot probes need `--quick-start` under xvfb.** Without it the title screen waits
  for the player, `scene.g` stays null, and a probe script that touches `g` errors out
  before `quit()` and idles forever (my first attempt ran 11 minutes with no output for
  exactly this reason). `Layout.build` only auto-deals headless or with `--quick-start`.

## Measured

- **Profile size probe** (headless, Godot .NET 4.7.2, this branch): filled
  `get_combined_minimum_size()` is **(580, 721) for every living NPC sampled** (7/7
  identical — the size is content-fixed: guesses grid wide, header + tabs + 140 px page
  tall). Empty-state combined minimum before the fix was (360, 31); after the fix it is
  (580, 721), and the panel rect at game start is (580, 721) at 1920x1080 (xvfb smoke run:
  `state=day profile_size=(580.0, 721.0)`). Selecting a person moves neither the footprint
  nor the panel rect.
- **C# build:** `dotnet build Demonologist.csproj -c Debug` exit 0, 0 errors, 26
  pre-existing warnings (no C# touched).
- **Suites** (`python3 tools/run_gd_tests.py --godot $GODOT`, Godot .NET 4.7.2, this branch):
  7/7 passed, failures: none.

  | Suite | Checks | Failures | Time |
  |---|---|---|---|
  | test_main_view_ui (new) | 25 | 0 | 13.0 s |
  | test_travel_confirm | 14 | 0 | 12.7 s |
  | test_day_plaque | 9 | 0 | 14.9 s |
  | test_board | 55 | 0 | 9.0 s |
  | test_buildings_tavern_town_hall | 33 | 0 | 28.0 s |
  | test_gossip_tiers | 6 | 0 | 11.8 s |
  | test_connections_pairings | 64 | 0 | 480.5 s |

- **Golden:** not run. This PR touches `ui/` + test scripts only (presentation lane per
  `ci.yml`); CI skips golden for that lane. No game logic changed.
- **Screenshots** (xvfb, opengl3, 1920x1080, `--quick-start`, all three read and verified
  as real renders, not black/error screens):
  - `~/workspace/demonologist-screenshots/ui-main-view-profile-start.png` — game start,
    nobody clicked: profile column shows only the "Choose someone" dropdown, at full
    580 px width with the footprint reserved below it.
  - `~/workspace/demonologist-screenshots/ui-main-view-town-hall-button.png` — zoomed-in
    Square, morning, committed: "Check the Town Hall Records (3/3)" in the Travel button's
    bottom-centre slot, enabled; Town Hall map marker shows the 3/3 pill.
  - `~/workspace/demonologist-screenshots/ui-main-view-gossip-button.png` — same spot,
    evening: "Listen to the gossip" takes the slot; the Town Hall button is gone.
  - Two probe artefacts, not defects: the "Day 1 Dawns" headline overlaps the map edge in
    all three shots (mid-animation headline overlay, pre-existing), and the gossip shot's
    day plaque still reads "Morning" because the probe forced `g.w.phase` directly after
    the last refresh — the button itself is refreshed every frame and is the asserted
    behaviour (also asserted headlessly in the suite).
- **Items 1–2 verification, stated honestly:** the map NPC click and the gossip visibility
  are verified by the headless suite (clicking Jory on the zoomed-in Market block opens
  his profile while uncommitted; building clicks still don't travel or select; gossip
  shows at the Town Hall in the evening, hides uncommitted / other-block / morning) plus
  the gossip screenshot. No live-browser or manual playthrough was done.

## Files

- `ui/main.gd` — NPC carve-out in `_on_map_clicked`; gossip gate flip + Town Hall clause
  in `_sync_travel_button`; `town_hall_button` declaration.
- `ui/main_layout.gd` — `TownHallButton` beside `GossipButton`; profile floor
  `Vector2(580, 721)`.
- `ui/profile_panel.gd` — `_hold_panel_size()` + deferred call in `refresh()`.
- `tools/test_main_view_ui.gd` (new), `tools/ci_fast_suites.txt` — suite + fast-list entry.

## CI follow-up (Dec 1, 2026, ~22:00 UTC)

**What failed:** CI failed on `tools/test_control_flow.gd`, `_test_day_pane` — the
check "a person clicked before committing zooms to their block and isn't offered for a
talk". Reproduced locally (same single failure, 7eeac744).

**Why the expectation was superseded:** two of its three conjuncts no longer hold by
design after item 1. The click now picks the person (`_select_person` + `_day_pick = id`
in `ui/main.gd` `_on_map_clicked`), and a picked person gets a "Talk to \<name\>" button
— the pre-existing Nov 29 walk-to-talk in `ui/main_actions.gd` `day()` (uncommitted
branch): it asks first via `talk_confirm`, then `talk_to_person` walks you to their block
and talks. It is the same button picking someone from the Townsfolk list produces. The
click itself moves nobody and starts no conversation, so this is not a commit-gate
bypass. And the click no longer zooms: the old gate path zoomed to the block, the new NPC
path selects the profile without zooming. Kept that way (small implementation call):
item 1's scenario is already zoomed to the block, where zoom is a no-op, and the map
offers no NPC hit rects at town view, so the zoom case only exists in a direct
`_on_map_clicked` call. The test file's own header ("nobody's offered for a talk until
you've clicked them") already describes the new behaviour.

**Fix (test-only, no implementation change):** `_test_day_pane`'s pre-commit click
scenario is now the item-1 scenario — Examine the person's block first (so `zoom_block`
is their block), then click the person, then assert: the profile is selected
(`scene.profile.current() == id` and `scene._day_pick == id`), the pane offers
"Talk to \<name\>", `not g.moved`, and `zoom_block` stays on their block. The
"before you've clicked anyone, nobody's offered for a talk" check is unchanged (still
true). The scenario now runs against Isolde on the Market block.

**Measured:** `test_control_flow` PASS — 56 checks, 0 failures. Shard 1 of the
presentation-lane CI split (`tools/ci_pick_suites.py --shard 1 --shards 4
tools/ci_fast_suites.txt`, 62 suites including `test_control_flow`): **62/62 passed,
failures: none** (~21 min, Godot .NET 4.7.2, this branch). No other shard re-run: the
change touches only `test_control_flow.gd` plus this handoff entry, and CI runs the
remaining shards itself.
