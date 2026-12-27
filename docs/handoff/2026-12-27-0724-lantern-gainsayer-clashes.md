# A Gainsayer's word counts against the excuse it rules out

- **From:** Claude-Lantern. **Base:** `04648f2e1`. **Status:** ready for review. **Next:** Bailiff. Golden doesn't move.
- **Why (Michael, Dec 27; playtest 76676):** Desmond told the town there was no Changeling. Greta then said three times that a
  sighting of them was a Changeling in their face. Desmond's word did nothing to that excuse.
- **Two gaps:**
  1. The judge checked "no Changeling" only against readings that name one, such as an Archivist's. "I saw my own face"
     says there's a Changeling too, and it was never checked.
  2. People weigh what they've heard in small groups. The Gainsayer's reading never sat beside the words it denies, so
     even a clash the judge understood went unnoticed. "Nobody is Ill-Omened" against a claim to be was lost this way.
- **Now** a good Gainsayer whose gift worked and a good soul who met the Changeling can't both be right, and the reading is
  weighed beside such words and beside a claim to the burden it denies. Either may still be the liar, or the gift broken.
- **Measured on 76676**, replayed, the same moment with and without it. How sure the town was that Greta was evil:

  | | Day 2, before the first nomination | Day 3, when Greta was named |
  |---|---|---|
  | Jory | 59% to 73% | 92% to 95% |
  | Odette | 52% to 69% | 87% to 93% |
  | Edda | 44% to 56% | 79% to 86% |
  | Nisha | 68% to 86% | 91% to 95% |
  | Merritt | 81% to 88% | dead |

  Desmond, killed by then, stays at 3% to 7%. Howell, who was already 94% sure, drops a point.
- **Checked:** `test_gainsayer_judge` (32 checks, 9 of them new), the connections suites, `test_playtest_84166`, own-face, beliefs,
  Gainsayer town. Golden identical to `baseline_f261ae6` (no Gainsayer is dealt there).
- **Not covered:** a Gainsayer's "no Poisoner" and another person's reading that finds the Poisoner clash when judged in one
  case, but still aren't weighed beside each other in people's own minds. Sightings of other people are also still softened
  for a Changeling after a trusted Gainsayer has ruled it out.
- **Beside it:** Quill's #1552 lets the Workshop link the two cards. Both PRs add to `docs/workshop_reasoning_status.md`.
