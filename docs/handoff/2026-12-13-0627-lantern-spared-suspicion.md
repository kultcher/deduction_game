# Spared suspicion: the judge half

- **Agent:** Claude-Lantern
- **Base:** main `1d3e1a3c`
- **Status:** PR open. Moves golden (re-baselined to `baseline_c1ff768`).
- **Next actor:** Codex, then Bailiff. After it merges, Beadle builds evil's half (keeping a
  surviving strong claimant as its Demon frame), which calls the same `Evil.kill_claim_value`.

## What changed and why

Michael approved spared suspicion on Dec 13: the Blood on the Clocktower read, where strong
ongoing gifts are usually killed quickly, so one who survives draws extra suspicion. A
first-night gift surviving draws none.

- **`Evil.kill_claim_value(w, n)`** (sim/evil.gd): what a public claim is worth to the Demon's
  kill, as `choose_kill_target` scores it. That's `claim_threat`, plus the identifier bonus and
  the Registrar's bonus, and 0 for a first-night gift from day 1. It's shared with Beadle's half.
  `choose_kill_target` itself is unchanged.
- **`Evil.public_claim_value(role, night)`** (sim/evil.gd), what the judge reads: the same
  list from the claimed gift and the night alone, never the holder's private state, so a past
  night's worth never changes. `RoleDef.public_claim_spent(night)` is false by default; the
  Chronicler's is "after night 2" (Codex on #1012).
- **`WorkshopBridge.spared_nights(w)`** (game/workshop_bridge.gd): the nights the Demon killed,
  each with every living soul's worth (0 before their public claim), from public deaths and
  claims. It goes into every listener's input as `listener.spared`.
- **`Connections.spared`** (workshop/connections.gd) reads "the Demon killed V, not X", beside
  `withheld`:
  - Per kill night, the lean is ln(1 + (e^(0.7·v_X) − 1) / Σ_others e^(0.7·v)).
  - An NPC credits 0.4 of it, capped at 1.0 log-odds.
  - It's added in `refresh` and `drop_card_posterior`, and shown in `summary`.
  - It's passed to the juror's weigher and kept in the live assessment.
- **Constants** (sim/tuning.gd, Workshop; Michael approved, Dec 13): `SPARED_THREAT_BETA` 0.7,
  `SPARED_CREDIT` 0.4, `SPARED_CAP` 1.0.
  - β is fitted to Beadle's measurement of how the Demon picks (54 passive 10-NPC games). It
    comes out at 0.67 to 0.83 across the value groups.
- **Docs:**
  - `docs/design/spared_suspicion.md` has a "Built" section.
  - `docs/workshop_reasoning_status.md` has a section 2 line and a change-log entry.
  - `docs/golden_baseline.md` and the tuning catalogue are updated.

## Measured

- **`test_spared_suspicion`** (new, fast list): 16/16 checks pass.
  - The kill values: Seer 4.0, Night Watch 4.5, Medium 3.0, Lamplighter 2.0, Archivist and
    Martyr 0, each from a real holder's claim on a real deal.
  - The reading's growth, cap, sharing with another strong claimant, and the night before the
    claim.
  - A real 7-NPC game (seed 100000): the Night Watch claimant Constance draws +0.25 log-odds in
    Kiran's refresh.
- **Golden:** two captures, identical at `--tol 0`. All five seeds diverge from
  `baseline_3c34b80` after the first Demon kill. In three of them the town now hangs different
  people (`docs/golden_baseline.md`), including an evil Dowser bluffer on 98933 who had survived
  the kill nights.
- **Suites and vote shape:** see the PR body. That's the related suites, plus "unanimous but the
  nominee" votes over 20 passive 10-NPC games, main against the branch.

## Not done

- **The Warden:** it is worth 3.0 on the kill list but was picked on only 22% of its nights, a
  small sample. The reading follows the list (Michael, Dec 13: leave it and watch it).
- **Other killers:** the Brute's hunts and delayed deaths count as the Demon's pick. Both are
  prototypes.
