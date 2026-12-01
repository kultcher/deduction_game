# Workshop UI batch (items 6–9): dropdown sizes, Assume removal, Present-button removal, vertical toolbar

Muse, Dec 1 2026, 20:54 UTC.

- **Base:** main `0251fe98` (merge PR #710), branch `muse/ui-workshop-2026-12-01`,
  worktree `~/workspace/projects/deduction_game_ui_workshop`.
- **Status:** ready for review. Branch pushed to origin; no PR opened, no merge
  (the coordinator opens the PR).
- **Next actor:** CI / Codex, then reviewing lead **Herald** (UI), then Bailiff.
- **Merge order: THIRD of the three UI PRs — main-view → nomination → workshop.**
  This branch is based on main, not on the nomination branch.

## Merge-order / sequencing note

The nomination-flow batch (item 5) was ON HOLD pending Michael's decision on the
"already presented" definition when this batch started, so this branch is based on
main. The two batches share `ui/live_case_workshop.gd` only at the Present-button
code that item 8 removes. The decision has since landed (settled 2026-12-01 15:15
EST): the item-5 structure is two separate budgets — exactly 1 open-floor case per
meeting/day (`presented_today`) and exactly 1 case per nomination
(`statement_used`) — which is outcome (i), "only this nomination": the existing
line 534 already disables the Present button on `statement_used`, so the
nomination PR needs no change there and **there is no merge dependency between the
two PRs**. Had the decision landed on (ii) ("floor cases count"), the nomination PR
would have merged first and this branch would have rebased onto main after it.
Either way the overlap is confined to the Present-button code item 8 deletes, and
this branch deletes it outright.

## What changed and why

All four items from
`~/workspace/demonologist-ui-changes-investigation-2026-12-01.md` (HEAD 0251fe98),
decisions settled 2026-12-01.

**Item 6 — even dropdown rows.** Portraits at 0.08 scale span 32–53 px tall, so
`PopupMenu` rows came out uneven. `WorkshopSkin.tex()` (`ui/theme.gd`) takes an
optional uniform `box`: the image is fitted inside it (never enlarged) and padded
with transparency to exactly the box, cached under a box-aware key. New constants
`PORTRAIT_MENU_BOX` (40×40) and `ROLE_MENU_BOX` (24×24). Applied at the four
dropdown call sites: the premise "who" picker and the profile-person picker
(`ui/live_workshop_fields.gd`), the "Add Townsfolk Profile Info" picker
(`ui/live_case_workshop.gd`), and the claim-"role" dropdown (role icons at 0.06
span 16–23 px tall — same pattern, same fix). Other `tex()` callers are untouched;
`_draw_face` (0.25) and role icons drawn at fixed rects never had the problem.

**Item 7 — Assume is gone, UI + compile only.** The "Assume…" canvas label, the
whole premise answer window (`_refresh_case` premise branch: the "Assumed
identities" label, `Fields.premise_details`, the trace/circumstantial summaries and
"Connections…" button, and the per-person Good/Evil rows writing
`node.positions`), the premise card's G/E/M mini-portrait row and tooltips, the
`body()` "Assume %s" lines, `_idle_assumptions` and the test-juror chip tooltip it
fed, and the live `_identity_hint` override are all removed. The click path is
guarded at the one choke point: `_open_answer` (`ui/case_workshop_canvas.gd`)
returns early for premises, so card click, double-click and the context menu can
no longer open the window for them — and the context menu no longer offers
"Answer / inspect" on a premise. Other card types keep the window. Compile
(`workshop/canvas_model.gd`) stops emitting `positions` / `assumption_sets` /
`given_sets` / `temporal_positions` (empty by `Solver.empty_case()` defaults).
Untouched by design, as dead-but-harmless machinery that still works with positions
always empty: `solver.gd`, `jury.gd`, `reasoner.gd`, `theory.gd`, `session.gd`;
`workshop/case_eval.gd:445–461` derived positions from lying/misled answers stay
(solver inference, not the Assume UI); node `positions` fields and their validation
stay, so old drafts still load. No storage/migration of old assumptions — cases
aren't saved between games. The latent `"marked"` assumption value goes with it
(no UI ever offered it).

**Item 8 — "Take meeting floor" button removed.** Deleted the Present button
(`PresentLiveCase`), its `_sync()` text/disable logic, `_present()`, `_send()` (with
the progress window and the results-preview population that only it reached),
`presenting`, `progress_window`/`progress_label`, the `execute` callable on the
editor and the `editor.execute = execute` assignment in `ui/workshop_drawer.gd`,
and `_carried_note` (the carried-answers note now lives only in the filing status
line, where `_file()` already put it). `file_button.disabled` reads the premise
check directly (premise with a claim selected), not the old button's state. The
filed-row tooltip now reads "Present it with `present %d` at the meeting." The
advance revision warning goes with the button; the typed path still narrates a
revision after presenting (`GamePresentation._revision_narration`).
`revision_of()` is kept: it still truly describes the draft (and the
mistake-signpost test pins it). Presenting is by typed command only:
`present <n>` (meeting), `convince <n>` (talk), `case <n>` (nomination).
**No new gate code was needed for the typed paths** — verified by reading the
handlers: each requires a filed deduction (`present`/`convince` check kind +
not-deleted; `case` uses `nomination_case_rejection`), each runs the
`_presentation_gate` (blocks unjudgeable submissions), commands are state-routed
in `Game._dispatch` with an explicit game-over rejection, and the `case` command
already checks `statement_used`. So the typed paths already follow the button's
disable rules (no premise/claim, blocked, wrong state, game over, nomination
statement already used) — "already used" meaning `statement_used` as today, per
the settled item-5 definition; the nomination PR may extend it later if the
decision ever changes.

**Item 9 — vertical toolbar.** The `tools` row is now a left `VBoxContainer`
column beside the canvas (new `body_row` HBox: toolbar + right column holding the
context label, filed row, canvas, actions row, support/status labels). Top section,
descending: Add premise, Add Townsfolk Profile Info, Add Circumstantial Evidence
( wording kept, not a rename), Trace Solver, Whereabouts Solver (renamed from
"Whereabouts"). A flexible spacer, then the bottom section anchored to the bottom,
ascending: Undo remove (topmost), All cards, Fit case, Fullscreen (lowest). Buttons
expand to fill the column width. The Debug menu, filed-cases row and bottom actions
row stay put; the two hidden OptionButtons (`premise_person`, `premise_type`) moved
with the container.

**Tests updated to the new behaviour** (spec-driven, not behaviour-preserving):
- `tools/test_workshop_canvas.gd`: the three checks that pinned compile emitting
  positions. The two `Solver.analyze` checks now assert compile emits no positions
  or `assumption_sets`, then inject positions the way compile used to and assert the
  solver core still flags the conflict (the dead-but-harmless machinery still
  works). The given-link check now asserts the direct line carries no
  `assumption_sets`.
- `tools/test_workshop_live_canvas.gd`: the `_send`/`progress_window` checks are
  now a typed `convince` through `main.g.command`, asserting the delivery is
  recorded on the game and the question is spent; the embedded-dialogs check drops
  the removed progress window.
- `tools/test_mistake_signpost.gd:189`: asserts `revision_of() == a` only (no
  Present-button text to read).

**Small decisions not in the spec, with reasoning:**
- `_support_warning` now says "Answers are hypotheses, not extra evidence."
  (assumptions no longer exist as a player concept).
- The preview window is retitled "Live case · preview" — it now only shows the
  Debug preview / support / why readouts, never presentation feedback.
- The premise card height is now a flat `PREMISE_H`: the +24 px that only ever
  accommodated the assumptions row is gone with the row.
- `Fields.premise_details` is deleted with its only caller (the premise answer
  window); the epoch/role/mod/report pickers live on the canvas fields.
- The base `_identity_hint()` returns `""`, so the surveyor/dowser label in
  `ui/case_workshop.gd` is now guarded (`!= ""`) instead of adding an empty label.
- Left in place as a dead tail: `WorkshopDrawer.execute`, `CaseView.workshop_execute`
  and `Main._run_workshop` are now assigned but never read — removing them touches
  `ui/main.gd` / `ui/main_layout.gd`, which belong to the main-view batch; cleanup
  belongs there (or a follow-up), not in this PR.

**Files touched (11):** `ui/live_case_workshop.gd`, `ui/live_workshop_fields.gd`,
`ui/theme.gd`, `ui/workshop_canvas_view.gd`, `ui/case_workshop_canvas.gd`,
`ui/case_workshop.gd`, `ui/workshop_drawer.gd`, `workshop/canvas_model.gd`,
`tools/test_workshop_canvas.gd`, `tools/test_workshop_live_canvas.gd`,
`tools/test_mistake_signpost.gd`. No main-view or nomination files touched. No C#,
no `sim/`, no `game/` changes.

## Measured

- Godot .NET 4.7.2, fresh `--import`, `dotnet build` via the test runner (no C#
  touched; build green every run).
- Suites run with `python3 tools/run_gd_tests.py --godot $GODOT` (HEAD 0251fe98 +
  this branch). All green:
  - `test_workshop` 14.9s, `test_workshop_cases` 9.4s, `test_mistake_signpost`
    21.3s, `test_relay_challenge_menu` 8.5s.
  - `test_workshop_canvas` 12.2s (68 checks, 0 failures — failed first on the 3
    old-behaviour checks above, then passed after the test update),
    `test_workshop_live_canvas` 46.8s, `test_workshop_live` 12.2s,
    `test_workshop_live_ui` 20.4s, `test_workshop_ui` 18.6s,
    `test_workshop_ui_selection` 12.7s.
  - `test_workshop_presentation` 23.1s, `test_workshop_nested_cases` 15.0s,
    `test_workshop_remaining` 27.8s, `test_workshop_why` 19.2s,
    `test_premise_step3` 21.9s, `test_premise_centring` 21.9s,
    `test_workshop_card_answers` 13.3s, `test_workshop_reading_identity` 15.9s,
    `test_workshop_regressions` 21.1s.
  - `test_connections_pairings` **PASS, 899.8s, 64 checks, 0 failures**. Note: it
    first "failed" only because the runner's default 600 s per-suite timeout
    killed it on this loaded VM (three agents' Godot runs sharing 1.5 CPUs); it
    contains no `positions` references, so the compile change cannot affect it,
    and a re-run with `--timeout 1800` passed cleanly.
  - 21 suite runs in all, 21 green (pairings counted on its passing run).
- Main-scene smoke: `test_workshop_live_canvas` instantiates `ui/main.tscn` and
  passes; the screenshot probe also bound the live editor (`editor.g == main.g`).
- Screenshot verification (xvfb, 1920×1080, read, not black/error):
  - `~/workspace/demonologist-screenshots/ui-workshop-toolbar.png` — the Workshop
    sheet at half width: left column with Add premise / Add Townsfolk Profile Info
    / Add Circumstantial Evidence / Trace Solver / Whereabouts Solver on top and
    Undo remove / All cards / Fit case / Fullscreen anchored to the bottom, one
    even button width; bottom actions row shows only "File / update case".
  - `~/workspace/demonologist-screenshots/ui-workshop-premise-no-assume.png` — a
    "Constance is evil" premise card: who/what fields, "No evidence" chip, and
    only a Link button at the bottom — no Assume, no Details, no G/E/M row; the
    probe also asserted `answer_buttons` has no premise entry and `_open_answer`
    on the premise leaves the answer window closed.
  - Note: a first screenshot attempt through the full main scene was killed after
    ~10 min without producing an image (software-GL main-scene startup under
    load); the shots above use a bare CaseView, which renders the same editor.
- **Golden: not applicable.** This PR touches `ui/` and test scripts only
  (presentation lane), so CI skips golden; no game logic changed and no golden
  capture was run.

## Proposed for the backlog

- Clean up the now-unused present-command plumbing above the drawer:
  `WorkshopDrawer.execute`, `CaseView.workshop_execute`, `Main._run_workshop`.
  Suggested tag: UI, owner Herald. (Left for the main-view batch or a follow-up
  because it touches `ui/main.gd` / `ui/main_layout.gd`.)
