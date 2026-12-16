# Herald: no command-line text in the release build

- **Agent:** Claude-Herald
- **Base:** 5293be85
- **Status:** PR open
- **Next actor:** Bailiff (review and merge)

## What changed and why

Michael (Dec 7, through Seneschal) asked to remove the remaining command-line references from
the release build (Steward 2026-11-30 A14 and 2026-12-07 A12, A15). Dev builds keep them all.

- **The release log filter** (`ui/log_text.gd` `for_release`) is now general rather than a
  list of patterns. A quoted command is a quote not inside a word, opening a lower-case word,
  such as 'vote yes' or 'go <place>'. In release, every sentence or bracket holding one is cut,
  and what's left stays. For example, "Nominations are open (6 votes needed of 11)." and "Vote
  on Odette. 6 to put Odette on the block instead of Greta; …" keep their numbers. Menu-only
  lines go whole: Actions, Your turn, the night's work, In conversation, and Record privately.
  The "(3 questions: …)" menu is cut off the end of "You draw X aside." Speech is untouched,
  but a narrator's bracket after it goes: "(You can say 'present 1 for <name>' …)".
- **The Workshop's filed-case tooltip** reads "Case #n." in release, instead of "Present it with
  `present n` at the meeting".
- **Stale "vigil" in the Field Manual:** `evil_roles_overview` now says "lookouts".

No new wording: everything is a cut.

One thing to note: the guess prompt keeps only its second sentence, "A case can end at this
meeting; guessing is optional and costs no time." It still reads sensibly next to the
profile's guess control.

## Measured

- `test_text_ui` has 7 new checks over the real prompts and passes.
- A scan (a throwaway probe, not committed) played 6 games at 10 NPCs with mixed commands. It
  sent every log line holding a quote, pipe or "<" through the release filter. 323 distinct
  lines were checked, with no typed command, pipe or placeholder left after the fix.
- Golden: only `ui/` and `.md` changed, so this is the presentation lane and golden is
  skipped.
