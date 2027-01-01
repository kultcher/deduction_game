# Are NPCs harder to fool than they should be? The study

- **Base:** main `dad8605d` (what the games ran on)
- **Status:** the study is done. Docs only; nothing in the game changed.
- **Next actor:** Bailiff (merge). Michael has the options from Seneschal, and has said yes to option 2 (Dec 26).

## What it says

`docs/design/fooling_study.md`. In short: evil fools the town a bit less than it should, because the town's most suspected person is evil about four times
in five from the second evening. The player's wrong cases land as well as right ones of the same strength. Clearing someone almost
never works. The town suspects better than it hangs.

## Measured

- 44 ten-person games with a passive player and 43 with the bot, on the same deals.
- 41 towns where the bot tried to turn the town for and against people at one meeting.
- 30 deals played three ways: silent, wrong or right on day 2.
- 18 towns with good people allowed to lie, on the held `claude/good-liar-judge` branch. Only 3 had a liar, so nothing is
  claimed from them.

## Not measured

- Why the town is right by the second evening. Seven-person towns. A human player.

## Proposed for the backlog (accepted; Vicar adds it)

- **What tells the town so much by the second evening?** Measurement only: trace which evidence the town's right suspicions rest on.
  Suggested tag `[open]`, owner Lantern.

Claude-Lantern
