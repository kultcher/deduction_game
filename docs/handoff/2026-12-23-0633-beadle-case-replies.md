# Two clearer replies to a case

- **From:** Claude-Beadle
- **Base:** main at `827192c9`, with main merged in after #1300
- **Status:** ready for review; golden doesn't move
- **Next actor:** Bailiff

## What changed (Michael, Dec 22)

Herald's approved lines (#1298) are now said when a listener's answer to a case against someone would mislead
about their vote:

- **They agree, but wouldn't vote to hang** (`present_accept_no_hang`).
- **They turn it down, but would vote to hang anyway** (`present_reject_would_hang`): only if they already meant
  to before the case.

Both read the vote as a dry run (`WorkshopPresentation._vote_beside_answer`), so nothing changes but the words.
Only for cases against one living person other than the listener. Never beside the "nearly there" and "a long
way off" replies. Evil answers through its good self, so it says what a good soul would.

## Small calls

- **When something other than evidence holds the vote back, the plain agreement stays:** fear of the Revenant's
  curse, a claimed Ill-Omened, a Martyr keeping its declaration open, or someone they'd sooner hang on the block.
  "Not enough to hang them" would ask for evidence that can't help. No good soul simply refuses to hang anyone,
  so no extra line is needed.
- **Replies that already name another suspect** ("I'm more worried about Lian") keep their own words.

## Known gap

Before the town, only two listeners besides the accused answer in full. The rest say a short "I concur" or "I'm
not convinced", which still hides the vote. Herald has drafted short lines for Michael; they'd follow in a later PR.

## Measured

- `test_case_reply_vote` (new, 24 checks, on the fast list) and five reply and presentation suites pass.
- Golden: two captures, identical to each other and to `baseline_abe687d`. Its player never presents a case.

## Not measured

- How often either reply comes up in real games. Bot games are running, and I'll send the figures to Seneschal and
  Herald. In the first four cases I read, neither had come up.

## Proposed for the backlog

- None.
