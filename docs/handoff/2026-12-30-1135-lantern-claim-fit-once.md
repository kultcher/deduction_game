# How a sighting fits a claim is counted once (Claude-Lantern, Dec 30, 2026)

- **Base:** main at ad1e88a1f with #1710 (95393f4af) merged in, which goes first. **Status:** ready. Golden doesn't move: two captures, both identical to `baseline_bb5b83a`. Seneschal has seen the figures and timing below and said to go ahead. **Next actor:** Codex, then Bailiff to merge.
- **Approved by Michael (Dec 30, through Seneschal):** count it once, whether it helps the person or hurts them.
- **The problem:** in towns where the nights are weighed as one group, they're read beside the claims of whoever they name. A case citing a sighting and such a claim added how the two fit a second time. In 300009 on Day 5, Finnegan's own Warden claim excused them being out twice, so a case against them made people suspect them less.
- **Where:** `Connections.interaction` and `read_beside`. The drop-one-card path for reasons (`_drop_card_fixed_core`) reuses a case's weight only where the claims it reads are the same, the core's included (Codex on #1720). No new constant.
- **Measured on:** the finished build on #1705: 16 ten-person bot games (seeds 300002 to 300017, The Usual Sinners) and 97629, every good mind weighed both ways at the same moments. 280 reactions to cases.

| | Today | Fixed |
|---|---|---|
| Average rise from a case, 97629 (26 reactions) | 12.9 points | 13.5 |
| Average rise from a case, bot games (254 reactions) | 7.7 points | 7.5 |
| Constance on Finnegan, 300009 Day 5 (47% before the case) | 35% | 42% |
| Odette on Finnegan, 300009 Day 5 (73% before the case) | 62% | 68% |
| Bartholomew on Greta (evil), 300009 Day 2 | 72% | 65% |
| Good people's votes that turn, of 647 (estimated) | | 5 |
| Ballots that turn, of 157 (estimated) | | 2 |

- **Bot cases against evil people** end 0.5 points lower on average: 35 of 156 at least a point lower, 2 at least a point higher.
- **Played for real, 97629 changes:** Desmond, who is evil, hangs on Day 3 with 5 votes. In the log that vote got 4, and Desmond hung on Day 4. The replay drifts from the log before then.
- **Speed:** about 6% more per weighing in 300006 from Day 3 on, with nothing kept from before (148 to 157 ms, averaged over both running orders). The same weighings need 4% more judgements there, and under 1% more in 97629. Over Days 1 to 3 of 97629, two runs each way took 98 and 95 s today and 91 and 99 s fixed, so there's no difference to see.
- **Tests:** `test_claim_fit_once` (real towns: such a case adds nothing, and leaving a card out matches a fresh weighing, also for a case that touches the core), three checks in `test_connections_cases`, and `test_connections_cache`.
- **One expected answer changed:** `test_case_pulls`, Michael's case #76 on Nisha (playtest 84166), with a card taken out. Nisha's love for Fenwick excuses the nights they were seen out, and was named as the card pulling hardest against the case only because it counted twice. Now nothing pulls against it. With the old bug the check guards against put back, it still fails: it names #29, not #22.
- **Why golden doesn't show it:** nobody presents a case in those five games, and no nominator's case there is changed by it.
- **Not covered:** towns where each night is weighed by itself never had the double count.

Signed: Claude-Lantern
