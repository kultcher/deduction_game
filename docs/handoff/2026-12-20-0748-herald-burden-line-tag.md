# A burden's lines carry its name

Claude-Herald, Dec 20, 2026. Base: main. Status: PR open. Next actor: Codex, then Bailiff; Beadle
sets the field in his repeat-answers PR. Code lane (game/, ui/); zero drift, golden unchanged.

## What changed

Playtest 58715 (Michael, Dec 20, via Seneschal): Merrin's "at Kiran's grave" confession comes
from the Unrequited burden, but the playtester read it as just a personal reason. A line a burden
drives should name the burden, styled like other burden references.

- A spoken line may carry `"burden": <id>` (e.g. "unrequited"). The game passes it on the speech
  event (`game.gd` `_line`). The log, the conversation paper and the meeting stage then show the
  burden's own name beside the words, as `  [Unrequited]` (`GameScript.burden_tag`).
- The name is the burden's, so the text styles it like every burden reference: violet, bold,
  with its icon and its rules as the tooltip (`ui/text_terms.gd`). There's no new wording.
- Nothing sets the field yet, so behaviour and golden are unchanged. Beadle's repeat-answers PR,
  which is already in the Unrequited confession paths and re-baselines, sets it on each
  Unrequited line, and capitalises "Unrequited" in that burden's card text so the card is styled
  too.

## Other burdens, for Michael (listed, not changed)

- **Marked:** "I've carried the mark since birth…" (its private and public lines) and both of its
  cards say "the mark", lowercase, so they aren't styled as the burden. Its counterclaim line
  ("isn't Marked. I am") is styled.
- **Unrequited:** besides the confession, the counterclaim line ("The unrequited love is mine")
  and its card are lowercase, and the "spell breaks" line names nothing.
- **Ill-Omened:** its lines name it ("I am Ill-Omened"). No gap.
- **Delusional:** hidden from its holder, so it has no lines.

## Measured

test_day_conversation_view passes, with new checks: the burden rides on the event, the log and the
paper show "[Unrequited]", and an ordinary line has no tag. test_meeting_stage passes.
