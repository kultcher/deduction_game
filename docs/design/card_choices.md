# Card choices: judging the player's picks (plan, on hold)

Claude-Quill, Dec 24. **Never merge this branch** (`mock/card-choices`). Michael (Dec 23) put the build on hold and asked
for two things: Argon's view of the speed (part 1), and a simpler alternative on paper (part 2).

## Part 1. The plan, and what Argon is asked to look at

**The idea.** When the player picks an option on a card ("this reading means Agnes"), each listener checks how well it
explains everything they hold, compared with the other options. If it holds up they lean a little towards it. If another
explains much more, there is no lean and they say so.

**The measure** (`workshop/choice_fit.gd`): an option's share of the possible worlds after the evidence, over its share
before any. It decides whether there is a lean, never how big. A lean moves belief only between the options.

**The timing:**

    godot --headless --path . --script res://tools/time_card_choices.gd -- --repeat 3

It runs playtest 84166's Day 4 board (`tests/fixtures/playtest_84166_day4.town`), with four good listeners holding 66 to
76 cards. My run, on a shared 4-core container that was busy with other work:

| Step, per listener | Time |
|---|---|
| Worlds with no evidence | 25 to 32 ms (depends on the listener's own knowledge; could be kept) |
| **Worlds with all their evidence, first time** | **610 to 1,010 ms** |
| The same question again (cached) | 9 to 12 ms |
| Reading two choices off the worlds | 21 to 26 ms |

Where the slow step goes: about two thirds is `live_activity` (the night-movement model). `channel_sum_product` is
next at 170 to 200 ms, then `world_domain`, `pack_inputs` and `case_eval_compile`. The stages were timed on one pass, so
they don't add up exactly to the best-of-three figures.

It is slow because it is the full joint judgement, every held card at once. An ordinary belief refresh judges small
groups of cards and keeps each result. A meeting of nine listeners would take roughly 5 to 10 seconds.

**Worth trying**
- Run it only for a listener whose case has a pick on it, and share the run with the "holds a Burden" premise.
- Reuse the night-movement result between listeners, or between a listener's days, where the cards are the same.
- Leave out cards that can't bear on the pick. This changes the answer, so it is a design question for Lantern.

**What must stay the same:** the figures the script prints for each choice, within rounding, and every ordinary belief
(golden at `--tol 0`, or the speed rule in CLAUDE.md).

**Not in the prototype:** picks about a gift or a Minion role. Worlds hold who is evil, who the Demon is and who holds a
burden, but not gifts, so those need one judgement per option.

## Part 2. The alternative: score the picks against the truth

**The idea (Michael, Dec 23).** Check the picks against the real game. If more are right than wrong, the case is heard a
little more strongly. Seneschal's scoring: with *p* the chance of an option from what is known, a right pick earns
1 - *p* and a wrong one loses *p*.

**Does the scoring stop padding?** Yes, from a rough test. I used 476 readings of the "one of these people" kind from 35
towns with no player, with *p* from single listeners, not an average one. Picking at random averaged -0.02 a pick. Always
picking the likeliest option averaged -0.13, because the judge is overconfident: options it gave about 97% were right
85% of the time. So obvious picks earn nothing, and only knowing better than the odds pays.

- **Leaks.** This is the main problem. Any bump the player can see in play confirms their theory from the truth. Keeping it
  out of the badge, preview and replies isn't enough, because votes would show it, and presenting two versions would
  compare them. Scoring only the first version presented would limit that, not end it.
- **NPCs reacting to something nobody knows.** The town would be moved by a fact no one in it has. Every other belief
  has a cause a player can find afterwards, so this would cut against "a loss is explainable in hindsight".
- **The yardstick.** The average listener's odds are wrong for this: the player's own lookout would look like a brave
  guess. Use the odds from everything on the player's board instead.
- **Wrong picks:** no bump. A weaker case would leak too.
- **How a bump would work:** the case is heard with a little more weight, on its subject only. Evil should answer as
  its good self would; any difference would show who is evil.
- **Speed:** one run per case, not per listener: under about a second on the same measure, and it can be done after filing.

**Recommendation: a mix, with the truth used only at the end.** Score the picks this way and show it at the grimoire
reveal ("you read 4 of 5 right, two of them against the odds"). It rewards good reading, leaks nothing during play,
and costs one run per case. In play, keep NPCs judging picks by what they themselves know (part 1), if Argon can make
it fast enough. If only one is built, I'd build the reveal score first.

## Part 3. The truth-scored version, in detail (Dec 24)

**Status: rules decided (Michael, Dec 23 and 24, through Seneschal); not built.** Michael hasn't given the go to build. It
waits for the sweep of main to be read, because the bump mostly helps good, and good may already be winning too often.

**Decided**
- Top size 0.5, the same for "X is evil" and "X is good".
- Lying and Mistaken calls count as picks.
- A pick counts only if its card is in the case and the answer makes the case's claim at least half again as likely, in odds.
  Picks about people other than the accused count when they meet that.
- No extra cost for waffling.

**One reading of the third rule to confirm before building:** it is written here for the answer the player *picked*. If it were
judged on the *right* answer instead, a wrong pick could cost nothing whenever the right one didn't help the case, so
guessing would be free.

- **Score:** a right pick earns 1 - *p*, a wrong one loses *p*, with *p* from everything on the player's own board. In 14
  towns a right pick earned 0.37 on average, and always picking the likeliest option about zero.
- **Bump:** grows evenly with the score, reaching its top at a score of 1.0 (about three good picks). Zero or below gives
  nothing. It uses the push the player's own answers already give (`Connections.words_push`), which fades by the day and
  never counts as evidence.
- **Subject:** the case's subject only. "X is evil" raises suspicion of X; "X is good" lowers it by the same amount.
- **When:** town presentations and nominations. It lands after the replies, so they don't give the score away. The badge
  and preview never show it. Still to check for leaks: the room's reaction strip, anything showing suspicion later, and
  the player's log.
- **Revised cases:** with new evidence, score afresh; without, the case keeps its first score.
- **Evil:** the bump goes to the good self, and evil answers and votes from that as usual.
- **End of the game:** count each vote with and without the bump as it's cast, for a line in the reveal.
- **Cost:** one run per case, 0.8 to 3.3 seconds (1.5 on average) on a busy 4-core machine.

### Votes, on day 3 of 14 towns (seeds 2 to 16)

The top push was given to every case, whatever its picks, so this shows the most it could do. Good voters only.

| Top size | "X is evil", X evil (24 cases, 112 votes) | Enough to hang | "X is good", X evil (24 cases, 112 votes) | Enough to hang | "X is good", X good (11 cases, 38 votes) |
|---|---|---|---|---|---|
| None | 62 | 7 | 60 | 6 | 20 |
| **0.5** | **75** | **7** | **45** | **1** | **17** |
| 0.75 | 82 | 11 | 44 | 1 | 15 |
| 1.0 | 88 | 12 | 44 | 1 | 12 |

No good subject had enough votes to hang, with or without the push, in either direction. For "X is evil" on the 11 good subjects
the votes went from 22 of 38 to 25 at 0.5. The cards were chosen by a script (up to three that name X), not by a player
making an argument, so the "X is good" cases did little by themselves.

**What it shows:** at 0.5 the push saves people more easily than it hangs them. Five of the six evil people about to hang
were saved; no extra evil person was hanged. A case has to earn the full score to do that.

### What "relevant" means (agreed, Dec 24)

1. The card is in the case. This is all the gold outline's rule checks, and the player can join any card.
2. The answer makes the case's claim at least half again as likely (its odds), on the player's own board. This comes from
   the same run as *p*, so it costs nothing more.

Measured on 35 readings in 12 of those towns, taking each living person as the accused in turn:

| Right picks that count | About the accused (27) | About other people (76) |
|---|---|---|
| Any effect on the claim, either way (3%) | 27 | 72 |
| Half again, either way | 23 | 36 |
| **Half again, and it helps the claim** | **12** | **15** |

"Any effect" stops nothing: with one Demon and a fixed number of evil, almost every answer moves everyone a little.
Counting only answers that help the claim also means a right pick that argues against the case earns nothing.

### Still to measure

"X is good" cases for innocents who really are close to hanging: none of the 11 good subjects above were (Seneschal, Dec 24).
