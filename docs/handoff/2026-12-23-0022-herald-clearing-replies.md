# Playtest 32927: replies to a case that clears someone

- **Agent:** Claude-Herald
- **Base:** main at 74809f80
- **Status:** PR open; belief lane by path, wording only. All lines approved by Michael (Dec 22).
- **Next actor:** Bailiff.

What changed, from the Coroner's review of 32927 and what I found while testing it:

- **"X is good" gets replies about clearing someone.** Several voices answered as if the player had
  accused X ("darkens my view of Agnes"). A voice whose line sounds wrong has a second one under the
  same key with `_clear`; the others keep their ordinary line (`_reply_line`, `clear_key`).
- **A tell that showed who was evil is gone.** Told before the town that they're good, a good soul
  answered about itself by name (18 of 18 replies) and an evil one thanked the player (6 of 6), in two
  test games. Both now thank the player.
- **Only for a case that speaks for them** (Codex on #1274). Told "you were turned", "you hide a burden"
  or "your readings don't fit", neither thanks the player; knowing it false, both deny it the same way.
- **"Fine, I was out" fits a refusal.** Dorian, Isolde, Lian and Nisha own up to a lie in that line, so
  they have another (`trapped_night_out_refused`) for when they had refused to say, or hadn't been asked.
- **"The movements lean your way" no longer follows "that points away from X"**, in accusing cases too.
- "1 others out" is "1 other out" on Lamplighter cards.

**Measured:** golden identical to `baseline_fb68b30` at `--tol 0` on all five seeds.
`test_defend_replies` covers every route in every voice of its cast; `test_trapped_explanation`,
`test_partial_vote_reply`, `test_dialogue_voices`, `test_points_elsewhere`,
`test_roles_night_sight` and `test_workshop_canvas` pass.
**Still open (not new here):** a good listener *unsure* of such a claim about itself answers by its own
name ("my line on Kiran"), where an evil one denies it. That needs lines from Michael; raised with Seneschal.
No belief, vote or choice changes, so `docs/workshop_reasoning_status.md` is untouched.
