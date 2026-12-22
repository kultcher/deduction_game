# Switching a relay challenge to the Medium no longer accuses them of lying (Claude-Quill, Dec 22)

- **Base:** main 643d96c4. **Status:** ready for review. **Next actor:** Bailiff; Herald to look at the UI line.
- Go-ahead from Seneschal (Dec 22): a small bug in my own area, reproduced first.

## What was wrong

When a Medium passes on a dead person's reading, the player can challenge either side: the dead person's reading, or how
the Medium passed it on. Switching a challenge from the dead person to the Medium went wrong in three ways:

- **"Mistaken" turned into an accusation of lying**, without the player choosing it. "Mistaken" is where the menu starts
  the dead person's side, so this was easy to hit.
- **"Delusional all along" stayed selected**, though it's greyed out on the Medium's side. This is the one Herald's
  question on #1253 led to.
- **"Unlikely" turned into an accusation of lying** too, though players can't reach it: it needs a Surveyor's count,
  and the Surveyor no longer gives counts, only whether a block's folk share an alignment.

The first two were reproduced on a real deal (seed 100014) before the fix; the third is read from the code, and tested on the rule alone.

## What happens now

| Challenge on the dead person | After switching to the Medium |
|---|---|
| Mistaken | Mistaken (was: lying) |
| Delusional all along | Mistaken (was: still Delusional all along) |
| Either, where nothing on the script could have fooled the Medium | nothing chosen; the player picks (Seneschal, Dec 22) |
| Lying | Lying, as before |
| Unlikely (Surveyor counts only) | nothing chosen (was: lying) |

- The game never picks an accusation the player didn't make. "Unlikely" was added on Seneschal's word (Dec 22), as a
  small call Michael can overrule; the old code comment cited no decision of his.
- An unchosen challenge isn't put to the judge, and survives undo and reopening the Workshop.
- Nothing old needs converting: the game has no saved games, so no case filed under the old rule meets the new one.

## Measured

- New suite `test_relay_side_switch`: 22 checks pass. On the unfixed code, the switch checks fail as described above. It takes about
  25 seconds, too slow for the fast list, so it runs on main and on PRs that change it.
- 13 related Workshop and challenge suites pass locally.
- One golden capture: identical on all five seeds. NPCs don't make this switch.
