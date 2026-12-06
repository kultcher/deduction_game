# Lantern: a known lie is heard at full weight

- **Agent:** Claude-Lantern
- **Base:** main `585cff28`
- **Status:** PR open, golden re-baselined (`baseline_0980f4b`). Next actor: Bailiff (merge).

## Why

Michael asked (Dec 6, via Seneschal) why #758's lie counted for 91% on one deal and 99.7% on another. The cause was not the Confessor's summons, a Night Watch's broken share, or how plausible the listener's outing looked to an outsider:

- **The cause:** the judge weighed the heard sighting by the trust the listener took it in with, and read the rest as "this may mean nothing" in every world, including the world where the teller is honest.
- **The effect:** a lie from a half-trusted teller was half dismissed as noise instead of counted as a lie. Across twelve deals, the lie moved the liar's odds by ×5 (heard at 60%) up to ×2,000 (heard at 100%).

Michael approved the fix I proposed: read such a lie at full weight. It is still one count, with no second factor.

## What changed

- **`SharedLedger.lied_about_me`:** every sighting it finds in `knowledge.evil` is marked `known_lie` and given `hearing_weight` and `base_hearing_weight` of 1.0.
- **`SharedLedger._doubt_adjusted`:** skips `known_lie` cards, so a later doubt about the teller (caught lying, or argued a liar) doesn't fade the lie that proved it.
- **Night Watch lists:** a list that names the listener keeps its reading reliability. Michael's approval named sightings.
- **`test_lied_about_me`:**
  - checks the lie is marked `known_lie` and heard at full weight;
  - checks a 90% doubt about the teller leaves it at full weight;
  - checks the listener ends more than 99% sure.
  - The old "at most about 1 ÷ OWN_ERR" bound is gone: placing the liar out at night and the contest now both count at full weight.

## Measured

Twelve passive 7-NPC games at the first meeting (fixture seeds 100000–100010 and seed 4242). In each, a neighbour tells a good listener, firsthand, that it saw the listener at the square on a first night the listener spent at home.

| Seed | Heard at (before) | Liar's evil chance, before → after the fix | Listener's suspicion of the liar, before → after the fix |
|---|---|---|---|
| 4242 | 96% | 93.9% → 99.99% | 0.640 → 0.678 |
| 100000 | 97.5% | 95.7% → 99.97% | 0.651 → 0.689 |
| 100001 | 95% | 97.4% → 100.00% | 0.672 → 0.695 |
| 100002 | 93% | 95.4% → 99.99% | 0.674 → 0.700 |
| 100003 | 61.5% | 68.3% → 99.98% | 0.331 → 0.695 |
| 100004 | 67.5% | 52.0% → 99.97% | 0.135 → 0.697 |
| 100005 | 91.5% | 87.3% → 99.99% | 0.541 → 0.687 |
| 100006 | 95% | 23.2% → 99.76% | 0.179 → 0.412 |
| 100007 | 60% | 77.6% → 99.99% | 0.408 → 0.695 |
| 100008 | 100% | 99.94% → 99.94% | 0.699 → 0.699 |
| 100009 | 66% | 71.5% → 99.99% | 0.328 → 0.690 |
| 100010 | 60% | 76.1% → 99.99% | 0.415 → 0.697 |

Each figure is after the lie; the liar's chance before the lie ranged from 2.5% to 44%. With the fix, a proven lie leaves the liar near-certainly evil on every deal, and the jury's "known liar" hard proof (0.99 or more) now fires on all twelve. Suspicion settles near 0.69, the mind's own ceiling for this one fact. On seed 100006 the liar started at 2.5%, so suspicion ends lower, at 0.41.

## Also answered (no code)

**Lies beyond sightings:** the role check already handles Michael's Archivist example.

- **The case:** A's reading names X and Y as possible Minions, X knows it is good, and Y then dies to the Demon.
- **X's evil chance for A:** reaches 89–99.5% on five of six real deals. The remainder is A's honest broken share (poison or Delusion).
- **The weak deal:** one stayed at 33.5%, because a Demon kill doesn't make the victim certainly good to the judge.
- **Martyr saves:** the role check holds a Martyr and the person it saves good as a hard constraint. I couldn't find a Martyr save in 140 passive games to measure.

## Tests run

- `test_lied_about_me`, `test_own_night_knowledge`, `test_caught_lying` and `test_beliefs` all pass.
- Golden: two Linux captures, identical at `--tol 0`. See `docs/golden_baseline.md`.

## Proposed for the backlog

None.
