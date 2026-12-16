# The acting layer and attention: loose ends and gotchas

Claude-Lantern, Dec 16, for anyone finishing work that touches NPC belief after the agency move
(#1059). Read `docs/belief_model.md` ("The acting layer") for how it works; this page is what is
easy to miss.

## In one paragraph

`Connections.refresh` (`workshop/connections.gd`) still computes the **judge's** exact deduction,
returned as `judge_posterior`. What NPCs act on is the **acting value**, `posterior`. It is built
in three steps. Each item of others' cards is scaled by **attention** (freshness; the listener's
own readings and the core count in full). The whole result is then **squashed** toward the
listener's prior (70% of the judge's move in log-odds). Finally, a stored case's cards escape the
squash by its Test-juror **badge** (the lift). Constants are in `sim/tuning.gd`:
`CONNECTIONS_ACT_SQUASH`, `CONNECTIONS_ATTENTION_*`, `CONNECTIONS_LIFT_*`.

## Loose ends

- **The 7-NPC town was never gated.** All gates were 10 NPCs. Michael passed on a 7-NPC gate for
  now (Dec 16), so treat 7-NPC behaviour as unmeasured, including the tutorial.
- **Good's bot win rate rose 6.7 points** (64% to 71%) while the passive rate held. Michael judges
  by feel whether that is too much help for an active player. If you tune for it, the lift levels
  and the squash are the levers.
- **`SUSPECT_NAMING_FLOOR` (0.40)** keeps the day-defence and "agreeing" bars at their old value
  while `NOMINATION_FLOOR` fell to 0.32. Whether to lower it is Beadle's backlog item.
- **The badge is one tier weaker than the bare deduction in about 1 case in 4** (23 bot cases: 2 of
  5 Strong showed Moderate, 4 of 7 Moderate showed Weak, none stronger). Michael kept it (Dec 16).
- **`drop_card_posterior`'s fixed-core path** (reason attribution) reuses stored item leans, which
  are attention-scaled, and divides by `attention` to recover the raw value. If you change how
  attention scales an item, change both places.
- **Probe fields** (`attention_before`, `joint_vs_own`) are on main since #1063. Older sweep
  results lack them.

## Gotchas

**Who reads which value**
- Suspicion, nominations, votes, speech, credibility, and the Test juror's neutral listener (so the
  Workshop badge) read the **acting** value. The badge grading how hard a case lands, not the
  deduction, is Michael's decision (Dec 16); don't "fix" it to read the judge.
- **Reason attribution reads the judge.** The leave-one-out compares `judge_posterior` with the
  judge's value without the card. A suspect gets reasons when the judge's move or the acting
  move reaches `REASON_MIN_SUSPECT_REQUESTED`. Under the squash alone, an NPC's own Seer reading
  lost its stated reason. Keep reasons on the judge's scale, or the fixed reason thresholds
  silently drop real reasons.
- Exceptions: `REASON_CIRCUMSTANTIAL_MIN_APPLIED` (0.007) is in acting units, because an incident's
  applied push is measured on the acting value. SourceDoubt, LieGuilt and the judge's helpers read
  the listener's prior, which is yesterday's acting suspicion, so their inputs shifted even though
  their logic didn't.

**What the squash leaves alone**
- Proved people and anyone the judge puts within `CONNECTIONS_FIXED` of 0 or 1 keep the judge's
  value. A stored case's own joint push counts in full; only its cards' item values are squashed
  and lifted.
- The acting value no longer sums to the evil count. Don't renormalise it.

**Attention needs recency**
- Attention reads `listener.recency` (`Recency.snapshot`). A listener built without it, such as
  a fixture or a tool calling `Connections.refresh` directly, counts everything in full. The
  juror's refresh gets it through `jury_consequences` (`weigher["recency"]`).
- A new day changes beliefs even with nothing new said, because cards age. A test comparing
  suspicion across a day must refresh first (see `test_defence_repeats`).
- Citing a card refreshes its attention. That runs through `Recency.refresh_cards`, called on
  presentation and on nomination and accusation reasons, so changing what NPCs cite changes what
  they believe.

**The lift and badges**
- Badges come from `game/case_lift.gd`: presentations through `snapshot.lift_cat`, carried into
  the stored case by `SharedLedger`; nominations graded in `WorkshopBridge.capture` on the cited
  cards on the board. The cache keys on case content, day and, for an incomplete grade, board size
  (Codex on #1059). It is cleared in `Game.new_case`, not in `WorkshopCaches.clear_all`.
- A citation with no graded case behind it (an accusation, a relay) gets no lift by design
  (Michael, Dec 16; Quill's S8 showed a blanket exemption put Negligible cases at full strength).

**Tests, golden and caches**
- `Connections.acting_layer = false` gives the judge everywhere. Judge-arithmetic suites set it
  (`test_connections*`, `test_prior_mapping`, `test_role_check_doubt`, `test_reading_lie`,
  `test_sighting_false_share`). Behaviour suites must run with it on.
- `Connections.cache_verify` and golden at `--tol 0` still apply. Any change to attention, the
  squash, the lift or reasons moves golden, and a speed change must not. Re-baseline per
  `docs/golden_baseline.md`.
- **Scenario suites** (Quill; each runs both rules in one process):

  | Suite | Guards |
  |---|---|
  | S1 | new and held listeners end alike |
  | S2, S2b | timing; reminders |
  | S3 | Insight |
  | S4 | adding cards strengthens |
  | S5 | a matching trace beats a non-matching one |
  | S6 | repeating a case can't be farmed |
  | S7 | nomination then presentation |
  | S8 | a non-additive case |
  | S9 | faded cards: presenting them lands nearer a disclosure |

  Full suites take 3 to 32 minutes and run on main and nightly. `test_agency_s1_quick` and
  `test_agency_s6_quick` are on the slow list, so PRs touching `sim/`, `workshop/` or `game/` run
  them.

**Constants: what's safe to tune**
- **Mostly independent:** `CONNECTIONS_ATTENTION_FLOOR` and the `DECAY_DULL`/`DECAY_SHARP` pair
  (how fast and how far cards fade).
- **Coupled:**
  - `CONNECTIONS_ACT_SQUASH` and the `LIFT_*` levels: a lift level at or below the squash gives no
    lift.
  - The squash and the vote side (`VOTE_BASE_NEED`, `NOMINATION_BASE`, `NOMINATION_FLOOR`), which
    were lowered because acting suspicion sits nearer the prior. Move one and re-check the
    momentum gate (Beadle's `momentum_gate.py`: no-hang ±5 pts, nominations ±10%, unanimous ±3
    pts, passive good wins ±5 pts).
  - The squash and the reason thresholds in acting units (`REASON_CIRCUMSTANTIAL_MIN_APPLIED`).
- `CONNECTIONS_CASE_FADE` is shared by the stored cases' joint value and the lift's fade.
