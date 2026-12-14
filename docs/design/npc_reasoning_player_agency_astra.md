# No Saints at Sundown | NPC reasoning and player agency

**Status (Michael, Dec 14): open for review and planning; nothing is built until Michael picks.**
Michael finds the "unassigned suspicion" angle (idea 1 below) worth exploring: it reflects how
people play Clocktower, sensing how many evils remain without naming them all. Narrowing by exclusion
(Priority item 9 in `BACKLOG.md`, and [exclusion_narrowing_argon.md](exclusion_narrowing_argon.md))
comes off hold for review and planning only. **Lantern** leads, with **Beadle**, **Quill** and
**Herald**: the leads review this note, propose experiments and a concrete plan, and Michael picks.
A related new backlog item, "Reasoning styles" (Lantern adds it, `[open]`), covers NPCs who approach
facts differently. Written by GPT Astra; landed by Vicar from Seneschal's branch, text unchanged below
this header. Nothing here was re-run by Vicar.

**Design review · 14 December 2026 · For the simulation, Workshop and dialogue teams**

**Decision requested** — Should villagers be allowed to leave some suspicion unassigned? If so, what can a player demonstrate with already-public evidence that the village would otherwise miss?

## What the playtests suggest

The strongest reason to change the system is the gap between **persuasion, action and feedback**. In four reconstructed games, 16 of 26 good listeners moved at least ten suspicion points toward the player's conclusion. Yet only three individual yes votes crossed the recorded voting threshold on the strength of that suspicion change alone, holding other factors fixed. None of those three votes individually decided who took the block.

The player can move a room. The game sometimes gives them little indication that they did, and sometimes the room has already made up its mind about whom to execute.

My recommendation is to investigate three questions separately.

1. **What does the town work out alone?** Test whether some indirect suspicion can remain unassigned. Requiring every listener to distribute the full evil count can undo much of a discount.
2. **What does the player contribute?** Give credit for demonstrating a connection the listener had missed, even when both facts were public. First measure how often this already happens.
3. **What does the player hear?** Make it clear when a villager concedes a premise, changes their overall view, or becomes willing to vote. Those are three different reactions.

This is a small retrospective study. The numbers below are reasons to run controlled comparisons, not proposed production tuning values.

## The original design problem

In game 73881, the motivating example was a pair of Dowser readings recalled as one evil among Merrin and Hollis, and one among Merrin and three others. A natural first theory is that Merrin explains both. A solver can instead favor Hollis because of how many complete explanations remain compatible with each candidate, given the rest of the game.

The desired behavior is for a villager under pressure to sometimes stop at a plausible explanation. A player who traces the alternatives should have something interesting to bring to the meeting. We should preserve the possibility that the player is wrong and a villager has good reasons to disagree.

None of the other sampled games reproduced that exact overlap. The audit below measures more general indirect suspicion. In particular, a heuristic that discounts evidence about **unnamed** people can miss the original effect when both suspects are named in the evidence being evaluated. The Dowser example needs its own controlled test.

## Evidence from the games

Of 35 other logs, five contained Workshop presentations or case-backed nominations. Four supplied usable numerical reconstructions. Those four contained ten distinct presented cases. One was a defense of Odette when the only other surviving villagers were evil. That left nine first presentations with at least one good listener other than the target. Repeat presentations are shown separately.

A listener here means one person hearing one case. The 26 observations include recurring characters and several cases about Lian. They are not 26 independent games. Percentages below are the bounded suspicion scores used by NPCs, rounded for readability. A change from 20% to 30% is ten points.

| Movement toward the player's conclusion | Listener observations |
|---|---:|
| At least 20 points | 8 |
| 10 to under 20 | 8 |
| 5 to under 10 | 3 |
| Under 5 in either direction | 6 |
| At least 5 in the opposite direction | 1 |

Every measured first presentation moved someone at least ten points in the intended direction. **Seven of the eight largest movements came from a single game, 94534.** Treat that game as evidence of what is possible, not a typical session.

### 94534 — Preserve the strong cases

On Day 3, Nisha nominated Edda, the Scion. The player supported the nomination with four reports. On Day 4, the player used nine reports to argue that Agnes was the Demon. Agnes was the Poisoner.

| Case | Constance | Hollis | Jory | Nisha |
|---|---:|---:|---:|---:|
| #117, Edda is evil | 18 → 66 | 20 → 57 | 30 → 63 | 28 → 64 |
| #143, Agnes is the Demon | 16 → 50 | Dead | 29 → 64 | 28 → 50 |

All eligible good listeners voted yes both times. Dorian, the actual Demon, also voted to execute Agnes. The town executed Dorian the next day and won.

These are useful examples of broad persuasion and an imperfect theory producing a useful action. The scores measure suspicion of evil. They do not establish that the listeners accepted the specific Demon identification.

### 90470 — The same accusation lands differently across people and days

Lian was the Poisoner. The player repeatedly tried to execute him.

| Day and case | Original reports | Edda | Kiran | Merrin | Vote result including player |
|---|---:|---:|---:|---:|---|
| 3 · #129 | 4 | 24 → 24 | 5 → 23 | 15 → 38 | 3 votes, needed 4 |
| 4 · #129 again | 4 | 31 → 31 | 11 → 14 | 34 → 34 | Repeated before a new case |
| 4 · #187 | 2 | 50 → 37 | 5 → 17 | 30 → 48 | 3 votes, Edda already had 4 |
| 5 · #208 | 12 | Dead | 0 → 12 | 46 → 52 | 2 votes, needed 3 |
| 6 · #217 | 15 | Dead | 1 → 19 | Dead | 3 votes, needed 2 |

Hollis also heard #129 on Day 3 and remained at zero. Immediately attaching that already-presented case to the nomination produced no further suspicion change. The next day's repeat had little effect. That is sensible protection against repetition.

Three questions stand out.

- **What happened overnight?** Kiran repeatedly starts low after moving toward the accusation. New evidence, changing alternatives and how held arguments are refreshed could each explain this. The snapshots do not establish forgetting. Trace what displaced the previous argument before adding persistence.
- **Can players tell which way they moved someone?** Edda's response to #187 included “tips the pan your way” even as her overall suspicion fell twelve points. She still voted yes. A concession, a net belief change and a vote can all point in different directions.
- **Does the conclusion match the evidence?** The final case called Lian the Demon. Kiran voted yes alongside the player and Fenwick, the surviving Demon. The player finally got the execution and lost. Keep that kind of consequential error possible.

The two-report case moved Kiran and Merrin more than the twelve-report case did. The circumstances differed. This supports testing concise arguments without assuming a causal advantage for shorter cases.

### 14323 — A near miss followed by a loss of voting power

On Day 4, Edda and Odette voted for Dorian, the Demon. The player voted no. A yes would have reached the threshold of three. The subsequent three evil votes against Edda could still have tied it.

The player then correctly accused Constance, the Revenant, with ten reports. Edda went from 16% to 26% and Odette from 0% to 12%. Both voiced acceptance. Neither voted yes. Edda's vote margin was **−0.0019**. Even winning her over would have left the player one vote short.

After Edda's execution, the player's ward saved Odette. A defense of Odette had no other good listener to persuade. A fresh six-report accusation moved her suspicion of Constance from 0% to 11%. Even perfect agreement between the two remaining good-side voters could not reach three without evil cooperation.

This is a useful role for the proposed discussion of how many evils remain. Villagers can express fear that the town has lost voting control without revealing the actual alignment count.

### 67494 — Preserve resistance and indirect agency

The player defended Kiran, the Poisoner. Constance fell from 71% to 60% and Greta from 63% to 56%. Merrin went the other way, from 57% to 62%. All six good NPCs voted to execute Kiran. A persuasive defense can reasonably fall short.

Later the player granted Merrin clemency. The next day Merrin nominated Nisha, the ascended Scion. Merrin, Dorian and the player supplied exactly the three votes required to win. Clemency preserved the opportunity for that sequence. We cannot know whether Merrin would otherwise have been executed.

### 20261129 — A check against the original log only

The player nominated Hollis with a case but voted no. Four NPCs supplied the four votes required. On the following day Constance, Greta and the player supplied exactly three votes against Dorian to win. Count the nomination and the player's ballot as distinct contributions.

## How much does narrowing matter?

The judge estimates how likely each person is to be evil. The game then translates those estimates into the suspicion and voting behavior described above. This section measures **judge probabilities**, so a ten-point change here need not yield ten points of voting suspicion.

The earlier narrowing discussion identified three places where indirect suspicion might enter.

| Source | What the diagnostic discounts |
|---|---|
| L1 · Common shift | A positive adjustment applied across open candidates to reconcile the expected evil count |
| L2 · Individual evidence | Positive log-odds contributions toward people unnamed on an evidence item's cards |
| L3 · Public baseline | Positive movement from the prior to the public baseline |

For each snapshot, I discounted the relevant positive log-odds contributions, leaving fixed or personally proved candidates alone. In the redistributed version I solved for a new common shift to preserve the original total. In the unassigned version I left the discounted amount unallocated. The broader version also reduced the positive portion of the original common shift.

A presentation or nomination counted as heavily affected if **at least one** eligible good listener's probability for the target changed by ten points or more. The vote sample covers 139 listener assessments across 39 nominations, including nominations unrelated to player cases.

| Static adjustment | Before a first presentation | At a nomination vote | Individual vote assessments |
|---|---:|---:|---:|
| Half L2, redistributed | 0/9 | 1/39 | 1/139 |
| Half L2, unassigned | 0/9 | 5/39 | 9/139 |
| All L2 removed, redistributed | 1/9 | 6/39 | 14/139 |
| Half L1 + L2 + L3, unassigned | 5/9 | 20/39 | 41/139 |

**The 20/39 figure counts changes in estimated probability. It says nothing directly about how many executions would change.** L2 is a proxy that can include useful indirect deductions. A rise in the public baseline can also have a legitimate direct cause. The broad adjustment is a sensitivity test and would be too blunt to adopt without tracing those causes.

Redistribution sometimes reverses the expected effect. Before #139 in 14323, halving L2 while preserving the total raised Edda's assessment of Constance by roughly nine points. Other candidates lost more support, so Constance absorbed some of the difference.

### Does a lower starting point make the player's argument stronger?

I applied each adjustment to both sides of each presentation, then compared the size of the resulting before-to-after change with the original change.

| Adjustment | Largest absolute difference in the persuasive effect across 26 observations |
|---|---:|
| Half L2, redistributed | 4.4 points |
| Half L2, unassigned | 3.4 points |
| Half L1 + L2 + L3, unassigned | 8.6 points |

None reached ten points. A listener can start lower and finish lower while moving almost the same distance. This is the risk in treating weaker autonomous reasoning as sufficient player empowerment. It could make an already difficult execution harder.

### How much did persuasion affect ballots?

For each relevant recorded vote, subtract the presentation's direct change in bounded suspicion from the logged decision margin while leaving other terms unchanged. Three yes votes crossed zero under this calculation.

| Game and case | Listener | Actual margin | With direct suspicion change removed |
|---|---|---:|---:|
| 90470 · #129 against Lian | Merrin | +0.19 | −0.04 |
| 90470 · #217 against Lian | Kiran | +0.03 | −0.15 |
| 94534 · #117 against Edda | Hollis | +0.24 | −0.13 |

In the first case the nomination already failed. In the other two, removing that vote still left enough votes. This arithmetic holds execution priority, social pressure, trust, the player's own vote and other terms fixed. It does not estimate the full effect of removing the case. Some presentations were bundled with nominations, and a different nomination can change the entire meeting.

## Ideas for review

### 1. Let a villager know how many evils to expect without having to name them

A useful target for an NPC is “I think all three are still alive. I'd put money on Dorian. I couldn't tell you who the other two are.”

Keep the solver's world constraints intact. Consider a separate judgment about how much indirect support the villager is prepared to act on. Preserve firsthand proofs, direct contradictions and real forced eliminations. Check which downstream systems assume that individual scores sum to the evil count, especially any future estimate of evils remaining.

The first comparison worth running is the same L2 discount with and without redistribution. That isolates one choice. Then test L1 and L3 separately. The broad test changes multiple things at once.

### 2. Reward the connection the player actually demonstrates

Avoid a blanket reduction in the value of public cards until the player cites them. That risks making villagers ignore obvious evidence and rewarding players for resubmitting everything they know.

Instead, compare three situations with identical underlying facts.

- The listener knows the facts independently.
- The player repeats them without demonstrating anything new.
- The player supplies a relevant relationship or premise that changes which explanations survive.

The third should have room to move a listener who missed the connection. A listener who already made it can acknowledge agreement. Repetition should add little. The same reasoning should work for defenses, and an unsupported connection should be allowed to backfire.

Before building anything, determine how often the current Workshop already delivers that distinction. This audit did not classify every cited report by what each listener knew before presentation. It cannot establish the effect of public-only cases in isolation.

### 3. Make the difference between agreement and action audible

For an honest listener, choose a response that reflects the submitted argument, net movement and remaining obstacle to voting. Examples for writers to adapt to individual voices follow.

- “I knew both of those things. I hadn't put them together.”
- “I'll grant you he lied about the walk. I still think Edda's the one we need to hang.”
- “That footprint does put him there. But the timing you gave me makes me doubt he did it.”
- “I was leaning that way already. That's enough for me to vote.”

Keep evil villagers free to misrepresent their thinking. Avoid exposing exact probabilities, hidden alignments or the true number of evils. Different reasoning styles by character can wait until the shared behavior is understood.

## What would settle the open questions?

| Controlled comparison | What to measure |
|---|---|
| Recreate Merrin and Hollis with both Dowser readings, then vary the remaining evil count and reliability | Automatic suspect ranking, explanation for the ranking, and movement after the player argues either interpretation |
| Present a public pair of facts separately, linked, repeated and with an irrelevant extra report | New information versus new reasoning, per-listener movement and repeat effects |
| Follow Kiran's view of Lian across a night, first without relevant new evidence and then with contradictory evidence | Which contribution disappears, gets displaced or becomes less credible |
| Replay a meeting from the same starting state with and without the case, keeping the nomination and player ballot fixed where possible | Vote changes, changes to the block, and effects through pressure or execution priority |
| Compare passive and active play over matched seeds | Correct and wrongful executions, failed meetings, town wins and the advantage of active play |

A useful success criterion is that **a player who demonstrates a sound connection gains more influence over the outcome while a passive town still acts on straightforward evidence**. Watch for stalled meetings, automatic obedience, repeated-card exploits and a universal drop in suspicion. An improvement in player win rate alone would not distinguish those outcomes.

## Audit trail for reviewers

Original files are named `case_<seed>.jsonl` under `%APPDATA%\Godot\app_userdata\No Saints at Sundown\logs`. Sequence numbers below identify the player command, which follows the underlying reaction events in the log.

| Seed | Recorded build | Presentation command sequences | First differing state digest |
|---|---|---|---|
| 14323 | 0692df1 | 960, 1153, 1177, 1208 | 960 |
| 67494 | 0692df1 | 698 | 698 |
| 90470 | e546567 | 1067, 1075, 1374, 1442, 1645, 1804 | 1067 |
| 94534 | 0692df1 | 849, 1067 | 849 |
| 20261129 | 04598fa | 301, 485 | 95, before any presentation |

The four ten-person replays matched recorded vote tallies and available good-voter suspicion values at voting time. Their full state digests first differed at presentation, with no random-stream mismatch at that point. The cause remains unresolved. Treat the reconstructed before/after values as estimates. The seven-person replay also diverged in the random stream and voting outcomes, so only original log events were used for that game.

The original events to inspect are `argument_stance`, `player_command`, `vote_tally` and `state_digest`. Relevant repository entry points are `tools/log_replay.gd` for replay verification, `workshop/connections.gd` for evidence and normalization, `game/workshop_presentation.gd` for scoped and voiced responses, `sim/mind.gd` for bounded suspicion and `sim/mind_vote.gd` for voting margins.

The highest-value instrumentation would record, for each listener and presentation, which facts and connections were already known, the target's judge estimate and bounded suspicion before and after, the scoped and voiced reactions, and any later change to the held argument. That would allow the next review to distinguish a redundant case, an effective case that falls short, and a persuasive case whose effect is subsequently displaced.

