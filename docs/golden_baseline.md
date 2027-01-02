# Golden behaviour baseline

A recorded run of the game to diff against during a port (the C# migration) or any
refactor that should not change behaviour. If the candidate matches the baseline,
nothing drifted; if not, the diff names the first refresh or command where the two
runs part ways.

## What is recorded

`tools/golden_capture.gd` plays fixed seeds with a passive player (decline, bye,
wait, vote no, sleep) to the start of Day 4 and writes one
JSON line per:

- **refresh**: every shared belief refresh (after phase) for every mind, covers
  included: suspicion, outside layer, requested/applied joint effects, circumstantial
  effects, `source_doubt`, owned entries, issues, resentments, `npc_trust`, trust.
- **step**: every command, with the reply text, the world RNG state, day/phase/state,
  public log, executions, meeting, board, and the full traced state
  (`DevLog.TRACE_FIELDS`) of every NPC and cover, plus each cover's RNG state.
- **meta / end**: seed, size, day reached, refresh count, fallbacks, executions.

Default seeds: 900 and 42 (7 NPCs), 54875, 692 and 98933 (10 NPCs). RNG states are
strings (they are 64-bit); doubles are written at full precision.

## Finding a capture

The checkout keeps only the five logs named by the current baseline directory
in `.github/workflows/ci.yml`. Earlier entries below describe historical captures.
To recover an old directory, find its last deletion and extract the preceding
version into a scratch directory outside the checkout. For example, from the repo root
in Bash, using a new directory named `../golden-history`:

```bash
path=tools/golden/baseline_3bd51ea
removed=$(git log -1 --diff-filter=D --format=%H -- "$path")
mkdir ../golden-history && git archive "$removed^" "$path" | tar -x -C ../golden-history
```

## Historical migration baselines

`tools/golden/baseline_3bd51ea/` holds the capture from main at `3bd51ea` (purge 2b
plus the dialogue pass, Nov 2), gzipped. It was recorded twice in parallel and the two
captures were identical at zero tolerance, so the game is deterministic under capture.

### Post-purge baseline (the C# oracle)

`tools/golden/baseline_82faa5b/` is the capture from `claude/purge-2c-3` at `82faa5b`:
legacy purge 2c and 3 plus the tuning literal hoist, Nov 2. This was the reference
the C# migration used (`--tol 0`). Recorded twice in parallel, identical.

Against `baseline_3bd51ea` (with `--ignore engine,discounted,honesty,effects,applied,eff,enabled`,
the fields the purge retired) seeds 42, 54875 and 900 are identical; 692 and 98933 differ
only by two intended 2c fixes:

- 98933: the Revenant curse's "+0.15 to every yes-voter" ledger entry was never owned
  by the shared model, so the legacy path pushed five outside values to 0.245. 2c
  stops generating legacy effects, so the outside layer stays flat at 0.1.
- 692: role beliefs were derived from the previous refresh's source doubt. Greta kept
  believing Constance's Clerk claim after catching her lying; now she doesn't.

**Re-baselining** (CLAUDE.md's rule): capture twice, identical; commit the capture as
`tools/golden/baseline_<sha7>/`; set `BASELINE` in `ci.yml`; update "Current baseline" below; and
delete the baseline folder the new one replaces, in the same PR (Michael, Dec 7).
A speed-only PR doesn't have to be identical at `--tol 0`, so long as nobody's reasoning changes
(Michael, Jan 1; replaces Dec 20). The full rule is in CLAUDE.md under "Performance belongs to
Argon". It then re-baselines like any other change, and its entry below says what moved.

### Current baseline (Jan 2, a Medium says which night): `baseline_931efe4`

`tools/golden/baseline_931efe4/` is a local Linux capture of `claude/quill-11604` at `931efe4` (main `5a889716f` merged in), captured twice and identical. Only words move: a Medium now says when the dead person's reading was from (playtest 11604). Nobody's suspicion, vote or fate changes, and no town has a Medium told something the town had heard.
- **900 (7 NPCs):** on day 3 Odette says "on the first night, they learned that at least one of these two statements..." of Lian's reading.
- **692 (10 NPCs):** Greta's own reading, of Nisha's, says "on the first night". Nobody hears it.
- **42, 54875 and 98933** are identical.

### Previous baseline (Jan 2, the Diviner is the Dowser): `baseline_8425519` (replaced Jan 2)

`tools/golden/baseline_8425519/` is a local Linux capture of `claude/quill-dowser-swap` at `8425519` (the two voting changes below merged in), captured twice and identical. Captured twice again with #1803 and #1808 merged in, it's the same. The Dowser now says whether a Minion was in its crowd, where the old one counted the evil there, and it usually comes out later (#1771).
It moves the four towns with a Dowser claimed or dealt; 692 (10 NPCs) has none and is identical.
- **42 (7 NPCs):** Nisha, the Dowser, comes out on day 1, not day 2, with "a Minion among Isobel and Finnegan", which is right. Finnegan, who is good, hangs on day 2, not day 3, and Kiran, good too, on day 3. Poisoned that day, Nisha senses no Minion in a crowd with Isobel, the Poisoner. Still running at day 4.
- **54875 (10 NPCs):** Desmond, the Dowser, says "no Minion" and then "a Minion" where they counted 0 and 2. They no longer have 2 evil to cite against Jory, the Demon. Isobel, the Changeling, hangs on day 2 by the same votes. The Demon's last kill is Odette, not Greta. Still running at day 4.
- **900 (7 NPCs):** Greta, the Dowser, used to come out on day 1 with 2 evil among four, two of them the Demon and the Changeling. Now they keep a right "a Minion" and a right "no Minion" to themselves, and the Demon kills them before day 3. Kiran, the Changeling, hangs on day 3, not day 2, and Constance, the Demon, isn't
  hanged: still running at day 4, where good won on day 3.
- **98933 (10 NPCs):** Agnes, the Poisoner, bluffs the Dowser, and claims it before the town on day 2, not day 1. They say "a Minion" each day, always of a crowd without one. Isobel, who is good and in the first of those crowds, hangs on day 2, where nobody did. Edda, the Demon, still hangs on day 3, and good still wins.

### Earlier baseline (Jan 2, two voting changes together): `baseline_341fd17` (replaced Jan 2)

`tools/golden/baseline_341fd17/` is a local Linux capture of `claude/beadle-evil-votes` at `341fd17` (#1809's head `a195d07e5` and #1810 merged in), captured twice and identical. Captured again with #1810's last fix, it's the same. It covers two PRs, which Michael agreed to merge together (Jan 1).
- **Evil's votes no longer give it away for a doomed Minion (#1802),** captured alone against `baseline_ed29c19`: moves 54875 only.
  - **54875 (10 NPCs):** on day 2 Isobel, the Changeling, hangs, as before. Jory, the Demon, used to stay quiet and cast the only other no. Now they speak against Isobel and vote yes, so it's 8 votes, not 7. On day 3 Constance nominates Agnes, not Jory. Agnes and Jory then tie
    at 4, so nobody hangs, where Jory did and good won. Still running at day 4.
- **People who'd rather hang someone else drop out once a vote has enough (#1810),** captured on top of it: each vote now records who dropped out and who filled in, so all five towns differ. Nobody drops out in them, and no vote, hanging or death changes.
  - **54875:** Greta explains a yes on Agnes in the new line, and **98933 (10 NPCs):** Isobel explains a yes on Edda in it.
  - **692 (10 NPCs), 42 and 900 (7 NPCs):** nothing else.

### Earlier baseline (Jan 1, three changes together): `baseline_ed29c19` (replaced Jan 2)

`tools/golden/baseline_ed29c19/` is a local Linux capture of `claude/case-push-against-accused` at `ed29c19`, captured twice and identical. Captured twice again with main at `7a23a9efd` and the last test fixes merged in, it's the same. It covers five PRs, which Michael agreed to merge together
(Jan 1). #1788 and #1784 moved what the two entries below say (`baseline_e0f9a04`, then `baseline_c87b87f`; neither was ever main's). The other three were each captured alone against `baseline_c87b87f`, and change nobody's vote, hanging or death.
- **A case's own push never counts against the person it accuses (#1795):** moves all five towns.
  - **900 (7 NPCs):** suspicion moves by up to 9.8 points. On day 3 Jory also backs Odette against Constance, and Isobel gives their reason for nominating in one line, not two.
  - **98933 (10 NPCs):** by up to 6.1 points. On day 3 Howell speaks against Edda, where Bartholomew did, and speaks up for Agnes, where nobody did.
  - **692, 54875 (10 NPCs) and 42 (7 NPCs):** by up to 2.3, 1.7 and 1.0 points. Every word is the same.
- **An excuse has to fit the night (#1790):** 900 only. Odette, the Medium, no longer says "If I was out after dark, it is because I'm the Medium" of the first night, when nobody was dead. Three listeners hold one fewer thing.
- **A Veteran who survives an attack always tells (#1789):** moves none.

### Earlier baseline (Jan 1, a badge strengthens only what tells against the accused): `baseline_c87b87f` (replaced Jan 1)

`tools/golden/baseline_c87b87f/` is a local Linux capture of `claude/badge-against-accused` at `c87b87f` (#1788 at `5b92e9495` and #1781 merged in), captured twice and identical. A case's badge no longer strengthens what speaks for the person it accuses (Michael, Jan 1).
- **98933 (10 NPCs) and 900 (7 NPCs):** suspicion moves by up to 6.2 and 5.2 points, from NPC nominations. Every word, vote and death is the same.
- **42 (7 NPCs) and 54875 (10 NPCs):** suspicion moves by up to 0.3 points. Every word, vote and death is the same.
- **692 (10 NPCs):** identical to `baseline_e0f9a04`.

### Earlier baseline (Jan 1, a kept Burden fact or rumour): `baseline_e0f9a04` (replaced Jan 1)

`tools/golden/baseline_e0f9a04/` is a local Linux capture of `claude/beadle-burden-timing` at `e0f9a04` (#1781's head `5aeed2980` merged in), captured twice and identical. A Gainsayer's Burden fact and a Rumormonger's reading come out at about Day 3, or as soon as they'd contradict or support something the town has heard (Michael, Dec 31 and Jan 1). Good wins three of the five by the end of day 3, where it won none; five games are too few to say more.
- **900 (7 NPCs):** nominations start on day 1. Kiran, the Changeling, hangs on day 2 with 4 votes, where it was day 3 with 3, and Constance, the Demon, on day 3 with 3, so good wins.
- **54875 (10 NPCs):** Isobel, the Changeling, hangs on day 2 with 7 votes, as before. On day 3 Constance, the Rumormonger, nominates Jory, the Demon, who hangs with 4, so good wins. It was still running at day 4.
- **98933 (10 NPCs):** nobody hangs on day 2, where Agnes, the Poisoner, did. On day 3 Edda, the Demon, hangs with 5 votes, where Desmond, the Changeling, did, so good wins. Nisha dies on the first night and Lian on the second, where it was Lian and then Bartholomew.
- **692 (10 NPCs):** Merritt hangs on day 1 with 9 votes, as before. Nobody hangs on day 3, where Constance, the Poisoner, did. Still running at day 4 in both.
- **42 (7 NPCs):** identical to `baseline_0574e1b`.

### Earlier baseline (Jan 1, the Sexton saves its bell): `baseline_0574e1b` (replaced Jan 1)

`tools/golden/baseline_0574e1b/` is a local Linux capture of `claude/verger-sexton` at `0574e1b` (main at `0bf1b68b7` and #1769 merged in), captured twice and identical. A clever Sexton waits for a night that matters, evil's fake toll explains a walk or covers a poisoned reading, and the town doubts a silent Sexton later (Michael, Dec 31 and Jan 1).
- **98933 (10 NPCs):** Lian, the Sexton, no longer rings on the first night, and the Demon kills them that night, where it killed Bartholomew. On day 2 Agnes, the Poisoner, hangs with 5 votes, where Isobel, who is good, did. On day 3 Desmond, the Changeling, hangs with 4, where Edda, the Demon, did and good won. Still running at day 4.
- **692 (10 NPCs):** small changes in what people believe at the start of day 4. Every word, vote and death is the same.
- **42, 900 (7 NPCs) and 54875 (10 NPCs):** identical to `baseline_1570ded`.

### Earlier baseline (Jan 1, when each gift comes out): `baseline_1570ded` (replaced Jan 1)

`tools/golden/baseline_1570ded/` is a local Linux capture of `claude/beadle-reveal-timing` at `1570ded` (main at `1d6da5c6` merged in), captured twice and identical. Each gift now has its usual day for coming out before the town, and people need to tell somebody by then (Michael, Dec 29 to 31). That changes whom people talk to from day 1, so all five games go their own way from there.
- **42 (7 NPCs):** two claim on day 1, where three did, and four by day 3, where six had. On day 3 Finnegan, who is good, hangs with 4 votes, where Merritt, the Demon, hanged with 3 and good won. Desmond, Kiran and Agnes die in the night, where Agnes and Nisha did. Still running at day 4.
- **900 (7 NPCs):** Jory's Clerk comes out on day 2, where it was day 1, and Isobel's Surveyor on day 1, where it was day 2. On day 3 Kiran, the Changeling, hangs with 3 votes, where Constance, the Demon, did and good won. Still running at day 4.
- **54875 (10 NPCs):** one claims on day 1, where six did. Isobel, the Changeling, hangs on day 2 with the same 7 votes. On day 3 Jory, the Demon, and Agnes, the Revenant, tie at 4 and nobody hangs, where Agnes hanged with 5. Still running at day 4 in both.
- **692 (10 NPCs):** the same people claim on the same days, but for Howell, the Demon, who no longer claims on day 3. Merritt hangs on day 1 with 9 votes and Constance, the Poisoner, on day 3 with 4, as before, though others nominate. The same people die, and it's still running at day 4 in both.
- **98933 (10 NPCs):** on day 2 Isobel, who is good, hangs with 5 votes, and on day 3 Edda, the Demon, with 5, so good wins. Nobody hanged before, and it was still running at day 4.

### Earlier baseline (Jan 1, evil's Psychologist): `baseline_817eaa9` (replaced Jan 1)

`tools/golden/baseline_817eaa9/` is a local Linux capture of `claude/verger-psychologist-bluff` at `817eaa9` (main at `375ed72d` merged in), captured twice and identical. Evil's fake Psychologist gives up a teammate already lost, sets its scapegoat's words beside those of whoever the town talks against least, and seldom swears nobody lied (Michael, Dec 30 and 31).
- **42 (7 NPCs):** on day 1 Isobel, the Poisoner, still casts doubt on Finnegan's Surveyor reading, but beside Kiran's words where it was Finnegan's own. Day 2 then goes another way: Merritt, the Demon, is nominated and gets 3 votes, and nobody hangs, where Finnegan, who is good, hanged with 4. On day 3 Merritt hangs with 3 votes of 5 and good wins. The earlier game was still running at day 4. Agnes and Nisha die in the night in both.
- **54875 (10 NPCs):** evil's Psychologist says the same as before, but picks it with different random draws, so people meet elsewhere on day 2. Isobel hangs with the same 7 votes, nominated by Odette where it was Constance, and Agnes with the same 5, nominated by Greta where it was Howell. On night 3 the Demon kills Greta, where it killed Edda. Still running at day 4 in both.
- **692, 900 and 98933:** identical to `baseline_d35c3af`.

### Earlier baseline (Jan 1, what a Medium learns of the dead): `baseline_d35c3af` (replaced Jan 1)

`tools/golden/baseline_d35c3af/` is a local Linux capture of `claude/quill-medium-gift` at `d35c3af` (main at `ad6423706` merged in), captured twice and identical. A working Medium with nothing better to learn learns the dead person's real gift, or a Burden they never told, and evil's made-up message can say the same (Michael, Dec 29 to 31).
- **54875 (10 NPCs):** on night 2 Howell's Medium learns that Desmond was Unrequited and loved Isobel, where it learned nothing new, and tells the town on day 3. Howell then nominates Agnes, the Revenant, where it was Greta, and Agnes hangs with 5 votes, where nobody hanged that day. Their curse turns one of those who voted for it, and the Demon kills Edda that night, where it killed Lian. Still running at day 4 in both.
- **42, 692, 900 and 98933:** identical to `baseline_c8805d6`.

### Earlier baseline (Jan 1, a Medium's claim is kept): `baseline_c8805d6` (replaced Jan 1)

`tools/golden/baseline_c8805d6/` is a local Linux capture of `claude/medium-claim-kept` at `c8805d6` (main at `591b1dc7` and #1776 merged in), captured twice and identical. Someone told a reading keeps the gift claim they'd heard beside it, where the reading used to take its place (playtest 54238). That starts before day 1, since friends may already know both, so 54875 and 98933 differ from the first record.
- **54875 (10 NPCs):** suspicion moves by under 2 points up to day 2, when Howell now speaks up for Edda's reading against Isobel, who hangs with the same 7 votes. The Demon then kills Odette where it killed Lian, and Day 3's nominations differ with it: nobody hangs in either. Lian dies on night 3, where Howell did. Still running at day 4.
- **98933 (10 NPCs):** on day 3 Bartholomew owns that Isobel had told them of the Surveyor, in place of a line of Merritt's, and the nomination of Isobel fails with 3 votes, where it failed with 2. Suspicion moves by under 3 points before that. The same people die, and it's still running at day 4.
- **42 (7 NPCs) and 692 (10 NPCs):** suspicion moves by up to 1.3 points. Every word, vote and death is the same.
- **900 (7 NPCs):** identical to `baseline_d70ce26`.

### Earlier baseline (Jan 1, the Psychologist's pair): `baseline_d70ce26` (replaced Jan 1)

`tools/golden/baseline_d70ce26/` is a local Linux capture of `claude/quill-psychologist-pairs` at `d70ce26` (main at `f7b82bc5` merged in), captured twice and identical. The Storyteller chooses what goes beside the false statement in a working Psychologist's pair, and with one statement heard there's no reading (Michael, Dec 30).
- **98933 (10 NPCs):** on night 2 Merritt's Psychologist names the same two statements, the other way round. Picking them uses the Storyteller's own draws, so the town's later draws differ, and day 3 goes its own way: Desmond, Lian, Merritt and Agnes nominate, where Agnes, Lian, Isobel and Odette did. Every nomination still fails. On night 3 Merritt's pair is Odette's Clerk reading and Agnes's Dowser reading, where it was Agnes's and a sighting by Desmond. The Demon kills the same people, and it's still running at day 4 in both.
- **42, 54875, 692 and 900:** identical to `baseline_3b0d6ea`.

### Earlier baseline (Jan 1, new lines for Kiran and Finnegan): `baseline_3b0d6ea` (replaced Jan 1)

`tools/golden/baseline_3b0d6ea/` is a local Linux capture of `claude/voice-pass-2` at `3b0d6ea` (main at `94625b8` merged in), captured twice and identical. Words only: 34 lines of Kiran's and 13 of Finnegan's (Michael, Dec 29 and 31).
- **900 (7 NPCs):** on day 3 Kiran nominates Jory and sums up the case in a new line. That one reply is the only difference in the file: every belief, vote and hanging is the same. Good wins on day 3 in both.
- **42, 54875, 692 and 98933:** identical to `baseline_9ee504b`.

### Earlier baseline (Dec 31, a faint reason isn't given as the real one): `baseline_9ee504b` (replaced Jan 1)

`tools/golden/baseline_9ee504b/` is a local Linux capture of `claude/strongest-reason-first` at `9ee504b` (main with #1714 merged in), captured twice and identical. When the best clue someone can name did less than a fifth of their suspicion, they say it's the reports considered together first, and the clue after it (Michael, Dec 30; playtest 80217, note 7).
- **900 (7 NPCs):** on day 2 Isobel gives the general line before their own reading. That brings other clues back to the town's mind, so suspicion moves by up to 8 points. Every vote and hanging is the same. Good wins on day 3 in both.
- **42, 54875, 692 and 98933:** identical to `baseline_bb5b83a`.

### Earlier baseline (Dec 30, five fixes from playtest 97629): `baseline_bb5b83a` (replaced Dec 31)

`tools/golden/baseline_bb5b83a/` is a local Linux capture of `claude/beadle-97629-bugs` at `bb5b83a` (main at `d8d18257` and #1705 at `3f8f18c4` merged in), captured twice and identical. Evil doesn't claim a Burden that proof has ruled out, keeps to one story in private, and nobody speaks up for someone they've accused at the same meeting (Michael, Dec 29-30; playtest 97629).
- **98933 (10 NPCs):** on day 3 Odette votes yes on Isobel as well, so the nomination fails with 2 votes of 5, where it failed with 1. It starts with someone who had accused a neighbour no longer weighing whether to speak up for them. Still running at day 4.
- **54875 and 692 (10 NPCs):** from day 3's nominations one person's private random draw differs. Every accusation, nomination, vote and death is the same.
- **42 and 900:** identical to `baseline_8fd5235`.

### Earlier baseline (Dec 30, a case freshens only what tells against its target): `baseline_8fd5235` (replaced Dec 30)

`tools/golden/baseline_8fd5235/` is a local Linux capture of `claude/case-freshens-against` at `8fd5235` (main at `928ef87e` and #1682 at `a4899358` merged in), captured twice and identical. A case brings old clues back only for what they say against its own target (Michael, Dec 29 and 30). Every NPC now also keeps whom each clue was brought up against (`refresh_against`), so all five files change.
- **42 (7 NPCs):** on day 3 the nomination of Merritt fails with 2 votes of 5, where it failed with 1: Desmond now votes yes. Suspicion moves by up to 3 points. Still running at day 4.
- **900 (7 NPCs):** suspicion moves by up to 2.4 points. Every word, vote and hanging is the same. Good wins on day 3 in both.
- **54875 and 98933 (10 NPCs):** suspicion moves by up to 1 and 2 points. Every word, vote and hanging is the same. Both are still running at day 4.
- **692 (10 NPCs):** only the new record differs.

### Earlier baseline (Dec 30, the Storyteller picks what a Medium learns): `baseline_4976bce` (replaced Dec 30)

`tools/golden/baseline_4976bce/` is a local Linux capture of `claude/quill-medium-picks` at `4976bce` (main at `24e035a6` and #1706 merged in), captured twice and identical. The Storyteller picks whose hearth a Medium visits and what it learns there (Michael, Dec 29).
- **54875 (10 NPCs):** on night 3, Hollis's Medium learns that Lian was home on their last night, where it heard nothing new before. Nobody says, does, votes or suspects anything different. Still running at day 4.
- **42, 692, 900 and 98933:** identical to `baseline_7ea47e1`.

### Earlier baseline (Dec 30, evil's invented sightings): `baseline_7ea47e1` (replaced Dec 30)

`tools/golden/baseline_7ea47e1/` is a local Linux capture of `claude/beadle-invented-sightings` at `7ea47e1` (main at `43bbd3a2`, the Clerk's pair and #1693 merged in), captured twice and identical. Before telling a sighting it made up, evil asks whether anyone would believe it and what it costs (Michael, Dec 29).
- **54875 (10 NPCs):** on day 2 Agnes, the Revenant, keeps back a made-up sighting of Howell, who would know it for a lie, and tells Constance a bluffed reading instead. On day 3 Agnes and Howell tie at 4 votes each, so nobody is hanged, where every nomination had failed. On night 3 the Demon kills Howell, not Greta. Still running at day 4 in both.
- **42, 692, 900 and 98933:** identical to `baseline_1f099d4`.

### Earlier baseline (Dec 30, the Clerk's pair): `baseline_1f099d4` (replaced Dec 30)

`tools/golden/baseline_1f099d4/` is a local Linux capture of `claude/beadle-clerk-pair` at `1f099d4` (main at `6cf23cac` merged in), captured twice and identical. The Demon takes a Clerk's pair for a lead, and a careful Clerk tells the pair before the town (Michael, Dec 26 and 29).
- **900 (7 NPCs):** the Demon has heard Jory's reading, so on night 1 it kills Lian, the Psychologist, instead of Greta, the Dowser. Greta lives to tell the town a reading, and on day 3 Constance, the Demon, is hanged by 3 votes to 2, where Jory, the Clerk, was. Good wins on day 3, where it was still running at day 4.
- **98933 (10 NPCs):** Odette, a careful Clerk, keeps the reading from the town at first. Nobody dies on night 1, where Lian, the Sexton, did. On day 2 all three nominations fail 1 to 9, where Isobel, the good Surveyor, was hanged by 6 to 3; on day 3 nobody is hanged, where Agnes, the Poisoner, was by 4 to 3. The Demon kills Nisha on
  night 2 in both, and Lian on night 3 instead of Odette. Still running at day 4.
- **42, 54875 and 692:** identical to `baseline_7593997`.

### Earlier baseline (Dec 29, the Demon must be alive): `baseline_7593997` (replaced Dec 30)

`tools/golden/baseline_7593997/` is a local Linux capture of `claude/living-demon` at `7593997` (main at `6be72401` merged in; only a comment has changed since), captured twice and identical. Nobody takes a dead person for the living Demon (Michael, Dec 27 and 29), so suspicion moves from the dead to the living on all five seeds from the first death.
- **42 and 900 (7 NPCs):** every nomination, vote count and death is the same. Both still running at day 4.
- **54875 (10 NPCs):** same hanging and same deaths. On day 3 the nominations differ and come closer: Howell gets 3 votes to 4, and Jory, the Demon, 3 to 4. None passes in either. Still running at day 4.
- **692 (10 NPCs):** on day 3 Constance, the Poisoner, is hanged by 4 votes to 3, instead of Odette, the good Sexton, by 4 to 3. The Demon kills Greta and then Bartholomew, instead of Bartholomew and then Agnes. Still running at day 4.
- **98933 (10 NPCs):** on day 2 Isobel, the good Surveyor, is hanged by 6 votes to 3, where a tie hanged nobody, and the Demon kills Nisha that night, where it killed nobody. Agnes, the Poisoner, is hanged on day 3 in both. Still running at day 4.

### Earlier baseline (Dec 29, reasons that moved the speaker): `baseline_d8b9830` (replaced Dec 29)

`tools/golden/baseline_d8b9830/` is a local Linux capture of `claude/cite-what-moved` at `d8b9830` (main at `5035e3dc` merged in), captured twice and identical. People give the reasons that moved them most, and none that hardly did (Michael, Dec 29). What someone says is then heard by others, so words and suspicions change on all five seeds.
- **42 (7 NPCs):** on day 2 Finnegan says something else against Merritt, and Desmond's nomination of Isobel on day 3 gets 2 votes instead of 1. Same hanging and same deaths. Still running at day 4.
- **900 (7 NPCs):** Odette and Jory leave out a reading that hardly counted with them. Every nomination, vote count and death is the same. Still running at day 4.
- **54875 (10 NPCs):** different words from day 2, and different nominations on day 3, none of which passes in either. Same hanging and same deaths. Still running at day 4.
- **692 (10 NPCs):** on day 3 Odette and Constance tied at 4 votes and nobody was hanged. Constance, the Poisoner, now gets 3, so Odette, the good Sexton, is hanged. The Demon then kills Agnes instead of Greta. Still running at day 4.
- **98933 (10 NPCs):** on day 3 Agnes, the Poisoner, is hanged by 6 votes to 3, instead of Isobel, the good Surveyor, by 7 to 2. The Demon kills Odette instead of Merritt. Still running at day 4.

### Earlier baseline (Dec 29, what a broken Gravedigger says): `baseline_92666b8` (replaced Dec 29)

`tools/golden/baseline_92666b8/` is a local Linux capture of `claude/quill-gravedigger-broken` at `92666b8` (main at `767734c4` merged in), captured twice and identical. A broken Gravedigger's Minion is the one a reading has already tied to the dead person, and a good role it names makes them look like they lied for good reasons (Michael, Dec 28). It also holds a correction to #1646: asking whether a reading an evil Medium passed on was broken no longer counts the dead person's claim.
- **692 (10 NPCs):** Nisha's poisoned reading of Merritt says the Poisoner, as before. But an evil Archivist's reading had already tied Merritt to it, so there's only one Minion to pick, and every later roll of the dice shifts. Bartholomew, the Night Watch, sees someone else that night. Bartholomew is killed on night 2 and Greta on night 3, the other way round from before. Constance, the Poisoner, was hanged on day 3 and now isn't: nobody is. Still running at day 4.
- **900 (7 NPCs):** the correction alone, from day 3. Private suspicions move by less than 0.001. Nobody says, does or votes anything different.
- **42, 54875 and 98933:** identical to `baseline_4013025`.

### Earlier baseline (Dec 29, a surviving Veteran's report is never poisoned): `baseline_4013025` (replaced Dec 29)

Nobody takes a Veteran's word of the attack it lived through for a poisoned reading (Michael, Dec 29; playtest 90566). Captured twice on the branch merged with main at 6ea3463d5, and identical both times.

- **42, 54875, 692 and 900:** identical to the last baseline.
- **98933:** the first difference is on day 2, when Howell, a real Veteran, survives an attack. Private beliefs move by up to about 6 points after that. Everyone says, does and votes the same, and the outcome is the same: Isobel is hanged on day 3, and the game is still running at day 4.

### Earlier baseline (Dec 29, the Night Watch tells of one person): `baseline_bb678f6` (replaced Dec 29)

`tools/golden/baseline_bb678f6/` is a local Linux capture of `claude/quill-night-watch` at `bb678f6` (main at `1e0a9969` merged in; no game code has changed since), captured twice and identical. The Wakeman's rules replace the Night Watch: one person seen out on a block each night, or not, where it told of everyone who passed (Michael, Dec 28: "Make the switch").
- **692 (10 NPCs):** Bartholomew is the Night Watch. The same people hold the same gifts, but evil is dealt other bluffs, since the Night Watch now counts as a gift that keeps learning. So the game differs from the start. Merritt, the good Ill-Omened Veteran, is hanged on day 1, where nobody was. Constance, the Poisoner, is hanged on day 3 in both. Still running at day 4.
- **900 (7 NPCs):** Kiran, the Changeling, bluffs the Night Watch in both, with one name a night now. On day 3 Kiran gets Jory, the good Clerk, hanged. Before, Kiran was hanged that day. Still running at day 4.
- **42, 54875 and 98933:** identical to `baseline_1a5f37c`. No Night Watch is dealt, bluffed or told of in them.

### Earlier baseline (Dec 29, a lying Medium's account): `baseline_1a5f37c` (replaced Dec 29)

`tools/golden/baseline_1a5f37c/` is a local Linux capture of `claude/lying-medium` at `1a5f37c` (main at `2c423c37` merged in; no game code has changed since), captured twice and identical. Where a Medium is evil, the dead person's reading they pass on now says nothing about the town (Michael, Dec 28).
- **900 (7 NPCs):** changes from day 3, when Odette, an honest Medium, passes on that two of Isobel, Lian and Kiran are evil. People trust Odette less for it and suspect Kiran less. Kiran, who is evil, is still hanged that day, now nominated by Odette rather than Lian, and Constance votes no rather than yes. The same people are dead, and it's still running at day 4.
- **42, 692, 54875 and 98933:** identical to `baseline_5a8b316`.

### Earlier baseline (Dec 29, new lines for Desmond, Isobel and Odette): `baseline_5a8b316` (replaced Dec 29)

`tools/golden/baseline_5a8b316/` is a local Linux capture of `claude/voice-pass` at `5a8b316c` (main at `5a3b901d` merged in; no game code has changed since), captured twice and identical. It is `baseline_4083eb0` with Desmond's, Isobel's and Odette's spoken lines reworded (Michael, Dec 28 and 29). **Only the words change:** of 1,151 records, 8 differ, each only in a line Isobel says. Every belief, action, nomination, vote, hanging, kill and random draw is the same.
- **42 and 900 (7 NPCs):** 2 replies each. **54875 (10 NPCs):** 1. **98933 (10 NPCs):** 3.
- **692 (10 NPCs):** identical.

### Earlier baseline (Dec 29, a Veteran's night read by that night's Demon): `baseline_4083eb0` (replaced Dec 29)

`tools/golden/baseline_4083eb0/` is a local Linux capture of `claude/veteran-past` at `4083eb0` (main at `2d7b9a64` merged in; no game code has changed since), captured twice and identical. The block a Veteran's attacker came from is now checked against whoever was the Demon that night, not today's (Michael, Dec 28). **No play changes on any seed.**
- **98933 (10 NPCs):** after Isobel is hanged on day 3, people allow that the Demon who came for Howell, the Veteran, may have been Isobel. Their suspicion of Howell falls by up to 0.15, and suspicion of others moves by up to about 0.1. Every nomination, vote, hanging and kill is the same. Still running at day 4.
- **42, 692, 900 and 54875:** identical to `baseline_d984887`.

### Earlier baseline (Dec 28, the town remembers a Burden told before it): `baseline_d984887` (replaced Dec 29)

`tools/golden/baseline_d984887/` is a local Linux capture of `claude/beadle-burden-heard` at `d984887` (main at `8f415402`, and #1623's branch, merged in; no game code has changed since), captured twice and identical. It is `baseline_a5435f5` with everyone at a meeting keeping a Burden told there (Michael, Dec 27).
- **692 (10 NPCs):** on day 2 Merritt tells the town they're Ill-Omened, which is true, and now the town remembers it. From there the game goes another way. Agnes nominates Finnegan, the Scion, that day (3 votes, not enough). On day 3 Constance, the Poisoner, is hanged by 6 votes to 2, instead of Howell, the Demon, by 5 to 3. The Demon kills Bartholomew and then Nisha, instead of Nisha and then Bartholomew. Still running at day 4.
- **42, 900, 54875 and 98933:** identical to `baseline_a5435f5`.

### Earlier baseline (Dec 28, people say what really made them suspect someone): `baseline_a5435f5` (replaced Dec 28)

`tools/golden/baseline_a5435f5/` is a local Linux capture of `claude/spoken-reasons` at `a5435f5` with main at `c36fec7b` and #1579 merged in (no game code has changed since), captured twice and identical. It is `baseline_a282a66` with six spoken lines changed, and the meeting's note of the words. Nothing anyone does or believes changes, and every game ends as it did.
- **54875 (10 NPCs):** Constance, nominating Isobel, says "Edda's records tie them to the Changeling" at once, where a vaguer reason came first.
- **692 (10 NPCs):** Nisha and Howell, each nominating Constance, say they said they were home but Bartholomew saw them out. Constance gives the reason for nominating Lian in the nomination itself, where it came in the next line.
- **900 (7 NPCs):** Jory says who saw Odette out: Kiran.
- **98933 (10 NPCs):** Isobel accuses Howell on Agnes's reading, where it was "fear alone".
- **42 (7 NPCs):** only the note of the words.

### Earlier baseline (Dec 28, the town remembers every sighting told before it): `baseline_a282a66` (replaced Dec 28)

`tools/golden/baseline_a282a66/` is a local Linux capture of `claude/beadle-town-remembers` at `a282a66` (#1570's branch and main at `07485db` merged in; no game code has changed since), captured twice and identical. It is `baseline_b1f59f7` with everyone at a meeting keeping a night sighting told there, however it was told (Michael, Dec 27).
- **692 (10 NPCs):** the same people hang and die, but day 3's meeting goes a little differently. Howell nominates Constance instead of Odette, and Constance answers without claiming the Warden. Constance gets 4 votes instead of 3, and Merritt 2 instead of 1. Lian loses nearly all trust in Finnegan (0.79 to 0.01). Howell, the Demon, is still hanged that day. Still running at day 4.
- **42, 900, 54875 and 98933:** identical to `baseline_b1f59f7`.

### Earlier baseline (Dec 28, the Storyteller chooses a rumour's other name): `baseline_b1f59f7` (replaced Dec 28)

`tools/golden/baseline_b1f59f7/` is a local Linux capture of `claude/beadle-rumour-pair` at `b1f59f7` (main at `194f146` merged in), captured twice and identical. It is `baseline_110c5c9` with the Storyteller choosing whom a true rumour names beside the burden's real holder (Michael, Dec 26). Both games below change from day 1, because the Rumormonger hears a different name.
- **54875 (10 NPCs):** Constance hears "one of Edda and Desmond is Unrequited" instead of "Lian and Desmond". Isobel, the Changeling, is hanged on day 2 by 7 votes to 2, instead of on day 3 by 7 to 1. The Demon kills Desmond, Lian and Greta instead of Howell, Lian and Greta. Still running at day 4.
- **98933 (10 NPCs):** Bartholomew hears "one of Odette and Lian is Marked" instead of "Odette and Merritt". Day 2 ends in a tie between Howell and Isobel, so nobody hangs. On day 3 Isobel, the good Surveyor, is hanged by 7 votes to 2, instead of Agnes, the Poisoner, by 5 to 3. The Demon kills Lian and Merritt, with nobody dead on night 2, instead of Lian, Howell and Nisha. Still running at day 4.
- **42, 692 and 900:** identical to `baseline_110c5c9`.

### Earlier baseline (Dec 28, one past for all the readings): `baseline_110c5c9` (replaced Dec 28)

`tools/golden/baseline_110c5c9/` is a local Linux capture of `claude/one-past` at `110c5c9` (main at `4e990b2` merged in), captured twice and identical. The judge holds everyone's readings to one past where a Scion may have risen (#1571). **No play changes on any seed:** everything said and done is the same.
- **42 (7 NPCs):** private beliefs move by about 0.002. **54875 (10):** one figure by 0.001. **692 and 98933 (10):** by rounding only.
- **900 (7):** identical to `baseline_752fa02`.

### Earlier baseline (Dec 27, Archivist bluffs usually name a Minion that isn't in play): `baseline_752fa02` (replaced Dec 28)

`tools/golden/baseline_752fa02/` is a local Linux capture of `claude/beadle-archivist-bluffs` at `752fa02` (main at `c023f48` merged in), captured twice and identical. It is `baseline_528cb23` with a made-up Archivist reading naming a Minion that isn't in play about two times in three, and never the Revenant unless it's the only one (Michael, Dec 27).
- **692 (10 NPCs):** Finnegan's made-up reading, "one of Agnes and Nisha is the Scion", names the Changeling instead, and Nisha and Agnes repeat it. Private beliefs move by up to 0.04. Every nomination, vote, hanging and kill is the same, with Howell, the Demon, hanged on day 3. Still running at day 4.
- **42, 54875, 900 and 98933:** identical to `baseline_528cb23`.

### Earlier baseline (Dec 27, a Scion that has risen since a reading): `baseline_528cb23` (replaced Dec 27)

`tools/golden/baseline_528cb23/` is a local Linux capture of `claude/risen-scion` at `528cb23` (with #1561, #1565, #1560, #1540 and #1554 merged in), captured twice and identical. **No play changes on any seed.** An Archivist's or Chronicler's reading now allows that the Scion it found may be the Demon since.
- **692 (10 NPCs):** after Hollis (now Howell) is hanged on day 3, the town's private suspicions move by at most 0.04. Everything said and done is the same: the block, the votes, and the hanging of Hollis by 5 votes to 3. The case is still running at day 4.
- **The other four** are identical to `baseline_e5ccf8d`.

### Earlier baseline (Dec 27, the Demon bluffing the Lamplighter counts the killer): `baseline_e5ccf8d` (replaced Dec 27)

`tools/golden/baseline_e5ccf8d/` is a local Linux capture of `claude/beadle-lamplighter-count` at `e5ccf8d` (main at `7b99214b` merged in), captured twice and identical. It is `baseline_733288e` with the Demon's own Lamplighter bluff counting the killer an honest Lamplighter would have met (Michael, Dec 27; playtest 69657).
- **54875 (10 NPCs):** Jory, the Demon, tells the town "I counted 2 others out", twice, instead of "1 other". Every nomination, vote and kill is the same, and Isobel is hanged on day 3 in both. Private beliefs differ by up to 1e-15, from the cards' new ids sorting differently. Still running at day 4.
- **42, 692, 900 and 98933:** identical to `baseline_733288e`.

### Earlier baseline (Dec 27, a reading that proves one of two good only may speak for them): `baseline_733288e` (replaced Dec 27)

`tools/golden/baseline_733288e/` is a local Linux capture of `claude/pair-reading-lines` at `733288e`, captured twice and identical. It is `baseline_f261ae6` with three lines of dialogue changed (Michael, Dec 26), and nothing else in any record: every belief, vote, hanging, kill and outcome is the same.
- **692 (10 NPCs):** Agnes, backing Lian's reading: "It may speak well of Merritt", instead of "It speaks well of Merritt". Still running at day 4.
- **900 (7 NPCs):** Kiran, backing Jory's: "it may favor Constance", instead of "it favors Constance". Still running at day 4.
- **98933 (10 NPCs):** Isobel, backing Bartholomew's: "it may speak for Merritt", instead of "it speaks for Merritt". Still running at day 4.
- **42 and 54875:** identical to `baseline_f261ae6`.

### Earlier baseline (Dec 26, new names for five townsfolk): `baseline_f261ae6` (replaced Dec 27)

`tools/golden/baseline_f261ae6/` is a local Linux capture of `claude/new-names` at `f261ae6` (main at `4fe402a2` merged in), captured twice and identical. It is `baseline_c227cc2` with five people's shown names changed (Michael, Dec 26). Every seed plays out the same: nothing said, done, voted or decided differs but the names.
- **The names:** Isobel (was Isolde), Desmond (Dorian), Merritt (Merrin), Finnegan (Fenwick) and Howell (Hollis). The town is Vesper's Cross (was Hollowmere). Entries below use the old names.
- **Checked with** `tools/golden_text_diff.py`, which swaps the names in the old capture and sorts what's left.
- **What else moved:** five card ids and each card's fingerprint, which are hashes of the card's text.
- **42 (7 NPCs):** three of those ids sort differently, so the same cards are added up in another order, and private beliefs differ by up to 3.3e-16.

### Earlier baseline (Dec 26, evil's bluffs are chosen to suit the case): `baseline_c227cc2` (replaced Dec 26)

`tools/golden/baseline_c227cc2/` is a local Linux capture of `claude/beadle-tailored-bluffs` at `c227cc2` (main at `e487dd41` merged in), captured twice and identical. It is `baseline_3c93fda` with every set of evil's bluffs having a role that walks at night and one with ongoing info, leaning towards a first-night role and away from a Lamplighter beside a real Night Watch (Michael, Dec 24 and 25; approved Dec 26). The towns, seats and evil's roles are the same.
- **42 (7 NPCs):** evil's bluffs are the Archivist, Psychologist and Medium, instead of the Sexton, Medium and Seer. Fenwick is hanged on day 2, when before nobody was. The Demon kills Agnes, Nisha and Kiran, instead of Dorian and Agnes. Still running at day 4.
- **54875 (10 NPCs):** the Clerk replaces the Veteran among evil's bluffs, and its two Minions' bluffs swap. Isolde is hanged on day 3 in both. The Demon kills Hollis, Lian and Greta, instead of Hollis, Greta and Dorian. Still running at day 4.
- **692 (10 NPCs):** the Warden, Martyr, Dowser and Archivist, instead of the Lamplighter, Seer, Archivist and Warden: a good Night Watch was dealt. Hollis, the Demon, is hanged on day 3, when before nobody was. The Demon kills Greta and Nisha in both, and then Bart instead of Agnes. Still running at day 4.
- **900 (7 NPCs):** the Warden, Rumormonger and Night Watch, instead of the Martyr, Seer and Lamplighter. Kiran, a Minion, is hanged on day 3 instead of Constance, the Demon, so good no longer wins that day. It's still running at day 4.
- **98933 (10 NPCs):** identical to `baseline_3c93fda`, since evil's bluffs there already fitted the rules.

### Earlier baseline (Dec 25, evil chooses its targets together): `baseline_3c93fda` (replaced Dec 26)

`tools/golden/baseline_3c93fda/` is a local Linux capture of `claude/beadle-evil-targets` at `3c93fda` (main at `0e1fa8e5` merged in), captured twice and identical. It is `baseline_5af1ca9` with the Demon and the Poisoner agreeing whom to kill and whom to poison on a day they've talked (Michael, Dec 24; approved Dec 25).
- **42 (7 NPCs):** the same until the night of day 2, when Merrin, the Demon, and Isolde, the Poisoner, agree to kill Dorian and poison Nisha, and on day 3 to kill Agnes and poison Nisha again. Before, the Demon killed Nisha and then Agnes, and the Poisoner broke Dorian. On day 3 the nominees are Kiran, Fenwick and Nisha, instead of Merrin, Kiran and Isolde. Nobody is hanged in either. Still running at day 4.
- **692 (10 NPCs):** on day 1 Hollis, the Demon, and Constance, the Poisoner, agree to kill Greta and poison Odette, but the bell stops the poison. The same two die on nights 1 and 2, Greta and Nisha, but the town votes differently: Merrin and Hollis, hanged on days 2 and 3 before, aren't now, and nobody is. The Demon kills Agnes on night 3 instead of Lian. Still running at day 4.
- **98933 (10 NPCs):** on day 2 Edda, the Demon, and Agnes, the Poisoner, agree to poison and kill Hollis, a Veteran they know of, who dies that night instead of Odette. On day 3 the town hangs Agnes instead of Isolde. The Demon kills Nisha on night 3 instead of Merrin. Still running at day 4.
- **54875 and 900:** identical to `baseline_5af1ca9`.

### Earlier baseline (Dec 25, the Hexer shares its hex and evil meets in the evening): `baseline_5af1ca9` (replaced Dec 25)

`tools/golden/baseline_5af1ca9/` is a local Linux capture of `claude/beadle-hex-shared` at `5af1ca97` (main at `5aad1da7` merged in), captured twice and identical. It is `baseline_8ceebb0` with the Demon and the Poisoner meeting on purpose some evenings, and a Hexer telling the Poisoner about its hex (Michael, Dec 24; approved Dec 25). None of the five seeds has a Hexer.
- **42 (7 NPCs):** the same until the evening of day 2, when Merrin, the Demon, and Isolde, the Poisoner, make for the chapel to talk. The Poisoner then breaks Dorian on nights 2 and 3 instead of Nisha, and the Demon kills Nisha on night 2 instead of Dorian. It kills Agnes on night 3 in both. On day 2 Merrin also nominates Kiran. On day 3 the nominees are Merrin, Kiran and Isolde, instead of Agnes, Nisha and Fenwick. Nobody is hanged in either. Still running at day 4.
- **54875, 692, 900 and 98933:** identical to `baseline_8ceebb0`.

### Earlier baseline (Dec 25, the Poisoner strikes before the Demon): `baseline_8ceebb0` (replaced Dec 25)

`tools/golden/baseline_8ceebb0/` is a local Linux capture of `claude/beadle-poisoner-first` at `8ceebb03` (main at `8fbe55fd` merged in), captured twice and identical. It is `baseline_cae4b23` with the Poisoner striking before the Demon chooses on every script, and the Demon passing over whoever was just poisoned (Michael, Dec 24).
- **42 (7 NPCs):** the first two poisonings are the same. The Demon kills Dorian on night 2 and Agnes on night 3, instead of Agnes and then Dorian. On day 3 the nominees are Agnes, Nisha and Fenwick, instead of Kiran, Nisha and Isolde. Nobody is hanged in either. Still running at day 4.
- **692 (10 NPCs):** beliefs differ from the first night after a meeting. The town hangs Merrin, the Veteran and Ill-Omened, on day 2, when before nobody was hanged. The Demon then kills Nisha on night 2 and Lian on night 3, instead of Bart and then Nisha. Hollis, the Demon, is hanged on day 3 in both, and Fenwick the Scion plays on. Still running at day 4.
- **98933 (10 NPCs):** the Poisoner breaks Hollis on night 1 instead of Bart. The same votes, and Isolde is hanged on day 3 in both. The Demon kills Merrin on night 3 instead of Nisha. Still running at day 4.
- **54875 and 900:** identical to `baseline_cae4b23`.

### Earlier baseline (Dec 24, a lying Veteran says nothing): `baseline_cae4b23` (replaced Dec 25)

`tools/golden/baseline_cae4b23/` is a local Linux capture of `claude/liars-veteran` at `cae4b23` (main at `473f5d8e` merged in), captured twice and identical. It is `baseline_484689b` with a lying Veteran's block, and two lying Sextons' nights, saying nothing in towns where their teller is evil (Michael, Dec 24).
- **42 (7 NPCs):** beliefs differ from day 2. Nisha accuses Fenwick instead of Kiran, and Kiran is no longer nominated that day. The Demon kills Agnes on night 2 instead of Nisha. On day 3 the nominees are Kiran, Nisha and Isolde, instead of Isolde, Fenwick and Kiran. Nobody is hanged in either, and Dorian dies on night 3 in both. Still running at day 4.
- **54875, 692, 900 and 98933:** identical to `baseline_484689b`.

### Earlier baseline (Dec 24, unnamed tellers keep their own times): `baseline_484689b` (replaced Dec 24)

`tools/golden/baseline_484689b/` is a local Linux capture of `claude/invented-night-watch` at `484689b` (main after #1376, #1399 and #1400 merged in), captured twice and identical. It is `baseline_e9eb905` with one new record: when each person first and last told an unnamed reading (`unnamed_by`, on its entry in the listener's ledger; Codex on #1376).
- **All five seeds:** nothing else differs, with that field left out. Every belief, line, vote, hanging and death is the same.

### Earlier baseline (Dec 24, what evil hears in private counts as in public): `baseline_e9eb905` (replaced Dec 24)

`tools/golden/baseline_e9eb905/` is a local Linux capture of `claude/beadle-private-as-public` at `e9eb905` (with #1377 merged in), captured twice and identical. It is `baseline_06eeaf7` with the Demon's kill and the Poisoner's choice weighing what evil hears in private just as they would in public (Michael, Dec 23).
- **900 (7 NPCs):** play differs from night 1. The Demon kills Greta on night 1 instead of Lian, and Odette on night 2 instead of Greta. Constance is hanged on day 3 by 3 votes, and good wins; before, nobody was hanged and it was still running at day 4.
- **692 (10 NPCs):** differs only from the night of day 3. The same votes, hangings and deaths. Still running at day 4.
- **42, 54875 and 98933:** identical to `baseline_06eeaf7`.

### Earlier baseline (Dec 24, nobody home all day): `baseline_06eeaf7` (replaced Dec 24)

`tools/golden/baseline_06eeaf7/` is a local Linux capture of `claude/beadle-home-all-day` at `06eeaf7` (with #1372 merged in), captured twice and identical. It is `baseline_7ab3967` with someone off work who stayed home in the morning going out in the evening (Michael, Dec 23).
- **692 (10 NPCs):** from the evening of day 3, someone who had stayed in goes out, so people pair up and talk differently before the meeting. The same votes on Merrin, Hollis and Odette, and the same hanging and deaths. Still running at day 4.
- **42, 900, 54875 and 98933:** identical to `baseline_7ab3967`.

### Earlier baseline (Dec 24, bystanders back a reason the town has heard): `baseline_7ab3967` (replaced Dec 24)

`tools/golden/baseline_7ab3967/` is a local Linux capture of `claude/beadle-back-reasons` at `7ab3967` (main after #1359 merged in), captured twice and identical. It is `baseline_ce5379d` with a bystander at a nomination able to back a reason the town has already heard (Michael, Dec 23). Considering it takes one of the world's draws even when they keep quiet, so later chances differ too.
- **42 (7 NPCs):** nobody backs a reason aloud, but later draws differ from day 2. The Demon kills Nisha on night 2 instead of Agnes, and Kiran isn't hanged on day 3. Still running at day 4.
- **54875 (10 NPCs):** on day 2 Greta backs Dorian's reading against Isolde, and Odette backs Greta's against Jory. On day 3 Odette backs Edda's against Isolde and Lian backs Constance's for Dorian. Isolde is still hanged on day 3 by 7 votes. Still running at day 4.
- **692 (10 NPCs):** nobody backs a reason aloud; later draws differ from day 2. The same votes, hangings and deaths. Still running at day 4.
- **900 (7 NPCs):** on day 2 Kiran backs Jory's reading for Constance, where Odette spoke up before. The same votes and deaths.
- **98933 (10 NPCs):** on day 2 Isolde backs Bartholomew's reading for Merrin. On day 3 Isolde is hanged by 6 votes, where nobody was before. Still running at day 4.

### Earlier baseline (Dec 24, evil lets up once three people have accused someone): `baseline_ce5379d` (replaced Dec 24)

`tools/golden/baseline_ce5379d/` is a local Linux capture of `claude/beadle-ease-off` at `ce5379d` (main after #1337, with #1353 merged in), captured twice and identical. It is `baseline_f801a3c` with evil judging that the town suspects its scapegoat plenty by how many people have accused them since yesterday, three or more, instead of by the readings told in public (Michael, Dec 23). #1353 moves nothing.
- **98933 (10 NPCs):** play differs from day 2. Agnes (the Poisoner) makes up a Dowser reading of one evil among Odette, Isolde and Bartholomew instead of none, and points it at Isolde. Edda nominates Merrin that day, which nobody did before. The Demon kills Odette on night 2 instead of Nisha, and Agnes isn't hanged on day 3. Still running at day 4.
- **42, 692, 900 and 54875:** identical to `baseline_f801a3c`.

### Earlier baseline (Dec 23, a witness's own window alibi): `baseline_f801a3c` (replaced Dec 24)

`tools/golden/baseline_f801a3c/` is a local Linux capture of `claude/witness-window-alibi` at `f801a3c` (main after #1340 merged in), captured twice and identical. It is `baseline_da997f5` with someone who watched a neighbour go in for the night weighing that themselves, in full (playtest 38229; Michael, Dec 22 and 23).
- **54875 (10 NPCs):** play differs from day 2. Isolde (the Changeling) is hanged on day 3 by 7 votes instead of day 2, and Agnes (the Revenant) isn't hanged on day 3. Still running at day 4.
- **692 (10 NPCs):** Nisha nominates Merrin on day 1, which nobody did before. Hollis (the Demon) is hanged on day 3 by 5 votes to 3 instead of day 2 by 5 to 4, and Constance (the Poisoner) isn't hanged on day 3. Still running at day 4.
- **98933 (10 NPCs):** on day 3 Hollis nominates Agnes (the Poisoner) instead of Odette; the same count of five votes hangs Agnes.
- **42 and 900:** the same words and outcomes.

### Earlier baseline (Dec 23, "I saw my own face"): `baseline_da997f5` (replaced Dec 23)

`tools/golden/baseline_da997f5/` is a local Linux capture of `claude/beadle-own-face` at `da997f5` (main after #1329, with #1307 merged in), captured twice and identical. It is `baseline_58ebdd1` with people meeting the Changeling in their own stolen face and telling of it, and evil lying about it (Michael, Dec 22 and 23). #1307 moves nothing.
- **692 (10 NPCs):** on day 2 Constance (the Poisoner) tells the town a Changeling wore their face the night before. Hollis is still hanged that day by 5 votes. On day 3 Constance is hanged by 6 votes, where nobody was before. Still running at day 4.
- **42, 900, 54875 and 98933:** identical to `baseline_58ebdd1`.

### Earlier baseline (Dec 23, blaming a Changeling twice at one meeting): `baseline_58ebdd1` (replaced Dec 23)

`tools/golden/baseline_58ebdd1/` is a local Linux capture of `claude/beadle-changeling-again` at `58ebdd1` (main at `4aaae9cb`), captured twice and identical. It is `baseline_450752b` with a second wording for someone who blames a Changeling for the same night again at one meeting (Michael, Dec 23). Only two lines change.
- **692 (10 NPCs), days 2 and 3:** Constance (evil), nominated after denying Bartholomew's sighting that way at the same meeting, repeats it in other words.
- **42, 900, 54875 and 98933:** identical to `baseline_450752b`.

### Earlier baseline (Dec 23, a few more voices against a nominee): `baseline_450752b` (replaced Dec 23)

`tools/golden/baseline_450752b/` is a local Linux capture of `claude/beadle-speak-up-bars` at `450752b` with main after #1322 merged in, captured twice and identical. It is `baseline_c0c3708` with bystanders speaking against a nominee at a lower suspicion (`VIBES_SUSP_MIN` 0.55 → 0.45, `SUPPORT_PILE_ON_MIN_SUSP` 0.45 → 0.35).
- **54875 (10 NPCs):** play differs from day 2. Isolde is still hanged on day 2 by 7 votes; on day 3 the town hangs Agnes by 6 votes instead of Jory by 5, so good no longer wins that day and the Demon kills Dorian on night 3. Still running at day 4.
- **42, 692 and 98933:** nothing anyone says or does changes, and no suspicion moves. Some people work out their reasons at an earlier nomination, since they now consider speaking.
- **900:** identical to `baseline_c0c3708`.

### Earlier baseline (Dec 23, blaming a Changeling in public): `baseline_c0c3708` (replaced Dec 23)

`tools/golden/baseline_c0c3708/` is a local Linux capture of `claude/beadle-blame-changeling` at `c0c3708` with main after #1316 and #1319 merged in, captured twice and identical. It is `baseline_8b42529` with someone seen out at night able to blame a Changeling before the town (Michael, Dec 22). Only what's said about those sightings changes, and the home account that goes with it no longer says the witness lied. Every hanging and winner is the same.
- **54875 (10 NPCs), days 2 and 3:** Lian, reported out by Odette and then Agnes, says it might have been a Changeling instead of calling each a liar.
- **692 (10 NPCs), days 2 and 3:** Constance (evil) does the same about Bartholomew's sightings, when denying them and when nominated.
- **42, 900 and 98933:** identical to `baseline_8b42529`.

### Earlier baseline (Dec 23, "I'm being framed"): `baseline_8b42529` (replaced Dec 23)

`tools/golden/baseline_8b42529/` is a local Linux capture of `claude/beadle-framed-defence` at `8b42529` (main after #1311 merged in), captured twice and identical. It is `baseline_abe687d` with a second plea for a nominee who has nothing to show (Michael, Dec 22). Only words change: one line in each of three games. The choice has its own seeded draw, so no kill, vote or hanging moves.
- **42 (7 NPCs), day 2:** Kiran says evil has stacked the hand, instead of "I don't know what's going on".
- **54875 (10 NPCs), day 2:** Constance says evil arranged the accusation.
- **692 (10 NPCs), day 3:** Odette says they're being framed.
- **900 and 98933:** identical to `baseline_abe687d`.

### Earlier baseline (Dec 23, the Demon's kill, poison-keep and the Poisoner): `baseline_abe687d` (replaced Dec 23)

`tools/golden/baseline_abe687d/` is a local Linux capture of `claude/beadle-kill-choice` at `abe687d` (on #1291), captured twice and identical. It is `baseline_7ea42ee` with Michael's Dec 22 decisions: the Demon no longer counts a shared reading that points at evil and takes 2 off for a gift used up for good, the poison-keep spare goes from −4 to −8, the Poisoner ignores sightings told to the town, evil never takes an Archivist for Delusional while Marked is on the script, and a Surveyor bluffer leans to "same" on a block its frame shares with the Demon.
- **42 (7 NPCs):** the Demon kills Dorian on night 3 instead of Nisha. Same hanging; still running at day 4.
- **692 (10 NPCs):** the Demon kills Agnes on night 2 instead of Lian. Hollis is still hanged on day 2, but nobody is on day 3, where Constance (the Poisoner) was. Still running at day 4.
- **98933 (10 NPCs):** nobody dies on night 3, where Odette did. Same hanging; still running at day 4.
- **900 and 54875:** identical to `baseline_7ea42ee`.

### Earlier baseline (Dec 23, a Seer's "no" and the Demon-frame check): `baseline_7ea42ee` (replaced Dec 23)

`tools/golden/baseline_7ea42ee/` is a local Linux capture of `claude/beadle-seer-no-nominate` at `7ea42ee` (on main after #1288 and #1285), captured twice and identical. **No play changes on any seed:** with `--ignore engine,cleared` all five are identical to `baseline_b613192`. What moves is one field in each mind's record: someone a Seer's own "no" cleared is now marked `"demon"` (not the Demon, though maybe a Minion) instead of `true`.

### Earlier baseline (Dec 23, whom the Poisoner visits): `baseline_b613192` (replaced Dec 23)

`tools/golden/baseline_b613192/` is a local Linux capture of `claude/beadle-poisoner-choice` at `b613192` (on the bare-accusation branch, #1282), captured twice and identical. It is `baseline_db23eb0` with Michael's Dec 22 decisions on how the Poisoner chooses: someone the poison would do nothing to is chosen only when nobody else is left, and acting against evil in public, or having shared a reading that points at evil, no longer counts.
- **692 (10 NPCs):** the Poisoner's visits differ from night 1. Hollis (the Demon) is now hanged on day 2 by 5 votes instead of day 3, and Constance (the Poisoner) on day 3 by 6. The case is still running at day 4; before, good won on day 3.
- **98933 (10 NPCs):** the visits differ from night 2. Agnes is still hanged on day 3 by 5 votes; still running at day 4.
- **42, 900 and 54875:** identical to `baseline_db23eb0`.

### Earlier baseline (Dec 23, evil accuses on nothing less often): `baseline_db23eb0` (replaced Dec 23)

`tools/golden/baseline_db23eb0/` is a local Linux capture of `claude/beadle-bare-accuse-065` at `db23eb0` (on #1268; #1274, merged in since, isn't meant to move golden), captured twice and identical. It is `baseline_da8a966` with `BARE_ACCUSE_HOLD` 0.55 → 0.65 (Michael, Dec 22): with no reason to give, evil holds its tongue about two times in three instead of a little over half.
- **692 (10 NPCs):** on day 2 Hollis (the Demon) no longer accuses Odette on nothing, and Fenwick claims the Seer instead. Hollis is still hanged on day 3 by 5 votes, but good now wins there. Before, the case was still running at day 4.
- **900 (7 NPCs):** accusations differ from day 2. No hanging through day 4, as before.
- **42 (7 NPCs):** accusations differ from day 3. Kiran is still hanged that day by 4 votes; still running at day 4.
- **54875 and 98933:** identical to `baseline_da8a966`.

### Earlier baseline (Dec 22, evil stands by what it said at a meeting): `baseline_da8a966` (replaced Dec 23)

`tools/golden/baseline_da8a966/` is a local Linux capture of `claude/beadle-32927-fixes` at `da8a966` (on #1262; #1267, merged in since, doesn't move golden), captured twice and identical. It is `baseline_fb68b30` with three fixes from playtest 32927 (Michael, Dec 22): evil looks at what it has said aloud at the meeting before it speaks up, answers a case, nominates or votes; "They told me the same thing" answers only a relay told at the same meeting; and evil nominating someone names a reading it has already told the town. The meeting's record also gains a new entry (`evil_side`), so every seed differs in that entry. In the three below, evil had spoken against someone at the meeting and then spoke up for them; now it keeps quiet.
- **692 (10 NPCs):** on day 2 Constance (the Poisoner) no longer speaks up for Merrin after speaking against them, and the vote on Merrin gets 4 of 10 instead of 1 (it still fails). On day 3 the town now hangs Hollis (the Demon, 5 votes) instead of Constance (7 votes). Still running at day 4.
- **900 (7 NPCs):** on day 2 Kiran no longer speaks up for Greta. No hanging through day 4, as before.
- **98933 (10 NPCs):** on day 3 Agnes no longer brings out a reading that clears Isolde. Agnes is still hanged that day by 5 votes; still running at day 4.
- **42 and 54875:** play is identical to `baseline_fb68b30`.

### Earlier baseline (Dec 22, a liar's third Lamplighter count): `baseline_fb68b30` (replaced Dec 22)

`tools/golden/baseline_fb68b30/` is a local Linux capture of `claude/lantern-third-count` at `fb68b30` (#1262 and main after #1261 merged in), captured twice and identical. It is `baseline_1fa8d67` with one change Michael asked for (Dec 21): Lamplighter counts past the two the judge weighs as sound or broken say nothing in worlds where their teller is evil. Before, they were believed outright. (It replaces this PR's earlier `baseline_9c9358c`, taken before #1262.)
- **692 (10 NPCs):** diverges at record 180 (day 2). The vote on Hollis still fails 3 of 10, with Lian voting yes instead of Constance. Constance (the Poisoner) is still hanged on day 3 by 7 votes; still running at day 4.
- **42, 900, 54875 and 98933:** identical to `baseline_1fa8d67`.

### Earlier baseline (Dec 22, no legal world standing for an impossible one): `baseline_1fa8d67` (replaced Dec 22)

`tools/golden/baseline_1fa8d67/` is a local Linux capture of `claude/lantern-fallback-burden` at `1fa8d67` (on main `11fc938`), captured twice and identical. It is `baseline_c320107` with one fault fixed in the case judge (Astra, #1245): a world where a Rumormonger holds a lone burden, which the deal never makes, could share a group with a legal one and take a small weight from it.
- **54875, 692 and 98933 (10 NPCs):** only private beliefs move, from day 1, by at most 0.009 (692, Lian). In 54875 one listener also stores reasons about three people it stored none for before (day 3). No words, votes, hangings, kills or outcomes change.
- **42 and 900 (7 NPCs):** identical to `baseline_c320107`.

### Earlier baseline (Dec 22, the player's sightings and three 1% allowances): `baseline_c320107` (replaced Dec 22)

`tools/golden/baseline_c320107/` is a local Linux capture of `claude/lantern-player-sightings` at `c320107` (on #1238's head `66df72e`), captured twice and identical. It is `baseline_2948602` plus three changes Michael approved (Dec 21): the player's sightings, and the player's word that nobody passed, are heard at 0.80 + 0.20 x credibility; the home-block vigil's miss, a claimed walker staying home and a stay-at-home soul's stray walk go from 5% to 1%; and the Confessor's reading has no flat 8% doubt. The golden player shares no sightings and no golden seed has a Confessor on its script, so the 1% allowances are what move it.
- **692 (10 NPCs):** on day 3 the town now hangs Constance (the Poisoner, 7 votes) instead of Hollis (the Demon, 5 votes). Still running at day 4.
- **42, 900, 54875 and 98933:** private beliefs move from day 1. The hangings, votes and end state are the same as `baseline_2948602`.

### Earlier baseline (Dec 22, three doubt allowances and the liar's watch list): `baseline_2948602` (replaced Dec 22)

`tools/golden/baseline_2948602/` is a local Linux capture of `claude/lantern-doubt-allowances` at `2948602` (on main `6d1a2f22`), captured twice and identical. It is `baseline_c7f246c` plus four changes to the movement model that Michael approved (Dec 21): in worlds where a Night Watch is evil, who its list leaves out no longer counts (playtest 35941), and a stolen face excuses a contradicted sighting as it does a vouch; a Night Watch list or Monitor report is doubted only for its watcher's poison and Delusional chance, with no flat 8% on top; a good person with a stay-at-home claim who was out and said "I was home" counts as a 1-in-50 lie instead of 1 in 5 (the Unrequited, an excused lie and a tolling Sexton excepted); and the Confessor's summons fades as the living claim other gifts. No golden seed has a Confessor on its script, so the first two move them.
- **692 (10 NPCs):** on day 3 the town now hangs Hollis (the Demon, 5 votes) instead of Odette (good, Sexton, 6 votes). Still running at day 4.
- **42, 900, 54875 and 98933:** private beliefs move from day 1 or 2 (98933: day 3), and some conversations differ. The hangings, votes and end state are the same as `baseline_c7f246c`.

### Earlier baseline (Dec 21, playtest 35941: no credit for echoing a hanging, smaller confirmation trust): `baseline_c7f246c` (replaced Dec 22)

`tools/golden/baseline_c7f246c/` is a local Linux capture of `claude/lantern-echo-trust` at `c7f246c` (main `4bcebfa` merged in, after #1230 and #1233), captured twice and identical at `--tol 0`. It is `baseline_5cb3aec` plus two changes Michael approved (Dec 21; playtest 35941). First, a reading that names as evil someone already hanged, or someone the listener voted to hang, confirms only through its content, never by agreeing with what the listener believes, since the town (or the listener) already said it. Second, the trust a confirming reading earns is cut by about a third: small 0.06 to 0.04, moderate 0.12 to 0.08, known 0.20 to 0.15. (It replaces this PR's earlier captures, taken before #1226, #1229 and #1230.)
- **Every seed diverges early** (day 1 or 2), from the smaller trust steps: trust feeds credibility, then beliefs.
- **42 (7 NPCs):** before, no hanging through day 4. Now Kiran (Clerk, good) is hanged on day 3, nominated by Dorian; still running on day 4.
- **54875, 692, 900 and 98933:** the same hangings and the same end state as `baseline_5cb3aec` (54875: Isolde day 2, Jory day 3; 692: Odette day 3; 900: none; 98933: Agnes day 3).

### Earlier baseline (Dec 21, the town's pile-on weakened): `baseline_5cb3aec` (replaced Dec 21)

`tools/golden/baseline_5cb3aec/` is a local Linux capture of `claude/beadle-bandwagon-lowest` at `5cb3aec` (main merged in after #1229), captured twice and identical at `--tol 0`, and matching this PR's first capture (`baseline_d0d17e2`, on #1226) at `--tol 1e-9`. It is `baseline_6f73c18` with `CONSENSUS_BASE` 0.09 → 0.06 and `CONSENSUS_CAP` 0.22 → 0.15 (Michael, Dec 21: "lowest" from Beadle's 10-game test). Every voter's push from the town changes, so every seed diverges at its first meeting.
- **42 (7 NPCs):** diverges at record 55 (day 2). Outcome unchanged: no hanging through day 4, still running.
- **54875 (10 NPCs):** diverges at record 25 (day 1). Isolde (evil, Changeling) is still hanged on day 2. On day 3 the town now hangs Jory (the Demon, 5 votes) instead of Agnes (evil, Revenant, 6 votes), and good wins on day 3. Before: still running at day 4.
- **692 (10 NPCs):** diverges at record 20 (day 1). On day 3 the town now hangs Odette (good, Sexton, 6 votes) instead of Hollis (the Demon, 5 votes). Still running at day 4.
- **900 (7 NPCs):** diverges at record 17 (day 1). Outcome unchanged: no hanging through day 4, still running.
- **98933 (10 NPCs):** diverges at record 20 (day 1). Outcome unchanged: Agnes (evil, Poisoner) hanged on day 3 by 5 votes; still running at day 4.

### Earlier baseline (Dec 21, night secrets purged from the judge): `baseline_6f73c18` (replaced Dec 21)

`tools/golden/baseline_6f73c18/` is a local Linux capture of `claude/lantern-night-secret-purge` at `6f73c18` (main `36c2467` merged in, after #1226), captured twice and identical at `--tol 0`. It is `baseline_4544f3a` with the judge's retired night-secret errand removed (Michael, Dec 21: night secrets abandoned for strictly mechanical solutions). The profile had been off since Nov 21 with its share kept home; now that share is home by construction, and `WALKER_CLAIM_SECRET` folds into `WALKER_CLAIM_HOME` (0.03 + 0.02 = 0.05). (It replaces this PR's earlier `baseline_e54179f`, taken before #1226.)
- **No behaviour change:** at `--tol 1e-9` every seed matches `baseline_4544f3a`, with the same record counts, words, votes, hangings and outcomes. At `--tol 0` values differ only in their last floating-point digits (about 1e-16), because two interpolated shares are now one.
- **Outcomes, unchanged** from `baseline_4544f3a` (below).

### Earlier baseline (Dec 21, the planter waits after a public denial): `baseline_4544f3a` (replaced Dec 21)

`tools/golden/baseline_4544f3a/` is a local Linux capture of `claude/beadle-planter-cooldown` at `4544f3a` (main merged in after #1209), captured twice and identical at `--tol 0`. It is `baseline_5912c2c` plus the planter cooldown (Michael, Dec 21; playtest 35941): evil plants no sighting of a frame the day after that frame publicly denied one, and the planter leans to an evil soul living on the murder block.
- **42, 54875, 692 and 98933 are identical** to `baseline_5912c2c`.
- **900 (7 NPCs):** diverges at refresh #80 (day 3). The cooldown holds back the day-3 planted sighting of Jory, so Constance's nomination of Jory cites only her own window sighting from the night before the Demonologist arrived, and no first-night sighting goes on the board; Jory's defence answers that night. Beliefs shift slightly after it. A capture with the murder-block lean switched off diverges at the same record, so the cooldown is the cause. Outcome unchanged: no hanging through day 4, still running at the capture's end.

### Earlier baseline (Dec 21, a reading invented for the dead, smarter evil 3.3): `baseline_5912c2c` (replaced Dec 21)

`tools/golden/baseline_5912c2c/` is a local Linux capture of `claude/beadle-dead-reading-main` at `5912c2c` (main merged in after #1218), captured twice and identical at `--tol 0`. It is `baseline_1faf729` plus smarter evil 3.3 in Michael's scope (Dec 21, option 2): an evil soul that talked with a dead good soul who never claimed publicly may say it confided a gift that fits and a reading in it. Evil draws once per pair, which takes a value from the world's random stream whether or not it goes ahead.
- **42, 54875, 692 and 98933 are identical** to `baseline_1faf729`.
- **900 (7 NPCs):** diverges at refresh #27 (day 2). Constance (evil) had the chance to say the late Lian confided an Archivist reading for the first night, and drew. The shifted stream changes the beliefs after it. Before: good won on day 3 by hanging Constance. Now: no hanging through day 4, still running at the capture's end. (The same divergence as this PR's earlier `baseline_401a424`, taken before #1186 and #1218.)

### Earlier baseline (Dec 21, playtest 35941: citations that fit the case): `baseline_1faf729` (replaced Dec 21)

`tools/golden/baseline_1faf729/` is a local Linux capture of `claude/beadle-35941-fixes` at `1faf729` (main `8b6c8b4` merged in, after #1186), captured twice and identical at `--tol 0`. It is `baseline_cbd02b5` plus the playtest 35941 fixes (Michael, Dec 21): an evil soul's good self follows a rewritten untold report; "it isn't me, look at the other" only for a reading that points the pair toward evil; a cited sighting delivers the night spoken; a repeated late relay is said as agreement; the Veteran never says its gift may have been turned.
- **Behaviour is identical on all five seeds.** Ignoring reply text, the board and the meeting's case and spoken facts (`--ignore engine,reply,board,case_facts,spoken_facts`), every record matches `baseline_cbd02b5` at `--tol 0`, with the same record counts and outcomes.
- **What diverged (one recap):** 42 (record 159, day 3): Dorian's nomination recap "I saw them out on the Market on the first night" now also puts that night's sighting on the board (#77), the night he named. 54875, 692, 900 and 98933 are identical.

### Earlier baseline (Dec 21, incremental daily core, a speed change): `baseline_cbd02b5` (replaced Dec 21)

`tools/golden/baseline_cbd02b5/` is a local Linux capture of `argon/incremental-daily-core` at `cbd02b5` (main `67dd6b3` merged in, after #1198, #1199 and #1208), captured three times and identical at `--tol 0`. It is `baseline_387f48b` with #1186, Argon's incremental daily `Connections.core` rebuild, finished by Lantern: on a new day with unchanged firsthand cards, only items that could have moved are re-tested against the seed. That means current members, items holding a card or context card new since the last full rebuild or now weighed differently (its hearing, doubt or reliability; `rebuild_known` keeps each card's fingerprint), and items touching someone whose status changed (residents of the block, for a reading that names no one). A seed that grew forces a full rebuild.
- **A speed change under Michael's Dec 20 rule.** Ignoring the three new keys it keeps in core memory (`--ignore engine,rebuild_known,rebuild_status,seed_cards`), every record matches `baseline_387f48b` at `--tol 0`: no value, line, vote, hanging or outcome moves. The cause of the golden change is those state keys alone, not reasoning (Lantern).
- **What diverged:** only the new keys, `rebuild_known`, `rebuild_status` and `seed_cards`, inside each mind's core memory, on every seed.
- **Outcomes, unchanged** from `baseline_387f48b` (below).
- It replaces the PR's earlier captures: Argon's Windows `baseline_5e66504`, which differed from Linux by float rounding (largest 6.7e-16), and `baseline_aede487`, taken before `rebuild_known` held fingerprints.

### Earlier baseline (Dec 21, Lamplighter counts from a claim baseline): `baseline_387f48b` (replaced Dec 21)

`tools/golden/baseline_387f48b/` is a local Linux capture of `claude/beadle-lamplighter-rubric` at `387f48b` (main `9fc7b24` merged in, after #1197, #1200, #1201 and #1205), captured twice and identical at `--tol 0`. It is `baseline_ff8386a` plus Michael's Lamplighter rubric (Dec 21; playtest 73956): an evil Lamplighter bluff counts the walkers evil can vouch for (claimed good walkers, the Demon once it walks, walking bluffs) with a kept offset of -1, 0 or +1, and the Storyteller's broken count reads the same baseline (Quill). The old count's draw is still taken, so the world's stream is unchanged. (It replaced this PR's earlier `baseline_f5d2ca1`, taken before main moved.)
- **Outcomes are identical on all five seeds** (hangings, winners, days, and the record count of every seed).
- **What diverged:** the Lamplighter counts and their reasons. 54875 and 900: the bluffer's first count's reason (baseline 0, +1 to suggest a walking Minion that isn't there). 692: Hollis's first bluff count, 2 to 1. 42: Dorian's broken night-2 count (the Storyteller's). 98933 is identical.

### Earlier baseline (Dec 21, playtest 73956 wording): `baseline_ff8386a` (replaced Dec 21)

`tools/golden/baseline_ff8386a/` is a local Linux capture of `claude/73956-wording` at `ff8386a` (main `787543d` merged in, after Beadle's #1187), captured twice and identical at `--tol 0`. It is `baseline_4b63662` with Michael's approved wording from playtest 73956 (Dec 21): four close-vote lines say the closeness was the voter's own, the one on the block no longer names themself as the town's choice, and every Red Herring defence keeps to one lane ("I'm the one the Seer misreads: the Red Herring") without the modern words.
- **Behaviour is identical on all five seeds.** Ignoring reply text, the meeting's `said` record and the board (`--ignore engine,reply,said,board`), every record matches `baseline_4b63662` at `--tol 0`.
- **What diverged (two replies):** 692 (record 348, day 3): Odette's Red Herring defence. 900 (record 116, day 3): Jory's Red Herring defence. 42, 54875 and 98933 are identical.
- **Outcomes, unchanged** from `baseline_4b63662` (below).

### Earlier baseline (Dec 21, evil keeps a strong gift poisoned rather than killed): `baseline_4b63662` (replaced Dec 21)

`tools/golden/baseline_4b63662/` is a local Linux capture of `claude/beadle-poison-keep` at `4b63662` (main `baseline_7305322` merged in, after #1191), captured twice and identical at `--tol 0`. It is `baseline_7305322` plus smarter evil 3.2 (Michael, Dec 20): the first night a claimant's shared readings show a case for it (a wrong reading from a night its own Poisoner poisoned them, or only true clears), evil draws once whether to keep them poisoned rather than kill them. That draw takes a value from the world's random stream, so a game where a case comes up shifts from there even when evil declines.
- **54875, 692, 900 and 98933 are identical.**
- **42 (7 NPCs):** diverges at refresh #72 (day 2): evil drew for Nisha (a wrong reading from a poisoned night) and declined, and the shifted stream changes Merrin's night-2 Seer reading and the beliefs after it. Still nobody hanged; still running on day 4, as before. (The same divergence #1187 showed on `baseline_2246dbe`, as `baseline_024befb`, before #1191 merged.)

### Earlier baseline (Dec 21, NPCs don't pass on a conversation the town view showed): `baseline_7305322` (replaced Dec 21)

`tools/golden/baseline_7305322/` is a local Linux capture of `claude/beadle-public-conversations` at `7305322` (main `60df944`), captured twice and identical at `--tol 0`. It is `baseline_2246dbe` plus playtest 73956's fix (Michael, Dec 21): a meeting someone saw after the player's choice is marked `after` on the witness's belief and on the gossip that carries it, and only those are passed on to the player (the town view already showed the rest).
- **Behaviour is identical on all five seeds.** With `--ignore engine,after`, every record matches `baseline_2246dbe` at `--tol 0`; the passive golden player never asks the questions the fix touches.
- **What diverged (data only):** the new `after` key on meeting beliefs and on meeting gossip in NPCs' hearsay, from day 1 on 54875, 692, 900 and 98933; 42 is identical.

### Earlier baseline (Dec 20, fewer bare accusations from evil): `baseline_2246dbe` (replaced Dec 21)

`tools/golden/baseline_2246dbe/` is a local Linux capture of `claude/beadle-bare-accuse-tune` at `2246dbe` (main `1dffa3d`), captured twice and identical at `--tol 0`. It is `baseline_f4881f1` with `BARE_ACCUSE_HOLD` 0.40 → 0.55. With nothing to cite or borrow against its frame, evil now holds its tongue a little over half the time rather than accuse on "something's off" alone (Michael, Dec 20; the Dec 20 sweep).
- **42, 692 and 900 are identical.**
- **54875 (10 NPCs):** diverges at refresh #52 (day 2). The same two souls hang, in the other order: Isolde (the Changeling) on day 2, nominated by Odette, then Agnes (the Revenant) on day 3, nominated by Dorian. Before, Agnes hanged on day 2 and Isolde on day 3. Still running on day 4.
- **98933 (10 NPCs):** diverges at refresh #48 (day 2); beliefs move. Agnes still hangs on day 3, nominated by Merrin; still running on day 4.

### Earlier baseline (Dec 20, vote explanations said once a meeting): `baseline_f4881f1` (replaced Dec 20)

`tools/golden/baseline_f4881f1/` is a local Linux capture of `claude/vote-line-variety` at `f4881f1` (main `e22126c` merged in, after Beadle's #1168), captured twice in parallel and identical at `--tol 0`. It is `baseline_60754c1` plus what voters say after a ballot (playtest 58715; Michael, Dec 20): each vote explanation is given once per meeting, by its first speaker; a close yes ("Aye, though it was a close thing") is voiced only when the vote carried; voice variants are picked by speaker as well as by line; and a voter kept quiet files no "readings agree" card (Codex on #1164).
- **Behaviour is identical on all five seeds.** Ignoring reply text, the meeting's new `said` record and the held-back cards (`--ignore engine,reply,said,board,resistance_facts`), every record matches `baseline_60754c1` at `--tol 0`: every refresh, random-stream state, nomination, vote, hanging and outcome.
- **What diverged (text, one stored record, two cards):** the meeting gains `said` entries for vote lines (`vote:<key>`). Replies change where a variant pick moved or a line is now held back: 42 (record 75), 54875 (101), 692 (32), 900 (57) and 98933 (88). In 98933 Merrin's "Aye, though…" no longer follows Agnes's failed nomination. In 42, two "readings agree" cards from voters who stayed quiet are gone (day 3).
- **Outcomes, unchanged** from `baseline_60754c1` (below).

### Earlier baseline (Dec 20, playtest 58715 fixes: repeated answers and the pair rebuttal): `baseline_60754c1` (replaced Dec 20)

`tools/golden/baseline_60754c1/` is a local Linux capture of `claude/beadle-repeat-answers` at `60754c1` (main `f284f17` merged in), captured twice and identical at `--tol 0`. It is `baseline_4e01b03` plus Beadle's playtest 58715 fixes. A pair reading is rebutted once per accuser, partner and proof, not once per reading. Repeated night answers are said as repeats. A night confession's card keeps its night. The podium stands by an earlier home account. A first home account pressed with a sighting acknowledges it. An empty lookout on a night-walking claimant's block can be pressed. Unrequited lines carry their burden.
- **42, 54875, 692 and 98933 are identical.**
- **900 (7 NPCs):** behaviour is identical; only two replies differ. At the day-3 meeting, Constance (the Demon, bluffing Seer) no longer rebuts Greta's pair reading a second time, having already rebutted that pair. The reveal therefore counts 7 of her lies, not 8. Constance still hangs on day 3, nominated by Jory, and good wins on day 3.

### Earlier baseline (Dec 20, a turned soul's good self knows its own burden): `baseline_4e01b03` (replaced Dec 20)

`tools/golden/baseline_4e01b03/` is a local Linux capture of `claude/lantern-own-burden-shadow` at `4e01b03` (main `638c9cd`), captured twice in parallel and identical at `--tol 0`. It is `baseline_c4c4c52` plus one fix (playtest 58715, note 8): an evil soul's cover mind now passes the judge its real self's known burden. Before, it passed none, so a burdened soul turned by the Revenant's curse ruled itself out as the holder.
- **42, 692, 900 and 98933 are identical.**
- **54875 (10 NPCs):** diverges at refresh #152 (day 2, Dorian's cover). Dorian, a good Unrequited holder, is turned when Agnes (the Revenant) hangs on day 2, and his good self now reasons with his burden. The only change in play: on day 3, at Constance's nomination, Dorian rises to say "I don't think it's Constance". After that, board card numbers shift by one. Hangings, the night kill, votes and the random stream's final state are unchanged. Still running on day 4.

### Earlier baseline (Dec 20, a window sighting's card says what its line said): `baseline_c4c4c52` (replaced Dec 20)

`tools/golden/baseline_c4c4c52/` is a local Linux capture of `claude/sighting-detail-field` at `c4c4c52` (Limner's #1146 at `3f60e3f`, main `e08ac80` merged in), captured twice and identical at `--tol 0`. It is `baseline_4774d0d` plus one stored field: a window sighting's card now carries `detail` ("leaving_home" or "street"), the words its line already spoke, for the interface's "near the murder" tag (Michael, Dec 20, via Seneschal). Nothing in the sim, the judge or the Workshop reads it, and it isn't in the fact id.
- **Behaviour is identical on all five seeds.** With `detail` removed from sighting cards, every record matches `baseline_4774d0d` at `--tol 0`.
- **What diverged (stored field only):** board cards and pending meeting case facts for window sightings gain `detail` (first at record 22 in 42, 74 in 54875, 184 in 692, 17 in 900 and 69 in 98933).
- **Outcomes, unchanged** from `baseline_919604d` (below).

### Earlier baseline (Dec 19, Gossip renamed Discretion, inverted): `baseline_4774d0d` (replaced Dec 20)

`tools/golden/baseline_4774d0d/` is a local Linux capture of `claude/discretion-trait` at `4774d0d` (main `0bc6ed2`), captured twice and identical at `--tol 0`. It is `baseline_919604d` with the Gossip trait renamed Discretion and turned over (Michael, Dec 18): the same draw, stored the other way up, and every formula reads it turned back on the deal's 0.01 grid.
- **Behaviour is identical on all five seeds.** With the capture mapped back to the old form (the `discretion` keys read as `gossip`, values as 1 − d, tiers low and high swapped), every record matches `baseline_919604d`: every refresh and suspicion, every random-stream state, nomination, vote, hanging and outcome, and every reply but the lines below. Over 10,000 deals (seeds 1–5000, 7 and 10 townsfolk), each townsperson's talkativeness is bit-for-bit the old Gossip value and the deal's random stream ends in the same state.
- **What diverged (text and stored names only):** each NPC's traced `traits`, `trait_base` and `revealed_traits` hold `discretion` in place of `gossip`, flipped; decision inputs log `discretion`, and the vibes score part is named `indiscretion`. In replies, "You get the measure of …" lines name the trait "(Discretion: low)" where they said "(Gossip: high)", with the description word for word the same (42, 54875, 692 twice, 98933). The end-of-case grimoire's trait line reads "disc high" for "goss low" (900).
- **Outcomes, unchanged** from `baseline_919604d` (below).

### Earlier baseline (Dec 19, the Revenant as the Minion frame): `baseline_919604d` (replaced Dec 19)

`tools/golden/baseline_919604d/` is a local Linux capture of `claude/beadle-revenant-frame` at `919604d` (main `23594be` merged in), captured twice and identical at `--tol 0`. It is `baseline_1cbc690` plus the Revenant as the Minion frame (Michael, Dec 18): while its curse is ready, evil's voices push their own Revenant as the Minion frame instead of the innocent scapegoat, and they go back to the innocent when the curse isn't ready. The Revenant never pushes itself, and no lie names it the Revenant.
- **42, 692, 900 and 98933 are identical.**
- **54875 (10 NPCs):** diverges at refresh #52 (day 2). Agnes (the Revenant) now hangs on day 2, nominated by her teammate Dorian, and her curse fires. Isolde hangs on day 3, nominated by Edda. Before, Isolde hanged on day 2 and Agnes on day 3. Still running on day 4.

### Earlier baseline (Dec 19, truth when the lie gains little): `baseline_1cbc690` (replaced Dec 19)

`tools/golden/baseline_1cbc690/` is a local Linux capture of `claude/beadle-truth-little-gain` at `1cbc690` (main `9307a1f` merged in), captured twice and identical at `--tol 0`. It is `baseline_6ebdff3` plus truth when the lie gains little (Michael, Dec 18): a fresh made-up Seer, Dowser, Archivist or Magistrate reading that would move the town's suspicion of evil's frame by less than `LIE_GAINS_LITTLE` (0.02) is swapped for a reading of the same gift that evil knows is true. The swap happens only when that reading is safe for the team, doesn't point straight at a teammate, and doesn't clear anyone its earlier lies implicated.
- **42, 54875 and 900 are identical.**
- **692 (10 NPCs):** no swap: Fenwick, bluffing Seer, had a true reading that qualified, but it would have cleared someone Fenwick's earlier readings implicated, so the lie stands. The game diverges on day 3, from the random draws used to list the gift's other readings. Hollis (the Demon) still hangs on day 3, now nominated by Bart where Odette did; still running on day 4.
- **98933 (10 NPCs):** diverges at setup, with no swap. A night-0 lie gained little, but no true reading qualified, and listing the gift's other readings used random draws, which shifts the game's random sequence. On day 3 the town now hangs Agnes (the Poisoner), nominated by Merrin, where it hanged Isolde (`surveyor`, good); still running on day 4.

### Earlier baseline (Dec 19, evil's bare accusations): `baseline_6ebdff3` (replaced Dec 19)

`tools/golden/baseline_6ebdff3/` is a local Linux capture of `claude/beadle-bare-accusations` at `6ebdff3` (main `4671ed5` merged in), captured twice and identical at `--tol 0`. It is `baseline_84d88be` plus evil's bare accusations (Michael, Dec 18): with no lie of the team's to cite, evil first borrows a reason the town already has against its frame, and otherwise holds its tongue `BARE_ACCUSE_HOLD` (40%) of the time rather than accuse on "something's off" alone.
- **692 is identical.** The other four diverge at the first meeting where evil speaks against its frame (day 2, afternoon).
  - **42 (7 NPCs):** beliefs move; still no hangings, still running on day 4.
  - **54875 (10 NPCs):** Isolde (the Changeling) still hangs on day 2, nominated by Lian where Odette did. On day 3 the town hangs Agnes (the Revenant) where it hanged Jory (the Demon); her curse turns a yes-voter, and the game runs to day 4 where good won on day 3.
  - **900 (7 NPCs):** Constance hangs on day 3, nominated by Jory, and good wins on day 3, where no one hanged by day 4.
  - **98933 (10 NPCs):** Isolde (`surveyor`, good) still hangs on day 3, nominated by Edda where Dorian did; still running on day 4.

### Earlier baseline (Dec 18, uncertain yes votes hedge): `baseline_84d88be` (replaced Dec 19)

`tools/golden/baseline_84d88be/` is a local Linux capture of `claude/uncertain-yes` at `84d88be` (main `74c4067`), captured twice and identical at `--tol 0`. It is `baseline_e12cf0a` plus the uncertain-yes hedge (Michael, Dec 18): a swing yes within the reluctant friend's closeness margin says it was close, and otherwise the closest close yes on the ballot says "Aye, though it was a close thing for me", at most one hedge per ballot.
- **Behaviour is identical on all five seeds.** Every refresh, every state field, RNG state, nomination, vote, hanging and outcome matches `baseline_e12cf0a`; only the reply text of 2 or 3 meeting votes per seed differs.
- **What diverged:** the hedge lines after a vote. 42: Fenwick ("Aye, though for me the tale nearly turned the other way!"), twice. 54875: Agnes's hedge, and the meeting's lines reordered around it. 692: Agnes (twice) and Nisha. 900: Kiran and Constance. 98933: Merrin's hedge, and Hollis's swing line now "I voted to hang Isolde, though only by a narrow margin: the dead saw them out at night."
- **Outcomes, unchanged** from `baseline_e12cf0a` (below).

### Earlier baseline (Dec 16, the acting layer): `baseline_e12cf0a` (replaced Dec 18)

`tools/golden/baseline_e12cf0a/` is a local Linux capture of `claude/agency-acting-layer` at `e12cf0a` (main `505ddbb8`, after #1047, #1055 and #1056, merged in), captured twice and identical at `--tol 0`. It is `baseline_2d92814` plus the acting layer (Michael, Dec 15: acting layer and attention; Dec 16: lift by badge, nominations graded, no lift for an ungraded citation): a deduction from others' cards counts by how fresh it is in the listener's mind, what an NPC acts on is the judge's value pulled 30% back toward its prior, and a stored case's cards escape that by its Test-juror badge. The vote side moved with it (`VOTE_BASE_NEED` 0.45, `NOMINATION_BASE` 0.57, `NOMINATION_FLOOR` 0.32; the defence and agreement bars keep 0.40 as `SUSPECT_NAMING_FLOOR`). Reasons are measured on the judge's scale (the leave-one-out, and a suspect's reasons gated on the judge's move as well as the acting one), and `REASON_CIRCUMSTANTIAL_MIN_APPLIED` is 0.007. #1047, #1052, #1055 and #1056 left golden as it was. It replaces `baseline_2d92814` (and this PR's earlier capture, `ec12e14`).
- **Fidelity:** before the reason changes, with the defence and agreement bars at the new floor (as the mock had them), this code captured identical at `--tol 0` to the gated mock (`mock/agency-act-attn-votes` with its env flags and #1053 merged) on all five seeds.
- **What diverged from `baseline_2d92814`:** all five seeds, from the first refresh: every listener's suspicion moves (the squash and attention), and the stored refresh items carry `attention` and `lift`.
  - **42 (7 NPCs):** beliefs move; still no hangings, still running on day 4.
  - **54875 (10 NPCs):** the Changeling Isolde still hangs on day 2 (nominated by Odette, not Greta). On day 3 the town hangs Jory, the Demon, where it hanged Agnes (the Revenant); good wins on day 3, where the game ran to day 4.
  - **692 (10 NPCs):** day 2 now ends with no hanging, where Hollis (the Demon) hanged; Hollis hangs on day 3 instead, and Constance (the Poisoner) is no longer hanged; still running on day 4.
  - **900 (7 NPCs):** no hanging, where Constance hanged on day 3 for a good win; still running on day 4.
  - **98933 (10 NPCs):** Isolde (`surveyor`, good) hangs on day 3, where Agnes (the Poisoner) hanged on day 2 and Merrin (`psychologist`, good) on day 3; still running on day 4.

### Earlier baseline (Dec 16, common-knowledge homes and work): `baseline_2d92814` (replaced Dec 16)

`tools/golden/baseline_2d92814/` is a local Linux capture of `claude/common-knowledge-homes` at `2d92814` (main `fb20b592`), captured twice and identical at `--tol 0`. It is `baseline_c1ff768` plus common knowledge (Michael, Dec 15: NPCs know common knowledge from the start): every mind holds the town's home and work cards, built from each person's current home and workplace, and they sit outside a bounded listener's card budget (background, not evidence competing for attention). It replaces `baseline_c1ff768`.
- **Behaviour is identical on all five seeds.** Every belief refresh has the same suspicion for every listener and target, every command the same reply text, and the same nominations, votes, hangings and outcomes as `baseline_c1ff768`.
- **What diverged:** only stored state, from the first refresh on every seed: each mind's held facts, owners and the core's known facts now include the town's home and work cards.
- **Outcomes, unchanged:** 42 no hangings, running on day 4; 54875 Isolde (day 2), Agnes (day 3); 692 Hollis (day 2), Constance (day 3); 900 Constance (day 3), good wins; 98933 Agnes (day 2), Merrin (day 3).
- (An earlier capture on this PR, before the cards were kept out of the budget, also changed one line on 98933: Hollis cited the Surveyor's reading and where Agnes lives instead of Lian's sighting. With the cards outside the budget that line is back as it was.)

### Earlier baseline (Dec 13, spared suspicion): `baseline_c1ff768` (replaced Dec 16)

`tools/golden/baseline_c1ff768/` is a local Linux capture of `claude/spared-suspicion` at `c1ff768` (main `1d3e1a3c`), captured twice and identical at `--tol 0`. It is `baseline_3c34b80` plus spared suspicion (Michael, Dec 13): a living soul who claimed a gift the Demon wants dead, passed over on a night it killed someone else, leans toward evil for every listener, by the gift's worth on the Demon's own kill list (`Connections.spared`). It replaces `baseline_3c34b80`. Codex's fixes on #1012 (the judge values a claim from public facts and per night) left both fresh captures identical to it.
- **What diverged from `baseline_3c34b80`:** all five seeds, from the first refresh after the first Demon kill.
  - **42 (7 NPCs):** beliefs move from the first night on; still no hangings, still running on day 4.
  - **54875 (10 NPCs):** the Changeling Isolde still hangs on day 2. On day 3 the town hangs Agnes (the Revenant, evil, claiming the Gravedigger) instead of Hollis (`medium`, good); still running on day 4.
  - **692 (10 NPCs):** Hollis (the Demon) still hangs on day 2. On day 3 the town hangs Constance (the Poisoner, claiming the Archivist) instead of Odette (`sexton`, good); still running on day 4.
  - **900 (7 NPCs):** beliefs move; the same hanging of Constance and good win on day 3.
  - **98933 (10 NPCs):** before, no one hanged. Now Agnes (the Poisoner, claiming the Dowser) hangs on day 2 and Merrin (`psychologist`, good) on day 3; still running on day 4.

### Earlier baseline (Dec 13, readings caught about others, #1000): `baseline_3c34b80`

`tools/golden/baseline_3c34b80/` is a local Linux capture of `claude/beadle-readings-about-others` at `3c34b80` (main `9bf6a16`, after #992 and #996, merged in), captured twice and identical at `--tol 0`. It is `baseline_b42fa7d` plus readings about others: a reading heard firsthand (in private, or told at the meeting) that names only others, and that the listener's own readings prove false by the "lied about me" gates, costs the teller trust. No rebuttal. It replaces `baseline_b42fa7d` (and #1000's earlier capture, `34a344a`).
- **What diverged from `baseline_b42fa7d`:** one seed, with the same hangings and outcome.
  - **54875 (10 NPCs), from day 3's meeting:** a reading told at the meeting is caught by a listener whose own readings speak to it; trust moves from there. The Changeling Isolde on day 2, Hollis (`medium`, good) on day 3; still running on day 4.
- **Identical to `baseline_b42fa7d`:** 42, 692, 900, 98933.

### Earlier baseline (Dec 13, the reveal's frames and Changeling faces, #992): `baseline_b42fa7d`

`tools/golden/baseline_b42fa7d/` is a local Linux capture of `claude/reveal-frames` at `b42fa7d` (main `66636b7`, with #987 and #997, merged in), captured twice and identical at `--tol 0`. It is `baseline_fde8ca0` plus the reveal's frame history: the text grimoire at a case's end now says "framed as a Minion from day 1" and the like, where it said "evil's scapegoat" or "evil's demon frame", and the Changeling's line lists the faces it wore (Michael, Dec 12). The simulation's new records (`evil_plan["frame_history"]`, written at setup, whenever a frame is picked and after each morning review; `evil_plan["faces_worn"]`) aren't captured and change nothing else. It replaces `baseline_fde8ca0` (and #992's earlier captures `8df049c`, `b922880`, `255b914` and `c91cc31`).
- **What diverged from `baseline_fde8ca0`:** one seed, only in the end-of-game grimoire text.
  - **900 (7 NPCs), record 191 (the game-over screen):** Odette "framed as a Minion on day 2", Lian "framed as a Minion from day 1", Greta "framed as a Minion on day 1", Jory "framed as the Demon from day 1", and the Changeling Kiran's "faces worn: Jory (night before you arrived through the second night)"; the same good win on day 3.
- **Identical to `baseline_fde8ca0`:** 42, 54875, 692, 98933.

### Earlier baseline (Dec 12, no broken reading clears the Demon frame: Augur, Registrar, Rumormonger, Medium, #987): `baseline_fde8ca0`

`tools/golden/baseline_fde8ca0/` is a local Linux capture of `claude/storyteller-demon-frame-rest` at `fde8ca0` (main `ac27148`, after #986, merged in), captured twice and identical at `--tol 0`. It is `baseline_40c774c` plus the rest of Michael's Dec 12 rule: with the Storyteller at work, a broken Augur, Registrar, Rumormonger or Medium reading never clears evil's Demon frame. It replaces `baseline_40c774c`.
- **What diverged from `baseline_40c774c`:** seed 692 only.
  - **692 (10 NPCs), from the first night:** Lian's broken Rumormonger said "one of Constance and Odette is Delusional", and Odette (`sexton`, good) is the Demon frame. It now names Agnes. Before, Hollis (the Demon) hanged on day 3. Now Hollis hangs on day 2, and Fenwick, the Scion, takes over as the Demon (the expected succession, as in earlier baselines for this seed). Odette hangs on day 3; still running on day 4.
- **Identical to `baseline_40c774c`:** 42, 54875, 900, 98933.

### Earlier baseline (Dec 12, pair readings answered with a Demon death or a proven-innocent partner): `baseline_40c774c`

`tools/golden/baseline_40c774c/` is a local Linux capture of `claude/beadle-pair-reading-rebuttal` at `40c774c` (main `ee093ed`; the docs-only #983 and #984 since merged in), with Herald's voiced `rebut_reading_*` lines, and only readings that point toward evil at both of the pair answered (not a "no", not a Night Watch's passers-by; Codex on #986). Captured twice and identical at `--tol 0`. It replaces #986's first capture, `baseline_3c6172b`. It is `baseline_6ea5186` plus pair-reading rebuttals: a soul named in a public two-person reading, whose partner died to the Demon or is proven innocent, says so at the meeting, once per reading; evil answers too as cover, except against a teammate's reading. Spoken only: no new fact or case-board card. It replaces `baseline_6ea5186`.
- **What diverged from `baseline_6ea5186`:** all five seeds, each where a rebuttal is first spoken, with the same hangings and outcome.
  - **42 (7 NPCs), from day 3's meeting:** Agnes and Dorian each answer one of Merrin's two Seer readings (Nisha died to the Demon); no hanging; still running on day 4.
  - **54875 (10 NPCs), from day 2's meeting:** the Changeling Isolde on day 2, Hollis (`medium`, good) on day 3; still running on day 4.
  - **692 (10 NPCs), from day 3:** Merrin and Odette answer Constance's and Fenwick's readings (Agnes died to the Demon); Hollis hangs on day 3; still running on day 4.
  - **900 (7 NPCs), from day 3's meeting:** Jory answers Constance's reading (Odette died to the Demon); Constance hangs, a good win on day 3.
  - **98933 (10 NPCs), from day 3's meeting:** no hangings; still running on day 4.

### Earlier baseline (Dec 12, caught lying about someone else, #981): `baseline_6ea5186`

`tools/golden/baseline_6ea5186/` is a local Linux capture of `claude/beadle-caught-lying-others` at `6ea5186` (main `ba1817b`, with Lantern's #982, merged in), captured twice and identical at `--tol 0`. It is `baseline_e4af915` plus caught lying about someone else: an NPC that saw Y elsewhere on a night trusts a teller who placed Y out somewhere no walk of Y's could also pass less, and answers at the meeting; evil judges through its cover mind. It replaces `baseline_e4af915` (and #981's earlier captures `ad66cba` and `07f3bcd`).
- **What diverged from `baseline_e4af915`:** two seeds, each with the same hangings and outcome: beliefs and trust move after a caught lie.
  - **54875 (10 NPCs), from day 2:** the Changeling Isolde on day 2, Hollis (`medium`, good) on day 3; still running on day 4.
  - **98933 (10 NPCs), from day 2's meeting:** no hangings; still running on day 4.
- **Identical to `baseline_e4af915`:** 42, 692, 900.

### Earlier baseline (Dec 12, the Changeling never walks as itself, Muse #7, #963): `baseline_e4af915`

`tools/golden/baseline_e4af915/` is a local Linux capture of `claude/changeling-walk-rate` at `e4af915` (main `77d9930`, after #971 and #974, merged in), captured twice and identical at `--tol 0`. It is `baseline_57817fe` plus the Changeling walk-rate split: on a Changeling script, a glimpse that may be a stolen face can't see a Minion's disguised walks as the person; Vigils, traces and toll nights still see every walk (Michael, Dec 12, option (a)). It replaces `baseline_f24b74e`, #963's earlier capture.
- **What diverged:** every seed, from record 1 (an evil shadow's first-day beliefs read the movement model).
  - **98933 (10 NPCs):** before, Isolde (`surveyor`, good) hanged on day 2. Now no one hangs by day 4.
  - **42, 54875, 692 and 900:** beliefs shift, with the same hangings and outcomes (42: no hanging by day 4; 54875: Isolde on day 2 and Hollis on day 3; 692: Hollis on day 3; 900: Constance, a good win on day 3).

### Earlier baseline (Dec 12, two frames step 3: the brakes): `baseline_57817fe`

`tools/golden/baseline_57817fe/` is a local Linux capture of `claude/beadle-frames-brakes` at `57817fe` (on main `4c9ec3e`; #973 since merged in, a test-only change), captured twice and identical at `--tol 0`. It is `baseline_ff89437` plus the brakes: once evil notices the town already suspects a frame plenty (`FRAME_PLENTY` 0.6, on the Demon's Insight roll), its lies, plants and accusations go to the other frame, or spare everyone when both are; and two evil members don't publicly accuse the same frame on the same day. It replaces `baseline_ff89437`.
- **What diverged:** four seeds.
  - **42 (7 NPCs), from day 3:** the same outcome: no hanging; still running on day 4.
  - **54875 (10 NPCs), from day 2:** the Changeling Isolde still hangs on day 2, but on day 3 the town hangs Hollis (`medium`, good) instead of Jory (`demon`); still running on day 4, where it was a good win on day 3.
  - **692 (10 NPCs), from day 2:** nobody hangs on day 2 (it was Merrin, `veteran`, good), and on day 3 Hollis (`demon`) hangs instead of Constance (`poisoner`); still running on day 4.
  - **98933 (10 NPCs), from day 2:** Isolde (`surveyor`, good) still hangs on day 2; the same deaths.
- **Identical to `baseline_ff89437`:** 900.

### Earlier baseline (Dec 12, two frames step 2: a reading's identity includes what it says): `baseline_ff89437`

`tools/golden/baseline_ff89437/` is a local Linux capture of `claude/beadle-frames-readings` at `ff89437`, captured twice and identical at `--tol 0`. It is `baseline_dc3dba3` plus whom each public reading points toward evil and speaks for, added to its identity, so a Medium's made-up relay credited to a dead teller isn't taken for the teller's real reading. It replaces `baseline_dc3dba3`.
- **What diverged:** all five seeds, from day 1's meeting, only in the identity data on public reading events. With that field ignored all five are identical to `baseline_dc3dba3`.

### Earlier baseline (Dec 12, two frames step 2: readings matched by identity): `baseline_dc3dba3`

`tools/golden/baseline_dc3dba3/` is a local Linux capture of `claude/beadle-frames-readings` at `dc3dba3`, captured twice and identical at `--tol 0`. It is `baseline_e3a2712` plus one change: a public reading event now carries the reading's identity (its gift, teller and the night it was made; a Medium's relay carries the relayed reading's), and the frame choice counts a reading as heard only when that same reading was told, not another telling that names the same pair. It replaces `baseline_e3a2712`.
- **What diverged:** all five seeds, from day 1's meeting, because the public reading events now carry the identity data. Ignoring that field, 42, 54875 and 900 move from day 2, 692 from day 2's meeting and 98933 from day 4. Every seed keeps the same winner, the same hangings and the same votes as `baseline_e3a2712`.

### Earlier baseline (Dec 12, two frames step 2: choosing from readings): `baseline_e3a2712`

`tools/golden/baseline_e3a2712/` is a local Linux capture of `claude/beadle-frames-readings` at `e3a2712` (main after #971 merged in), captured twice and identical at `--tol 0`. It is `baseline_4bd56d3` plus two frames, step 2: a true reading the town has heard (from its teller, a Medium, or a friend relaying it after a death) leans the good souls it could mean toward the frame its gift speaks to (`FRAME_READING_LEAN` 0.3), noticed on the Demon's Insight roll; a Medium's copy isn't counted again. It replaces `baseline_80ecad2`, #972's earlier capture.
- **What diverged:** four seeds, each with the same outcome. Evil weighs its frames differently, so beliefs and later choices move.
  - **42 (7 NPCs), from day 2:** no hanging; Nisha and Dorian die in the night; still running on day 4.
  - **54875 (10 NPCs), from day 2:** the Changeling Isolde hangs on day 2 and Jory (`demon`) on day 3, a good win.
  - **900 (7 NPCs), from day 2:** Constance (`demon`) hangs on day 3, a good win.
  - **98933 (10 NPCs), from day 4:** Isolde (`surveyor`, good) hangs on day 2; the same deaths.
- **Identical to `baseline_4bd56d3`:** 692.

### Earlier baseline (Dec 12, C14: the Changeling walks as itself on its own block): `baseline_4bd56d3`

`tools/golden/baseline_4bd56d3/` is a local Linux capture of `claude/beadle-changeling-own-block` at `4bd56d3` (main `f2d81ba`, after #961 and #970, merged in), captured twice and identical at `--tol 0`. It is `baseline_e61290b` plus C14 (Michael, Dec 12): the Changeling walks in its own face on its own block and puts on the stolen face as it leaves its street; the owner of the stolen face can see it leave home there (Codex on #971).
- **What diverged:** two seeds, with the same outcomes.
  - **54875 (10 NPCs), from the meta record** (the night-0 sightings draw differently): the Changeling Isolde hangs on day 2 and Jory (`demon`) on day 3, a good win, as before; the night kills swap order (Dorian night 1, Edda night 2).
  - **98933 (10 NPCs), from record 256 (day 4, Bart's refresh):** beliefs move late; the same hanging (Isolde, `surveyor`, day 2) and the same deaths.
- **Identical to `baseline_e61290b`:** 42, 692 and 900.

### Earlier baseline (Dec 12, the Psychologist pair weighed per world, F25, #961): `baseline_e61290b`

`tools/golden/baseline_e61290b/` is a local Linux capture of `claude/psychologist-pair` at `e61290b` (main `586d12b`, after #955, merged in), captured twice and identical at `--tol 0`. It is `baseline_0ae6a47` plus F25: every listener weighs a Psychologist's "one of these two statements was false" per world, with no answer needed. It replaces `baseline_e0a2f83`, #961's earlier capture.
- **What diverged:** three seeds, each from its first refresh that reads a Psychologist's pair.
  - **54875 (10 NPCs), from record 32 (day 1, Isolde's covered refresh):** the same hangings, Isolde (`changeling`, evil) on day 2 and Jory (`demon`) on day 3, a good win on day 3. Jory now votes against Isolde's hanging; the capture is 25 records longer.
  - **900 (7 NPCs), from record 22 (day 1, Lian's refresh; Lian is the Psychologist):** before, no one hanged and the game was still running on day 4. Now Constance (`demon`) hangs on day 3, nominated by Lian: a good win on day 3.
  - **98933 (10 NPCs), from record 56 (day 1, Merrin's refresh; Merrin is the Psychologist):** the same day-2 hanging of Isolde (`surveyor`, good). Merrin is no longer hanged on day 3; no one hangs on day 3, and the game is still running on day 4.
- **Identical to `baseline_0ae6a47`:** 42 and 692.

### Earlier baseline (Dec 12, two frames step 1): `baseline_0ae6a47`

`tools/golden/baseline_0ae6a47/` is a local Linux capture of `claude/beadle-two-frames` at `0ae6a47` (main `7c748c5`, after #966, #958, #967 and #959, merged in), captured twice and identical at `--tol 0`; a capture before #959 was merged in (main `4a47f62`) was identical too. It is `baseline_7892b03` plus two frames, step 1, with every Codex fix on #955: evil keeps a Demon frame beside its scapegoat (the Minion frame), each lie and voice goes to its frame, the Minion frame is spared at night only half as much, the Changeling wears the Demon frame, and no evil plant clears the Demon frame. It replaces `baseline_4caecac`, #955's earlier capture.
- **What diverged:** every seed, from record 1 (the plan names a Demon frame, and the made-up first readings aim at the frames).
  - **42 (7 NPCs):** before, Isolde (`poisoner`, evil) hanged on day 3. Now no one hangs; the night deaths are Nisha (night 2) and Dorian (night 3), and the game is still running on day 4.
  - **54875 (10 NPCs):** before, Lian (`martyr`, good) hanged on day 3. Now Isolde (`changeling`, evil) hangs on day 2 and Jory (`demon`) on day 3: a good win on day 3.
  - **692 (10 NPCs):** the same day-2 hanging of Merrin (`veteran`, good), then Constance (`poisoner`, evil) hangs on day 3; Agnes dies on night 2 instead of Odette.
  - **900 (7 NPCs):** before, Greta (`dowser`, good) hanged on day 2. Now no one hangs and Greta dies on night 1 instead of Jory.
  - **98933 (10 NPCs):** the same day-2 hanging of Isolde (`surveyor`, good); Merrin (`psychologist`, good) hangs on day 3 instead of Nisha (`seer`, good), and the night kills change (Lian, Bart, Hollis).

### Earlier baseline (Dec 12, Michael's bluff rule after Codex): `baseline_7892b03`

`tools/golden/baseline_7892b03/` is a local Linux capture of `claude/beadle-demon-walk-bluff` at `7892b03` (on #964, main `6b330bb`), captured twice and identical at `--tol 0`. It is `baseline_a0a642d` plus the Codex fix on #966: the two-games-in-three roll for the lone walking gift now applies even when the deal hands the Demon that gift first (before, it kept it every time); when the roll fails it bluffs the first gift that stays at home. The extra roll shifts the dice from setup on. The same commit places the player at an NPC's door when an NPC at home approaches them (no golden seed reaches that).
- **What diverged:** **42 (7 NPCs), from the meta record.** Before, Merrin (the Demon) bluffed the Medium and hanged on day 3, a good win. Now the roll fails: Merrin bluffs the Seer and Isolde (the Poisoner) the Medium; Isolde hangs on day 3, and the game is still running on day 4 when the capture ends.
- **Identical to `baseline_a0a642d`:** 54875, 692, 900 and 98933.

### Earlier baseline (Dec 12, Michael's bluff rule): `baseline_a0a642d`

`tools/golden/baseline_a0a642d/` is a local Linux capture of `claude/beadle-demon-walk-bluff` at `a0a642d` (on #964, main `6b330bb`), captured twice and identical at `--tol 0`. It is `baseline_5b4582b` plus Michael's Dec 12 bluff rule: the Changeling's bluff has no lean (his Dec 10 stay-at-home preference is gone), and when the bluff pool holds only one gift that walks at night the Demon takes it about two games in three (`DEMON_LONE_WALK_BLUFF` 0.65).
- **What diverged:** two seeds, from the meta record (the bluffs are dealt differently).
  - **54875 (10 NPCs):** main hanged Edda (`archivist`, good) on day 2. Now no one hangs, and the night kills change (Edda, Dorian, then Greta and Lian on night 3).
  - **900 (7 NPCs):** main hanged Kiran (`changeling`, evil) on day 3. Now Greta (`dowser`, good) hangs on day 2, and the night kills change (Jory, Odette, Lian).
- **Identical to `baseline_5b4582b`:** 42, 692 and 98933.

### Earlier baseline (Dec 12, rechecking evil's lies, PR #916): `baseline_5b4582b`

`tools/golden/baseline_5b4582b/` is a local Linux capture of `claude/vagabond-lie-recheck` at `5b4582b` (main merged in after #913), captured twice and identical at `--tol 0`. It is `baseline_3de2bf2` plus #916: evil rechecks a fabricated reading it hasn't told yet (a ward announcement now counts as proving someone innocent), and a reading it holds back is marked unlisted and logged.
- **What diverged:** every seed from record 1, but only by a new field: each vetted fabricated reading now records which deal it was checked against (`vet/record`). Ignoring that field (`--ignore vet`), only **54875 (10 NPCs), from record 147 (day 3)** differs: Agnes (`revenant`, evil, bluffing Gravedigger) now keeps a made-up reading back, unlisted ("Edda, whom we hanged, was the Revenant"), and the capture is one record shorter. Every seed's deaths and hangings are unchanged.
- **Identical to `baseline_3de2bf2` apart from `vet/record`:** 42, 692, 900 and 98933.

### Earlier baseline (Dec 12, #913 with #917 merged in): `baseline_3de2bf2`

`tools/golden/baseline_3de2bf2/` is a local Linux capture of `claude/vagabond-bluff-and-martyr` at `3de2bf2`, which is `972dfb8` with main merged in after #917 (the Demon-first kill-proof rule), captured twice and identical at `--tol 0`. #917 alone left golden unchanged, but together with #913 one seed moves.
- **What diverged:** **98933 (10 NPCs), from record 22 (day 1):** the first night's kill moves to Bartholomew (`rumormonger`). Isolde (`surveyor`, good) hangs on day 2, as on main before #913, and Nisha (`seer`, good) hangs on day 3; Merrin and Odette die in the night.
- **Identical to `baseline_972dfb8`:** 42, 54875, 692 and 900.

### Earlier baseline (Dec 12, the Martyr's protection and the bluff review, PR #913): `baseline_972dfb8`

`tools/golden/baseline_972dfb8/` is a local Linux capture of `claude/vagabond-bluff-and-martyr` at `972dfb8` (main merged in), captured twice and identical at `--tol 0`. It is `baseline_433df08` plus #913: a declared Martyr the speaker spares is no longer the Lookout's top suspect, nor the block a voter falls back on, and a silenced Martyr spares no one.
- **What diverged:**
  - **900 (7 NPCs), from record 1:** the first night's kill moves (Lian, `psychologist`, instead of Jory). Main hanged Greta (`dowser`, good) on day 2; now no one hangs on day 2, Greta dies in the night, and Kiran (`changeling`, evil, bluffing Martyr) hangs on day 3.
  - **54875 (10 NPCs):** the same day-2 hanging of Edda (`archivist`, good); main then hanged Isolde (`changeling`, evil) on day 3, and now no one hangs on day 3 and Hollis (`medium`) dies in the night instead of Lian (`martyr`).
  - **98933 (10 NPCs):** main hanged Isolde (`surveyor`, good) on day 2; now no one hangs, and the night kills change (Merrin on night 2, Nisha on night 3).
- **Identical to `baseline_433df08`:** 42 and 692.

### Earlier baseline (Dec 12, one stolen face a night, PR #911, with Codex's fixes): `baseline_433df08`

`tools/golden/baseline_433df08/` is a local Linux capture of `claude/vagabond-one-face` at `433df08`, captured twice and identical at `--tol 0`. It is `baseline_ff01c4c` plus the review fixes: a doubted admission, Unrequited claim or walking-gift claim explains a glimpse only as far as it's believed; only an innocent glimpsed that night keeps the whole face chance in source doubt.
- **What diverged:** **692 (10 NPCs), from day 2:** suspicion shifts under 0.001 (the Poisoner reasoning now weighs a doubted walking-gift claim). The same outcome: Merrin (`veteran`, good) hanged 7–2 on day 2; still running on day 4.
- **Identical to `baseline_ff01c4c`:** 42, 54875, 900 and 98933.

### Earlier baseline (Dec 11, one stolen face a night, PR #911): `baseline_ff01c4c`

`tools/golden/baseline_ff01c4c/` is a local Linux capture of `claude/vagabond-one-face` at `ff01c4c`, with main at `2e71358` merged in (#907 and everything before it), captured twice and identical at `--tol 0`. It adds PR #911: with a Changeling on the script, a glimpse of someone publicly proven innocent uses up most of that night's stolen face for everyone else seen that night (with Lantern's fixes from Argon's review).
- **What diverged** (each from the first night a Changeling's face could be read):
  - **42 (7 NPCs), from the first night:** small suspicion shifts. The same outcome: Merrin, the Demon, hanged 3–2 on day 3 and good won.
  - **54875 (10 NPCs), from the first night:** the same outcome: Edda, the Archivist (good), hanged on day 2 and Isolde, the Changeling, on day 3; still running on day 4.
  - **692 (10 NPCs), from the second night:** the same outcome: Merrin (`veteran`, good) hanged 7–2 on day 2; still running on day 4.
- **Identical to `baseline_25dd816`:** 900 and 98933.
- **Stability:** two local Linux captures were identical at `--tol 0`; this PR's CI run compares another.

### Earlier baseline (Dec 11, support speeches, PR #907): `baseline_25dd816`

`tools/golden/baseline_25dd816/` is a Linux capture of `claude/vagabond-support-voices` at `25dd816`, with main at `37f7ad8` merged in (#908 and everything before it). It is `baseline_2c07151` plus #907: bystanders speak up at nominations about twice as often, nobody repeats their own accusation as a speech, and every voice has its own support lines (Michael's wording for Lian's and Edda's, Dec 11).
- **What diverged** (each at the first nomination where someone newly speaks, or only draws for it):
  - **42 (7 NPCs), from day 2:** the same outcome: Merrin, the Demon, hanged 3-2 on day 3 and good won.
  - **54875 (10 NPCs), from day 1:** the same outcome: Edda, the Archivist (good), hanged on day 2 and Isolde, the Changeling, on day 3; still running on day 4.
  - **692 (10 NPCs), from day 1:** a different game. Merrin (`veteran`, good) is hanged 7-2 on day 2, nominated by Hollis (the Demon), and nobody hangs on day 3; still running on day 4. Before, Hollis was hanged on day 3 and good won.
  - **900 (7 NPCs), from day 1:** the same outcome: Greta, the Dowser (good), hanged on day 2; still running on day 4.
  - **98933 (10 NPCs), from day 2:** Isolde, the Surveyor (good), is still hanged on day 2, but Agnes, the Poisoner, isn't hanged on day 3; still running on day 4.
- **Stability:** two Linux captures were identical at `--tol 0`.

### Earlier baseline (Dec 11, the Martyr rare in readings, PR #908): `baseline_2c07151`

`tools/golden/baseline_2c07151/` is a Linux capture of `claude/vagabond-martyr-readings` at `2c07151`, with main at `346a79d` merged in (#909, #910, #914, #915 and #922). It replaces `baseline_07c3418`, which captured the branch before those merges: on main they moved only seed 54875, from day 4 (a few listeners' suspicion by a hair), with the same outcome. Lantern's belief fixes (`4113450`) moved nothing. It is `baseline_3e82111` plus #908 (Michael, Dec 10; playtest 73881, note 3), with Quill's `hold_back` fix. The Martyr, and for the Chronicler anyone a Martyr's save proved good, is rare in the Clerk's, Archivist's and Chronicler's readings, whatever the lean. A Martyr's save proves a Clerk's reading. The new draws shift the Storyteller's stream, so every seed diverges from its first day, but only one outcome changes.
- **What diverged:** all five seeds, from day 1.
  - **54875 (10 NPCs):** Edda, the Archivist (good), hanged on day 2, and Isolde, the Changeling, on day 3; still running on day 4. It was Edda on day 3 alone.
  - **42 (7 NPCs):** the same outcome: Merrin, the Demon, hanged on day 3 and good won.
  - **692 (10 NPCs):** the same outcome: Hollis, the Demon, hanged on day 3 and good won.
  - **900 (7 NPCs):** the same outcome: Greta, the Dowser (good), hanged on day 2; still running on day 4.
  - **98933 (10 NPCs):** the same outcome: Isolde, the Surveyor (good), on day 2 and Agnes, the Poisoner, on day 3; still running on day 4.
- **Stability:** two Linux captures were identical at `--tol 0`.

### Earlier baseline (Dec 10, Seer doubted yes & pressing, PR #899): `baseline_3e82111`

`tools/golden/baseline_3e82111/` is a Linux capture of `claude/vagabond-seer-reveal` at `3e82111` (main at `b8d7b44`), taken from CI run `48472497958`. It adds PR #899 (Seer doubted "yes" caveats/naming, podium press & outing privacy fix, plus the Codex ordinary-testimony late-doubt fix) on top of `#902`, `#898`, `#900`.
- **What diverged** (passive players never press, so only the Seer `"yes"` caveat/call-out changes fire):
  - **42 (7 NPCs), from day 2:** Isolde (`poisoner` bluffing `seer`) tells a `"yes"` on Nisha & Agnes and names her scapegoat Nisha with `seer_yes_names`, spending her accusation there (`called_out`) and shifting day 2 accusations (Fenwick accuses Merrin earlier). On day 3, Kiran (`clerk`) nominates Merrin (`demon`), who is hanged 3–2 (`good` wins on day 3); under `baseline_746342d`, Isolde nominated Kiran (`clerk`), Kiran hanged on day 3, and the game reached day 4.
  - **692 (10 NPCs), from day 2:** Fenwick (`scion` bluffing `seer`) tells two `"yes"` readings on Agnes & Merrin and names his scapegoat Merrin with `seer_yes_names`, shifting who leads the Merrin accusation (Fenwick before Agnes). Hollis (`demon`) is still hanged on day 3 (5–3) and `good` wins on day 3.
  - **900 (7 NPCs), from day 2:** Constance (`demon` bluffing `seer`) tells a `"yes"` on Odette & Greta and names her scapegoat Greta with `seer_yes_names`, pulling Odette & Isolde onto Greta on day 2. Greta (`dowser`) is now hanged on day 2 (nominated by Isolde, 4–2), instead of day 3 (nominated by Constance); still running on day 4.
- **Identical to `baseline_746342d`:** 54875 and 98933.
- **Stability:** this PR's next CI run compares a second Linux capture at `--tol 0`.

### Earlier baseline (Dec 9, playtest 73881 fixes): `baseline_746342d`

`tools/golden/baseline_746342d/` is a Linux capture of `claude/vagabond-73881-fixes` at `746342d` (main at `41e0535`), taken by CI. It is `baseline_1861169` plus eleven fixes from playtest 73881 and their review round.
- **What diverged:**
  - **900 (7 NPCs), from day 2:** glimpses of Kiran, the Changeling, carry `really` on the belief. On the second night Constance, the Demon, kills Lian, the Psychologist, rather than Greta, the Dowser; a lower threat on Greta from the stolen face is the likely reason, not isolated. Greta is now hanged on day 3, where nobody was before; still running on day 4.
  - **692 (10 NPCs), from day 1:** Merrin's trust in the Demonologist falls from 0.52 to 0.48 at the first night, as no secret-keeping trust follows a secret told to the town (the likely cause, not traced). Hollis is still hanged on day 3 and good wins.
  - **54875 and 98933 (10 NPCs), from the first record:** only `really` on the belief of a glimpsed Changeling; the same hangings and day 4 as before.
- **Identical to `baseline_1861169`:** 42.
- **Stability:** this PR's next CI run compares a second Linux capture at `--tol 0`.

### Earlier baseline (Dec 8, reading confirmation by role facts): `baseline_1861169`

`tools/golden/baseline_1861169/` is a Linux capture of `claude/reading-confirm-role-facts` at `1861169` (main at `aa46659`). It is `baseline_edac8bf` plus Argon's #877, with Lantern's review change. A Clerk reading, whose pair nearly always "holds" on alignment alone, now confirms only when the listener knows the named role holds: its own role in the pair, or its own Gravedigger or unassigned Executor reading naming that role. A Registrar "yes" about the listener confirms only on its own role. A Registrar "yes" about someone else still confirms by what the listener believes of that person, as any one-person reading does (Michael, Nov 19).
- **What diverged** (no NPC now gains trust in a Clerk teller from a pair that merely contains someone good):
  - **42 (7 NPCs), from day 1:** Nisha's trust in Kiran falls from 0.86 to 0.74. Kiran, the Clerk (good), is still hanged on day 3; still running on day 4.
  - **900 (7 NPCs), from day 1:** Odette's trust in Jory, the real Clerk, stays at 0.27; it was 0.39, from his reading on Constance and Lian, which held only because Lian is good. His case against Kiran, the Changeling (evil), so weighs less, and on day 3 Odette votes no: Kiran's nomination fails 2 to 3. No one is hanged through day 3; still running on day 4. It was Kiran on day 3.
  - **98933 (10 NPCs), from day 1:** small trust drops; Isolde, the Surveyor (good), hanged on day 2 and Agnes, the Poisoner, on day 3, as before; still running on day 4.
- **Identical to `baseline_edac8bf`:** 54875 and 692.
- **Stability:** two Linux captures were identical at `--tol 0`.

### Earlier baseline (Dec 8, Storyteller batch 5): `baseline_edac8bf`

`tools/golden/baseline_edac8bf/` is a Linux capture of `claude/storyteller-batch5` at `edac8bf` (main at `98f73f8`). It is `baseline_7f772c1` plus Storyteller batch 5 (Michael, Dec 7). Leaning evil, the Burdens are placed where they help evil, and a broken Chronicler, Confessor, Psychologist or Executor gives Michael's reading. The Revenant's curse picks its victim. The Confessor's and Martyr's Marked checks use the per-lean rates.
- **What diverged:**
  - **54875 (10 NPCs), from the deal:** Dorian, the Unrequited Dowser, now loves Isolde, the Changeling (evil), not Greta, the Seer. Edda, the Archivist (good), hanged on day 3; still running on day 4. It was Edda on day 2 and Isolde on day 3.
  - **98933 (10 NPCs), from the second night:** Merrin, the Psychologist, was broken by the Poisoner and now hears two true statements. Isolde, the Surveyor (good), hanged on day 2, and Agnes, the Poisoner, on day 3; still running on day 4. It was Isolde on day 2 and Bart, the Rumormonger (good), on day 3.
- **Identical to `baseline_7f772c1`:** 42, 692 and 900.
- **Stability:** two Linux captures were identical at `--tol 0`.

### Earlier baseline (Dec 7, Storyteller batch 3): `baseline_7f772c1`

`tools/golden/baseline_7f772c1/` is a Linux capture of `claude/storyteller-batch3` at `7f772c1` (main at `6bcb054`, with #851 and #842, merged in). It is `baseline_1b60fa1` plus Storyteller batch 3 (Michael, Dec 6–7): for the Dowser, Surveyor, Magistrate, Monitor and Registrar, Marked registrations and broken readings are now the Storyteller's.
- **What diverged:** seed 900 only (7 NPCs; its deal has a Dowser and a Surveyor), from day 2. Kiran, the Changeling, hanged on day 3; still running on day 4. It was Greta, the Dowser (good), on day 3.
- **Identical to `baseline_1b60fa1`:** 42, 54875, 692 and 98933.
- **Stability:** two Linux captures were identical at `--tol 0`.

### Earlier baseline (Dec 7, meeting silence-breaking): `baseline_1b60fa1`

`tools/golden/baseline_1b60fa1/` is a Linux capture of `claude/beadle-silence-breaking` at `1b60fa1` (main at `5293be8`, with #837, merged in). It is `baseline_5ac0af2` plus the meeting's second pass changes (Michael, Dec 6): "someone ought to say something" opens only the first speaker's turn, and the pass stops once the meeting has `SILENCE_USEFUL_MIN` useful items. Fewer speeches at a meeting can shift what the town hears and how it votes. Reactions still come (a rebuttal owed, a rival claim to answer), including those to the turn that reached the quota.
- **What diverged:** only 98933 (10 NPCs), from day 1. Isolde, the Surveyor (good), hanged on day 2, and Bartholomew, the Rumormonger (good), on day 3; still running on day 4. Under `baseline_5ac0af2`, Agnes, the Poisoner, hanged on day 2 and the game was still running on day 4.
- **Identical to `baseline_5ac0af2`:** 42, 54875, 692 and 900.
- **Stability:** two Linux captures were identical at `--tol 0`.

### Earlier baseline (Dec 7, setup choices lean as often as play): `baseline_5ac0af2`

`tools/golden/baseline_5ac0af2/` is a Linux capture of `claude/setup-lean-share` at `5ac0af2` (main at `442cc7c`): `baseline_9a3980d` with `Tuning.Storyteller.SETUP_LEAN_SHARE` raised from 0.36 to 0.65, the same as `LEAN_SHARE` (Michael, Dec 7). The Storyteller's setup and first-night choices now lean its way as often as its choices in play. Golden plays the default Balanced setting, which leans evil at the start, so seeds whose deal has a setup choice that now leans take a different branch from day 1.
- **What diverged:**
  - **900 (7 NPCs):** from day 1. Greta, the Dowser (good), hanged on day 3; still running on day 4. It was: Greta hanged on day 2 and Isolde (Surveyor) on day 3, and evil won on day 3.
  - **98933 (10):** from day 1. Agnes, the Poisoner, hanged on day 2; still running on day 4. It was: Agnes on day 2 and Isolde (Surveyor) on day 3.
- **Identical to `baseline_9a3980d`:** 42, 54875 and 692.
- **Stability:** two Linux captures were identical at `--tol 0`.

### Earlier baseline (Dec 7, lied about me scaled by Confidence): `baseline_9a3980d`

`tools/golden/baseline_9a3980d/` is a Linux capture of `claude/beadle-face-confidence` at `9a3980d` (main at `49237f9`, with #828 and #830, merged in): `baseline_2386ac5` plus the lied-about-me Confidence roll (Michael, Dec 6–7). A listener told it was out on a night it spent at home now sets the Changeling's stolen face aside by a roll on its Confidence and its trust in the teller. Set aside, the lie weighs on the teller almost as it did before the Changeling; kept, the teller keeps the benefit of the doubt. The roll is drawn from its own hash, not the world's stream.
- **What diverged:** two seeds, in a listener's beliefs only. Every hanging and every outcome is the same as `baseline_2386ac5`.
  - **54875 (10 NPCs):** from day 2 (Edda's refresh). Edda, the Archivist (good), hanged on day 2, and Isolde, the Changeling, on day 3; still running on day 4.
  - **98933 (10):** from day 3 (Isolde's refresh). Agnes, the Poisoner, hanged on day 2, and Isolde, the Surveyor (good), on day 3; still running on day 4.
- **Identical to `baseline_2386ac5`:** 42, 692 and 900.
- **Stability:** two Linux captures were identical at `--tol 0`.

### Earlier baseline (Dec 7, Argon's judge fixes A10–A12, #824): `baseline_2386ac5`

`tools/golden/baseline_2386ac5/` is a Linux capture of `claude/pr824-landing` at `2386ac5`: Argon's
`argon/pr695-lantern-judge-fixes` (#824) with main `fac061a` merged in. It is `baseline_a480b77`
plus #824: the Monitor's broken-walked chance named once (A10, no change), a person with no haunts
summoned at their workplace or home (A11, no golden seed has one), and the script's town, Minions
and Demons in the NPC-side public view (A12), which moves the drift below.
- **What diverged:**
  - **42 and 98933:** identical.
  - **54875 (10 NPCs) and 692 (10):** from day 1's meeting, in a public vote's weights (0.5120 to
    0.5115). The NPC-side public view now knows the script's roles.
  - **900 (7):** from day 3's dawn, in Constance's Veteran reading's lift (0.001 to 0.023).
- **Unchanged:** every hanging and outcome. 42: Kiran on day 3. 54875: Edda on day 2 and Isolde
  on day 3. 692: Hollis on day 3; good wins. 900: Greta on day 2 and Isolde on day 3; evil wins.
  98933: Agnes on day 2 and Isolde on day 3.
- **Stability:** two Linux captures were identical at `--tol 0`.

### Earlier baseline (Dec 7, the Breathstealer Demon, #804): `baseline_a480b77`

`tools/golden/baseline_a480b77/` is a Linux capture of `claude/breathstealer-demon` at `a480b77` (main at `b9fe7ee`, with #814, #818 and #819, merged in). It is `baseline_d1a4bf4` plus #804. The Breathstealer leaves the Minions to become an experimental Demon (not dealt in normal games), and the Changeling is now a ready Minion, so the Default script deals from a different Minion pool and every seed's deal changes. The Night Watch now names each face once: a Changeling wearing the face of someone also out on the block made it report that name twice, which the judge rejected.
- **What diverged:** every seed, from its first records (a different deal).
  - **42 (7 NPCs):** Kiran, the Clerk (good), hanged on day 3; still running on day 4.
  - **54875 (10):** Edda, the Archivist (good), hanged on day 2, and Isolde, the Changeling, on day 3; still running on day 4.
  - **692 (10):** Hollis, the Demon, hanged on day 3; good wins on day 3.
  - **900 (7):** Greta, the Dowser (good), hanged on day 2, and Isolde, the Surveyor (good), on day 3; evil wins on day 3.
  - **98933 (10):** Agnes, the Poisoner, hanged on day 2, and Isolde, the Surveyor (good), on day 3; still running on day 4.
- **Against #804's own pre-#818 capture (`baseline_66f5ef7`, an interim capture on this branch, now removed):** identical on every seed when the board is ignored. #814 and #819 move nothing here, and #818 moves only the board, from the first vote.
- **Stability:** two Linux captures were identical at `--tol 0`.

### Earlier baseline (Dec 7, the nomination card): `baseline_d1a4bf4`

`tools/golden/baseline_d1a4bf4/` is a Linux capture of `claude/nomination-vote-card` at `d1a4bf4` (main at `0aa091b`, with #817, merged in): `baseline_fb9179f` plus one board card per nomination in place of the vote card (Michael, Dec 7; BACKLOG "Show the no votes on the vote card"). The card's kind, fields, subjects and text change. Nothing the simulation does changes.
- **What diverged:** on every seed, only the board, from the first vote on.
  - **42 (7 NPCs):** from day 1's vote.
  - **54875 (10):** from day 1's vote.
  - **692 (10):** from day 1's vote.
  - **900 (7):** from day 1's vote.
  - **98933 (10):** from day 2's vote.
- **Unchanged:** every NPC's state, the public log, every hanging and every outcome.
  - 42: Nisha hanged on day 3.
  - 54875: Agnes on day 2.
  - 692: Fenwick on day 3.
  - 900: Kiran on day 3; good wins.
  - 98933: Nisha on day 2 and Isolde on day 3.
- **Stability:** two Linux captures were identical at `--tol 0`.

### Earlier baseline (Dec 7, Storyteller batch 2): `baseline_fb9179f`

`tools/golden/baseline_fb9179f/` is a Linux capture of `claude/storyteller-batch2` at `fb9179f` (main at `c8ddde5` merged in): `baseline_236c3a8` plus the Storyteller's second batch (Michael, Dec 6-7). The Augur now learns at the start of the night and mirrors the Seer. The Archivist's Marked-soul role is now a Storyteller draw, weighted so the Revenant comes up a quarter as often; it was a world draw. So seeds whose deal has an Archivist take one fewer world draw at setup, and everything after shifts. No golden seed deals an Augur, so golden doesn't exercise the Augur change; `test_storyteller_batch2` and the Augur suites do.
- **What diverged:** only the two seeds that deal an Archivist.
  - **54875 (10 NPCs):** from day 1. Agnes, the Revenant, hanged on day 2; still running on day 4.
  - **900 (7):** from its first record (the world's random state after setup). Kiran, the Demon, hanged on day 3; good wins on day 3.
- **Identical to `baseline_236c3a8`:** 42, 692 and 98933 (no Archivist or Augur in their deals).
- **Stability:** two Linux captures were identical at `--tol 0`.

### Earlier baseline (Dec 6, Storyteller batch 1): `baseline_236c3a8`

`tools/golden/baseline_236c3a8/` is a Linux capture of `claude/storyteller-batch1` at `236c3a8` (main with #797 merged in): `baseline_5c08724` plus the Storyteller's first batch of roles (Michael, Dec 6). The Seer's Red Herring (chosen once the deal is done), Marked registrations for the Seer, Gravedigger, Executor and Archivist, a broken Seer's answer, and the Clerk's and Archivist's readings are now the Storyteller's choices, drawn from its own random stream, so seeds whose deal has one of those roles take fewer world draws at setup and everything after shifts. It also carries a judge cache fix: the listener's own burden is in CaseEval's compile key (found by `test_connections_cache`), which moves no golden seed by itself.
- **What diverged:**
  - **42, 54875, 900, 98933:** from their first record (the world's random state after setup).
    - **42 (7 NPCs):** Nisha, the Dowser (good), hanged on day 3; still running on day 4.
    - **54875 (10):** Agnes, the Revenant, hanged on day 2, and Isolde, the Breathstealer, on day 3; still running on day 4.
    - **900 (7):** Jory, the Breathstealer, hanged on day 3; still running on day 4.
    - **98933 (10):** Nisha, the Surveyor (good), hanged on day 2, and Isolde, the Gravedigger (good), on day 3; still running on day 4.
  - **692:** identical to `baseline_5c08724` (none of batch 1's choices arise): Fenwick, the Scion, hanged on day 3; still running on day 4.
- **Stability:** two Linux captures were identical at `--tol 0`.

### Earlier baseline (Dec 6, the judge reads a Marked soul's false reading at 65%): `baseline_5c08724`

`tools/golden/baseline_5c08724/` is a Linux capture of `claude/seer-marked-demon` at `5c08724` (main `6952ff6` merged in): `baseline_5b73813` plus
Michael's Dec 6 decision. Every gift whose reading of a Marked soul the judge weighs reads it at `MARKED_CHECK_CHANCE` (0.65): the Seer, Augur,
Gravedigger, Executor, Archivist, Monitor and the counting gifts. Before, it was the even chance. The sim's draws are unchanged.
- **What diverged:** every seed, from its first record. The first refreshes weigh Marked explanations differently, so suspicions move by up to a
  few hundredths.
  - **42, 54875, 692:** the same hangings and the same outcome as `baseline_5b73813`.
  - **900 (7 NPCs):** the same hangings (Jory on day 2, Kiran on day 3), and good wins on day 3. The game ends 7 records sooner (155, not 162).
  - **98933:** the same hangings (Isolde on day 2, Bart on day 3). Bart is nominated by Hollis, not Dorian. Still running on day 4.
- **Stability:** two Linux captures were identical at `--tol 0`.
- **The Martyr and Registrar** (added later in the same PR, at the same 65%): two captures at `04af67d` (main `ead045c` merged in) are identical to `baseline_5c08724`. No golden seed weighs a Martyr's or Registrar's Marked registration.

### Earlier baseline (Dec 6, the judge reads a Marked soul's role reading at even odds): `baseline_5b73813`

`tools/golden/baseline_5b73813/` is a Linux capture of `claude/gravedigger-marked-even` at `5b73813` (main `afa163f` merged in): `baseline_ab305a9` plus
Michael's option 1 (Dec 6). When a Gravedigger or Executor names a Marked soul's role, the judge allows for it registering evil at
the rules' even chance (`MARKED_EVIL_CHANCE`, as every other gift), not the sim's own 30%. The sim is unchanged.
- **What diverged:**
  - **42, 54875, 900, 98933:** identical to `baseline_ab305a9`.
  - **692:** diverges at record 330 (day 3 evening, Nisha's refresh). Her suspicions move by under a ten-thousandth. The same hanging (Fenwick, day 3, 6 yes); still running on day 4.
- **Stability:** two Linux captures were identical at `--tol 0`.

### Earlier baseline (Dec 6, a reading proven false by what I know): `baseline_ab305a9`

`tools/golden/baseline_ab305a9/` is a Linux capture of `claude/beadle-reading-lie` at `ab305a9` (main `cc8e68c`, with #781 and #784, merged in): `baseline_6c7d913` plus caught lying about me, by a reading (#778; Michael, Dec 6). A good NPC told firsthand a reading that names it trusts the teller less when its judge finds the reading at least 90% likely false (`LIE_PROVEN_MIN`) and what it knows makes that at least 3 times likelier, in odds, than a blank view would (`LIE_PROVEN_LIFT`, new; Lantern's `p_false_prior`, #782).
- **What diverged:**
  - **42, 54875, 900, 98933:** identical to `baseline_6c7d913`.
  - **692:** diverges at record 85 (day 2, Agnes's refresh): trust and suspicion move a little. The same hanging (Fenwick, the Scion, day 3, nominated by Merrin); still running on day 4.
- **Stability:** two Linux captures were identical at `--tol 0`.

### Earlier baseline (Dec 6, the Storyteller deals every case): `baseline_6c7d913`

`tools/golden/baseline_6c7d913/` is a Linux capture of `claude/storyteller-only-deal` at `6c7d913` (main `7d6883d` merged in): `baseline_503a0aa` with the Storyteller's deal as the only deal path (Michael, Dec 6). The pre-Storyteller dealer and the `STORYTELLER_CURATE_DEAL` toggle are gone, and the deal draws from its own random stream, so every seed deals a different town.
- **What diverged:** every seed, from its first record (a different deal):
  - **42 (7 NPCs):** Merrin, the Demon, hanged on day 3: good wins on day 3, as before (on the old deal it was Agnes).
  - **54875:** Constance (good, the Rumormonger) hanged on day 2. On day 3, Lian, the Martyr, takes Dorian's place on the gallows. Still running on day 4.
  - **692:** Fenwick, the Scion, hanged on day 3; still running on day 4.
  - **900 (7 NPCs):** Jory, the Breathstealer, hanged on day 2, and Kiran, the Demon, on day 3: good wins on day 3.
  - **98933:** Isolde (good, the Gravedigger) hanged on day 2, and Bart, the Poisoner, on day 3; still running on day 4.
- **Stability:** two Linux captures were identical at `--tol 0`.

### Earlier baseline (Dec 6, evil truly seen out can call the sighting a lie): `baseline_503a0aa`

`tools/golden/baseline_503a0aa/` is a Linux capture of `claude/beadle-evil-rebut-fresh` at `503a0aa` (main `8cc457c` merged in): `baseline_0980f4b` plus
the rebuttal gap closed (Michael, Dec 6). Evil truly seen out on a night it has given no account of decides on the spot,
with the usual lie-or-stonewall weights, whether to call the sighting a lie; if it does, it rebuts publicly and says it
was home.
- **What diverged:**
  - **42, 54875:** identical to `baseline_0980f4b`.
  - **98933:** diverges at record 8 (day 1). The same two good people are hanged, in the other order: Dorian on day 2, then Bart on day 3 (before: Bart, then Dorian). Still running on day 4.
  - **692:** diverges at record 53 (day 2). The same hangings (Constance day 2, Merrin day 3), one fewer yes for Merrin; still running on day 4.
  - **900:** diverges at record 139 (day 3). The same hanging (Odette, day 3) and a good win on day 3.
- **Stability:** two Linux captures were identical at `--tol 0`.

### Earlier baseline (Dec 6, a known lie is heard at full weight): `baseline_0980f4b`

`tools/golden/baseline_0980f4b/` is a Linux capture of `claude/lie-full-weight` at `0980f4b` (on main `585cff28`): `baseline_26135ee` plus
Lantern's full-weight lie (Michael, Dec 6). A sighting an NPC heard firsthand and knows is false (it was home that night) is weighed in full, not by the trust it was taken in with, and a later doubt about the teller doesn't fade it.
- **What diverged:**
  - **54875, 900, 98933:** identical to `baseline_26135ee`.
  - **42:** diverges at record 44 (day 2, Fenwick's refresh): Fenwick, lied about by Agnes, is surer she is evil. Fenwick now nominates Agnes on day 3 (Dorian did before). The same hanging (Agnes, day 3) and a good win on day 3.
  - **692:** diverges at record 146 (day 3, Merrin's refresh): Merrin is surer Hollis, who lied about it, is evil. The same hangings (Constance day 2, Merrin day 3), still running on day 4.
- **Stability:** two Linux captures were identical at `--tol 0`.

### Earlier baseline (Dec 6, a lie told the town is answered on the spot): `baseline_26135ee`

`tools/golden/baseline_26135ee/` is a Linux capture of `claude/beadle-lied-rebut` at `26135ee` (main `bfe60e3` merged in): `baseline_3a91dac` plus
lie-about-me part 3 (§3a). When a sighting or Night Watch report told at the meeting puts someone out on a night it spent at home, that person gets a turn to say the teller lied, and its home alibi for that night goes public.
- **What diverged:**
  - **54875, 900:** identical to `baseline_3a91dac`.
  - **42:** diverges at record 45 (day 2). Fenwick rebuts Agnes's sighting of it on night 1. The same hanging (Agnes, day 3) and a good win on day 3.
  - **692:** diverges at record 147 (day 3). Merrin rebuts Hollis's sighting of it on night 2. The same hangings (Constance day 2, Merrin day 3), still running on day 4.
  - **98933:** diverges at record 225 (day 3, Hollis's refresh): a Night Watch report naming someone out on a night it spent home is rebutted too. The same hangings (Bart day 2, Dorian day 3), still running on day 4.
- **Stability:** two Linux captures were identical at `--tol 0`.

### Earlier baseline (Dec 5, a known lie is still heard as evidence against its teller): `baseline_3a91dac`

`tools/golden/baseline_3a91dac/` is a Linux capture of `claude/beadle-lie-hearing-weight` at `3a91dac`: `baseline_b4c6d93`
plus a fix to #760. An NPC told a lie about its own night still loses nearly all its trust in the teller, but the lie
itself is weighed at no less than the trust it held less the old flat drop, as before #760, so the steep cut no longer
hides the lie as evidence of the teller's guilt.
- **What diverged:**
  - **54875, 900, 98933:** identical to `baseline_b4c6d93`.
  - **42:** diverges at record 44 (day 2, Fenwick's refresh). The same hanging (Agnes, day 3) and a good win on day 3.
  - **692:** diverges at record 146 (day 3, Merrin's refresh). The same hangings (Constance day 2, Merrin day 3), still running on day 4.
  - **Either way:** suspicion values move a little; no hanging or outcome changes.
- **Stability:** two Linux captures were identical at `--tol 0`.

### Earlier baseline (Dec 5, a firsthand lie costs nearly all trust in the liar): `baseline_b4c6d93`

`tools/golden/baseline_b4c6d93/` is a Linux capture of `claude/beadle-lied-trust` at `b4c6d93`: `baseline_33ee926` plus
lie-about-me part 2 (Michael, Nov 30), on Lantern's part 1 (#758, zero drift). Told directly that it was out on a
night it spent at home, an NPC keeps only 5% of its trust in the teller, scaled by how sure it is
that it wasn't an honest slip. The old 0.1 drop is the floor, and hearsay and readings keep the old drop.
- **What diverged:**
  - **54875, 900:** identical to `baseline_33ee926`.
  - **42:** diverges at record 44 (day 2, Fenwick's refresh). The same hanging (Agnes, day 3) and a good win on day 3.
  - **692:** diverges at record 146 (day 3, Merrin's refresh). The same hangings (Constance day 2, Merrin day 3), still running on day 4.
  - **98933:** diverges at record 165 (day 2, Dorian's refresh). The same hangings (Bart day 2, Dorian day 3), still running on day 4.
  - **Either way:** only NPCs' trust in each other moves on these seeds; no hanging or outcome changes.
- **Stability:** two Linux captures were identical at `--tol 0`.

### Earlier baseline (Dec 5, a doubted reading fades as a whole): `baseline_33ee926`

`tools/golden/baseline_33ee926/` is a Linux capture of `claude/heard-reliability-split` at `33ee926` (main `6361072` merged in): `baseline_f39e641` plus the Test juror fix. A listener's doubt in a reading (its hearing, route and trust in its tellers, poison or Delusion) goes to the role check once, and a doubted reading fades toward saying nothing rather than counting against its teller. A known lie still counts.
- **What diverged:** every seed, from record 1 (day 1 suspicion: a heard reading's teller is credited a little less).
  - **42, 692, 900:** the same hangings and outcomes.
  - **54875:** the game turns. Before: Greta (the Poisoner) on day 2, then Constance (the Demon) on day 3, a good win. After: no hanging on day 2, then Edda (the Revenant) on day 3; still running on day 4.
  - **98933:** the same two good people hanged in the other order: Bart on day 2, then Dorian on day 3 (before: Dorian, then Bart); still running on day 4.
- **Stability:** two Linux captures were identical at `--tol 0`.

### Earlier baseline (Dec 5, no secret-walker allowance in the judge): `baseline_f39e641`

`tools/golden/baseline_f39e641/` is a Linux capture of `claude/no-secret-allowance` at `f39e641` (main `2027e5f` merged in): `baseline_0053875` plus `good_walk_chance` keeping the retired secret errand's share at home, as the movement model already does (no generic "secret walker" allowance).
- **What diverged:** suspicion values only, first at record 3 (98933) to record 51 (692). Every hanging, outcome and day count is unchanged on all five seeds.
- **Stability:** two Linux captures were identical at `--tol 0`.

### Earlier baseline (Dec 4, the Unrequited spell blocks nominating the beloved): `baseline_0053875`

`tools/golden/baseline_0053875/` is a Linux capture of `claude/beadle-spell-nominate` at `0053875` (main `2040d06` merged in): `baseline_1b3e149` plus
the Unrequited spell gap closed (Michael, Dec 4; Steward #695 A1). Under the spell an Unrequited
neither nominates its beloved nor speaks against them from the podium; votes stay exempt.
- **What diverged:**
  - **42, 54875, 692, 900:** identical to `baseline_1b3e149`.
  - **98933:** diverges at record 22 (day 1 meeting, Merrin's refresh). Merrin is the Unrequited, in love with Edda.
    - **Before:** Nisha (good, the Martyr) was hanged on day 2, sparing Dorian.
    - **Now:** Dorian (good) is hanged on day 2, nominated by Merrin, then Bart (good) on day 3.
    - **Either way:** the game is still running on day 4.
- **Stability:** two Linux captures were identical at `--tol 0`.

### Earlier baseline (Dec 4, the game-knowledge rates): `baseline_1b3e149`

`tools/golden/baseline_1b3e149/` is a Linux capture of `claude/game-knowledge-rates` at `1b3e149`: `baseline_8965700` plus Michael's Nov 30 rule that NPCs reason from their own town, not the game's own rates (items 1–6 and 1b; one commit each).
- **What diverged, item by item** (a capture after each golden-moving item):
  - **1 (an own "home" at human rates) and 1b (only on a contested night):** suspicion values move on every seed (from record 1 on 54875, 900 and 98933), but every hanging and outcome is unchanged.
  - **3 (the Hexer and Breathstealer read from presence):** identical; no golden seed has a hex or a silencing.
  - **5 (a minion's night-walk rate from the script, 0.25 to 0.288):** every seed diverges at record 1.
    - **42, 54875 and 900:** the same hangings and outcomes.
    - **692:** the same hangings, still running on day 4 (225 records, from 200).
    - **98933:** Nisha (good) is hanged on day 2 instead of Dorian then Bart (both good), still running on day 4.
  - **6 (a broken Monitor's word is neutral):** identical; no golden seed deals the Monitor.
- **Stability:** two Linux captures were identical at `--tol 0`.

### Earlier baseline (Dec 4, the Archivist's Marked weight): `baseline_8965700`

`tools/golden/baseline_8965700/` is a Linux capture of `claude/archivist-marked-weight` at `8965700`: `baseline_5ebaada5` plus
pricing an Archivist pair explained only by a Marked villager from the sim's own numbers
(`MARKED_EVIL_CHANCE` and the new `ARCHIVIST.marked_real_role_chance`), in place of a flat ×0.50.
- **What diverged:**
  - **42, 692, 900:** identical to `baseline_5ebaada5`.
  - **98933:** diverges at record 1 (Odette's first Archivist reading lifts its pair a little less); the same hangings (Dorian day 2, Bart day 3) and the same day-4 state.
  - **54875:** diverges at record 15 (day 1, Lian's refresh); the game turns. Greta is hanged on day 2 instead of day 3, then Constance on day 3, and good wins on day 3 (it had been still running on day 4).
- **Stability:** two Linux captures were identical at `--tol 0`.

### Earlier baseline (Dec 3, Archivist Marked + Registrar Night 0 slate): `baseline_5ebaada5`

`tools/golden/baseline_5ebaada5/` is the Linux CI capture (`run 47226523689`) of PR #729 (`argon/archivist-marked-registrar-slate` at `5ebaada5`). It is `baseline_86fb658` plus enabling `marked_registers = true` on Archivist (with in-play bias and Marked pair fallback in the solver) and removing the Delusional all-out-of-play Night 0 slate exception on Registrar.
- **What diverged:**
  - **42, 692, 900:** identical to `baseline_86fb658`.
  - **54875:** diverges at record 1 (`dorian`, Day 1 phase 0) because `dorian` is Archivist and `archivist.marked_registers = true` lowers initial belief on his pair (`greta`, `edda`), shifting Greta's execution from Day 2 to Day 3 (`greta` hanged; Day 4 phase 0 `over=false`, 358 records, 307 refreshes vs Day 3 good win in `baseline_86fb658`).
  - **98933:** diverges at record 1 (`odette`, Day 1 phase 0) because Demon `odette` bluffs Archivist and `vet/lift` moves `-0.016 -> -0.008`; same 355 records, 307 refreshes, Day 4 in-progress, and same executions (`[(2, dorian), (3, bart)]`).

### Earlier baseline (Dec 2, purge retired quarter and evening traces): `baseline_86fb658`

`tools/golden/baseline_86fb658/` is a Linux CI capture (`run 46998688996`) of PR #725 (`argon/purge-quarter-evening-traces` merged with `main` at `86fb658`). It is `baseline_e5076d2` plus purging retired `quarter` traces and removing `"evening"` / legacy `"material"` entries from `NIGHT_KINDS` and `LiveActivity` (keeping `"evening"` in `DAY_KINDS` for `DayPresence`).
- **What diverged:** all 5 seeds diverge on Day 1 phase 2 (night 0 `"evening"` trace removal):
  - **42:** diverges at record 10, refresh #5 (Dorian, day 1 phase 2); same outcome — Day 3 good wins (`[agnes]`), nominator shifts `fenwick` → `dorian`, 171 records (vs 124), 134 refreshes (vs 94), 34 steps (vs 27).
  - **54875:** diverges at record 9, refresh #5 (Hollis, day 1 phase 2); Day 2 hanging shifts `edda` → `greta`, Day 3 `constance`, still Day 3 good wins, 371 records (vs 350), 321 refreshes (vs 297), 47 steps (vs 50).
  - **692:** diverges at record 9, refresh #5 (Odette, day 1 phase 2); same 200 records, 165 refreshes, 32 steps, Day 4 in-progress, same executions (`[(2, constance), (3, merrin)]`).
  - **900:** diverges at record 7, refresh #3 (Kiran, day 1 phase 2); same 189 records, 148 refreshes, 38 steps, Day 3 good wins (`[odette]`).
  - **98933:** diverges at record 6, refresh #2 (Hollis, day 1 phase 2); same 355 records, 307 refreshes, 45 steps, Day 4 in-progress, same executions (`[(2, dorian), (3, bart)]`).

### Earlier baseline (Dec 2, Warden chance_content fix): `baseline_e5076d2`

`tools/golden/baseline_e5076d2/` is a Linux CI capture (`run 46969952613`) of PR #726 (`argon/warden-chance-content` at `e5076d2`). It is `baseline_9d29353` plus removing the free honesty bonus (`q = 0.5 → 1.0`) from ordinary Warden door reports in `CaseEval._chance_content_fixed` while keeping `q = 0.5` for quiet-night `saved == true` claims.
- **What diverged:**
  - **42, 900, 54875, 98933:** identical to `baseline_9d29353`.
  - **692:** diverges at record 52, refresh #41 (Nisha, day 2 phase 2) at float rounding (~1e-16), and >1e-12 at record 56, refresh #45 (Nisha, day 2 phase 2); same 200 records, 165 refreshes, 32 steps, same executions (`[(2, constance), (3, merrin)]`), and same Day 4 outcome.

### Earlier baseline (Dec 2, the nomination flow): `baseline_9d29353`

`tools/golden/baseline_9d29353/` is a Linux capture of #718 (Muse's nomination flow) merged with main,
taken by Bailiff at `9d29353` on `claude/nice-mayer-naok85`. It is `baseline_5d9a9c0` plus the
player's new meeting order: Present, Press and Proceed are open from the start, and the vote comes
after Proceed. Each nomination also logs `proceeded`.
- **What diverged:** every seed, at its first nomination. The capture's passive player now takes
  extra `hear` steps (42: 25 → 28 steps; 54875: 41 → 51; 692: 29 → 33; 900: 32 → 39;
  98933: 37 → 46), and each nomination carries `proceeded`.
- **What didn't change:** every NPC belief refresh is identical, in the same count on every seed,
  and so are every hanging, its yes-voters and the outcome.
- **Stability:** two Linux captures were identical at `--tol 0`.

### Earlier baseline (Dec 1, Item 8b: fixed-membership counterfactual in `drop_card_posterior`): `baseline_5d9a9c0`

`tools/golden/baseline_5d9a9c0/` is a Linux CI capture (`run 46747654003`) of PR #717 (`argon/perf-8b-fixed-core-drop` at `5d9a9c0`). It is `baseline_83b84fb` plus replacing the full-rebuild `Connections.refresh` fallback in `Connections.drop_card_posterior` (`workshop/connections.gd`) with the speech-only fixed-membership counterfactual `_drop_card_fixed_core` and sharing `cx_run_memo` across drops in `ReasonAttribution._connections_drop`.
- **What diverged:**
  - **42:** diverges at record 41 (day 2 phase 1 `wait`, Dorian's spoken reasons for Agnes/Merrin); same outcome — Day 3 good wins (`[agnes]`), 0 fallbacks, 94 refreshes.
  - **54875:** diverges at record 163 (day 2 phase 2 `vote no`, Edda's cover spoken reason for Constance); same outcome — Day 3 good wins (`[(2, edda), (3, constance)]`), 0 fallbacks, 297 refreshes (vs 306).
  - **692:** diverges at record 140 (day 3 phase 2, Lian cover refresh #118); same outcome — Day 4 in-progress (`[(2, constance), (3, merrin)]`), 0 fallbacks, 165 refreshes (vs 175).
  - **900:** diverges at record 105 (day 2 phase 2, Isolde cover refresh #88); same outcome — Day 3 good wins (`[odette]`), 0 fallbacks, 148 refreshes (vs 143).
  - **98933:** diverges at record 97 (day 2 phase 2, Bart refresh #83); Day 4 in-progress, same two executions in reversed order (`[(2, dorian), (3, bart)]` vs `[(2, bart), (3, dorian)]`), 0 fallbacks, 307 refreshes (vs 297).

### Earlier baseline (Dec 1, walker self-conviction: Night Watch + q=1.0): `baseline_83b84fb`

`tools/golden/baseline_83b84fb/` is a Linux CI capture (`run 46714605216`) of PR #713 (`argon/nightwatch-self-conviction` at `83b84fb`). It is `baseline_ac353cb` plus conditioning an honest Night Watch's own destination on its watched block (`LiveActivity.BuildProfilePaths`, `_profile_paths`), setting Night Watch's fixed `chance_content` (`q`) to `1.0` (`CaseEval._chance_content_fixed`), and wiring `listener.challenge_reports` into `CaseEval._list_broken` for `"misled"` Night Watch challenges.
- **What diverged:**
  - **900:** identical to `baseline_ac353cb` (177 records, Day 3 good wins, `[odette]`).
  - **42, 54875, 692, 98933:** diverge at record 1 (day 1 phase 0); every seed reaches the exact same day, hangings, and outcome with 0 fallbacks (`42`: Day 3 good wins, `[agnes]`; `54875`: Day 3 good wins, `[edda, constance]`; `692`: Day 4, `[constance, merrin]`; `98933`: Day 4, `[bart, dorian]`).

### Earlier baseline (Dec 1, walker self-conviction: Warden, Medium, Confessor): `baseline_ac353cb`

`tools/golden/baseline_ac353cb/` is a Linux capture of `claude/walker-self-conviction` (#709: Argon's #706 commit,
narrowed by Lantern) merged with main at `a6eb7df`, taken at `ac353cb`. It is `baseline_9da0533` plus conditioning an
honest Warden's, Medium's or Confessor's own gift destination on its own report (`LiveActivity.BuildProfilePaths`,
`_profile_paths`), so a walker's honest report no longer counts against them. The Night Watch is left
unconditioned, as before (follow-up).
- **What diverged:**
  - **42, 900, 54875, 98933:** identical to `baseline_9da0533`.
  - **692:** diverges at record 52 (day 2, refresh #41) in suspicion values only (under 1e-4 until record 217);
    same votes, hangings (Constance day 2, Merrin day 3) and outcome (day 4, 230 records).
- **Stability:** two Linux captures were identical at `--tol 0`.

### Earlier baseline (Dec 1, the Revenant non-curse penalty): `baseline_9da0533`

`tools/golden/baseline_9da0533/` is a Linux capture of #705 (Argon's `argon/revenant-non-curse-rule`)
merged with main, taken by Bailiff at `9da0533` on `claude/nice-mayer-naok85`. It replaces
Argon's `baseline_06a028a`, which was cut from CI on the older main (before #707). It is
`baseline_e666d19` plus a soft penalty in the case judge (`RoleConstraints`) against
assigning the Revenant to someone executed without the curse firing.
- **What diverged:** 42, 692, 900 and 98933 are identical. 54875 parts at record 258, at the
  day 3 meeting, where Edda's weight after a non-curse execution drops from about 0.70 to
  0.25. Its hangings and outcome are the same: good wins on day 3.
- **Stability:** two Linux captures were identical at `--tol 0`.

### Earlier baseline (Dec 1, Martyr declaration thresholds & player-no bump): `baseline_e666d19`

`tools/golden/baseline_e666d19/` is a Linux capture of #698 (`argon/tune-martyr-declare`) merged with
main, taken by Bailiff at `e666d19` on `claude/nice-mayer-naok85` (replacing Argon's Windows capture
`baseline_6c23e1f`, which it matches within 1e-9). Approved by Michael on Dec 1, via Seneschal. It is
`baseline_1e87f66` plus lower good-Martyr declaration thresholds in `Tuning.Roles.MARTYR`
(`trust_min` 0.60 → 0.45, `sure_start` 0.80 → 0.60, `sure_end` 0.55 → 0.40) and a player-no
credibility bump (`player_no_base = 0.03` at 0.5 credibility, scaling linearly to
`player_no_max = 0.12` at 0.9 credibility, clamped to 0 below).
- **What diverged:**
  - **42, 692, 900:** identical to `baseline_1e87f66`.
  - **54875:** diverges at record 76 (day 1 evening, where the good Martyr holds its vote); same hangings (Edda day 2, Constance day 3) and outcome (good win day 3; 279 vs 280 refreshes).
  - **98933:** diverges at record 33 (day 1 evening, where the good Martyr holds its vote); Bart now hangs on day 2 in addition to Dorian on day 3, still reaching day 4 (268 vs 314 refreshes).
- **Stability:** two Linux captures were identical at `--tol 0`.

### Earlier baseline (Nov 30, role-content world-share & listener-weighted q): `baseline_1e87f66`

`tools/golden/baseline_1e87f66/` is a Linux capture of #676 (Argon's `argon/fix-role-content-free-credit`)
merged with main, taken by Bailiff at `1e87f66` on `claude/nice-mayer-naok85`. Argon's own
`baseline_b89e4d7` was captured on another platform and differed from Linux in the last digits
of floats on every seed (it matched this one within 1e-9), so it was replaced. It is
`baseline_2435cc4` (the Lookout rename) plus PR #676 (removing free honesty credit from Executor, Clerk, Archivist,
Gravedigger, Registrar, and Martyr; script-only broken readings; listener-weighted `q` in
`CaseEval.evaluate`; Scion succession mask on `ContentRoleTarget`; 0.30 Marked misread weight and
fallen Ill-Omened skip in `RoleConstraints` for Executor/Gravedigger/Martyr).
- **What diverged:** all five seeds part at record 1 (day 1 morning, because starting readings now
  score `q` by listener-weighted world share instead of fixed 0.5):
  - **42:** same hanging (Agnes, day 3) and outcome (day 3).
  - **900:** same hanging (Odette, day 3) and outcome (day 3).
  - **54875:** hangings shift from Odette (day 2) and Agnes (day 3) to Edda (day 2) and Constance (day 3, game ends day 3).
  - **692:** Constance (the Demon) is hanged on day 2 instead of day 3, and Merrin (good) is hanged on day 3 (day 4).
  - **98933:** same hanging (Dorian, day 3) and outcome (day 4).
- **Stability:** two Linux captures were identical at `--tol 0`.

### Earlier baseline (Nov 30, the Lookout rename): `baseline_2435cc4`

`tools/golden/baseline_2435cc4/` is the capture from `claude/herald-lookout` at `2435cc4`:
`baseline_52ba47b` plus the player-facing rename of "Vigil" to "Lookout" (Michael, Nov 29).
- **What diverged:** every seed, in text only. Each parts at its first night prompt
  ("lookout <block> | sleep"). With "lookout" mapped back to "vigil", all five seeds match
  `baseline_52ba47b` record for record: same record counts, and the same hangings and outcomes.
- **Stability:** two captures were identical at `--tol 0`.

### Earlier baseline (Nov 30, Lookouts on a suspect): `baseline_52ba47b`

`tools/golden/baseline_52ba47b/` is the capture from `claude/beadle-vigil-suspect` at `52ba47b`:
`baseline_35aee13` plus the Vigil redesign (#662, Michael, Nov 29). A frightened NPC's trade for its
gift ("… tonight, and I'll tell you what I am") now names a suspect's block, so an NPC with no one
to name doesn't ask.
- **What diverged:** 54875, 900 and 98933 are identical. Two seeds part where an NPC with no
  suspect used to come asking the passive player to watch its own block:
  - **692** at record 5 (day 1 evening): Agnes no longer asks. Constance (the Demon) is now
    hanged on day 3, not day 2, and Merrin (good) is no longer hanged.
  - **42** at record 31 (day 2 morning): Kiran no longer asks. Agnes is still hanged on day 3 and
    good still wins; the nominator and some votes change.
- **Stability:** two captures were identical at `--tol 0`.
- **`test_connections_cache`** passes on 692's new path since #674 (the movement cache keys on
  card order).

### Earlier baseline (Nov 30, the movement cache keys on card order): `baseline_35aee13`

`tools/golden/baseline_35aee13/` is the capture from `claude/movement-cache-order` at `35aee13`:
`baseline_f88ce3b` plus one key change. The movement factor cache (`LiveActivity.factors`) now
keys on the order of the cards, so it never hands back a factor built from the same cards in
another order (seed 692 on #662). No mechanic changed.
- **What diverged:** 42, 54875, 692 and 900 are identical. **98933** parts at record 356
  (refresh #315, Lian, day 4 morning) in the last digit of three values: Dorian's applied,
  requested and suspicion (about 2e-16). The capture matches the old baseline at `--tol 1e-12`.
  Every seed's hangings and outcome are unchanged.
- **Stability:** two captures were identical at `--tol 0`.

### Earlier baseline (Nov 29, the Martyr declares at the gallows): `baseline_f88ce3b`

`tools/golden/baseline_f88ce3b/` is the capture from `claude/beadle-martyr` at `f88ce3b`:
`baseline_d8182f7` plus the Martyr rework (#641). The old secret night pick is retired; a Martyr
declares at the gallows. Lever (b) (Michael, Nov 29): one that means to declare votes no, so it
still can, and an evil NPC given the Martyr as its bluff plans its declaration at the vote.
- **What diverged:** 42 and 900 are identical. Three seeds part on day 1:
  - **54875** at record 48 (Lian, the good Martyr, day 1 afternoon refresh): the same hangings,
    Odette on day 2 and Agnes on day 3.
  - **692** at record 34 (Hollis's cover, day 1 evening): Hollis, the Scion, has the Martyr as
    its bluff. Constance (the Demon) is still hanged on day 2, and Merrin (good) is now also
    hanged on day 3.
  - **98933** at record 80 (Nisha, the good Martyr, day 1 evening): Bart (good) is no longer
    hanged on day 2. Dorian (good) is still hanged on day 3.
- **Declarations:** none in these five seeds.
- **Stability:** two captures were identical at `--tol 0`.

### Earlier baseline (Nov 29, night 0 as the town hears it): `baseline_d8182f7`

`tools/golden/baseline_d8182f7/` is the capture from `claude/herald-approved-voices` at `d8182f7`:
`baseline_4ba85b0` plus Herald's approved voices and Michael's night-0 rule. At a meeting or a
nomination, an NPC now says "the night before the Demonologist arrived" where it said "the night
before you arrived".
- **What diverged:** only the reply text of meeting steps. Every seed parts at its first meeting
  (day 1, evening): 42 at record 16, 54875 at 26, 692 at 29, 900 at 18, 98933 at 21.
  - The public form appears 8, 7, 5, 9 and 7 times in seeds 42, 54875, 692, 900 and 98933.
  - With "the Demonologist arrived" written back to "you arrived", every seed is identical to
    `baseline_4ba85b0`.
  - The new voice lines (the Confessor, the night-walker's defence, the Unrequited counter-claim,
    ward thanks) aren't spoken in these five seeds.
- **Outcome:** the same in every seed: the same hangings and deaths, and the same day reached.
- **Stability:** two captures in parallel were identical at `--tol 0`.

### Earlier baseline (Nov 29, a Seer's scattered look): `baseline_4ba85b0`

`tools/golden/baseline_4ba85b0/` is the capture from `claude/beadle-seer-scattered` at `4ba85b0`:
`baseline_752f587` plus the fix that a Seer's scattered look (its focus roll failed) picks two it
hasn't checked, or failing that two its own "no" hasn't cleared, rather than anyone. It supersedes
`baseline_752f587`.
- **Divergence from `baseline_752f587`:** only `seed_42_7`, at record 21 (day 1, the evening
  refresh), from the Seer's first scattered look. 54875, 692, 900 and 98933 are identical.
- **Outcome:** good still wins by hanging the Demon Agnes, now on day 3 instead of day 2
  (72 → 166 records).
- **Stability:** two captures were identical at `--tol 0`.

### Earlier baseline (Nov 29, an Unrequited doesn't accuse its beloved): `baseline_752f587`

`tools/golden/baseline_752f587/` is the capture from `claude/beadle-unrequited-no-accuse` at `752f587`,
after merging main (with #635): `baseline_4e2c679` plus the rule that, while the spell holds, a
good Unrequited doesn't accuse its beloved before the town; it accuses its next suspect instead
(#645). It supersedes `baseline_4e2c679`, and this branch's earlier `baseline_0f21a68`, made on
the older main.
- **Divergence from `baseline_4e2c679`:** only `seed_98933_10`, at record 13 (day 1 meeting),
  where an Unrequited's accusation goes to its next suspect instead. 42, 54875, 692 and 900 are
  identical.
- **Outcome:** the same hangings, Bartholomew on day 2 and Dorian on day 3, and the game reaches
  day 4 as before. Who's alive to vote changes (353 → 306 records).
- **Stability:** two captures were identical at `--tol 0`.

### Earlier baseline (Nov 29, playtest 94541 fixes): `baseline_4e2c679`

`tools/golden/baseline_4e2c679/` is the capture from `claude/beadle-playtest-94541` at `4e2c679`,
after merging main (with #627): `baseline_e3a4920` plus Beadle's 94541 fixes (#635).
- **What's in it:**
  - an evil NPC's made-up sighting told before the town is now a lie: flagged on each listener's
    hearing, and logged once, with its reason, for the telling;
  - the Medium's defence names where its gift took it;
  - a public claimant with nothing behind a hint declines "why?".
- **It supersedes `baseline_e3a4920`,** and this branch's earlier `baseline_560da10`, made on the
  older main.
- **Divergence from `baseline_e3a4920`:** two seeds, at the first meeting where an evil NPC tells
  a made-up sighting before the town.
  - `seed_42_7`: at record 47, day 2 meeting.
  - `seed_692_10`: at record 75, day 2 meeting.
  - 54875, 900 and 98933 are identical.
- **The differences:**
  - the new `lie: true` on those hearings, in each listener's hearsay;
  - on 42, the end-of-game reveal counts the Demon Agnes's lies as 3, not 2. The made-up sighting
    now counts, once.
  - No vote, hanging, claim, outcome or record count changes.
- **Stability:** two captures were identical at `--tol 0`.

### Earlier baseline (Nov 29, no approaches on the first morning): `baseline_e3a4920`

`tools/golden/baseline_e3a4920/` is the capture from `claude/beadle-no-morning-approach` at
`e3a4920`, after merging main (with #630): `baseline_608f878` plus Michael's Nov 29 rule that no
NPC approaches the player on day 1 morning (`GameConversation._maybe_approach`). It supersedes
`baseline_608f878` (and this branch's earlier `baseline_03a1a55`, which it equals in outcome).
- **Divergence from `baseline_608f878`:** all five seeds, at record 0 (the `meta` record's final RNG
  state).
  - On 692, the game used to open with an approach on day 1 morning, which the bot declined. Now
    it doesn't.
  - On all five, the first morning no longer rolls for an approach at all, so the draws after it
    fall differently.
- **Outcomes:**
  - `seed_42_7`: 77 → 72 records; the same outcome (Agnes hanged on day 2, nominated by Fenwick;
    good wins).
  - `seed_54875_10`: 334 → 319 records. Day 4 is reached without a winner: Odette is hanged on
    day 2 and Agnes on day 3, both nominated by Greta. Before, Greta and then Constance were
    hanged and good won on day 3.
  - `seed_692_10`: 252 → 241 records. Constance is still hanged on day 2, now nominated by Greta
    rather than Odette.
  - `seed_900_7`: 136 → 168 records. Good wins on day 3 (Odette hanged, nominated by Jory) instead
    of reaching day 4 after Greta's hanging on day 2.
  - `seed_98933_10`: 410 → 353 records. Bart is hanged on day 2 (nominated by Isolde) before
    Dorian on day 3; before, only Dorian was.
- **Stability:** two captures were identical at `--tol 0`.

### Earlier baseline (Nov 29, hangings in the public view): `baseline_608f878`

`tools/golden/baseline_608f878/` is the capture from `claude/public-view-hangings` at `608f878`:
`baseline_8910713` plus the town's hangings in the public view built from the world
(`ReasonAttribution.public_view_from_world` reads `w.executions`; playtest 94541, Coroner). It
supersedes `baseline_8910713`.
- **Divergence from `baseline_8910713`:** only `seed_900_7`, at record 90 (day 3, `sleep`), in
  one field: Isolde's (evil) first fabrication, a Gravedigger reading that the hanged Greta was
  the Seer. The fabrication check's `vet` record had it pointing at Isolde herself (lift 0.845),
  since no hanging was known and the reading couldn't be honest. Now the hanging is known, and
  it points mildly at Odette (lift 0.157). Its outcome is "slipped" either way, so nothing else
  changes: every other field of all 136 records is identical. 42, 54875, 692 and 98933 are
  identical.
- **Outcomes:** unchanged on all five seeds.
- **Stability:** two captures were identical at `--tol 0`.

### Earlier baseline (Nov 29, deliberate seeding): `baseline_8910713`

`tools/golden/baseline_8910713/` is the capture from `claude/beadle-seeding` at `8910713`, after
merging main (with #613, hidden sources): `baseline_3f2539b` plus deliberate seeding
(`sim/social_seed.gd`). A good holder that hasn't claimed before the town passes a reading to
someone it trusts, who passes it on with the source hidden. It supersedes `baseline_3f2539b`.
- **Divergence from `baseline_3f2539b`:** three seeds diverge; 42 and 900 are identical (no seed
  was rolled there, or none taken, before the game ended).
  - `seed_54875_10`: at record 7, Isolde's refresh on day 1 (afternoon). A seeded reading reached
    her.
  - `seed_98933_10`: at record 62, day 2 morning. Bart holds one more fact: a seeded reading
    passed on.
  - `seed_692_10`: at record 0, the `meta` record's final RNG state, since the run plays out
    differently.
- **Outcomes:**
  - `seed_42_7` and `seed_900_7`: unchanged.
  - `seed_54875_10`: 309 → 334 records, and good wins on day 3. Greta hanged on day 2 (nominated
    by Dorian) and Constance on day 3 (by Isolde), instead of Odette on day 2 and Agnes on day 3.
  - `seed_692_10`: 265 → 252 records, day 4 reached. Constance is still the one hanged, now on
    day 2 (nominated by Odette) instead of day 3 (by Greta).
  - `seed_98933_10`: 329 → 410 records, day 4 reached. Only Dorian hangs, on day 3 (nominated by
    Edda). Edda is no longer hanged on day 2.
- **Stability:** two captures were identical at `--tol 0`.

### Earlier baseline (Nov 28, Unrequited tuning): `baseline_3f2539b`

`tools/golden/baseline_3f2539b/` is the Linux CI capture from `argon/unrequited-tuning` at `3f2539b` (#611): `baseline_2e97efe` plus every-night Unrequited walks (`UNREQUITED_VISIT_CHANCE = 1.0`), same-block Unrequited visits counting as being out (sim + C#/GDScript `UnrequitedLikelihood`), contested evil Unrequited bluffing (`BLUFF_UNREQUITED_CONTESTED_DAMP = 0.4`), and public evil Unrequited bluffs in meeting defence and podium card press. It supersedes `baseline_2e97efe`.
- **Divergence from `baseline_2e97efe`:** every golden seed has `unrequited` on the default script, so all five diverge:
  - `seed_900_7` and `seed_98933_10`: diverge at record 0 (`meta` RNG) because an Unrequited holder now walks on night 0.
  - `seed_42_7`, `seed_54875_10` and `seed_692_10`: diverge at record 1 (`step -1`, Day 1 morning refresh) because `UnrequitedLikelihood` now scores every-night visits and same-block beloveds as out whenever Unrequited is on the script.
- **Outcomes:**
  - `seed_42_7`: unchanged (77 records; Agnes hanged on Day 2, good wins, same votes).
  - `seed_692_10`: unchanged (265 records; Constance hanged on Day 3, Day 4 reached, same votes).
  - `seed_54875_10`: 296 → 309 records, Day 4 reached; Odette still hanged on Day 2 (Constance votes no), plus Agnes hanged on Day 3 (nominated by Greta).
  - `seed_900_7`: 177 → 136 records, Day 4 reached; Greta hanged on Day 2 (nominated by Constance) instead of Lian on Day 3.
  - `seed_98933_10`: 320 → 329 records, Day 4 reached; Edda hanged on Day 2 (nominated by Dorian) instead of Bart, and Dorian still hanged on Day 3.
- **Stability:** verified by CI's second Linux capture diffing against `baseline_3f2539b` at `--tol 0`.

### Earlier baseline (Nov 28, withheld readings: NPCs ask and press): `baseline_2e97efe`

`tools/golden/baseline_2e97efe/` is the capture from `claude/beadle-withheld-asks` at `2e97efe`,
after merging main: `baseline_c0cb269` plus NPCs asking in private, and pressing at
the meeting, for a reading a claimed gift owes (`sim/mind_withheld.gd`). It supersedes
`baseline_c0cb269`.
- **Divergence from `baseline_c0cb269`:** seed 42 only, at record 36 (day 2, afternoon). In a
  conversation Kiran asks Fenwick, in private, what the Medium showed them; Fenwick, who has no
  reading yet, says there's nothing more to tell. That roll moves the random draws after it: the
  run is 77 records, not 104, and Fenwick, not Dorian, nominates Agnes. 900, 54875, 692 and 98933
  are identical: no conversation there met an owed reading, and no one qualified to press, so
  no roll was made.
- **Outcomes:** unchanged on every seed: the same winners, days and hangings (42: Agnes hanged on
  day 2, good wins, on the same votes).
- **Stability:** two captures were identical at `--tol 0`. Before #576 merged, the same change
  captured as `baseline_446c9c2` (never on main); with `--ignore engine,reply,text` the two are
  identical on every seed.

### Earlier baseline (Nov 28, Michael's 52102 wording and the Psychologist's all-clear): `baseline_c0cb269`

`tools/golden/baseline_c0cb269/` is the capture from `claude/herald-52102-wording` at `c0cb269`:
`baseline_1bf8a4b` plus the nine prompt and description lines Michael approved on Nov 27, and the
Psychologist's all-clear reading reworded on Nov 28 ("I learned that none of the information I
heard on day N was a lie or misread"). #561, #565 and #571 are zero drift, and come before it.
- **Divergence from `baseline_1bf8a4b`:** text only.
  - Every seed differs in its first prompts (step 0, day 1), in reply text: the day prompt's places, and
    later the night gifts' descriptions,
    Clemency at an NPC's nomination, and "No one rises to speak for or against …".
  - Seed 900 also differs at record 175 (day 4 morning), in the text of Constance's Psychologist
    reading.
  - With `--tol 0 --ignore engine,reply,text`, all five seeds are identical (104, 296, 265, 177 and
    320 records): no belief, vote, nomination, RNG state or execution moves.
- **Outcomes:** unchanged on every seed: the same winners, days and hangings as `baseline_1bf8a4b`.
- **Stability:** captured twice; the two are identical at `--tol 0`.

### Earlier baseline (Nov 23, lazy Delusion exposure): `baseline_1bf8a4b`

`tools/golden/baseline_1bf8a4b/` is the Linux CI capture from `argon/lazy-delusion-exposure` at `1bf8a4b`
(main at `f9ec1258`, #552). `WorkshopOwnership.delusion_exposed` is now `false` in play, so
`_stage_own_gift_doubt` no longer runs an eager `OwnGiftDoubt.delusion_of_npc` judgement on every
good NPC refresh; callers read Delusion chances lazily through `OwnGiftDoubt.delusion_of_npc(n)`.
- **Divergence from `baseline_ebea777`:** every seed from record 1 (`step -1`), only in those two
  retired `workshop_state` fields (`own_delusion` and `delusion_of` erased). With
  `--tol 0 --ignore own_delusion,delusion_of`, all five seeds are identical (104, 296, 265, 177 and
  320 records): no belief, vote, nomination, dialogue line, RNG state or execution moves.
- **Outcomes:** unchanged on every seed: the same winners, days and hangings as `baseline_ebea777`.
- **Stability:** verified by CI's second Linux capture diffing against `baseline_1bf8a4b` at `--tol 0`.

### Earlier baseline (Nov 23, the Seer looks for the likeliest Demon): `baseline_ebea777`

`tools/golden/baseline_ebea777/` is the capture from `claude/beadle-seer-demon-candidates` at `ebea777`:
`baseline_14f5b7d` plus the Seer ranking its picks by Lantern's DemonCandidates. It supersedes
`baseline_14f5b7d`. The final version of #549 (`fc89740`: its belief model's evil chance times the
judgement's chance each is the Demon if evil, and the trusted partner by evil order) captures
byte-identical to it, so the name stays.
- **Divergence from `baseline_14f5b7d`:** seed 900 only, at record 52 (day 2). Greta, the Seer, reads the
  same pair, but names Odette before Kiran, since the new ranking puts Odette higher. That flips the
  wording of the reading ("I looked at Odette and Kiran: neither is the Demon") in her ledger, the board
  and the public log: 23 of 177 records. No suspicion value, vote or hanging changes. 42, 54875, 692 and
  98933 are identical.
- **Outcomes:** unchanged on every seed: the same winners, days and hangings as `baseline_14f5b7d`.
- **Stability:** two captures were identical at `--tol 0`.

### Earlier baseline (Nov 23, Codex's second review of #547): `baseline_14f5b7d`

`tools/golden/baseline_14f5b7d/` is the capture from `claude/burdens` at `14f5b7d`: `baseline_d7d2e3a` plus
the two findings from Codex's second review. It supersedes `baseline_d7d2e3a`.
- **What changed:**
  - **The content priors (Lantern, 8eaccb5f)** now count every burden on the script. Unrequited and
    Ill-Omened each place a holder among the good, as Marked does
    (`CaseEval._healthy_modifier_worlds_per_team`, the Chronicler's numerator). So a Rumormonger's or
    Chronicler's reading is weighed against the right number of burden worlds.
  - **An Ill-Omened turned evil before it claimed (Beadle, 9dfd20ae)** still claims at its first
    nomination. Beadle measured this as golden-identical on its own.
- **Divergence from `baseline_d7d2e3a`:** every seed, from day 1: 42, 692 and 900 at record 1, and 54875
  and 98933 at record 0, where the run's random state differs. Suspicion moves wherever a Rumormonger
  or Chronicler reading is held (on 42, Kiran's suspicion of Agnes on day 1 goes from −0.113 to −0.125).
- **Outcomes:**

| Seed | `baseline_d7d2e3a` | `baseline_14f5b7d` |
|---|---|---|
| 42 (7 NPCs) | good wins day 2; Agnes hanged day 2 | the same |
| 900 (7) | good wins day 3; Odette hanged day 3 | **unfinished at day 4**; Lian hanged day 3 |
| 54875 (10) | unfinished; Odette (day 2), Edda (day 3) | unfinished; Odette (day 2) |
| 692 (10) | unfinished; Lian (day 2), Merrin (day 3) | unfinished; Constance (day 3) |
| 98933 (10) | unfinished; Bart (day 1), Dorian (day 2), Lian (day 3) | unfinished; Bart (day 2), Dorian (day 3) |

- **Stability:** two captures were identical at `--tol 0`.

### Earlier baseline (Nov 23, Codex's fixes on #547): `baseline_d7d2e3a`

`tools/golden/baseline_d7d2e3a/` is the capture from `claude/burdens` at `d7d2e3a`: `baseline_6504029` plus
Codex's three findings on #547. It supersedes `baseline_6504029`, which stays below as the record of the
Burdens landing's diff against main.
- **What changed:**
  - an NPC's own outing that ends on its own block is no longer read as a tour of every block, unless
    it's a real Lamplighter or Sexton;
  - a Magistrate reading splits Marked classes on its nominator and nominee;
  - an announced Unrequited spell break stops the holder's visits in the movement model from that night.
- **Divergence from `baseline_6504029`:** 900 at record 150 (day 3) and 98933 at record 257 (day 3),
  in suspicion values at about the seventh decimal place. Both match at `--tol 1e-5`; 42, 54875 and 692 are
  identical. I haven't isolated which of the three fixes moves them.
- **Outcomes:** unchanged on every seed: the same winners, days and hangings as `baseline_6504029`.
- **Stability:** two captures were identical at `--tol 0`.

### Earlier baseline (Nov 23, the Burdens landing): `baseline_6504029`

`tools/golden/baseline_6504029/` is the capture from `claude/burdens` at `6504029`: `mock/burdens-slot`
with main merged in (0 behind main at `e049f6fd`), plus #546 (Argon's vectorised counting pass,
zero drift on its own). It's the one re-baseline for the whole Burdens prototype (burdens.md §10):
the four burdens (Delusional, Marked, Unrequited, Ill-Omened) replace the Lovers, the Sleepwalker
and the secret errand. The belief model gains the shared Delusion doubt, own-burden and own-route
knowledge, teller grouping, the Seer's Scion succession, and the player's word at its credibility
(option b′).
- **Divergence from `baseline_35d96b9`:** every seed, from the deal (record 0 or 1), because the
  burdens change what's dealt.
- **Outcomes,** with the cap at day 4 ("unfinished" means the game was still going at the cap):

| Seed | Main (`baseline_35d96b9`) | Burdens |
|---|---|---|
| 42 (7 NPCs) | good wins on day 2; Agnes hanged on day 2 | the same: good wins on day 2, Agnes hanged on day 2 (now nominated by Fenwick) |
| 900 (7) | unfinished; Isolde hanged on day 2 | **good wins on day 3**; Odette hanged on day 3 |
| 54875 (10) | unfinished; Dorian (day 2), Odette (day 3) | unfinished; Odette (day 2), Edda (day 3) |
| 692 (10) | unfinished; Constance (day 3) | unfinished; Lian (day 2), Merrin (day 3) |
| 98933 (10) | unfinished; Agnes (day 2) | unfinished; Bart (day 1), Dorian (day 2), Lian (day 3) |

- **Stability:** two captures were identical at `--tol 0`.

### Earlier baseline (Nov 22, approved wording): `baseline_35d96b9`

`tools/golden/baseline_35d96b9/` is the capture from `claude/herald-51795-wording` at `35d96b9` (main at
`64669cf`, merged in). Michael's approved wording, Nov 22: four `public_claim` lines that fit any
day (Isolde, Dorian, Bart, Kiran), `support_vibes_for` ("I can't believe them evil"), and Nisha's
register (her claim and 31 lines without modern words), and Odette's public claim.
- **Divergence from `baseline_e2d39bd`:** reply text only, on every seed (first at a day-1 or
  day-2 meeting). With `--ignore engine,reply` all five seeds are identical, so beliefs, votes and
  outcomes are unchanged.
- **Outcomes:** unchanged on every seed.
- **Stability:** two captures were identical.

### Earlier baseline (Nov 22, dialogue slips): `baseline_e2d39bd`

`tools/golden/baseline_e2d39bd/` is the capture from `claude/herald-dialogue-slips` at `e2d39bd`
(main at the PR's base). Three wording fixes from Coroner's playtest 51795: no capital after a
run-on lead-in ("If it helps, last night…"), the Martyr's choice told in the past after "Last
night," and a reading's day spoken ("On the second day, in the evening") rather than a numeral.
- **Divergence from `baseline_01f5290`:** reply text only. 54875 at record 142, 692 at 69 and
  98933 at 232 differ in a spoken line; with `--ignore engine,reply` all five seeds are
  identical, so beliefs, votes and outcomes are unchanged. 42 and 900 are identical outright.
- **Outcomes:** unchanged on every seed.
- **Stability:** two captures were identical.

### Earlier baseline (Nov 21, caught lying about me): `baseline_01f5290`

`tools/golden/baseline_01f5290/` is the capture from `claude/beadle-caught-lying` at `01f5290`
(main at `c1519a3`; with Codex's fix on #506). An NPC told something about itself it knows is false
trusts the teller less, by the public-accusation loss (Michael, Nov 21). What counts:
- a sighting of it out on a night it spent at home, including a Night Watch report;
- a reading naming it alone as evil when it's good.
- **Divergence from `baseline_875370c`:**
  - 692 at record 65 (day 2);
  - 98933 at record 133 (day 2);
  - 54875 at record 242 (day 3).
  - In each, an NPC's trust in someone who told a falsehood about it drops, and the beliefs
    that follow differ.
  - 42 and 900 are identical.
- **Outcomes:** unchanged on every seed: the same people hang on the same days, and 42 is still a
  good win on day 2.
- **Stability:** two captures were identical.

### Earlier baseline (Nov 21, the Sleepwalker's doubt reads the Rumormonger): `baseline_875370c`

`tools/golden/baseline_875370c/` is the capture from `claude/sleepwalker-rumour-doubt` at `875370c` (main at
`db7a0a8`, after #488, merged in). An NPC's "am I the Sleepwalker?" doubt moves with every Rumormonger reading
it holds, however it learned it, weighted by that reading's route trust (`SourceDoubt.sleepwalk_doubt`,
applied in `SharedLedger.prepare`). This replaces the PR's earlier `baseline_922d89c` and `baseline_c515fc8`.
- **Divergence from `baseline_5c5642c`:** four seeds, at a refresh: 54875 at record 9 and 692 at 13
  (day 1), 42 at 42 and 98933 at 124 (day 2). 900 is identical.
- **Outcomes:** unchanged everywhere. The same hangings on the same days (42: Agnes, the Demon, on
  day 2, a good win; 54875: Dorian, then Odette; 692: Constance on day 3; 900: Isolde; 98933: Agnes).
  No winner by day 4 except 42.
- **Stability:** two captures were identical.

### Earlier baseline (Nov 21, made-up street sightings need a walking claim): `baseline_5c5642c`

`tools/golden/baseline_5c5642c/` is the capture from `claude/beadle-street-claimed` at `5c5642c`
(main at `f8bc26d`, after #474, merged in). Evil tells a made-up sighting seen "while out" only
once its teller has claimed a gift that takes it out at night (Michael, Nov 20).
- **Divergence from `baseline_b810754`:** seed 98933 only, at record 106 (day 2's meeting). Evil
  no longer says it saw someone out on Chapel Hill on the second night, since it had claimed no
  walking gift, and the "was out on" readings that followed from it are gone.
- **Outcomes:** unchanged on every seed. 98933 still hangs Agnes on day 2, with no winner by
  day 4.
- **Stability:** two captures were identical.

### Earlier baseline (Nov 21, a sighting places its teller): `baseline_b810754`

`tools/golden/baseline_b810754/` is the capture from `claude/sighting-places-teller` at `b810754` (main at
`03451a8` after #454, merged in). In a world where its teller is good, a street sighting puts
the teller out on that block that night, and a window sighting puts them home or on their own
block (`LiveActivity.teller_place`). A teller who was converted when they told it is left
unconstrained, as the sighter contests do. This replaces the PR's earlier `baseline_e8ff7e0`,
`baseline_7af7d2a` and `baseline_6f80578`.
- **Divergence from `baseline_5f4629f`:** every seed, at a refresh or the first step: 98933 at
  record 1 and 54875 at 4 (day 1), 42 at 41, 900 at 46 and 692 at 50 (day 2).
- **Outcomes:**
  - **54875:** Dorian on day 2 and Odette (a good Veteran) on day 3, instead of Edda (the Revenant)
    on day 1, Odette on day 2 and Jory on day 3.
  - **692:** Constance (the Demon) on day 3 alone, instead of Constance on day 2 and Lian on day 3.
  - **98933:** Agnes (a good Medium) on day 2 instead of day 3.
  - **42 and 900:** the same: the town hangs Agnes, the Demon, on day 2 (a good win), and Isolde
    on day 2. No winner by day 4 on the others.
- **Stability:** two captures were identical.

### Earlier baseline (Nov 21, the pressure of silence): `baseline_5f4629f`

`tools/golden/baseline_5f4629f/` is the capture from `claude/beadle-silence` at `5f4629f` (main at
`c2c5653`, after #412, merged in; with Codex's three fixes on #454). A good NPC needs 0.2 suspicion
to accuse in a meeting's first pass; a meeting that turns up fewer than three useful things runs
its speaking order once more, with the floor waived and nervous good NPCs pushed to speak
(Michael, Nov 20 and 21).
- **Divergence from `baseline_1d59c5a`:** every seed on day 1, at the first meeting (records 7-11),
  where an accusation under the floor no longer happens and the beliefs that follow differ.
- **Outcomes:**
  - **42:** the town hangs Agnes, the Demon, on day 2: a good win (no hanging and no winner by
    day 4 before).
  - **54875:** hangs Edda on day 1, then Odette and Jory (Greta on day 2 before).
  - **692:** hangs Constance on day 2 as before, then Lian on day 3.
  - **900:** hangs Isolde on day 2 instead of Greta.
  - **98933:** hangs Agnes on day 3 only (Agnes on day 2 and Lian on day 3 before).
  - No winner by day 4 on 54875, 692, 900 or 98933.
- **Stability:** two captures were identical.

### Earlier baseline (Nov 21, the Martyr bluff's reluctance): `baseline_1d59c5a`

`tools/golden/baseline_1d59c5a/` is the capture from `claude/beadle-martyr-bluff-quiet` at `1d59c5a`
(main at `8d60e8e`, after #455, merged in). An evil Martyr bluff stays quiet against its made-up chosen, and
now votes on them as a real Martyr would, its reluctance included (Michael, Nov 21).
- **Divergence from `baseline_8d60e8e`:** only 692, at record 228 (day 3): Hollis, a Martyr bluff,
  carries `martyr_reluctance` on its chosen, and its no vote gets firmer. 42, 54875, 900 and 98933
  are identical.
- **Outcomes:** unchanged on all five seeds.
- **Stability:** two captures were identical.

### Earlier baseline (Nov 20, a reader's self-doubt points at the Poisoner): `baseline_8d60e8e`

`tools/golden/baseline_8d60e8e/` is the capture from `claude/self-doubt-poisoner` at `8d60e8e` (main at
`bcc702a`, merged in). A listener who hears a reader say its gift may have been turned nudges
suspicion toward anyone seen on that reader's block on a night it read, as an accepted Mistaken call
does; and the Poisoner nudges (the strongest one, once) now add to a clear instead of overriding it.
- **Divergence from `baseline_6836d21`:** one seed.
  - **42**, record 35 (Nisha's refresh, day 2 afternoon): Agnes, seen on a self-doubting
    reader's block, is pressed a little more (requested 0.113 to 0.146).
  - 54875, 692, 900 and 98933 are identical. (On earlier baselines 54875 also moved, where a
    cleared Isolde was nudged; since #444 that refresh no longer arises.)
- **Outcomes:** unchanged on all five seeds (the same hangings).
- **Stability:** two captures were identical.

### Earlier baseline (Nov 20, joint reasons only for pairings the NPC weighed): `baseline_6836d21`

`tools/golden/baseline_6836d21/` is the capture from `claude/joint-reasons-combined` at `6836d21`
(main at `03968fd` after #448, merged in). A "taken together" reason names only two cards the
belief model weighed together. An NPC's own reading counts as known to the town or the
Demonologist by the reading itself (shared, claimed, or cited in a presentation to them), not by
the cards cited with it, so a reading already shared is no longer "revealed" again. This replaces
the PR's earlier `baseline_d9f8005` and `baseline_1fe73e4`, taken on older mains.
- **Divergence from `baseline_66be26f`:** 692 from record 67 and 900 from 41 (both the day 2
  meeting: an accusation no longer hints at a private reason). 42 diverges at record 71 and
  54875 at record 51, each at a refresh after a different line in talk. 98933 is identical.
- **Outcomes:**
  - **54875:** the town hangs Edda on day 1 instead of day 2, then Greta (the Poisoner) on
    day 2, instead of Agnes on day 3. No winner by day 4 either way.
  - **692:** Constance (the Demon) on day 2 as before. Lian is no longer hanged on day 3.
    No winner by day 4 either way.
  - **42 and 900:** the same hangings (none in 42; Greta in 900); only what is said differs.
  - **98933:** unchanged.
- **Stability:** two captures were identical.

### Earlier baseline (Nov 20, the Night Watch card says "out"): `baseline_66be26f`

`tools/golden/baseline_66be26f/` is the capture from `claude/herald-nightwatch-card` at `66be26f` (main at
`fff6b66`, with #413, merged in). The Night Watch card reads "I saw A and B out" instead of "I saw A, B
pass by", fabricated cards match, and the scapegoat fabrication's logged reason says "watched the
block of" instead of "the street of".
- **Divergence from `baseline_b96d2f2`:** text only. 42 and 54875 from record 1, 692 from 45 and
  98933 from 79, each at a Night Watch card's text (and on 98933 the fabrication's reason). 900 is
  identical. With " pass by" replaced by " out" and "street of evil" by "block of evil" in the old
  baseline, all five seeds are identical.
- **Outcomes:** unchanged on all five seeds.
- **Stability:** two captures were identical.

### Earlier baseline (Nov 21, the Gravedigger's hidden lean): `baseline_b96d2f2`

`tools/golden/baseline_b96d2f2/` is the capture from `claude/beadle-gravedigger-lean` at `b96d2f2` (main at
`0b44cae`, merged in). A good Gravedigger always leans a little toward nominating and voting to hang
(`GRAVEDIGGER.hanging_lean` 0.08; Michael, Nov 21: approved, and permanent, since its gift reads the
hanged). It's a hidden motive: a vote part (`gravedigger_wants_hanging`) and a logged nomination term.
This replaces the PR's earlier `baseline_82f6be4` and `baseline_68297e3`, where the lean held only
until the first hanging.
- **Divergence from `baseline_7005cc6`:**
  - 54875 at record 50 (day 1), 692 at 92 (day 2) and 900 at 69 (day 2), each at the first vote
    whose record carries the `gravedigger_wants_hanging` part;
  - 98933 at record 41 (day 1), a nomination;
  - 42 is identical.
- **Against the until-the-first-hanging version:** 54875, 692 and 900 also differ at day-3 votes,
  where the lean now stays; every hanging is the same.
- **Outcomes:**
  - **54875:** Agnes is now hanged as well as Edda, and the game runs longer (328 records against 293).
    No winner either way.
  - **692, 900 and 98933:** the same hangings; no winner.
  - **42:** unchanged.
- **Stability:** two captures were identical.

### Earlier baseline (Nov 20, the dead spare_pref removed): `baseline_7005cc6`

`tools/golden/baseline_7005cc6/` is the capture from `claude/beadle-spare-pref-dead` at `7005cc6` (main at
`d242a1f`, with #418, merged in). The dead "persuaded to spare" preference is gone: its field, vote
term, constant and trace entries. Nothing wrote to it after #395.
- **Divergence from `baseline_c712b7a`:** every seed from record 1, but only because each NPC record
  (real and shadow) no longer carries the always-empty `spare_pref` key. With that key ignored
  (`golden_diff.py --ignore engine,spare_pref`), all five seeds are identical.
- **Outcomes:** unchanged on all five seeds.
- **Stability:** two captures were identical.

### Earlier baseline (Nov 20, purge 6a, the headline reading removed): `baseline_c712b7a`

`tools/golden/baseline_c712b7a/` is the capture from `claude/purge-6a-headline` at `c712b7a`
(main at `bd4ac84`, with #405, merged in). A duller NPC no longer cites a reading it isn't
attending to, and the headline nudge is gone from the jury. A cited reading's strength keeps
its face-value term, so a reason feels as strong as before when it is cited.
- **Divergence from `baseline_9fa5a74`:** 42 from record 91, 54875 from 191 and 900 from 52, all
  in the day 2 meeting, where an NPC cites fewer or weaker reasons:
  - 42: Isolde's second reason against Nisha weighs about half as much;
  - 54875: Greta's shadow weighs her reason against Odette a little less;
  - 900: Jory's first reason against Constance is a different card.

  692 and 98933 are identical.
- **Outcomes:** unchanged on every seed.
- **Stability:** two captures were identical.

### Earlier baseline (Nov 20, the Muddler removed): `baseline_9fa5a74`

`tools/golden/baseline_9fa5a74/` is the capture from `claude/remove-muddler` at `9fa5a74` (main with
#397 merged in). The default script never deals the Muddler. But `reason_attribution`'s defence
view (an NPC weighing a disclosed fact) built its worlds from the whole secret roster, so NPCs
weighed impossible Muddler worlds. Those are gone, and a few close weighings shift.
- **Divergence from `baseline_58cb94a`:** 54875 at record 6 (day 1), 98933 at 22 (day 1), 42 at 44
  (day 2) and 900 at 85 (day 3). 692 is identical.
- **Outcomes:** unchanged on every seed. The same people are hanged on the same days, and no
  seed has a winner by day 4.
- **Stability:** two captures were identical.

### Earlier baseline (Nov 20, drops removed): `baseline_58cb94a`

`tools/golden/baseline_58cb94a/` is the capture from `claude/remove-drops` at `58cb94a` (main at
`ec0b48a`, with #394 and #401, merged in). Night walkers no longer drop anything on their route
(Michael, Nov 19, "Remove drops altogether"). The drop rolls no longer draw, so every night after
the first walker plays out differently. `LEGACY_EXTRA_SHIFT_DRAW` is kept, so deals are unchanged.
- **Divergence from `baseline_7792e9a`:** every seed, from the meta record. Night 0 runs inside
  `new_case`, so the world's random state after setup already differs.
- **Outcomes:**
  - **42:** main hangs Agnes on day 3 and good wins. Now nobody is hanged and there's no winner
    by day 4.
  - **54875:** main hangs Greta (day 2) and Constance (day 3) and good wins. Now Edda (day 2)
    and Hollis (day 3) are hanged and there's no winner by day 4.
  - **692:** Constance on day 2 and Lian on day 3, instead of Constance on day 3 only. No winner
    by day 4 either way.
  - **900:** Greta on day 2 instead of Isolde on day 3. No winner by day 4 either way.
  - **98933:** Agnes on day 2 and Lian on day 3, instead of Merrin on day 2 and Isolde on day 3.
    No winner by day 4 either way.
- **Stability:** two captures were identical.

### Earlier baseline (Nov 20, the player's no counts too): `baseline_7792e9a`

`tools/golden/baseline_7792e9a/` is the capture from `claude/beadle-symmetric-vote` at `7792e9a`
(main at `39a57d2`, with #390, merged in). The player's no now pushes later voters toward no, at
about two-thirds of a yes (`PLAYER_VOTE_NO_SLOPE` 0.12, `PLAYER_VOTE_NO_OFFSET` -0.03), and a
nominee the player votes to spare trusts them a little more (`VOTED_NO_ON_ME_RISE` 0.04).
Michael set these on Nov 19.
- **Divergence from `baseline_9ea3f99`:** every seed, at the first tally where the player votes no.
  A `player_votes_no` part enters each voter's record. 42 diverges at record 48 (day 2), 54875 at 52
  (day 1), 692 at 104 (day 2), 900 at 65 (day 2) and 98933 at 52 (day 1).
- **Outcomes:**
  - **54875:** good now wins on day 3. Greta is hanged on day 2 as before, then Constance on day 3.
    Before, there was no winner by day 4.
  - **692:** only Constance is hanged, on day 3. Before, Greta was also hanged on day 2. There is no
    winner by day 4 either way.
  - **42, 900 and 98933:** unchanged.
- **Stability:** two captures were identical.

### Earlier baseline (Nov 20, private sharing grows each day): `baseline_9ea3f99`

`tools/golden/baseline_9ea3f99/` is the capture from `claude/beadle-private-share` at `9ea3f99`
(main at `561e17f`, with #365, merged in). An NPC who hasn't claimed a gift publicly
brings up its gift and its readings in private talk a little more often each day past day 1
(`SHARE_UNCLAIMED_DAY_BOOST` 0.15, new; Michael approved it on Nov 19).
- **Divergence from `baseline_0d796b3`:** 98933 from record 81 (day 2, the first private-talk
  draw of the day), and 900 from record 107 (day 3). 42, 54875 and 692 are identical.
- **Outcomes:**
  - **98933:** main hangs Merrin on day 2. Now it hangs Merrin on day 2 and Isolde on day 3,
    with no winner by day 4 either way.
  - **900:** unchanged (Isolde on day 3).
  - **42, 54875 and 692:** unchanged.
- **Stability:** two captures were identical.

### Earlier baseline (Nov 19, the Demon never detours in inference): `baseline_0d796b3`

`tools/golden/baseline_0d796b3/` is the capture from `claude/beadle-demon-detour` at `0d796b3`
(main at `2bdb785`, with #346, merged in). The movement model's Demon now walks only the direct
way to its victim, as the live Demon does (Michael, Nov 17), instead of a 5% detour allowance.
Every belief that weighs a sighting or trace against the Demon's route moves a little.
- **Divergence from `baseline_652298a`:** every seed, from the first day's belief refreshes
  (42 at record 21, 54875 at 9, 692 at 14, 900 at 5, 98933 at 13).
- **Outcomes:**
  - 42, 692 and 98933: unchanged.
  - 54875: Greta is hanged on day 2 and nobody on day 3, instead of Edda on day 2 and Hollis
    on day 3. No winner by day 4 either way.
  - 900: Isolde is hanged on day 3 instead of Lian. No winner by day 4 either way.

### Earlier baseline (Nov 19, a Lamplighter's count can be broken, Lamplighter fix (b) step 1, #346): `baseline_652298a`

`tools/golden/baseline_652298a/` is the capture from `claude/lamplighter-count` at `652298a`
(main with #349 merged in). A Lamplighter's count is now mixed as sound or broken, like a Night
Watch list: a listener weighs the chance that the Lamplighter is evil, poisoned or Delusional, and
a broken count says nothing. Before, every count was taken as sound. (It replaces
`baseline_d33fdae`, made for this PR before #349 landed; the divergence is the same.)
- **Divergence from `baseline_7a10762`:** 42 from record 1 (a reading's vetting lift on the
  first day, 0.003 to 0.001), 54875 from record 79 (Jory's refresh on day 2), 900 from record 52
  (Isolde's cover on day 2) and 98933 from record 82 (Nisha's refresh on day 2). 692 is identical.
- **Outcomes:** the winner and the last day are unchanged on all five, and 42, 54875, 692 and 900
  hang the same people. 98933's hangings change: day 2 hangs Merrin (good, the Surveyor, nominated
  by Dorian) instead of Dorian (good, the Clerk), and day 3 hangs no one instead of Isolde (the
  Revenant).
- **Stability:** two captures were identical.

### Earlier baseline (Nov 19, several doubted readings weighed symmetrically, Steward A3): `baseline_7a10762`

`tools/golden/baseline_7a10762/` is the capture from `claude/a3-doubted-symmetric` at `7a10762`.
When a judged set holds several readings the listener doubts, the role check weighs them
symmetrically (all genuine, or exactly one broken), not one after another in card order.
- **Divergence from `baseline_ee15238`:** every seed, at the first night's refreshes (42 at
  record 9, 54875 at 59, 692 at 28, 900 at 17, 98933 at 58), in belief values only.
  - **Step records:** on 54875, 692 and 98933, every NPC's suspicion is identical. On 42, 102 of
    966 suspicion values move, by at most 0.004; on 900, 138 of 1,260, by at most 0.009.
- **Outcomes:** all five unchanged: the same hangings on the same days and the same winner.
- **Stability:** two captures were identical.

### Earlier baseline (Nov 19, movement factor handles on their own scale, #344): `baseline_ee15238`

`tools/golden/baseline_ee15238/` is the capture from `claude/factor-norm-handles` at `ee15238`
(main with #345 merged in). A movement factor's compiled handle is now shared only between uses
scored on the same scale. Before, a mixed Night Watch list's broken branch could share a handle
with an identical factor used on its own and rewrite that factor's scale; the last mix to attach
decided how it scored.
- **Divergence from `baseline_2ac19a1`:** seed 42 only, in 2 values at rounding level (the
  first at record 67, Fenwick's raw posterior on Kiran: 0.07560079988852052 to
  0.07560079988852055). That's one such collision on main, between two scales that differed only
  in the last digit. The other four seeds are identical, and seed 42 matches at `--tol 1e-12`.
- **Outcomes:** all five unchanged.
- **Stability:** two captures were identical.

### Earlier baseline (Nov 19, Argon's single end-of-night belief flush, #289): `baseline_2ac19a1`

`tools/golden/baseline_2ac19a1/` is the capture from `claude/nice-mayer-naok85` at `2ac19a1`
(Argon's `argon/dawn-belief-flush` at `72be00b` with main `7d9246f` merged in, by Bailiff on
Seneschal's instruction, Nov 19). The night's belief refreshes are consolidated into a single
flush at the end of the night, so each NPC refreshes fewer times. The values move only slightly
in each refresh that remains.
- **Divergence from `baseline_2829999`:** every seed, at the first night's refreshes (42 at
  record 9, 54875 at 56, 692 at 166, 900 at 17, 98933 at 55). There are fewer refresh records
  (69 to 64, 301 to 293, 250 to 245, 138 to 132, 253 to 245), and belief values differ in the
  third or fourth decimal place.
- **Outcomes:** all five unchanged: the same hangings on the same days, the same nominators and
  voters, and the same winner.
- **Stability:** two captures were identical, with engine fields included.

### Earlier baseline (Nov 19, "their readings agree with what I know"): `baseline_2829999`

`tools/golden/baseline_2829999/` is the capture from `claude/beadle-readings-agree` at `2829999`
(main with #319 merged in). A good listener whose record holds a moderate or known
confirmation of someone's readings gives it as its reason, in a vote against them or asked its
opinion of them, with a card citing the confirmed reading. Wording only: no suspicion moves.
- **Divergence from `baseline_8d946e7`:** 54875, 692 and 98933 at day 2's vote, where a no-voter
  gives the new reason; 42 and 900 are identical.
- **Outcomes:** all five unchanged.
- **Stability:** two captures were identical.

### Earlier baseline (Nov 19, trust from readings that confirm): `baseline_8d946e7`

`tools/golden/baseline_8d946e7/` is the capture from `claude/beadle-reading-trust` at `8d946e7`
(main with #320 merged in). The trust a confirming reading earns counts in the same refresh's
solve (Bailiff's `test_workshop_action` catch), so it takes effect one refresh sooner than in
the earlier captures of this branch. A good listener gains trust in a teller whose reading
confirms what it knows or strongly believes (small 0.06, moderate 0.12, known 0.20), once per
reading by its logical origin. The agreement step from #292 becomes 0.02 (Michael, Nov 19, set
R3). The record of confirmations is kept in `workshop_state`.
- **Divergence from `baseline_6569929`:** every seed, from record 1 (the record's place in each
  NPC's `workshop_state`, and the first day's refreshes judging the night-0 readings).
- **Outcomes:**
  - **42, 692 and 900:** unchanged.
  - **54875:** hanged Edda on day 3 with no winner by day 4. Now it hangs Edda on day 2 and
    Hollis on day 3, still with no winner by day 4.
  - **98933:** good won on day 2, hanging Odette. Now it hangs Dorian on day 2 and Isolde on
    day 3, with no winner by day 4.
- **Stability:** two captures were identical.

### Earlier baseline (Nov 19, self-doubt from the judge): `baseline_6569929`

`tools/golden/baseline_6569929/` is the capture from `claude/self-doubt-posterior` at `6569929`
(main `aef2ff9` merged in). A good NPC's self-doubt is now the judge's chance each night's own
reading was wrong (`OwnGiftDoubt`), computed when first read rather than stored; the poison and
Delusional prior that `workshop_state.self_doubt` used to hold is stored as
`workshop_state.self_doubt_prior`.
- **Divergence from `baseline_659996a`:** every seed from record 1, only in those stored fields
  (`self_doubt` gone, `self_doubt_prior` added). With `--ignore engine,self_doubt,self_doubt_prior`
  all five seeds are identical: no belief, vote, nomination or execution moves, since nothing in
  play reads self-doubt yet.
- **Outcomes unchanged:** the same executions, nominators, winners and record counts on every
  seed.

### Earlier baseline (Nov 19, "Demon" capitalised in player-facing text): `baseline_659996a`

`tools/golden/baseline_659996a/` is the capture from `claude/herald-hanged-refusals` (#312) at
`659996a` (main `05d81a3` merged in). Michael approved capitalising "Demon" throughout (Nov 19):
"the demon" becomes "the Demon" in readings, role descriptions, filed-case text, endings, logs and
dialogue. #312 also carries Michael's two hanged-Demon refusal lines, which golden doesn't reach.
- **Text only:** every record is identical to `baseline_d6a93f1` once case is ignored, on all five
  seeds. No belief, vote or outcome moves, and the record counts are the same.
- **First text difference:** 42 and 900 at record 1 (a Seer reading's text), 54875 and 98933 at
  record 54, and 692 at record 25 (the evening reply).
- **Stability:** two captures were identical.

### Earlier baseline (Nov 19, meetings feed the gossip network): `baseline_d6a93f1`

`tools/golden/baseline_d6a93f1/` is the capture from `claude/beadle-evil-confer` at `d6a93f1`
(main `8801906` merged in). Those at the place where two people talked after the player had
gone see it. A witness passes on a meeting in conversation, and asked about either person an
NPC reports it, first or second hand (BACKLOG item 3, Michael, Nov 18-19). The pairing itself is
unchanged.
- **Divergence from `baseline_22733aa`:**
  - 54875 from record 84 (day 2: a meeting seen after the player had gone);
  - 692 from record 40 (Bart's refresh on day 2, after hearing of a meeting);
  - 98933 from record 82 (Dorian's refresh on day 2);
  - 42 and 900 are identical.
- **Outcomes:**
  - **692:** hanged Constance on day 3; now also hangs Greta on day 2. No winner by day 4.
  - **42, 54875, 900 and 98933:** unchanged.
- **Stability:** two captures were identical.

### Earlier baseline (Nov 19, a Warden's guard read with its night): `baseline_22733aa`

`tools/golden/baseline_22733aa/` is the capture from `claude/warden-night-item` at `22733aa`
(main `0670ba8` merged in). A Warden's guard report now sits in its night's movement item with
that night's sightings and alibis (`Connections.NIGHT_ROLES`), so a quiet-night guard is weighed
together with who was seen near the guarded door, instead of alone.
- **Divergence from `baseline_74eb971`:** 692 from record 32 (Nisha's refresh on day 2, the
  first refresh that holds a Warden's guard). 42, 54875, 900 and 98933 are identical.
- **Outcomes:** 692 hangs the same person, Constance, on day 3, with the same eight yes votes.
  Nisha now nominates her instead of Fenwick. It still reaches day 4 with no winner, in 249
  records (was 251). Every other seed is unchanged.
- **Stability:** two captures were identical. The same divergence and outcome as this branch's
  earlier captures on older mains (`baseline_e1d1934`, `baseline_3710796`, never on main).

### Earlier baseline (Nov 19, backing a case builds trust): `baseline_74eb971`

`tools/golden/baseline_74eb971/` is the capture from `claude/beadle-agreement-trust` at `74eb971`
(main `4248293` merged in, with #296). A good NPC warms a little to those who vote
the same way, and to someone who nominates or accuses a person it already suspects (Michael,
Nov 18). The reading steps were taken out on Nov 19 and moved to their own item, so readings
change no trust here. It replaces this PR's earlier `baseline_6c45840`, which was on main before
#296; against it, only 98933 moves (from its day-2 nomination, under #296's retuned lie call),
with the same outcome.
- **Divergence from `baseline_21df80d`:** every seed, at the first ballot or the refresh after
  it. 54875 and 98933 from record 52 (day 1's vote), 42 from 55 and 900 from 74 (day 2's vote),
  692 from 62 (Nisha's refresh on day 2).
- **Outcomes:**
  - **42:** unchanged (good on day 3, hanging Agnes).
  - **692:** unchanged (Constance hanged on day 3, no winner by day 4).
  - **900:** unchanged (Lian hanged on day 3, no winner by day 4).
  - **54875:** hanged Greta on day 2 and Edda on day 3; now hangs only Edda, on day 3.
  - **98933:** hanged Dorian on day 2 and Isolde on day 3; now good wins on day 2, hanging Odette.
- **Stability:** two captures were identical.

### Earlier baseline (Nov 18, the Mistaken label): `baseline_21df80d`

`tools/golden/baseline_21df80d/` is the capture from `claude/honest-mistake` at `21df80d`
(main `678838f`). "misled" and "failed gift" become one honest-mistake label, Mistaken, and a
lie call's gate and floor are retuned so it moves suspicion.
- **Divergence from `baseline_e287b3d`:**
  - 98933 from record 147, 900 from record 138 and 54875 from record 295. Each is only the
    stored mode of an NPC's "misled" defence challenge, now "impaired", the merged mode's
    code name.
  - 42 and 692 are identical.
  - With `--ignore engine,mode`, all five seeds are identical, so no belief, vote or
    execution moves. Nothing in an autoplay game makes a player lie call.
- **Outcomes unchanged:** the same executions, nominators, winners and record counts on every
  seed.
- **Stability:** two captures were identical.

### Earlier baseline (Nov 18, a Night Watch list sound or broken as a whole): `baseline_e287b3d`

`tools/golden/baseline_e287b3d/` is the capture from `claude/nightwatch-whole-list` at `e287b3d`
(main `0670d55`). Another's Night Watch list is mixed as sound (each name at its small error)
or broken (it says nothing about who walked), with the watcher's poison and Delusional priors as
the broken chance. A list wrongly naming the listener is kept instead of set aside.
- **Divergence from `baseline_96e729f`:**
  - 692 and 98933 from record 1 (the first day's beliefs: small shifts wherever a Night Watch
    list is held).
  - 54875 from record 13 (Dorian's refresh on day 1).
  - 42 from record 61 (Fenwick's refresh on day 2).
  - 900 is identical.
- **Outcomes unchanged:**
  - The same executions, nominators and winners on every seed: 42 good on day 3; 54875, 692,
    900 and 98933 reach day 4 with no winner.
  - Record counts are the same except 54875 (345, was 352) and 98933 (291, was 307).
- **Stability:** two captures were identical.

### Earlier baseline (Nov 18, bluffers blend in or disrupt by evil type): `baseline_96e729f`

`tools/golden/baseline_96e729f/` is the capture from `claude/beadle-bluff-blend` (#269) at `96e729f`
(main `c4f5dc6` merged in): the Rumormonger, Clerk, Martyr, Gravedigger, Executor and Confessor
bluffs choose by evil type (Michael, Nov 18), with new rolls on the first night.
- **Divergence from `baseline_a3fd022`:** 54875, 692, 900 and 98933 from record 0 (the world's
  random state after the first night's fabrications). 42 is identical.
- **Outcomes:**
  - **42:** unchanged (good on day 3).
  - **54875:** was good on day 2 after hanging Constance. Now day 4 with no winner, after
    hanging Greta on day 2 and Edda on day 3.
  - **692:** hangs only Constance, on day 3. Merrin is no longer hanged on day 2.
  - **900:** hangs Lian on day 3, not Constance on day 2.
  - **98933:** now hangs Dorian on day 2 and Isolde on day 3 (none before).
  - Every seed but 42 reaches day 4.
- **Stability:** two captures were identical.

### Earlier baseline (Nov 18, premise centring B): `baseline_a3fd022`

`tools/golden/baseline_a3fd022/` is the capture from `claude/premise-centre-b` (#246) at `a3fd022`
(main `2430ea5` merged in). An item a case brings is judged against what the listener already
held of it, so only what it adds by itself is centred on the case's premise. A stored case
carries every person it argues about.
- **Divergence from `baseline_1dd16d5`:**
  - 42 from record 40 (Kiran's refresh on day 2).
  - 692 from record 30 (Constance's cover on day 1).
  - 900 from record 126 (Isolde's cover on day 2).
  - 98933 from record 155 (Merrin's refresh on day 2).
  - 54875 is identical.
- **Outcomes:**
  - The executions and winners are the same on every seed: 42 good on day 3, 54875 good on
    day 2, and 692, 900 and 98933 reach day 4 with no winner.
  - On 692, Bart rather than Nisha now nominates Constance for her hanging on day 3.
  - Record counts are the same except 692 (296, was 277) and 98933 (387, was 386).
- **Stability:** two captures were identical.

### Earlier baseline (Nov 18, eleven hint families): `baseline_1dd16d5`

`tools/golden/baseline_1dd16d5/` is the capture from `claude/hint-families` at `1dd16d5`
(main `92a247a` merged in): eleven hint families with deliberate overlaps, and a gift in
several families hints from the one with the most gifts on the script (`C.hint_package`).
- **Divergence from `baseline_45b7506`:** only which family a hint names, its wording and
  its role list. 692 from record 1 (Nisha hears a Medium's hint as night sight, not the
  dead) and 900 from record 5 (Kiran hears a Psychologist's hint as light against the
  dark, not reading people). With `--ignore engine,package,roles,text,reply,lines,statement`
  every seed is identical: no belief, vote or execution changes.
- **Outcomes:** all five unchanged; the end records are identical.
- **Stability:** two captures were identical.

### Earlier baseline (Nov 18, "was my reading poisoned?"): `baseline_45b7506`

`tools/golden/baseline_45b7506/` is the capture from `claude/poison-self-doubt` (#232) at
`45b7506` (main `f947be6` merged in): with a Poisoner possible, each of a good listener's own
readings carries the chance a Poisoner picked it that night as an honest doubt (combined with
the Delusional self-doubt as independent chances), and the judge weighs the reading as genuine
or broken by fit.
- **Divergence from `baseline_1e6b846`:** beliefs from the first record on every seed (the first
  day's own readings carry the doubt).
- **Outcomes unchanged:** the same executions, nominators and winners on every seed (42 good
  day 3; 54875 good day 2; 692, 900 and 98933 reach day 4 with no winner). Record counts are the
  same except 54875 (201, was 225).
- **Stability:** two captures were identical.

### Earlier baseline (Nov 18, "it's another of us"): `baseline_1e6b846`

`tools/golden/baseline_1e6b846/` is the capture from `claude/beadle-group-defence` (#249) at
`1e6b846` (main `23136f3` merged in): a nominee named by a reading over a group (a Dowser's count,
a Chronicler's three, a Surveyor's mixed street, a Medium's relay of one) says it's one of the
others, naming them when there are one or two and none is a teammate.
- **Divergence from `baseline_23d0330`:** 54875 from record 42 (Hollis's refresh on day 1) and
  692 from record 39 (Constance's cover on day 1): an owned defence that was a challenge is now
  the group defence ("rival"). 42, 900 and 98933 are identical.
- **Outcomes unchanged:** the same executions, nominators, votes and winners on every seed
  (54875 good on day 2; 692 reaches day 4 with no winner). Record counts are the same.
- **Stability:** two captures were identical.

### Earlier baseline (Nov 18, a relayed sighting's only teller is its relayer): `baseline_23d0330`

`tools/golden/baseline_23d0330/` is the capture from `claude/relayer-in-contest` at `23d0330`
(main `b65b728` merged in): in the sighter contests a Medium's relay is contested only as the
relayer's word. The dead person never told it, so it can't have invented it; counting them
as a teller too let the two-sighter cap drop the relayer, and an evil Medium's invented relay
was weighed as the dead's honest word.
- **Divergence from `baseline_be621cd`:** 98933 only, from record 209 (Agnes's refresh on day
  2, after the good Medium Agnes's relays): beliefs move in the fourth decimal. 42, 54875,
  692 and 900 are identical.
- **Outcomes unchanged:** the same executions, nominators and winners on every seed. Record
  counts are the same.
- **Stability:** two captures were identical.

### Earlier baseline (Nov 18, evil's lie reasons in plain words): `baseline_be621cd`

`tools/golden/baseline_be621cd/` is the capture from `claude/herald-lie-reasons` (#241) at
`be621cd` (main `040d115` merged in): evil's "think: lie" lines and fabrication reasons are
reworded for the reveal (names, roles, ordinal nights, "evil's scapegoat").
- **Divergence from `baseline_490cdcf`:** text only. 394 strings differ (the `why` of fake
  readings and sightings, and the lie lines), no number, list or other value. 42 and 900 are
  identical; 54875 differs from record 84, 692 from 82, 98933 from record 1.
- **Outcomes:** all unchanged (42 good day 3; 54875 good day 2; 692 and 900 reach day 4 with no
  winner, the same executions; 98933 reaches day 4 with no executions). Record counts unchanged.
- **Stability:** two captures were identical.

### Earlier baseline (Nov 18, a good listener doubts its own Delusional gift): `baseline_490cdcf`

`tools/golden/baseline_490cdcf/` is the capture from `claude/delusional-self-doubt-2` (#216) at
`490cdcf` (main `f23566a` merged in): with Delusional on the script, a good listener that
could hold it gives each night of its own readings a small honest doubt
(`DELUSIONAL_SELF_DOUBT`, 10%), so its own gift's word softens a little, never as a charge
of lying.
- **Divergence from `baseline_58dac68`:** beliefs from the first record on every seed (the
  first day's own readings carry the doubt: a Lamplighter's, Night Watch's, Clerk's,
  Surveyor's or Seer's reading weighs about a tenth less to its holder).
- **Outcomes:** 42, 54875, 692 and 900 unchanged (42 good day 3; 54875 good day 2; 692 and 900
  reach day 4 with no winner, the same executions). **98933 changes:** the town no longer
  hangs Isolde (the Revenant, evil) on day 3; all five day-3 nominations fail, Nisha's of the
  Demon Odette at 3 of the 5 votes needed. It still reaches day 4 with no winner. Record
  counts are the same except 98933 (386, was 414).
- **Stability:** two captures were identical.

### Earlier baseline (Nov 18, a "taken together" reason measured in the belief model): `baseline_58dac68`

`tools/golden/baseline_58dac68/` is the capture from `claude/joint-reasons-in-belief-model` at
`58dac68` (main `80f7605` merged in): reason attribution weighs a joint ("taken together")
reason by re-running the listener's own connections refresh without the card, so the reason
an NPC gives is what moved it in the belief model.
- **Divergence from `baseline_44073d9`:** reasons first, then what NPCs say and hear: 42 from
  record 77 (Fenwick's reason for Agnes, day 3), 54875 from 196 (Edda's reasons, day 2), 692
  from 38 (Nisha's suspicion, float noise at 1e-17, day 1), 900 from 116 (a few beliefs by
  about 0.2 points, day 2), 98933 from 117 (Lian's reasons, day 2). With the new measure's
  results thrown away but its refreshes still run, seeds 900 and 692 are identical to
  `baseline_44073d9`, so the change comes through the reasons, not a side effect. Record
  counts: 692 has 277 (was 266), 900 201 (was 202); the others are the same.
- **Outcomes unchanged:** the same executions, nominators and winners on every seed (42 good
  day 3; 54875 good day 2; 692, 900 and 98933 reach day 4 with no winner).
- **Stability:** two captures were identical, and identical to the capture before main was
  merged in.

### Earlier baseline (Nov 18, own home nights in the movement model): `baseline_44073d9`

`tools/golden/baseline_44073d9/` is the capture from `claude/own-night-knowledge` (#228) at
`44073d9` (main `65a41b4` merged in): a good listener's known home nights reach its movement
model as soft alibis, and the sighting contests take their balance from what an outsider
could know, so an invented sighting or relay of a home-staying listener counts against the
teller.
- **Divergence from `baseline_fdaccb0`:** beliefs only: 42 from record 9 (Isolde, day 1),
  54875 from record 65 (Odette, day 1), 692 from record 6 (Merrin, day 1), 900 from record 28
  (Constance, day 1), 98933 from record 85 (Lian, day 2).
- **Outcomes unchanged:** 42 good day 3; 54875 good day 2; 692, 900 and 98933 reach day 4 with
  no winner. Record counts are the same.
- **Stability:** two captures were identical.

### Earlier baseline (Nov 18, bluff motives in plain words): `baseline_fdaccb0`

`tools/golden/baseline_fdaccb0/` is the capture from `claude/herald-bluff-motives` at
`fdaccb0` (main `5ef66da` merged in): every fabricated reading's recorded motive (`why`)
now reads in plain words, as Michael approved (Nov 17). "Whom evil meant to hang" replaces
"scapegoat", "a fellow evil" replaces "teammate", street and role names replace codes, days
are ordinals, and numbers the player never saw are gone.
- **Divergence from `baseline_e1f0fc2`:** text only, on every seed, all in `why` fields
  (1,148 strings). Record counts are the same.
- **Outcomes unchanged:** the same hangings, votes and nominators as `baseline_e1f0fc2`.
- **Stability:** two captures were identical.

### Earlier baseline (Nov 18, the vigil watches who leaves): `baseline_e1f0fc2`

`tools/golden/baseline_e1f0fc2/` is the capture from `claude/vigil-leavers` at `e1f0fc2`
(main `eb74fad` merged in): the vigil sees residents leaving the watched block instead of
walkers arriving (Michael, Nov 17, `docs/design/vigil.md` option A), with Herald's wording.
- **Divergence from `baseline_823d388`:** text only, one string on every seed: the night
  prompt's help line, "'vigil <block>' (watch for activity arriving on a block)" is now
  "'vigil <block>' (watch who goes out from a block at night)". All five seeds diverge at
  the first night's prompt (42 record 6, 54875 61, 692 60, 900 23, 98933 71). With that
  string put back, all five are identical to `baseline_823d388` at `--tol 0`. Record counts
  are the same.
- **Why the rule itself doesn't move golden:** the passive golden player never keeps a
  vigil.
- **Outcomes unchanged:** the same hangings, votes and nominators as `baseline_823d388`.
- **Stability:** two captures were identical.

### Earlier baseline (Nov 17, joint reasons measured within one model): `baseline_823d388`

`tools/golden/baseline_823d388/` is the capture from `claude/count-reading-reasons` (#204) at
`823d388` (main `c1e1b70` merged in): a "taken together" reason's weight is what removing its
card really changes, measured within the attribution's own model. Beliefs don't change; what
NPCs cite does, and so what they do with it.
- **Divergence from `baseline_89770fe`:** where a cited reason changes: 42 from record 77
  (day 3), 54875 from record 87 (day 2), 692 from record 83 (day 2), 900 from record 131
  (day 2 meeting), 98933 from record 99 (day 2).
- **Outcomes:** 42 good day 3, 54875 good day 2, 692 and 900 reach day 4 with no winner (all
  unchanged). **98933 changes:** good won on day 3; now play reaches day 4 with no winner.
- **Stability:** two captures were identical.

### Earlier baseline (Nov 17, 89077 routing): `baseline_89770fe`

`tools/golden/baseline_89770fe/` is the capture from `claude/beadle-89077-routing` (#205) at
`89770fe` (main `f408a60` merged in): which answer a nominee gives. A sighting the nominator
already told the town now reaches the defence, a dead accuser is said to have "lied", the
"Then ... is lying" opener needs a line before it, and a gift's readings recap as one reason.
- **Divergence from `baseline_1f2e761`:** 42 (record 108, day 3) and 54875 (record 51, day 1)
  in spoken text only. 692 (record 111, day 2): Merrin answers Fenwick's sighting with where
  they were and "Fenwick lied" instead of a reading challenge, so listeners' beliefs about
  Merrin shift slightly and the record count changes. 900 (record 72, day 2): Constance's
  nomination keeps her told sighting for the defence, and Greta's line loses its "Then".
  98933 (record 60, day 1): Nisha's "made it up" line, with small belief shifts after it.
- **Outcomes unchanged:** same hangings, votes, nominators and deaths. 42 good day 3; 54875
  good day 2; 692 and 900 reach day 4 with no winner; 98933 good day 3.
- **Stability:** two captures were identical.

### Earlier baseline (Nov 17, Insight's joining bar): `baseline_1f2e761`

`tools/golden/baseline_1f2e761/` is the capture from `claude/insight-core-bar` (#199) at
`1f2e761` (main `ae6637a` merged in): Insight sets how readily a card joins an NPC's core
(the joining bar runs from 0.8 for a dull NPC to 0.1 for a sharp one; it was 0.8 for all).
- **Divergence from `baseline_eb8e59b`:** beliefs only, where a sharper NPC's core now takes
  in a card a dull one wouldn't: 42 from record 35 (Isolde, day 2), 54875 from record 24
  (Greta's cover, day 1), 692 from record 17 (Fenwick, day 1), 900 from record 88 (Kiran,
  day 2), 98933 from record 14 (Odette's cover, day 1).
- **Outcomes unchanged:** 42 good day 3; 54875 good day 2; 692 and 900 reach day 4 with no
  winner; 98933 good day 3.
- **Stability:** two captures were identical.

### Earlier baseline (Nov 17, bluff motives name people): `baseline_eb8e59b`

`tools/golden/baseline_eb8e59b/` is the capture from `claude/beadle-motive-names` at `eb8e59b`
(main `bf7b4f9` and #224 merged in): each fabrication's recorded motive (`why`) swaps
people's ids for their names (Steward A3).
- **Divergence from `baseline_5c99636`:** all 5 seeds, from record 1, in the `why` field
  only. Record counts are the same, and no other field differs.
- **Outcomes unchanged:** 42, 54875 and 98933 good wins as before; 692 and 900 unfinished
  as before. Same hangings, votes and nominators.
- **Stability:** two captures were identical.

### Earlier baseline (Nov 17, 23973 wording): `baseline_5c99636`

`tools/golden/baseline_5c99636/` is the capture from `claude/herald-23973-wording` at
`5c99636` (main `f754421` merged in): playtest 23973's wording. Of what it changes, only
Nisha's agreement line reaches these games: "My own model aligns with {accuser} regarding
{target}" is now "My own reckoning agrees with {accuser} about {target}".
- **Divergence from `baseline_3ef0e2f`:** text only, 3 strings, all that line: 692 from
  record 189 (day 3 meeting) and 98933 from record 117 (day 2 meeting). Record counts are
  the same. 42, 54875 and 900: identical.
- **Outcomes unchanged:** the same hangings, votes and nominators as `baseline_3ef0e2f`.
- **Stability:** two captures were identical.

### Earlier baseline (Nov 17, 89077 wording): `baseline_3ef0e2f`

`tools/golden/baseline_3ef0e2f/` is the capture from `claude/herald-89077-wording` at
`3ef0e2f` (main `ae6c304` merged in): playtest 89077's wording fixes. Nights are spoken as
ordinals (the Warden, the Medium, a home alibi for an earlier night), and a Lamplighter's
count given as a reason says "my count of folk abroad that night doesn't square with what
we've been told" instead of "...leaves them among the likeliest" (Michael, Nov 17).
- **Divergence from `baseline_f554c4a`:** text only, on two seeds; every changed field is a
  string (133 in all) and record counts are the same.
  - 692 from record 173 (day 3): Agnes's Medium reading, "...on the Docks on night 0" now
    "...the night before you arrived".
  - 98933 from record 134 (day 2): Bartholomew's nomination of Dorian gives the count line.
  - 42, 54875 and 900: identical.
- **Outcomes unchanged:** the same hangings, votes and nominators as `baseline_f554c4a`.
- **Stability:** two captures were identical.

### Earlier baseline (Nov 17, lie severity): `baseline_f554c4a`

`tools/golden/baseline_f554c4a/` is the capture from `claude/lie-severity` at `f554c4a`
(main `317e040`, after #194, merged in): a good person's own "I was home" is no longer
certain (`Tuning.Workshop.GOOD_OWN_ALIBI_OUT` = 0.2, measured: 26% of good people who were
out told the player "home"), so being seen out after saying "home" is strong evidence, not
proof.
- **Divergence from `baseline_928cb8b`:** 42 (record 23), 54875 (record 1), 692 (record 2)
  and 98933 (record 9): suspicion shifts wherever someone's own "home" meets a sighting.
  900 is identical.
- **Outcomes:** 42, 692, 900 and 98933 unchanged (same hangings, votes and nominators).
  - **54875 changes:** Constance (the Demon) is hanged on day 2 (5 to 4, Jory nominates)
    and good wins that day. Before, Dorian, a good Archivist and a Sleepwalker, was hanged
    on day 2: Isolde (good Lamplighter) saw him out on the Docks the night Hollis died,
    and Dorian, who honestly believed he'd been home, said so. A good person's own "home"
    against a sighting was proof; it is now 1 chance in 5 of an honest mistake, so the town
    doesn't hang him on it and turns to Constance a day earlier.
- **Stability:** two captures were identical.

### Earlier baseline (Nov 17, Delusional readings): `baseline_928cb8b`

`tools/golden/baseline_928cb8b/` is the capture from `claude/delusional-double-charge` at
`928cb8b` (main `730897c` merged in): in play a world where a reading's teller is the
Delusional holder no longer checks that reading's content in the role check (the
false-report likelihood already prices it), so "they were Delusional" stands beside "they
lied". The listener's own readings keep their check: nobody doubts what they read
themself (Bailiff's run of test_connections_pairings).
- **Divergence from `baseline_85e9b36`:** every seed from record 1. Delusional is a
  possible modifier on these scripts, so another teller's role-checked reading is a little
  less binding in the worlds where that teller could be Delusional: small shifts in
  suspicion from the first day.
- **Outcomes:** 42, 54875, 692 and 900 unchanged (same hangings, votes and nominators).
  - **98933 changes:** Isolde (the Revenant) hanged day 2, then Odette (the Demon) day 3,
    and good wins; before, Merrin, a good Surveyor with a Lovers secret, was hanged day 3
    and the case was open at day 4. On day 2 Merrin's Surveyor reading "doesn't fit the
    facts"; a Delusional Surveyor now explains part of that, so the nomination of her gets
    1 vote, not 4. Merrin owns her night out (meeting Hollis), and the town turns on
    Isolde, who had said she saw Merrin out where someone was killed. (My reading of the
    transcript, from the same change on an earlier base; the outcomes match.)
- **Stability:** two captures were identical.

### Earlier baseline (Nov 17, latest): `baseline_85e9b36`

`tools/golden/baseline_85e9b36/` is the capture from `claude/beadle-better-lie` at
`85e9b36` (main `c676018` merged in): a liar who notices its fabrication would point the
town at itself or a teammate tells a better lie from its gift's own alternatives, and a
held reading is checked again on the day it would be told.
- **Divergence from `baseline_a0a378d`:** two seeds.
  - **54875, from record 179 (day 3, afternoon):** Constance, bluffing Dowser, would
    have given a count that lifts the town's suspicion of her by about 0.24. She says
    "on the Square I sensed 1 evil among Odette and Edda" instead (about 0.06).
  - **900, from record 143 (day 3, morning):** Isolde's held-back Gravedigger reading
    ("Constance, whom we hanged, was the Scion") is checked again before it's told. It
    would now lift her by about 0.9, and this time she doesn't notice, so it goes out.
- **Outcomes unchanged:** 42 (Agnes hanged day 3, good wins), 54875 (Dorian day 2,
  Constance day 3, good wins), 692 (Merrin day 2, Constance day 3, open at day 4), 900
  (Constance day 2, open at day 4), 98933 (Merrin day 3, open at day 4). Every hanging's
  vote counts are the same.
- **Stability:** two captures were identical, and identical to a capture taken before
  main `c676018` was merged in.

### Earlier baseline (Nov 17, later): `baseline_a0a378d`

`tools/golden/baseline_a0a378d/` is the capture from `claude/beadle-fabrication-check` at
`a0a378d` (main `45ebd82` merged in): evil fabrications are checked against the public
readings before they're told (`sim/fabrication_check.gd`).
- **Divergence from `baseline_1c9ac48`:** every seed from record 1, because each
  fabrication now carries its check (`vet`: the lift it would give the liar's team, and the
  outcome) in the evil member's and its shadow's readings. Only one fabrication in the five
  games is self-incriminating: on 900, Isolde (bluffing Gravedigger) would have said
  Constance, a good woman just hanged, was the Scion, which beside the public record lifts
  the town's suspicion of Isolde by about 0.8. She notices and holds it back a day.
- **Outcomes unchanged:** 42 (Agnes hanged day 3, good wins), 54875 (Dorian day 2,
  Constance day 3, good wins), 692 (Merrin day 2, Constance day 3, open at day 4), 900
  (Constance day 2, open at day 4), 98933 (Merrin day 3, open at day 4); every hanging's
  votes are the same.
- **Stability:** two captures were identical.

### Earlier baseline (Nov 17): `baseline_1c9ac48`

`tools/golden/baseline_1c9ac48/` is the capture from `claude/martyr-alternatives` at
`1c9ac48`: a Martyr's public promise followed by the chosen's hanging, with the Martyr
still standing, is now read by the judge (the chosen evil or Marked, or the promise false).
- **Divergence from `baseline_bb6f01c`:** only 692, from record 244 (Hollis's cover, day 3
  night). Hollis, an evil Martyr bluff, promised his teammate Constance, and Constance was
  hanged on day 3 with Hollis alive, so every mind's reading of Constance and Hollis moves
  a little (Constance up about 0.02 for Hollis's cover).
- **Outcomes unchanged:** 692 still hangs Merrin (day 2) and Constance (day 3) and reaches
  day 4; 42, 54875, 900 and 98933 are identical.
- **Stability:** two captures were identical.
- **Re-checked on main `cd3aeb4`** (after Argon's #181, merged into the branch): two fresh captures identical to each other and to this baseline, so it stands unchanged.

### Earlier baseline (Nov 16, later): `baseline_bb6f01c`

`tools/golden/baseline_bb6f01c/` is the capture from `claude/triage-nov16` (#162): the
approach interstitial (2.8/8.3), the "+N people there" note on far sightings (8.2), and a
Lovers confession proving the partner (5.9).
- **Divergence from `baseline_a713ca5`:** text only on 42, 54875, 692 and 98933 (the
  sighting note on the board, the approach passage in replies); outcomes unchanged.
- **900 changes outcome:** Greta and Jory are the Lovers. A confession by one now proves the other
  too, so neither is hanged: Constance is hanged day 2 and play reaches day 4 (was: Greta
  and Jory hanged, evil wins day 3).
- **Stability:** two captures were identical.

### Earlier baseline (Nov 16): `baseline_a713ca5`

`tools/golden/baseline_a713ca5/` is the capture from `claude/triage-behaviour` (#160): the
connections belief model on by default (`Tuning.Workshop.CONNECTIONS`), plus the playtest
triage behaviour batch (3.1-3.6, 3.8, section 6's Dowser bluff, 7.1 the Warden on night 0).
- **Divergence from `baseline_b281427`:** every seed from its first refresh (record 1; 692 at
  its meta record), as every mind now carries `workshop_state.connections`. Outcomes at the
  capture's end:
  - 42: unchanged (Agnes hanged day 3, good wins);
  - 54875: Dorian hanged day 2 instead of Edda, Constance day 3, good wins;
  - 692: Merrin and Constance hanged, play reaches day 4 (was: good wins day 3);
  - 900: Greta and Jory hanged, evil wins day 3 (was: open at day 4);
  - 98933: only Merrin hanged (day 3), open at day 4.
- **Stability:** two captures were identical.

### Earlier baseline (Nov 13): `baseline_b281427`

`tools/golden/baseline_b281427/` is the capture from `claude/talk-sightings` (triage 1.7). A
conversation the player sees now also gives each talker their own sighting card (merged with
any sighting already held for them there). Player board only.
- **Divergence from `baseline_4a1a075`:** board length and card tags in every seed (42 at
  record 21, 54875, 692 and 900 at record 1, 98933 at record 4). Nothing outside `board` and
  `reply` changed in any record; record counts and outcomes are unchanged.
- **Stability:** two captures were identical.

### Earlier baseline (Nov 13): `baseline_4a1a075`

`tools/golden/baseline_4a1a075/` is the capture from `claude/playtest-fixes` (playtest triage
sections 1 and 2). Two kinds of change:
- **Play:** a Lover no longer passes on their partner's secret, which names them too. In 98933
  Merrin's only gossip was Hollis's "slips out to meet Merrin", so on day 1 afternoon
  Bartholomew approaches instead of Merrin.
- **Text only:** reading-based reason lines say why (`ReasonAttribution` joint lines, the
  off-block Surveyor line), the defence hinge lines, Hollis's and Nisha's "premises" wording.
- **Divergence from `baseline_6a22cac`:** 98933 at record 4 (the approach); 42 at record 40,
  54875 at 186, 692 at 52 and 900 at 62, all reason or speech text. Record counts and
  outcomes are unchanged.
- **Stability:** two captures were identical.

### Earlier baseline (Nov 12): `baseline_6a22cac`

`tools/golden/baseline_6a22cac/` is the capture from `claude/relay-bluff`. In play a held Medium
relay no longer proves its relayer is a good Medium (RoleConstraints): a world with the relayer
evil stays possible and the relay is their bluff. A relayed self-sighting is kept, as plain
ones are since #139.
- **Divergence from `baseline_300fe18`:** 42 at record 76 (refresh #57, Kiran, day 3
  evening) and 98933 at record 285 (refresh #251, Nisha, day 3 evening); the other three
  seeds are identical. Both outcomes are unchanged.
- **Record counts:** 98933 334 (was 346); the rest unchanged.
- **Stability:** two captures were identical.

### Older baseline (Nov 12): `baseline_300fe18`

`tools/golden/baseline_300fe18/` is the capture from `claude/self-sighting-clash`. A good NPC's
plain sighting of themselves on a night they know they spent at home is kept in the weighing
(it was rejected), so it counts against the sighter; with the Sleepwalker on the script the
listener's own home nights carry a 10% doubt. Night Watch lists and Medium relays are still
set aside.
- **Divergence from `baseline_f40ca05`:** 42 at record 31 (refresh #20, Nisha, day 2 evening:
  Agnes +0.05); the other four seeds are identical. The outcome of 42 is unchanged.
- **Record counts:** unchanged.
- **Stability:** two captures were identical.

### Earlier baseline (Nov 11): `baseline_f40ca05`

`tools/golden/baseline_f40ca05/` is the capture from `claude/gravedigger-bluff`. An evil
Gravedigger's report on a hanged good person reads the town's certainty from the hanging vote
and calls them a Minion more often the surer the town was (one extra evil decision roll).
- **Divergence from `baseline_bd1b404`:** 900 at record 91 (refresh #73, Isolde's cover mind,
  day 2 night); the other four seeds are identical. Counting the player's no vote in the
  town's certainty (Codex's review) moved only 900 again, from record 97.
- **Record counts:** 900 138 (was 143); the rest unchanged.
- **Stability:** two captures were identical.

### Earlier baseline (Nov 11): `baseline_bd1b404`

`tools/golden/baseline_bd1b404/` is the capture from `claude/sighter-contest`. A sighting (or a
Night Watch's "I saw X pass by") counts at `EVIL_SIGHTER_TRUTH` (0.15) of the time in a world
where its sighter is evil, and otherwise as an invented sighting (belief-model plan, Nov 11).
A sighter converted by the Revenant's curse is doubted only for what they told while converted.
- **Divergence from `baseline_a03bf72`:** every seed. 42 at record 31 (refresh #20, Nisha,
  day 2), 54875 at record 9 (refresh #6, Isolde, day 1), 692 at record 12 (refresh #7, Agnes,
  day 1), 900 at record 12 (refresh #8, Kiran, day 1), and 98933 at record 123 (refresh #105,
  Merrin, day 2). Adding the converted-sighter rule moved only 54875, from record 242 (day 3).
- **Record counts:** 42 101 (was 108), 54875 302 (321), 692 249 (251), 900 143, 98933 346 (285).
- **Stability:** two captures were identical.

### Older baseline (Nov 10): `baseline_a03bf72`

`tools/golden/baseline_a03bf72/` is the capture from `claude/own-alibi-lie-aware` (#124,
Quill). A person's own home alibi is lie-aware when the world makes them evil (belief-model
plan, Phase 1 fix 3).
- **Divergence from `baseline_73b103a`:** 42 at record 23 (refresh #14, Nisha, day 2),
  54875 at record 1, and 98933 at record 9 (refresh #3, Agnes, day 1). 692 and 900 are
  identical.
- **Record counts:** 42 108 (was 90), 54875 321, 692 251, 900 143, 98933 285.
- **Stability:** two captures were identical.

### Older baseline (Nov 10): `baseline_73b103a`

`tools/golden/baseline_73b103a/` is the capture from `claude/challenge-reliability`. An
accepted "lying" challenge no longer discounts the reading's reliability (belief-model plan,
Phase 1 fix 2).
- **Divergence from `baseline_0e64b81`:** only 98933, at record 256 (refresh #221, Isolde's
  cover on day 3, afternoon), by about 1e-6 in two requested suspicions. 42, 54875, 692 and
  900 are identical.
- **Record counts:** 42 90, 54875 321, 692 251, 900 143, 98933 285.
- **Stability:** two captures were identical.

### Earlier baseline (Nov 10): `baseline_0e64b81`

`tools/golden/baseline_0e64b81/` is the capture from `claude/npc-behaviour-1110` (#117).
Everyone now works one shift. The old extra-shift roll still draws, so setup deals the same;
every NPC with an old extra shift now has that phase free.
- **Divergence from `baseline_14f999c`:**
  - 54875 and 98933 part at the meta record (whose NPCs carry extra shifts).
  - 42 parts at record 2, 692 at record 3 and 900 at record 11, all on day 1 (more idle
    moves).
- **Smaller changes on the same branch:** the haunt-roll bonus, the dead's answers, and the
  −0.40 day-1 term.
- **Record counts:** 42 90, 54875 321, 692 251, 900 143, 98933 285.
- **Stability:** two captures were identical.

### Earlier baseline (Nov 9, late): `baseline_14f999c`

`tools/golden/baseline_14f999c/` is the capture from `claude/small-fixes-1109` at `14f999c`,
which is stacked on #113. Against `baseline_e25fca9`, only 692 changes, at record 76:
Nisha's defence is now a plea, not a challenge. She was out on the night Constance's
reading put her out, so she gives her account instead of calling the reading a lie (the
true-sighting defence). 42, 54875, 900 and 98933 are identical.

The branch's other changes don't reach the golden seeds:
- the board marks;
- the living-rival line;
- the clash-with-own-beliefs line;
- the doubt-after-a-hanging clause;
- the Breathstealer crowd boost: no Breathstealer acted in a crowd of three.

### Earlier baseline (Nov 9, night): `baseline_e25fca9`

`tools/golden/baseline_e25fca9/` is the capture from `claude/log-12926` at `e25fca9`. That
branch rewords an accusation reason when it rests on a reading about someone else. The old
wording was "my own reading contradicts their account". The new wording names the reading,
for example "my reading cleared Fenwick, and that doesn't square with their account".
- **900 and 54875:** only the reason text changes.
- **42 and 692:** behaviour changes too, because the meeting skips a point when its text was
  already spoken (`mind_meeting`, `spoken`). Distinct readings that used to share the
  generic wording no longer collapse into one, so different items get said, and owned
  defences and applied suspicion shift from there.
- **98933:** identical.
- **The Muddler's gossip floor** (also on that branch) changes nothing here: the default
  script has no Muddler.

Against `baseline_db5b24e`: 42 parts at record 43, 54875 at record 208, 692 at record 68,
900 at record 21; 98933 is identical. Record counts: 42 147, 54875 260, 692 207, 900 172,
98933 275. Two captures were identical.

### Earlier baseline (Nov 8, night): `baseline_db5b24e`

`tools/golden/baseline_db5b24e/` is the capture from `claude/recency` at `db5b24e`: PR #96
(recency, below) merged with main after #105–#109. It takes in three behaviour changes that
reached main tonight without a baseline of their own, so main's golden check was red between
#108 and this merge (Michael merged them for playtesting):
- #108, playtest 1709 fixes: one accusation per speaker per target per meeting (fewer
  testimony draws), the silenced give no greeting, the ward/sigil showing frees the floor,
  and reworded reasons ("doesn't fit the facts as I know them", the Surveyor's off-block
  line) that change reply text.
- #109, NPC chatter: per-slot conversation rolls, yesterday's talk at the tavern, the
  one-roll gift disclosure in NPC talk and the day-1 confidant. These change world RNG use
  from the first morning, so 54875, 692 and 98933 differ from the meta record on.
- #105 (demon types step 1) changed nothing (share 0).

Against `baseline_9a09894` (recency alone): 42 parts at record 41, 900 at record 2, the
other three at the meta record. Record counts: 42 142, 54875 254, 692 250, 900 169, 98933
275. Two captures identical.

### Earlier baseline (Nov 8, recency, branch only): `baseline_9a09894`

Removed: it never reached main (superseded by `baseline_db5b24e` above).

`tools/golden/baseline_9a09894/` is the capture from `claude/recency` at `9a09894` (PR #96,
on main `7017a98`): recency in bounded attention (card age fade, topic of the day, recall
on presentation, and NPCs' spoken reasons recalling their cards), the headline blend
scaled by strength, a dawn refresh of every living mind, and the topic halving from its
capped value (`docs/premises_plan.md`, "Recency as built"). This is meant to change
behaviour, and it does from day 1: cards from night 0 are a day old by the first refresh,
so bounded minds rank their leftover attention differently. Against `baseline_7034f36`,
900 parts at record 1 (greta on odette, 0.1933 → 0.1926), 692 at record 5 (merrin on
nisha, 0.067 → −0.031, an attention swap), 54875 and 98933 at record 16, and 42 at record
21, the first dawn refresh (a new record). Record counts: 42 111 → 142, 54875 267 → 265,
692 312 → 288, 900 133 → 131, 98933 229 → 186. Against the branch's own earlier
`baseline_06d26bf` (never on main, removed, as is `baseline_b157258`), the NPC recall
first shows at the day-1 meeting (900 record 22: a cited card moves up Constance's
attention order). Two captures identical.

### Earlier baseline (Nov 7, bare defences ungraded): `baseline_7034f36`

`tools/golden/baseline_7034f36/` is the capture from `7034f36`. An NPC's defence with no grounds is
no longer put through step 3's graded test (decided with Michael). A behaviour change, but a
small one: every seed parts from `baseline_5ba1d64` at its first stored bare challenge, which
has no `graded` result now. Ignoring `graded`, the first belief differences are about 4e-5 in
suspicion, from day 1 or 2's refreshes. Seed 54875 records 267 records instead of 286. The final
results are unchanged. Two captures identical.

### Earlier baseline (Nov 7, step 3 speed): `baseline_5ba1d64`

`tools/golden/baseline_5ba1d64/` is the capture from `5ba1d64`: `baseline_4e54261` with graded
challenges no longer running two of their three evaluations (the source's prior comes from the
holds evaluation; the cause isn't weighed when the effect is zero). The games are the same:
ignoring the `graded` diagnostics, every value matches `baseline_4e54261` within 1e-9 and every
seed has the same records (`--ignore engine,graded --tol 1e-9`). At `--tol 0` they part at the
first stored challenge: `graded.cause` and `evil_share` are 0 where the effect is 0, and r,
`wrong` and the agreements differ in the last digits (1e-15). Two captures identical.

### Earlier baseline (Nov 6, night, PR #95): `baseline_4e54261`

`tools/golden/baseline_4e54261/` is the capture from `4e54261`. It replaces Quill's
`baseline_858495d` (never on main; removed) after Bailiff's step 3 review fixes: "the
reading's content holds" is now content only, whoever the source is, so the graded test no
longer counts the source's goodness twice. Same divergence points from `baseline_50bd642`
as below (every seed at the first meeting's refresh, about 1e-4 in suspicion); against
`858495d` the values differ by 1e-5 to 1e-4 from the same records. Two captures identical.

Quill's description of `858495d`, which still holds for the shape of the change: the capture is `baseline_50bd642` plus the
premises pass steps 1–3 (Bailiff's review fixes included). The passive golden player never
presents a case, so steps 1 and 2 left it identical; step 3 does not: NPC bare defences ("X
is lying") have no grounds and a 5% hearing weight, and are now graded on each listener's
attended evidence, so they can land very slightly (as planned for step 0). Every seed parts
at the first meeting's refresh by about 1e-4 in suspicion (42 at record 48, 54875 at 27, 692
at 36, 900 at 52, 98933 at 23); 54875 now runs to 286 records (was 267). Two captures
identical.

Passive A/B: for Tally (the step 1–3 A/B rows).

### Earlier baseline (Nov 6, early): `baseline_50bd642`

`tools/golden/baseline_50bd642/` is the capture from `50bd642`: `baseline_55cea76` plus the
premises pass, step 0b (one attended set for presentations: salience by the premise's
target, the listener's own readings pinned, the trust reward judged on the case and own
readings; the belief update's focus target follows alignment premises only). Main's M4 bot
and tooling fixes are in it too; they're sim-neutral. Two captures identical. Seeds 42 and
54875 are unchanged; 692, 900 and 98933 part on Day 2 (records 82, 39 and 104), at the
first refresh after a presentation's attention changes.

Passive A/B: not run separately for 0b (the Codex game fixes stack on it the same night;
the next entry's A/B covers both against `baseline_55cea76`'s commit).

### Earlier baseline (Nov 6): `baseline_55cea76`

`tools/golden/baseline_55cea76/` is the capture from `55cea76`: `baseline_a64553d` plus the
premises pass, step 0. A bare defence now cites no grounds, so it no longer turns bounded
listeners into full-attention ones. Two captures identical. Every seed parts at the first
refresh after a nominee's defence (record 27 to 52, Day 1 or 2 evening).

Passive A/B, seeds 2000-2011, 12 games per cell, Default script:

| Cell | Good wins (main → new) | Good hanged | Evil hanged |
|---|---|---|---|
| 7 NPCs | 4 → 4 | 12 → 13 | 6 → 5 |
| 10 NPCs | 3 → 1 | 17 → 20 | 21 → 15 |

Within noise, but the direction is plausible. Before the fix, every defence quietly made
its listeners full-attention reasoners, so the town was sharper than its Insight budgets
say. Restoring the budgets makes it a little worse at finding evil.

### Earlier baseline (Nov 5, late night): `baseline_a64553d`

`tools/golden/baseline_a64553d/` is the capture from `a64553d`: `baseline_7a96d27` (NPC openness, M2c) plus
meeting plan M2d:
- the player's turn after the town;
- beliefs flushed before the vote;
- recorded voter parts;
- vote resistance lines.

Two captures identical. Against `baseline_7a96d27` every seed parts at the first nomination
(the new prompt text). With `--ignore engine,voter_parts,prev_block,prev_block_count,reply,text,statement,said`
they part at the first vote that the pre-vote flush moves (day 2-3).

### Earlier baseline (Nov 6): `baseline_7a96d27`

`tools/golden/baseline_7a96d27/` is the capture from `7a96d27`: `baseline_a9e0301` (M2c) plus NPCs being more open with each other. Chats pass on up to three
things; readings go far more readily to trusted listeners; hints and claims reach
acquaintances; the dead's private readings get passed on and told at the meeting. Two
captures identical. Every seed parts from `baseline_a9e0301` early, at the first NPC conversations. (The
branch alone, before M2c, was captured as `9379b1e`; the A/B below is from it.)

Passive A/B, seeds 2000-2011, 12 games per cell, Default script:

| Cell | Good wins (main → new) | Good hanged | Evil hanged | NPC shares |
|---|---|---|---|---|
| 7 NPCs | 4 → 3 | 10 → 12 | 9 → 7 | 133 → 228 |
| 10 NPCs | 5 → 3 | 14 → 18 | 20 → 17 | 460 → 633 |

Within noise for 12 games, but both cells lean the same way. Share mix at 10 NPCs, per game
(main → new): readings 2.2 → 4.1, role hints 1.0 → 2.7, claims 0.8 → 1.5, relayed readings
0 → 0.6, meeting relays of the dead's readings 0 → 0.08.

### Earlier baseline (Nov 5, late night): `baseline_a9e0301`

`tools/golden/baseline_a9e0301/` is the capture from `a9e0301`: `baseline_b9a0376` plus
meeting plan M2c (supporters, `sim/mind_support.gd`). Two captures identical. Against
`baseline_b9a0376` every seed parts at the vote of a nomination where a supporter spoke
(day 1 to 3); earlier records are identical.

### Earlier baseline (Nov 5, night): `baseline_b9a0376`

`tools/golden/baseline_b9a0376/` is the capture from `b9a0376`: `baseline_e9f1e47` plus the
playtest 13910 dialogue fixes (PR #73), which are wording only. Before main moved, the same
fixes were checked against `baseline_a42ef71`: all five seeds identical with `--ignore
reply,said,why_own,why_public,text,statement,why,dialogue_memory,reasons` (reason wording,
reply text, the new `meeting.said` record). Against `baseline_e9f1e47` all five seeds are identical with
the same `--ignore`. An accusation floor in that PR was reverted
before merging (BACKLOG, NPC behaviour); its A/B notes are in the handoff log.

### Earlier baseline (Nov 5, evening): `baseline_e9f1e47`

`tools/golden/baseline_e9f1e47/` is the capture from `e9f1e47` (`claude/evidence-honesty-fixes` with main merged in, including the 2026-11-05 maintenance fixes):
main after patch 015 plus the Nov 5 evidence honesty fixes:
- report chance content is the share of worlds where the content holds;
- the vigil exclusion is soft, about 10:1 against a walker's claim;
- walker claims bind to the duty;
- the Medium is modelled visiting earlier Demon victims only.

Two captures, identical. Against `baseline_a42ef71` every seed parts at record 1: the first
belief refresh already weighs readings differently. The passive and bot A/B is in
`docs/handoff_log.md`.

### Earlier baseline (Nov 5): `baseline_a42ef71`

`tools/golden/baseline_a42ef71/` is the capture from `a42ef71`: `baseline_9187b09` plus the
fixes from the 2026-11-05 maintenance report. Two captures identical. Captures now write
user-data paths as `user://` (the dev-log reply at game over), and `golden_diff.py`
normalizes them, so a baseline compares on any machine (the Nov 4-5 red X on CI was the
`/root/...` path in `baseline_9187b09`, not gameplay). Against `baseline_9187b09` only seed
42 differs, from day 3's vote on Merrin: Agnes (the Demon) now votes to hang Merrin (the
Revenant, totem hidden), since a Revenant with its curse ready is cheap to let hang. The
other four seeds are identical.

### Earlier baseline (Nov 4, night): `baseline_9187b09`

`tools/golden/baseline_9187b09/` is the capture from `9187b09`: `baseline_175e1f5` plus
Argon's patch_014 (Monitor, Confessor) and meeting plan M2b (podium press). Two captures
identical. Against `baseline_175e1f5` the only differences are the pending nomination's
new `press` field and the prompt text that offers the press (`--ignore engine,press,reply`
shows every seed identical): the new roles aren't on the Default script the seeds deal from.

### Earlier baseline (Nov 4, late): `baseline_175e1f5`

`tools/golden/baseline_175e1f5/` is the capture from `175e1f5`: main with dynamic scripts and
patch 013 (Psychologist rework, Muddler), plus the C# cutover, the Warden packing fix and
the `_fraction` C# port. C# only. Two captures identical. Identical to the
C# capture of `47913b7` (dynamic-script before the cutover); every seed differs from
`baseline_0534e6b` because of patch 013.

### Earlier baseline (Nov 4, evening): `baseline_0534e6b`

`tools/golden/baseline_0534e6b/` is the capture from `0534e6b` (Argon's patch_012
playtest fixes plus meeting plan M2a: anchored/raw player nominations, block safety,
reactive testimony and crowd fading; plus the M1 second-hand opinion note and the single
refresh call). Two GDScript captures identical,
`--mode csharp` identical. Against `baseline_4f7ba7f` every seed parts at record 1:
012's Rumormonger/Chronicler `chance_content` moves day-1 case-derived suspicion. Passive
A/B over seeds 2000-2011 (C#): good wins 42% -> 17% (7 NPCs), 8% -> 25% (10 NPCs);
executions similar. 12 seeds is noise-sized; M4's 150-seed sweep is the real measure.

### Earlier baseline (Nov 4, afternoon): `baseline_4f7ba7f`

`tools/golden/baseline_4f7ba7f/` is the capture from `4f7ba7f` (Argon's patch_011:
Chunk 2 world-mask roles Augur, Chronicler, Magistrate; Chunk 3 Executor and Registrar;
Surveyor/Dowser rework). Two GDScript captures
identical, `--mode csharp` identical. Against `baseline_165ce09` every seed parts at the
first record: the new roles change the starting deal. Passive A/B over seeds 2000-2011:
good wins 25% -> 42% (7 NPCs), 33% -> 8% (10 NPCs); worth a larger sweep at 10.

### Earlier baseline (Nov 4): `baseline_165ce09`

`tools/golden/baseline_165ce09/` is the capture from `165ce09` (meeting plan M1, peer
role hints and claims, on top of the Seer bluff fix and the refresh cost cleanup).
Recorded twice in parallel (identical),
and the `--mode csharp` capture is identical to it, so it is also the C# oracle.

Against `baseline_82faa5b`, the Seer fix and the refresh cleanup changed nothing on
these seeds (identical with `--ignore engine,sus_why,sus_src`). M1 moves all five from
the first private gift share on: new `role_hint` / `role_claim` hearsay, the small trust
bump those shares give, and the plays that follow (seed 98933 parts at step 8, Agnes
hearing Dorian's hint). Passive A/B over seeds 2000-2011: good wins 33% -> 25% (7 NPCs)
and 17% -> 33% (10 NPCs), executions similar; within noise for 12 seeds.

`baseline_82faa5b` and `baseline_3bd51ea` stay for history.

### One check (from Nov 4 evening: C# is the only solver)

The GDScript solver kernels were retired on Nov 4 (snapshot: branch
`archive/gdscript-solver-final`, commit `47913b7`), so there is no parity check any more.
CI captures once (C#) and diffs it against the fixed baseline at `--tol 0`, and that diff
is the gate:

- Behaviour-neutral work (refactors, ports, UI) must show "identical".
- An intended behaviour change will differ: re-record the baseline from that commit in
  the same branch (two captures, identical to each other), point `BASELINE` in
  `.github/workflows/ci.yml` at it, and run the passive A/B.

Changes to the solver kernels go in C# only (`workshop/cs/`); the GDScript files in
`workshop/` marshal inputs and call it. History: Nov 3 to 4, CI also diffed a GDScript
capture against a C# one from the same commit (the migration gate).

Check a capture's log for `SCRIPT ERROR` lines before trusting a diff: Godot keeps
running when a script fails to compile, and the capture then records the broken game.

## Using it

```
godot --headless --path . --script res://tools/golden_capture.gd -- --out /abs/candidate
baseline=$(awk '/^  BASELINE: / {print $2}' .github/workflows/ci.yml)
python3 tools/golden_diff.py "$baseline" /abs/candidate --tol 0
```

Options: `--seeds 900:7,54875:10` and `--day N` on the capture (a subset only diffs
against the same seeds in the baseline); `--tol` on the diff (default `1e-9` relative,
`0` for exact); `--ignore key1,key2` to skip keys anywhere, for fields intentionally
retired (for example `discounted,honesty`, which the legacy recompute still fills).

A full capture takes about 13 minutes in the container (the 10-NPC seeds are
3 to 5 minutes each).

## Porting notes

The usual sources of drift in a port, in rough order of likelihood:

1. **Iteration order.** GDScript dictionaries keep insertion order; C# `Dictionary`
   does not promise it. Loops over people, ledger entries and cards feed sums, sorts
   and tie-breaks. Use an insertion-ordered map.
2. **RNG call order.** Keep Godot's `RandomNumberGenerator` and the same seeds; one
   extra or reordered draw shifts everything after it (the step records' `rng` field
   shows exactly when).
3. **Floating point.** Both use 64-bit doubles, but reordering a sum or a different
   clamp/snap changes the last digits. Prefer exact matches; where a tolerance is
   needed, note which values needed it.
4. **Integer division, string formatting and sorting stability**, which differ
   subtly between the languages; some keys are built from formatted strings.

Matching numbers proves the port is faithful, not that the game plays well; if
behaviour is tuned during the migration, rerecord the baseline from the tuned commit
and rerun the passive A/B as well.
