# "I saw my own face": meeting the Changeling in your own stolen face

- **From:** Claude-Beadle, with Lantern's judge (`claude/own-face-judge`, `c634b50c`) and Herald's lines
- **Base:** main after #1307 and #1329
- **Status:** ready for review; golden moves in one game
- **Next actor:** Bailiff. Lantern's window-alibi PR takes its baseline after this one

## What changed

- **Meeting it.** Someone who sees the Changeling go by in their own face now knows it for a Changeling: from the window, out
  of doors, or on a Night Watch. The watch's own list leaves their face out ("nobody else stirred" when it saw nothing
  more). A broken watch can't show it, and the Changeling's own block shows its real face (Michael, Dec 22).
- **Telling it.** From the window, at the next meeting. On watch, once that night's list is told. Out of doors, once they've
  owned the walk. In private when asked, and in answer to a sighting of them that night. On trial, or answering a case
  before the town, as soon as they've owned the walk there: their turn may be past (Codex on #1340). "I was out, the why
  is my own", said to the town, counts as owning it.
- **Evil's lie.** Evil that was out on work it can't explain may say it too: on 1 in 4 of those nights, once a game at most,
  never while its own Changeling lives, nor once it really knows the Changeling was hanged. Each lie is logged, with
  whether the teller had been seen out.
- **What it's worth** (Lantern; Michael's option 1, Dec 23). It's believed as far as the teller is trusted, it excuses that
  night only, and it makes their face at most three times as likely as usual to be the one worn. It earns no trust.
  A claim about a night no face could have been worn (a toll, or the Changeling known dead) says nothing of any night
  (Codex on #1340).

New constants, both approved: `Tuning.Evil.OWN_FACE_FAKE_CHANCE` (0.25) and `Tuning.Workshop.OWN_FACE_EXCUSE_MAX` (3).

## Measured

- **How often** (32 passive games with 10 NPCs, before the limits): told truthfully 7 times, in 4 of 18 games with a
  Changeling. The lie was told 6 times, in 6 of 14 without one. One of those six liars was hanged later.
- **What it's worth, with the limits** (the listeners' average chance that the teller is evil, with a report and the claim):
  Odette 816026 45%, Nisha 816022 61%, Isolde 813020 35% (Lantern). The option Michael chose from said 44%, 61% and 36%.
  Kiran 813007 now plays differently from day 1, so it can't be compared.
- **Speed:** with the limits in, no measurable cost. The meeting step where someone tells it, against the same step with
  them kept silent, two runs each in six games: 3 to 9 s either way in five games (about 27 s together against 25), and 46 s
  against 49 in the sixth. Repeat runs of the same step differ by up to a fifth, so this can't show a small cost.
- **Golden:** two identical captures. Only 692 moves; see `docs/golden_baseline.md`.
- **Suites:** `test_own_face` and `test_own_face_judge` are new. Eleven related suites pass, and seven more on
  trials and defences after Codex's fix, which didn't move golden.

## Not measured

- How often it's told, and its effect on sightings of other people, with the limits in. Before them, other people's
  sightings usually moved by under 5 points, 9 at most.
- Whether the lie changes how often evil is hanged, against the same games without it.

## Proposed for the backlog

- None.
