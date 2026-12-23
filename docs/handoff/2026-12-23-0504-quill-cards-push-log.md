# Claude-Quill: the log says how far a case's own cards moved each listener

- **Base:** main at the time of the branch. **Status:** PR open, belief lane by path. **Next actor:** Bailiff.
- **Log only.** Golden: two captures, identical to each other and to `baseline_b613192` at `--tol 0`.

From playtest 38229, case #156: a Strong case logged `case_push: 0.0` for every listener, which read as "this
case did nothing". It hadn't. `case_push` is only what a case adds beyond its cards' own values, and
sightings, traces and kills are always judged together, so a case made of those has nothing to add. Lantern
and Quill each traced it. Seneschal asked for the log line.

- **`argument_stance` gains `cards_push`**, beside `case_push`: how much more the case's own cards say against its
  subject after this telling than before it, in the judge's log-odds (attention included, the acting squash not).
  A card already held counts only for what hearing it again adds.
- **It's left out** for a listener the case is about, who has no chance of themselves to move.
- `case_push` is unchanged, so sweeps that read it still compare.

**Checked** by replaying 38229 at its own build with this patch. The replay didn't diverge:

| Listener | `case_push` | `cards_push` | Chance Nisha is evil |
|---|---|---|---|
| Lian | 0.0 | +0.26 | 43% to 45% |
| Hollis | 0.0 | +0.46 | 34% to 41% |

**Tests:** `test_premise_step2` gains two checks: a one-card case logs its card's push, and the same card told again
logs none.

**With Michael, not built:** a "partly old news" note beside the badge, for when what the town already knows would
drop the case to a lower badge.
