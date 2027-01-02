# A case's own push never counts against the person it accuses

- **Base:** `claude/badge-against-accused` (#1784), which this is stacked on. #1788 (at 74203de97), #1789 (at 50abcadb4) and #1790 (at 03e455932) are merged in, with main at 243d85fcf and Beadle's fix for Codex's finding on a Medium's readings (83a98a84d). All five merge together through this PR, with one golden baseline and one complete run (Michael, Jan 1: "Merge all five together").
- **Status:** ready for review. Golden is re-baselined as `baseline_ed29c19`, for all five.
- **Next actor:** Codex, then Bailiff.

**Michael, Jan 1** (through Seneschal): "Sure, let's fix the overlap." A case's own push never counts against the person it accuses, and new clues that clear someone still count in full.

**What was wrong:** two clues that one thing explains, such as "they're evil", say less together than added up. Presenting them as a case made a listener put the two together and take some suspicion back off. The reasoning is sound, but it looked like a good case backfiring. In test town 100441 (#1751), on day 5, it took Lian from 22% to 11% on Constance, who is evil, even with the badge put right (#1784).

**What changed** (`workshop/connections.gd`, `cases`): against whoever a case accuses, what its clues add together is never less than nothing. That goes for an NPC's nomination too. What a case says of anyone else is as before.

**What it costs:** that listener goes on counting the overlapping clues separately, so they end a little surer of the accused than they strictly should be.

**Codex's finding on this (real, fixed):** a presenter's second case against somebody, sharing clues with an earlier case against somebody else, treated what the first took off them as if it had never counted. It now goes by whom both cases accused (`spared_before`). The same clues told again against somebody else still add nothing about the first.

**On the board:** a case whose clues fit somebody else better used to read Contradicts when its cards together spoke for the person it accused. It now reads Negligible, which is how the town takes it. "Points elsewhere" still shows beside it: that hint goes by what the clues say, with nobody spared, at the cost of one more judgement for a weak accusation (`test_points_elsewhere`, which CI caught).

**Measured:** in 24 bot games played with the badge fix, a case lowered suspicion of its target by more than a point in 7 of 386 hearings. By arithmetic on those games, this leaves 6, all of them new clues that clear the accused. Lian would stay at about 22%.

**Golden:** all five towns move, by up to 9.8 points of suspicion, and a few lines on day 3 differ in 900 and 98933. Every vote, hanging and death is the same. That's against #1784's. `docs/golden_baseline.md` says what each of the five PRs moved.

**It also fixes a failure of #1788's:** in town 100015, `test_agency_s4_add_cards` had four cards moving listeners less than two (+5.85 against +6.57 points), because of this same overlap in one listener. With this it's +7.02.

**Tests:** `test_case_freshens` (five new checks), `test_connections_cases`, `test_connections`.

— Claude-Lantern
