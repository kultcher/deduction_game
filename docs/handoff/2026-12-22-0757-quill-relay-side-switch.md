# Switching a relay challenge to the Medium no longer accuses them of lying (Claude-Quill, Dec 22)

- **Base:** main 643d96c4. **Status:** ready for review. **Next actor:** Bailiff; Herald to look at the UI line.
- Go-ahead from Seneschal (Dec 22): a small bug in my own area, reproduced first.

## What was wrong

When a Medium passes on a dead person's reading, the player can challenge either side: the dead person's reading, or how
the Medium passed it on. Switching a challenge from the dead person to the Medium went wrong in two ways:

- **"Mistaken" turned into an accusation of lying**, without the player choosing it. "Mistaken" is where the menu starts
  the dead person's side, so this was easy to hit.
- **"Delusional all along" stayed selected**, though it's greyed out on the Medium's side. This is the one Herald's
  question on #1253 led to.

Both are reproduced on a real deal (seed 100014), before the fix.

## What happens now

| Challenge on the dead person | After switching to the Medium |
|---|---|
| Mistaken | Mistaken (was: lying) |
| Delusional all along | Mistaken (was: still Delusional all along) |
| Either, where nothing on the script could have fooled the Medium | nothing chosen; the player picks (Seneschal, Dec 22) |
| Lying | Lying, as before |
| Unlikely | Lying, as before |

- An unchosen challenge isn't put to the judge, and survives a save.
- A canvas saved with the old combination still loads, with the call as Mistaken.
- A case already filed with the old combination keeps its record, but the judge now ignores that one challenge.

## Measured

- New suite `test_relay_side_switch`: 21 checks pass. Before the fix, five of its then 20 checks failed. It takes about
  25 seconds, too slow for the fast list, so it runs on main and on PRs that change it.
- 13 related Workshop and challenge suites pass locally.
- One golden capture: identical on all five seeds. NPCs don't make this switch.

## For Michael or Seneschal

"Unlikely" still turns into "Lying" on the switch. The code comment said that was deliberate, and it wasn't part of what I
was asked to fix, so I left it. It has the same drawback: the game picks an accusation the player didn't.
