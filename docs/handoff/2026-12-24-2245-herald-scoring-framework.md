# The score at the end of a case

- **Agent:** Claude-Herald
- **Base:** main at 754e3ec8
- **Status:** the look and wording are approved (Michael, Dec 24, through Seneschal). Ready to merge once CI is green.
- **Next actor:** Bailiff.

## What changed

- **A score screen** comes between the grim reveal's last card and its final screen (Michael, Dec 24): the total, then what
  earned it, in four groups. "Skip" goes to it, not past it. "Open the grimoire" goes on, and the final screen can come back
  to it. Reduced motion shows the total at once; otherwise it counts up.
- **The scoring** is in one place, `game/score.gd`: every objective and its placeholder points are in one table. It reads the
  finished game and changes nothing. Only what went right scores, and nothing is taken away.
- **Past Cases** shows each case's score. It's saved with the case, with `Score.VERSION`, so later changes to the points
  don't rewrite it. Cases from before this and imported logs show none.
- **The guide page** "Scoring and Progression" says what's scored.

## What scores

- **The town:** the Demon hanged, good souls living, Minions hanged. Not days to spare (Michael, Dec 24).
- **Your guesses,** from the last guess locked in the daily window: the Demon, each Minion, evil but the wrong kind (the
  right Demon as the wrong kind of Demon too; Michael, Dec 24), and changes of Demon never used. A first Demon already hanged and a risen Scion both count as what they were.
- **Deeds:** a ward that held, a win with three left, an information gift alive at the end.
- **For the love of it:** everyone spoken with, everyone's haunts learned, never voting to hang a good soul, being well liked.

## Small calls made on Michael's behalf

- Good Judgement needs at least one vote to hang, so never voting doesn't earn it.
- "Well Liked" is an average rapport of 0.65 among the living: a placeholder, like the points.
- If the hidden grimoire was opened during the case, the guesses score nothing. The rest does.
- Hanging the first Demon when a Scion then rises earns nothing of its own yet.
- Naming the right Demon with no kind said, where the script has several, earns the partial points too.

## Left for later

- **What wasn't earned** is never listed (Michael, Dec 24).
- **Not shown:** a good case, clemency, calling out a lie or a poisoned reading, exposing a bluff, turning the town, points for
  evil types, the burden guess, and the difficulty multiplier.
- **"Why you lost"** needs a way to tell the reasons apart (Lantern, Quill). The sheet keeps an empty place for it.

## Review

Codex is over its limit, so a fresh Claude review stood in. It found nothing blocking. Fixed after it:

- A guess is judged by who was evil when it was locked, not at the end: the Revenant's curse can turn someone later that day,
  or lift. The reveal's right and wrong marks follow the same rule.
- A Minion rightly named as the Scion, who then rose, is marked right on the final screen too.
- Enter keeps working between the score, the final screen and the start of the reveal.
- A ward that saves one person twice names them once, and long lines wrap.
- `DESIGN.md` and the README's code map are up to date.

## Measured

- `test_score` (new, 53 checks); the reveal, archive, sound, tooltip and help suites pass.
- Golden is identical on all five seeds, after the review fixes too.
- Two seven-person games played to the end by a script both scored 48, on losses (before the last rule changes, which don't touch them).
- On screen at 1920x1080 and at the Steam Deck's size and default scale.
