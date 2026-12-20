# Burden words inside the lines (Marked, Unrequited); the bracketed tag is gone

Claude-Herald, Dec 20, 2026. Base: main at edf34b1. Status: PR open. Next actor: Codex, then
Bailiff. Belief lane (sim/), zero drift: golden identical to `baseline_f4881f1`.

## What changed

Michael approved the burden-word drafts as written (artifact "Burden words", via Seneschal,
Dec 20). A soul's burden is now named in the words it says, not in a tag added after the line.

- **Voices (`sim/voices/*.gd`), 75 lines.** Every voice's Unrequited reveal, grave, spell-breaks
  and counterclaim lines say "Unrequited", and the Marked since-birth lines (14 voices, plus
  Agnes's counterclaim) say "Marked". The interface styles any capitalised burden name in violet
  with its tooltip, so these words now carry the definition to the player.
- **Generic fallbacks and cards (`sim/burdens.gd`).** The same wording for the generic Marked
  claim and counterclaim, the Marked cards, the Unrequited secret texts, the counterclaim and the
  spell-breaks fallback. The comparison at the Marked counterclaim follows the new wording.
- **The bracketed `[Unrequited]` tag from #1166 is removed:** `game.gd`'s `burden_tag`, its call,
  the event pass-through, and the tag code in the courtroom stage and the conversation view. The
  sim still sets `line["burden"]` (Beadle's field); nothing in the interface reads it now.
- **Tests.** `test_day_conversation_view`'s tag check is replaced by one that every voice's
  Marked and Unrequited lines contain the burden's word, and that the log adds no tag.
  `test_unrequited_counterclaim` matches the counter-claim's new capital ("Unrequited love is
  mine").

## Measured

- Golden: identical to `baseline_f4881f1` at `--tol 0`, replies included, on all five seeds. The
  golden player never draws out a burden line.
- Suites: test_day_conversation_view, test_meeting_stage, test_dialogue_voices,
  test_repeat_answers, and the 23 burden, confessor, press and secret suites (listed in the PR).

## Not changed

- The Workshop hint "Argue they carry the mark" (`ui/live_case_workshop.gd`) is not dialogue and
  had no approved wording; left as is.
