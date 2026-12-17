# Judge Inspector

Compare good listeners’ reactions to a numbered Workshop presentation in a
developer JSONL log. The inspector replays the recorded commands on your checkout
and reads stored evaluations. Use the game's matching build where possible.
Reports reveal private information and include dialogue from the log.

With Python 3.10+, the project's Godot 4 .NET build imported and C# built, run
from the repo root (PowerShell example).

```powershell
python tools/judge_inspector.py C:/logs/case_100119.jsonl --card 81 --listener greta,fenwick,merrin --godot $GODOT --out C:/reports/greta.html
python tools/test_judge_inspector.py
```

Set the GODOT environment variable or put godot on PATH to omit --godot. Use
--seq to select the JSONL player command sequence of a repeat (not the autoplay
step number). Default is the first numbered presentation with an argument_stance
for the first listener and target. Each named listener must have assessed the same presentation. Use --listener greta for a single trace. Use internal IDs (bart, greta). Replay can take
minutes. Adjust --timeout in seconds (default 600). Choose a fresh output name.
Open the HTML offline and expand any step. The V2 JSON sidecar nests each breakdown under listeners, keyed by NPC ID. Keep generated files outside version control.

## Sensitivity to individual tuning constants

Run `python tools/judge_inspector.py --list-tuning` for the supported GDScript
constants, defaults and accepted ranges. Use one or more `--vary NAME=VALUE`
arguments. Each is an absolute replacement in its own trial.

```powershell
python tools/judge_inspector.py C:/logs/case_100119.jsonl --card 81 --listener greta,fenwick,merrin --godot $GODOT --vary CONNECTIONS_LIFT_MODERATE=0.8 --vary VOTE_BASE_NEED=0.47 --vary VIBES_SWAY=0.02 --out C:/reports/sensitivity.html
```

Each unique trial costs one additional replay. The timeout applies per replay.
An opt-in run copies the scripts, Godot class cache and compiled .NET Debug
runtime into a temporary project. The unchanged replay and each trial run in
separate Godot processes there. Every trial starts from the original tuning
source. The repository and the recorded log stay untouched.

Read the comparison above the listener sections. Check the before column
first. A change can already have influenced earlier days, card attention,
grades and relationships. The difference between the two suspicion deltas
shows how much the *movement* from this presentation changed. Margin signs
indicate projected votes. The pre-ballot projection assumes the recorded
nominator and player signal. It cannot establish a different execution result.

The JSON `sensitivity` array includes the values, listener grades and
step-by-step baseline, trial and delta for judge, acting, suspicion, pressure
and margins. A failed trial reports an error. The inspector suppresses comparisons
when the command path changes (day, phase, game state, board size, pending
nominee or nominator, block, living cast) or the selected evidence differs.
These checks cannot detect every change to dialogue or unrelated facts.
The original log's replay warnings still apply. For a direct formula check,
use a controlled scenario that keeps earlier inputs fixed.

## Reading a trace

- The same event appears twice for the first command, before and after.
  The window ends at the first later ballot on that target in the same phase
  or the end of that phase. A command can contain several speeches. Expand
  the original text before attributing movement to any one speaker.
- The timeline uses a neutral dry vote when meeting state is available.
  It omits the nominator and an explicit player vote. The recorded ballot uses
  vote_tally directly, including real vote parts where available. A dry flip
  does not establish that the player changed the execution.
- The judge includes attention. Acting belief includes softening and lift.
  Suspicion is the resulting gameplay score. Signed item weights include
  attention, in log-odds. A cited item may also contain uncited cards. The
  extra case lean may be zero even when these cards move a vote. Missing
  learned timestamps are shown as unknown. They do not prove a late disclosure.
- Inspect replay warnings first. Command text and state digests can diverge
  even when the logged suspicion endpoints match. Missing values are unknown.


## V2 experiments

- All listeners share a replay. Dry votes compare undeclared, yes and no at
  each command, using the later ballot’s nominator if known. The pre-ballot
  comparison uses the last snapshot before the command containing the tally.
  A real ballot may refresh belief again. These estimates isolate the voting
  signal. They cannot tell us how the game would unfold without a case.
- Trust and credibility deltas come from replay. Reasons come from source
  events in the same command window. Nominee trust can change directly, so
  the report also identifies who voted against or for sparing that listener.
  These are clues to causality. A single command can contain many changes.
- Pressure checks mirror MindMeeting.refresh_consensus without modifying NPCs.
  Keep the formula and the 0.002 tolerance in sync. Missing learned dates in
  the prepared view and stale pressure are leads for investigation.
- After replay, JudgeEvidence evaluates copies of each listener’s prepared
  evidence at presentation. Only selected cards in scored items participate.
  Context includes other cards and dependencies of those items. The local
  judge runs with context alone, all cited cards, each card alone and each
  card omitted. Identical subsets share a result. Own knowledge stays fixed.
  These flat evidence runs omit argument structure, action softening and
  the separate Hexer day overlay. Use explain_case.gd --drop to refile cases.
- The all-cited run collects CaseEval report acceptance where available.
  A direct sighting can also give conditional block-crossing estimates via
  LiveActivity. This does not establish intent or the truth of an alibi.
- Positive world weights are grouped by the target’s alignment and original
  Demon assignment, plus the first other source’s alignment when available.
  The Demon table aggregates all assignments. Groups are suppressed on an
  index mismatch or if the evil marginal differs by more than 0.0001.
  Only aggregated results leave the replay worker.

## Manual regression

At main 29b4c628, dynamic ten-NPC seed 100119, Greta's projected margin on Bart
for case 81 moves from −0.03076 to +0.02620. After the ballot on Greta it is
−0.01628. After the two defenses it is −0.10808. The logged vote is no
(−0.05827 with the player's yes). These numbers describe this historical log,
not requirements for future balance.
