# Sweep tracker: where rapport, credibility and NPC trust come from

**Claude-Lantern**, Dec 20. Base: main at branch time. Status: PR open, log-only and zero drift
(golden identical at `--tol 0`). Next actor: Bailiff. **Merge order: after Beadle's #1145**, which
adds a log line a few lines from the `mind_meeting.gd` trust write; I'll merge main into this
branch once #1145 lands. Requested by Michael via Seneschal (Dec 20).

## What changed

- **`sim/value_tally.gd`** (new): a static tally, off unless autoplay runs under
  `--results-jsonl`.
  - `note(kind, source, delta)` adds a change.
  - `set_npc(n, other, value, source)` notes a trust-in-another change, then makes the same
    assignment.
  - `reason_key` groups rapport reasons by source.
  - Nothing reads it back, and it draws nothing.
- **Rapport:** one line in `Mind.set_trust`, keyed by the reason with names and numbers dropped.
- **Credibility:** `Credibility.dawn` splits its move exactly. Before the clamp, the move is
  STEP × (0.5 + SPAN × agreement − offset − old), and agreement is a weighted sum over claims, so
  each claim kind's term is its share. The rest is the pull toward the middle, the declaration
  offset and the clamp.
  - Claims carry a log-only `src`. `record()` and `record_public()` take it as a trailing argument,
    and their callers name the kind.
  - `claim_record` isn't captured by golden.
  - The one-off declaration penalty is noted in `demon_declaration.gd`.
- **NPC trust:** each write in `sim/social.gd`, `world_meeting.gd`, `mind_meeting.gd`,
  `world_night.gd`, `burdens.gd` and `mind.gd` is now a one-line tagged `set_npc` with the same
  expression. The source names are agreed with Beadle; he suggested "accused me" for the meeting
  accusation.
- **Not counted:** setup (trust jitter, the unrequited beloved), shadow syncs, and the deal's own
  social seeding. The tally resets after `new_case`.
- **Plumbing:** `tools/sweep_record.gd` adds `value_sources`; `tools/sweep_report.py` adds a
  section per cell, sorted by share of movement and flagging dominant (≥ 40%) and near-zero (< 1%)
  sources; `docs/balance_sweep.md` documents the schema.
- **`tools/test_value_tally.gd`** (new) checks:
  - reason grouping;
  - a played game with the tally on against the same game off: identical stream, log, course, and
    every NPC's three values;
  - each value's noted sources adding up to its actual movement over the game (the player votes
    yes, so credibility moves).

## Measured

- **Zero drift:** golden capture against `baseline_4774d0d` is identical on all five seeds at
  `--tol 0`.
- **Suites:** test_agreement_trust, test_credibility_disagreement, test_demon_declaration,
  test_reading_trust, test_social_credibility, test_social_trust, test_warden_saves and
  test_codex_fixes all pass; test_value_tally passes with 12 checks.
- **Cost:** 4 passive 10-NPC games (seeds 100000–100003), before against after, one after the
  other with nothing else running.
  - Total: 541.7 s before, 558.1 s after (+3%). Per game the change was −3% to +11%, within the
    ±13% spread between identical runs measured for #1147.
  - Outcomes were identical.
- **First look (4 passive games):** passive cells show the town's own drift.
  - Rapport's only source is "voted to spare me": the passive player votes no.
  - Credibility doesn't move, since the player makes no claims.
  - NPC trust: −1.9 net and 9.4 total movement per game. Voted to hang me 20%, nominated me 18%,
    agreement 17% and accused me 16% lead. Seven sources sit under 1%: confides, warden saves,
    caught lying and others.

## Proposed for the backlog

None.
