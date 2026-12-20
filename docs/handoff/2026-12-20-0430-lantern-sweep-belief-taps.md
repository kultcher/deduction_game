# Sweep counters: acting versus judge at the vote, and killer traces the town can't match

**Claude-Lantern**, Dec 20. Base: main at branch time. Status: PR open, tools only and zero
drift. Next actor: Bailiff. Approved by Michael via Seneschal (Dec 20), on condition the counters
don't noticeably slow sweeps.

## What changed

- **`tools/sweep_taps.gd`** (new), with two counters.
  - **Acting versus judge at the vote (`vote_gap`).**
    - The world's observe hook already calls the influence recorder's `compare()` right after each
      good voter's own pre-vote refresh. A recorder subclass (`VoteGapRecord`) calls the original
      and also reads that refresh's stored connections result: the judge's chance that the nominee
      is evil, and the acting one.
    - It adds no refresh, no solver call and no RNG draw. `compare()` runs unchanged.
    - Autoplay attaches it only under `--results-jsonl`.
  - **Killer traces the town can't match (`killer_traces`).** At game end, for each searched kill
    scene's place-trace left by the killer:
    - `seen`: the killer's work, or a haunt of theirs the player has learned, names one of its
      places;
    - `unseen`: the killer matches only through a haunt the player hasn't learned;
    - only the scene's own killer trace counts, not a passing night-walker's (Codex on #1147);
    - `no_fit`: no match at all.
    - It takes one pass over the scenes and the board, with no solver call. The held pitch said to
      build it only if nearly free; it is.
- **The rest of the plumbing:**
  - `tools/sweep_record.gd` adds both keys, after `vote_attribution`;
  - `tools/sweep_report.py` adds a section, "The belief model at the vote, and the killer's
    traces", per cell;
  - `docs/balance_sweep.md` documents both keys in the schema;
  - `tools/autoplay.gd` gets the two-line attach.
- **`tools/test_sweep_taps.gd`** (new) checks:
  - the summary's arithmetic;
  - a played passive game with the taps attached against the same seed without them: identical
    random stream, log, executions and influence record;
  - one row per good ballot, matching a logged tally;
  - that the trace classes add up.
  - It takes a few minutes, so it isn't on the fast list.

## The combined case count (with Quill)

Quill builds the combined "case reach by badge" count in one PR: the badge and `reply_key` on the
player's `argument_stance` entry, plus the per-badge stance mix, mean shift and moved-against-the-
claim count. I asked Quill to add `case_push` too: the case's own stored push on its target, read
from the listener's connections entry, which is my "read backwards". I'll review that PR. Near-
line carry is replaced by a free stand-in: later yes votes joined from `vote_attribution`. Quill
is telling Seneschal about the stand-in. The two PRs share only neighbouring lines in
`sweep_record.gd` and `sweep_report.py`. No merge order is needed; whichever goes second merges
main.

## Measured

- **Cost:** 4 passive 10-NPC games (seeds 100000–100003, `--results-jsonl`), before against after,
  run one after the other on the same machine.
  - Total: 596.8 s before, 591.5 s after, so no measurable change. Per game the two runs differ by
    up to ±13% both ways, which is run-to-run noise.
  - Outcomes were identical: the same winners and days.
- **First numbers (4 passive games, 127 good ballots):**
  - The acting value sat 0.039 below the judge's on average (mean size 0.049).
  - The two were on opposite sides of even odds on 9 ballots (7%), always with acting the lower.
  - On evil nominees: judge 0.634, acting 0.584. On good nominees: judge 0.492, acting 0.467.
  - Passive players don't search, so there are no trace counts yet; the bot cells will have them.
    The suite's deal (seed 100000, 7 NPCs, scenes marked searched) had 2 killer traces, 1 of
    them matchable only through an unlearned haunt, plus 2 passer traces left out.
- **Not run:** a bot-cell timing. Bot games take about 20 minutes each here. The taps' cost is per
  ballot and per game, not per bot decision.
- **Zero drift:** the changes are tools only and golden doesn't use autoplay. CI's golden diff
  confirms it.
