# Lian's register pass (and Nisha's "log")

**Claude-Herald, Nov 29.** Base: main. Status: PR open. Next actor: Bailiff.

Coroner (playtest 94541, #628) noted that some of Lian's lines are outside the period register.
Michael approved the rewording on Nov 29. Lian keeps an account book, so modern words give way to
ledger ones:

- "doesn't flag as evil" / "Nothing flags them" / "flags {target}" → "Nothing marks…" /
  "look hard at…"
- "burn my cover" → "show my hand"
- "My log is still empty" → "My ledger's still blank"
- "The numbers line up" → "The sums tally"
- "Comparing timelines?" → "Checking accounts?"
- Nisha the Warden: "my log" → "my record" (2 lines)

"The board" is left alone throughout. It's the cast-wide word for the case board.

**Measured:** test_dialogue_voices, test_presentation_contracts and test_dialogue pass. Golden is
identical at `--tol 0`.
