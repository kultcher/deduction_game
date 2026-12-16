# Handoff — Town Hall Built-in Pairing in Connections Belief Model

- **Agent:** Argon
- **Branch:** `argon/shared-ledger-roles-option`
- **Base:** `origin/main` (`5e037493`)

## Root Cause
In playtest `#14323` (Filing 159), presenting a Town Hall record (`[medium, psychologist]`) alongside Kiran's Medium claim (Demon victim) and Constance's Psychologist claim got an `accept` scoped reply from Odette, yet barely moved her standing suspicion.

Digging into `workshop/shared_ledger.gd` and `workshop/connections.gd`:
- `Shared._prepare_impl` *does* already call `Assess.prepare(input)`, which sets `view.world_options["roles"] = true` when a `town_hall` card is held.
- The real gap was in `workshop/connections.gd:items()`: unlike double-claims (`claims:<r>`), `town_hall` cards had **no built-in pairing**. A `town_hall` record sat alone as a `"card"` item (`ids: [th_id], ctx: []`) — producing `0.0` lean by itself — while lone `claim` cards sat in separate `"card"` items. Presenting a Town Hall card to a listener who already held both claims moved standing suspicion by `0.000`, and citing all three in a case only acted through the weaker stored-case interaction path.
- In `workshop/jury.gd`, `town_hall` was also omitted from `has_global_noncontext` alongside `["trace", "coverage", "totem"]`.

## Changes
- **`workshop/connections.gd`**: Added a built-in `"unit"` pairing (`town_hall:<id>`) in `Connections.items()` right before `claims:<r>`.
  - Groups overlapping `town_hall` records into connected components by role set.
  - Pairs each group with all unplaced held `claim` cards and unplaced non-night `report` cards declaring any role in that set.
  - Attaches other non-night/non-trace held cards naming any of those claimants as `ctx` (matching the `claims:<r>` rule, excluding reports that already declare one of those roles).
  - No-op when no `town_hall` cards are held (zero impact on passive autoplay / golden seeds).
- **`workshop/jury.gd`**: Added `"town_hall"` to `has_global_noncontext`.
- **`tools/test_connections_pairings.gd`**: Added `_town_hall_pairing()` verifying both `Connections.items()` grouping and end-to-end standing suspicion shift (`0.137 -> 0.651`) when presenting only a Town Hall record against pre-held claims.

## Verification
- `tools/test_connections_pairings.gd`: all checks PASS (0 failures).
- `tools/test_buildings_tavern_town_hall.gd`: all checks PASS (0 failures).
- Zero impact on passive golden seeds (no `town_hall` cards exist in passive autoplay).
