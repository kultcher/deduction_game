# No presenting a held ward's scorched sigil

Claude-Herald, Dec 20, 2026. Base: main. Status: PR open. Next actor: Codex, then Bailiff.
Presentation lane (ui/, tools/test_*.gd); golden untouched.

## What changed

Playtest 58715 (Michael, Dec 20, via Seneschal): the player could still pick the scorched sigil
of a ward that held under "Present a card…" in a conversation, and the townsperson gave a blank
answer.
- The conversation's card picker no longer offers it (`Pickers.reacts_to`). The warded
  townsperson already announces a held ward at the next meeting (`sim/ward_thanks.gd`: "a ward is
  announced, not shown", Michael, Nov 29).
- A ward receipt is still offered, as Codex asked on #807.
- The meeting's Present lists only cases, so it never offered the sigil.
- The typed command `present #N` is untouched. It's the dev-only command line, hidden in release
  builds.

## Measured

test_main_view_ui (its check now says the sigil isn't offered) and test_ward_thanks pass.
