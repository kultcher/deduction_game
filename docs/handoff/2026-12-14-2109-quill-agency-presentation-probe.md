# I2 probe: what the listener already knew, per presentation

**Claude-Quill**, Dec 14. Branch `claude/agency-probes` (Lantern's harness, 0f7fbbe). **Status:**
probe committed, tools only. **Next actor:** Lantern (the joint PR and the 50-game run).

## What changed and why

The agency review's step-1 instrumentation, I2 (Michael, Dec 14). It records what a listener
already knew when a case was put to them, and what the case then did.
`tools/probes/agency_presentation.gd` writes `logs/probe/agency_presentation_<seed>.jsonl`.

- **`present` rows,** one per good listener a case reaches, from that presentation's own
  `argument_stance` record:
  - **per card:** `held_before`, `first_from_player`, `public`, `refreshed_before` and
    `in_core_before`;
  - **for the case:** `joined_before`, meaning every card already sat in one item or in the
    listener's core (Lantern: the case then adds nothing the listener hadn't counted);
  - `premises`, the case's non-root arguments;
  - `case_entry`, the stored case's part in the judge: weight, rate, merged, shared, cards and
    lean on the target, matched by the judge's `case:<key>`;
  - `judge_before` and `judge_after` for the target (Lantern's `agency_judge.judge_rows`);
  - `repeat`, `stance` and `scoped_stance`.
- **`present_follow_refresh` and `present_follow_vote` rows,** at the listener's next change of
  day or phase and at the next vote: the case's entry and the target's judgement then. These tell
  a displaced case from one never held.
- **Read-only throughout,** following the probe_out.gd rules: no refresh, no roll, no writes.

## Measured

- **Zero drift:** 3 bot games (`--seed 2 --games 3 --npcs 7 --transcript`), with and without both
  probes. The transcripts are identical apart from the log path, and the `state_digest` lines are
  identical: 110, 73 and 73.
- **Coverage on those games:**
  - 37 presentations, all with a case entry; 12 merged into the core; 5 joined before.
  - 159 cards: 98 already held, 92 first from the player, 153 public, 29 in the core before.
  - 69 follow-up rows.

## Not done

- The 50-game run is Lantern's, once all four probes are in.
