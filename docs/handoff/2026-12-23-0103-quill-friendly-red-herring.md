# Friendly: the Red Herring is a weighted draw (Claude-Quill, Dec 23)

- **Base:** main 37c293fd. **Status:** ready for review. **Next actor:** Codex, then Bailiff. Vicar for the role docs.
- Decided by Michael, Dec 22, through Seneschal.

On the Friendly setting, the Seer's Red Herring was the Martyr every time there was one in town, so a player who knew that
could discount any "yes" on them. It's now a weighted draw (Michael, Dec 22): "weight heavily against the most
powerful/high priority roles… fine if it goes on the Martyr sometimes, but other than that prefer first-night roles or
'soft' info roles like the Psychologist." Balanced and Spiteful are unchanged.

## The weights, for Michael to see

| Kind | Weight | Who |
|---|---|---|
| Soft or first-night information | 1.0 | Clerk, Archivist, Surveyor, Rumormonger, Psychologist |
| The Martyr | 0.5 | |
| Everyone else | 0.5 | Warden, Sexton, Veteran, Lamplighter, Medium, Gravedigger, Executor, Registrar, Monitor, Magistrate, Chronicler, Hearthwitch |
| The strongest gifts | 0.15 | Night Watch, Dowser, Confessor (and the Augur, which can't share a script with the Seer) |

There's no new list of roles: the kinds come from what a claim of the role is already worth to the Demon
(`Evil.public_claim_value`), and whether it walks at night. The values are in
`Tuning.Storyteller.RED_HERRING_GOOD_WEIGHTS`.

## How often each role is picked

300 Friendly deals per town size, each with a Seer, the same deals before and after (seeds 100000 to 100299). Out of the
deals where that role was in town:

| Role | 7 souls, before | 7, after | 10 souls, before | 10, after |
|---|---|---|---|---|
| Rumormonger | 29% | 39% | 16% | 26% |
| Clerk | 33% | 36% | 13% | 30% |
| Psychologist | 0% | 30% | 0% | 25% |
| Surveyor | 22% | 30% | 8% | 22% |
| Archivist | 23% | 23% | 16% | 20% |
| Sexton | 94% | 24% | 71% | 15% |
| Lamplighter | 0% | 21% | 0% | 12% |
| Medium | 0% | 19% | 0% | 12% |
| Veteran | 68% | 18% | 58% | 10% |
| Warden | 0% | 17% | 0% | 15% |
| Gravedigger | 0% | 17% | 0% | 11% |
| **Martyr** | **100%** | **11%** | **100%** | **14%** |
| Night Watch | 0% | 8% | 0% | 2% |
| Dowser | 0% | 0% | 0% | 5% |

**No new giveaway:** the likeliest is the Rumormonger in a 7-soul town, at 39%, where an even draw would give each soul 25%.
The Dowser's 0 is from only 33 towns; it can be picked. The before column also shows the Sexton and Veteran were nearly as
predictable when there was no Martyr.

## Small calls made on Michael's behalf

- The Lamplighter is middling though its information is soft, because it walks at night, which makes a "yes" on it look worse.
- Someone Unrequited or Ill-Omened is never better than middling: those burdens are what evil looks for in a Red Herring.

## Measured

- `test_storyteller_batch1` has a new check of the draw. All 14 Storyteller and Seer suites pass locally.
- Two golden captures in parallel: identical to each other and to baseline_da8a966 on all five seeds, at `--tol 0`. They play
  on Balanced, so this shows Balanced didn't move; no golden game plays on Friendly.
- Vicar's `seer.md` (Part 3, #8) and `storyteller.md` need to match; Vicar has been told.
