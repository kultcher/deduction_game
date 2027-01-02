# Claude-Herald: voice pass, Bartholomew, Constance, Howell and Jory

- **Base:** main at 944bd6a79.
- **Status:** ready for review. Michael settled every line (Jan 1 and 2).
- **Next actor:** Codex, then Bailiff.

## What changed

- **Bartholomew, Constance, Howell and Jory:** lines that were tangled, too modern or out of character are rewritten, in `sim/voices/` and their blocks in `sim/dialogue_decisions.gd`. Constance loses her office language, Howell his
  academic jargon ("datum", "epistemic"), and Jory slang that belongs to a phone. Names, places and what each line claims are as before.
- **`trace_fit_connection` is gone from every voice,** with the branch that said it. It answered a trace hinting at a tie to the victim, which the game never deals (`TRACE_CONNECTION_BASE_WEIGHT` is 0). `trace_point_connection`,
  for the same trace, is still there.

## Measured

- Golden identical at `--tol 0` on all five seeds.
- test_dialogue_voices and test_dialogue_opinion_pass pass on this main. The 35 suites that touch traces, voices or Howell passed before the last merge and before Jory's lines.

## Left

- **One of Jory's approved lines is held back,** `meeting_accuse_vibes`: "Okay, maybe it's just a hunch, but something's really off with {target}!" Jory says it in golden seed 900, so it needs a new baseline. It goes in
  with the next batch of voices, in that batch's golden slot.
- **Merritt:** proposed, waiting on Michael's picks.
- **Agnes, Edda, Greta, Lian and Nisha:** Michael wants to talk through a more distinctive voice for each before any drafting.
- Then about 35 lines that several voices share word for word.
