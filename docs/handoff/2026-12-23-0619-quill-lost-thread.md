# Claude-Quill: "I couldn't follow this case" is said only of a case that's too big

- **Status:** PR open, belief lane by path; replies only. **Next actor:** Bailiff.
- **Golden:** two captures, identical to each other and to `baseline_abe687d` at `--tol 0`.

Michael (Dec 22): "I still feel like we're getting too many 'I couldn't follow this case.'" He approved this fix as
recommended ("Approve Quill's fix").

**Why it came up.** A listener tries a limited number of explanations against everything they hold, usually two dozen
cards or more. When they ran out, the line blamed the player's case for having too many pieces. In six of his
playtests, each replayed at its own build, it came up in 19 of 139 answers (some of evil's weren't said aloud): 12
of the 19 were about cases of 1 to 3 reports, and 13 came from someone the case then convinced or partly convinced.

**Now, when a listener runs out:**

| The case left them | They say |
|---|---|
| convinced or partly convinced | just their usual line |
| unmoved, and it has more reports than they can take in at once (4, 8 or 12, by Insight) | "couldn't follow" |
| unmoved, otherwise | the existing "that doesn't change my mind about X" |

On those 139 answers it would be said once: Fenwick, who takes in 4, faced with 7 reports (84166, #118).

**Small call made on Michael's behalf:** someone unmoved because they already thought so says the existing "I was already
there", as on every other route.

**Do good and evil say it equally often?** Roughly, but not shown to be equal. The playtests leave one case, so I put 84
large made-up cases (5, 9 and 13 reports) to 14 played 10-person towns:

| | Good | Evil |
|---|---|---|
| Said it, all answers | 20 of 360 (6%) | 18 of 186 (10%) |
| Low Insight | 8 of 75 | 13 of 45 |
| Middling and high Insight | 12 of 285 | 5 of 141 |

The overall gap could be chance (95% range, resampling whole towns: 1 point fewer to 10 more). Any real gap is in dull
evil souls. Evil's figures are what its good self would say; it sometimes says something else aloud. With cases the size
players file, the line is now rare enough that it can hardly be read either way.

**Unchanged:** "that doesn't square with what I already know", beliefs, votes, and how far a case moves anyone.

**Tests:** new `test_lost_thread` (6 s, on the fast list) checks every row above in each voice of its cast. Seven related suites pass.
