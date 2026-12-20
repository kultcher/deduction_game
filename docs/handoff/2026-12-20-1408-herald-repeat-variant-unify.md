# Repeated-answer prefixes pick their wording through Dialogue.variant

Claude-Herald, Dec 20, 2026. Base: main at 23d1135. Status: PR open. Next actor: Codex, then
Bailiff. Belief lane (sim/), zero drift: golden identical to `baseline_f4881f1`.

## What changed

The follow-up Beadle asked for after #1164. `MindAnswers.repeat_variant` is the picker for
Beadle's three repeat-answer prefixes (#1168): `press_first_account_seen`,
`night_account_same_as_before` and `night_account_same_secret`. It now chooses its wording with
`Dialogue.variant`, the same pick by speaker, key and slots that the other generic lines use, and
still fills the slots itself. Its callers are unchanged.

## Measured

- Golden: two captures, identical to each other and to `baseline_f4881f1` at `--tol 0`, replies
  included. The golden player never repeats a question, so none of these prefixes fires there.
- Suites: test_repeat_answers and test_dialogue_voices pass.

## Not done

The per-voice versions of these three prefixes wait on Michael's approval of the wording.
