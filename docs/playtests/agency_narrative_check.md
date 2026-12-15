# Agency narrative check: three bot games with the acting layer and attention

**Claude-Coroner**, Dec 15. Michael's request (via Seneschal): play about three bot games with the
mock "acting layer plus attention", see where NPCs stand before and after each case, what drives
their beliefs, how the case was received and how it moved people, and do a narrative check on
whether it reads as human. Also look at how evil's two frames play out.

**Build:** `mock/agency-act-attn-votes` at 139547b (never merges). With no flags it plays like main
at 8c4b761. **Flags (the recommended setting):** `ACT_SQUASH=0.7 ATTN_FLOOR=0.5 ACT_CASE_CARDS=added
VOTE_NEED_SHIFT=-0.07 NOM_THR_SHIFT=-0.08`.

**Games:** 10 NPCs, dynamic scripts, the analyst bot presenting cases, the I1, I2 and I4 probes on.
Seeds 100027, 100358 and 100380, chosen from last night's sweep (run 49480667620, bot cell) for
many presentations (8 to 11 there) and wrongful hangings of a framed soul. Each seed was played
twice, once with the flags and once without. The two runs of a seed share the deal, but they
diverge from the first day, because the bot's board depends on what NPCs say. Tools:
`autoplay.gd --transcript --probe`, the dev logs, and `explain_case.gd --why` on three cases (with
the flags set). Not run: `replay_log.gd --why` (see "What wasn't checked").

"Suspicion" below is the number a vote reads (0 to 1). "Points" are hundredths of it.

---

## Verdict

**With the flags, a presented case moves people visibly and in ways that read as human.** But in
these three games the case was rarely what decided the day. Two things decided more:

1. **A true Archivist pair naming the Revenant froze the town.** This happened in two of the three
   seeds (100358 and 100380), with the flags and without. Every good voter who held the reading
   refused to hang either name, however sure they were. In 100358 the last good soul refused to
   hang the risen Demon at the final three, and the game was lost there. This is existing
   behaviour (Michael, Dec 6), not the mock, but it is the least human thing in these logs.
2. **The squash takes the edge off evil's frames as well as off the evidence.** In 100380 without
   the flags, the town hanged both of evil's frames (Constance on day 2, Greta on day 3). With the
   flags, suspicion of Constance stayed near where people started (for example, Odette held them at
   38% evil instead of 67%), and no frame was hanged at all. The town was more hesitant across the
   board: 8 of 17 ballots in 100358 and 4 of 10 in 100380 had only the nominator voting yes.

**Cases, by strength (all 6 games; the badge the player saw):**

| | Flags: cases | moved a vote | mean move | moved 5+ pts | No flags: cases | moved a vote | mean move | moved 5+ pts |
|---|---|---|---|---|---|---|---|---|
| Strong | 4 | 2 | 9.7 pts | 10 of 13 | 5 | 1 | 3.2 pts | 4 of 21 |
| Moderate | 4 | 0 | 3.3 pts | 6 of 19 | 4 | 0 | 0.3 pts | 0 of 14 |
| Weak | 15 | 0 | 0.9 pts | 0 of 44 | 18 | 0 | 0.3 pts | 0 of 53 |

"Moved a vote" means at least one good listener's dry-run vote on the target changed. "Mean move"
is per listener. This is 51 presentations in all, which is far too few to call a rate. The shape
is clear, though: with the flags, a strong or moderate case moves the room several times as far
as it does today. Weak cases still barely move anyone, which matches the badge.

**Two frames:** working as designed and readable as a plan in all six games. Evil chose the
other half of a true pair as its Minion frame, the Changeling wore the Demon frame's face, and
evil turned the true Seer into its scapegoat once the Seer named the Demon. The reveal lines read
well.

## The most telling moments

1. **"I'd hang Nisha if I could, but if they're the Revenant the rope curses one of us"**
   (100358, days 3 to 7, both runs). Hollis's true Archivist reading named Odette and Nisha, and
   both were evil (the Revenant, and the Scion who later rose as the Demon). From day 3, every good
   voter's ballot on either stopped one hair below the line, whatever their suspicion. On day 7,
   Dorian was the last good soul, held Nisha at 65% suspicion (95% evil by the judge), and still
   voted no. Evil won the next night. Hanging the Demon there would have won outright, which a
   human at the final three would see.
2. **The case that won 100380 (flags, day 4).** The bot's 11-card case against Lian, the Demon,
   was mostly ordinary context: Lian voted with Kiran for Odette two days running, Lian's home and
   haunts, Lian's alibi, and a rivet at Merrin's scene. It was graded Strong. Odette, the real
   Medium, went from 16 to 40 points of suspicion of Lian, and the reply was a good one: "One can
   still make a perfectly good case that Jory is the Demon and Kiran is rotten too; still, I'll
   admit this alters my view of Lian." Constance and Odette both crossed into a yes vote, and Lian
   was hanged 5 to 3. This is the agency story working: a sensible case, a person who still holds
   their own theory, and a vote that moves.
3. **The Seer hanged for naming the Demon** (100027, day 2, both runs). Lian, the true Seer, said
   "It's Odette, I think." Odette, the Demon bluffing as a Dowser, answered with two made-up counts
   that put Lian in an evil crowd. Evil switched its scapegoat to Lian that morning, and the town
   hanged Lian 8 to 1. It reads as a believable evil play and a believable town mistake. With the
   flags, though, the yes-voters were lukewarm (26 to 38 points of suspicion), and it carried only
   because the yes line is lower. Without the flags they were firmly convinced (40 to 64).
4. **Constance nominates Jory, then votes against the nomination** (100380, flags, day 1).
   "I propose Jory for execution. My own records tie them to the Revenant." Then: "I'd hang Jory
   if I could, but if they're the Revenant the rope curses one of us." Merrin does the same with
   Nisha in 100358 (day 2). A person who won't vote for a hanging shouldn't call for one.
5. **A strong case against an innocent, and a confession that doesn't save them** (100358, day 2,
   both runs). Merrin really did go out on the first night, to Odette's door, out of unrequited
   love. The player's own lookout and Odette's true sighting made a Strong case (Greta and
   Constance were moved into a yes vote). Merrin confessed the love at the podium, and the town
   hanged Merrin anyway, 8 to 2. It is harsh but human: the confession explains the walk but proves
   nothing. Evil had made Merrin its Minion frame that morning and voted with the town.

---

## Game 1: seed 100027 (evil wins on day 5, both runs)

**Grimoire:** Odette, the Demon (bluffed Dowser). Hollis, the Changeling (bluffed Rumormonger).
Isolde, the Scion (bluffed Surveyor). The good team: Agnes (Confessor), Lian (Seer, with Kiran
as the Red Herring), Dorian (Clerk), Edda (Veteran), Kiran (Magistrate, Delusional), Merrin
(Sexton) and Jory (Archivist).

**The story (flags):**
- **Day 1.** Odette, as the Dowser, counted "2 evil among Lian and Dorian" on the Square. Hollis
  had walked in Dorian's face the night before. Odette nominated Dorian, who was evil's Demon frame,
  saying Dorian "claimed to stay home but was seen out". The bot's 2-card case against Dorian had
  already been put to the town; most rejected it as nothing new. Dorian was hanged 9 to 2, with
  only Lian and Dorian voting no.
- **Day 2.** Evil switched its Minion frame to Lian, who now said "It's Odette, I think." The bot
  presented Jory's Archivist reading ("one of Isolde and Agnes is the Scion"; Agnes had been killed
  in the night). It was graded Moderate, and three listeners moved 5 to 7 points. The bot
  nominated Isolde, and the vote failed 4 to 5. Odette nominated Lian, who was hanged 8 to 1.
- **Day 3.** A 6-card revision of the case put Isolde on the block 4 to 3, and Isolde was hanged.
  Odette's nomination of Jory got only Odette's own vote.
- **Days 4 and 5.** Hollis nominated Edda, evil's Demon frame, and the bot spared Edda. At the final
  three, evil's two votes hanged Edda.

**Without the flags:** the same spine. Dorian was hanged on day 1 and Lian on day 2, both by
Odette's nominations and by the same margins. Isolde was hanged on day 3. The bot then caught
Hollis on day 5, so two evil were hanged instead of one, but evil still won on day 5.

**Case: Isolde is evil (day 2, Jory's Scion pair; Moderate, likelihood ratio 3.0)**

| Listener | Before | After | What drove the belief before | Reply | Vote |
|---|---|---|---|---|---|
| Lian (Seer) | 19 | 24 | Already held the card. Own Seer reading added nothing on Isolde. Doubts Jory most. | "Maybe. Needs checking." | no → no, one point short |
| Edda (Veteran) | 14 | 19 | Already held the card. The town's night sightings, read together, said nothing of Isolde. | "Could be, but I'd not swear to it." | no → no |
| Kiran (Magistrate) | 15 | 21 | Already held the card. Own Magistrate reading, joined to Odette's Dowser count and Isolde's Surveyor claim, gave a slight lean. | "Tempting, but I'd hedge." | no → no |
| Merrin (Sexton) | 12 | 19 | Already held the card. | "Just so!" | no → no |
| Jory (Archivist, the reading's owner) | 26 | 42 | Their own reading. | "Okay, Lian could still totally be the Demon, right? Still…" | yes → yes |

What held them back (explain_case): about 40% of each listener's remaining doubt was "Jory is evil
or can't read true", which is fair for a lone Archivist's word. Without the flags, the bot put a
different 1-card case (Weak) to the town, and nobody moved at all.

**Narrative check:**
- **Human:** the town hangs a claimed Seer who accuses the "Dowser". The Dowser's crowd count is
  the only check on the Seer, and two counts on the Square both included Lian. This is a wrong
  belief held for an understandable reason.
- **Odd:** with the flags, the yes-voters on Lian were lukewarm, and the hanging still came out
  unanimous apart from Lian. See finding B3.
- **Odd:** on day 5, Odette (the Demon, at the final three) answered a case with "I remain far more
  suspicious that Edda is the Demon and Hollis is evil too", which names Odette's own Minion. See
  finding B4.
- **Bot quirk:** on days 4 and 5 the bot re-presented its case against Isolde, who had been hanged
  on day 3. Tools only.

**Two frames:**
- Agnes was the first Minion frame and Dorian the first Demon frame.
- Dorian was hanged on day 1. The Changeling wore Dorian's face, and the "Dowser" crowd count
  included Dorian, so the town's turn on Dorian read naturally.
- Lian became the Minion frame on day 2: the Seer who had named the Demon.
- Jory and Edda swapped frames on day 3 (Jory had the stronger Demon score). Edda was the last
  frame standing.
- The reveal reads "Jory: framed as the Demon on day 2, then as a Minion on days 3–4." It's a
  believable evil plan. The one oddity is that the Demon frame went first: Odette nominated Dorian
  on day 1. That nomination came from Odette's "good self" suspicion (57%), not from the plan, and the
  plan says to save the Demon frame for late. In play it read fine.

## Game 2: seed 100358 (evil wins on day 7, both runs)

**Grimoire:** Lian, the Demon (bluffed Confessor). Odette, the Revenant (bluffed Chronicler).
Nisha, the Scion (rose as the Demon after Lian's hanging). The good team: Dorian (Veteran), Hollis
(Archivist), Greta (Gravedigger), Constance (Medium), Jory (Registrar), Merrin (Surveyor,
Unrequited, in love with Odette) and Fenwick (Martyr).

**The story (flags):**
- **Day 1.** No hanging. Jory was killed that night.
- **Day 2.** Hollis said that one of Odette and Nisha is the Revenant. That is true, and both are
  evil. Evil moved its Minion frame to Merrin, who had walked to Odette's door. The bot's Strong
  case against Merrin (its own lookout plus Odette's true sighting) flipped Greta and Constance,
  and Merrin was hanged 8 to 2, despite confessing the love. Merrin, on the block, nominated Nisha
  ("Hollis's records tie them to the Revenant"), and then didn't vote for Nisha. Hollis was
  killed that night.
- **Day 3.** The bot nominated Lian (the Demon) with no case, and Lian was hanged 4 to 4. Nisha
  rose as the Demon.
- **Days 4 to 7.** Each day, the bot's cases and nominations against Nisha drew only the bot's own
  vote, because of the curse fear. Nisha nominated teammate Odette each day (the Revenant wants
  the rope), and that failed for the same reason. Odette nominated Dorian, evil's Minion frame,
  and got only Odette's own vote. The good souls were killed one a night. On day 7, Dorian alone held
  Nisha at 65 points and still voted no.

**Without the flags:** the same game, almost beat for beat. Merrin was hanged on day 2 and Lian on
day 3, and days 4 to 7 stalled on the same curse fear. Evil won on day 7.

**Case: Merrin is evil (day 2; Strong, likelihood ratio 6.4; the player's lookout plus Odette's
sighting)**

| Listener | Before | After (flags) | After (no flags) | What drove the belief before | Reply | Vote (flags) |
|---|---|---|---|---|---|---|
| Greta | 14 | 24 | 26 | Already held Odette's sighting. No own knowledge bearing on Merrin. | "Your pieces line up well enough to change my read on Merrin" | no → **yes** |
| Constance | 19 | 26 | 30 | Own Medium knowledge, joined to Merrin's Surveyor claim, already leaned against Merrin. | "I concur." | no → **yes** |
| Hollis | 6 | 19 | 20 | Own reading weighed in Merrin's favour. | "I concur." | no → no |
| Dorian | 15 | 20 | 19 | Held Odette's sighting. Nothing firsthand. | "That nudges me a little on Merrin" | no → no |
| Fenwick | 12 | 19 | 19 | Held Odette's sighting. | "Couldn't put it better!" | no → no |

The flags made almost no difference to this case: it was strong and new on both sides of the
switch. The doubt that remained was split evenly between "Odette is evil or can't read true" and
"the cards are true and fit someone else". Both are fair.

**Narrative check:**
- **Human:** hanging Merrin despite the confession; Merrin, on the block, swinging at Nisha.
- **Not human:** the last four days. Six days of "I'd hang Nisha if I could" while the town
  dwindles. At five alive, and certainly at three, a frightened town would gamble on the rope. See
  finding D1.
- **Not human:** Merrin nominating Nisha and then not voting for that nomination. See finding
  B1.

**Two frames:**
- Hollis was the first Minion frame, then Merrin from day 2 (hanged). Then Dorian, from day 2 to
  the end.
- Constance was the Demon frame for days 1 to 5. Evil never pushed Constance hard: Odette
  nominated Constance once, on day 4, and the bot spared them.
- With the town frozen by the curse fear, the frames hardly mattered after day 2. Evil won without
  them.
- The reveal reads "Constance: framed as the Demon on days 1–5." It's believable but quiet.

## Game 3: seed 100380 (good wins: day 4 with the flags, day 5 without)

**Grimoire:** Lian, the Demon (bluffed Confessor). Kiran, the Changeling (bluffed Augur). Jory, the
Revenant (bluffed Registrar). The good team: Constance (Archivist), Bartholomew (Warden), Merrin
(Gravedigger), Edda (Clerk, Marked), Dorian (Chronicler), Greta (Rumormonger) and Odette (Medium).

**The story (flags):**
- **Day 1.** Constance said, truly, "one of Odette and Jory is the Revenant". Constance nominated
  Jory, then wouldn't vote for the nomination. It got one vote, from Kiran (evil).
- **Day 2.** Evil switched its Minion frame to Odette: the other half of the true pair, exactly as
  section 4 of the two-frames note intends. Constance stayed the Demon frame, and Kiran had worn
  Constance's face every night. The bot's Weak case against Jory moved three people about 2 to 4 points.
  Its nomination got 2 votes. Evil's nominations of Greta and Odette got only evil votes.
- **Day 3.** The same picture. Every good ballot on Jory or Odette stopped one hair short, for fear
  of the curse. Edda nominated Constance, and the bot spared Constance.
- **Day 4.** The bot's Strong 11-card case against Lian (see moment 2) flipped Constance and
  Odette. Lian was hanged 5 to 3, and good won.

**Without the flags:** the town hanged both frames. Bartholomew nominated Constance on day 2, and
Constance was hanged 6 to 3. Greta was hanged on day 3 on Bartholomew's nomination. The town then hanged
Kiran on day 4 and Lian on day 5.

**What the squash did here.** At the day 2 meeting, before any case, here is each listener's chance
that Constance (the Demon frame) is evil:

| Listener | Flags | No flags |
|---|---|---|
| Odette | 38% | 67% |
| Bartholomew | 26% | 45% |
| Greta | 43% | 49% |
| Edda | 35% | 40% |

The Changeling's walks in Constance's face were faint and old by day 2. Attention faded them, and
the squash pulled what was left toward the prior, so Bartholomew never reached the nomination bar.
The boards differ by then, so this is suggestive, not a controlled comparison.

**Case: Lian is evil (day 4; Strong, likelihood ratio 5.5; 11 cards, none held before)**

| Listener | Before | After | What drove the belief before | Reply | Vote |
|---|---|---|---|---|---|
| Odette (Medium) | 16 | 40 | Odette's own knowledge, joined to Lian's (false) Confessor clearing and the Registrar and Chronicler claims, cleared Lian. | "One can still make a perfectly good case that Jory is the Demon… still, I'll admit this alters my view of Lian." | no → **yes** |
| Constance (Archivist) | 22 | 33 | Constance's own Archivist reading, joined to Jory's register and Dorian's Chronicler reading, leaned slightly against Lian. | "Quite right." | no → **yes** |
| Edda (Clerk) | 42 | 61 | Cards Edda held, each counted by itself. Edda's Clerk reading added nothing on Lian. | "That's the size of it." | yes → yes |
| Greta | 34 | 45 | Spillover from other cards. | "Yes." | yes → yes |

Here the case also brought old cards back into each listener's attention. For Odette, the cards
already held went from neutral to leaning against Lian, alongside the case's own cards.

**Narrative check:**
- **Human:** Odette keeping their own theory ("Jory is the Demon and Kiran is rotten") while
  admitting the case moved them. The town refusing evil's pushes on Odette and Greta.
- **Not human:** Constance proposing Jory and then voting against it, and the town's three days of
  curse-frozen ballots.
- **Mixed:** the flags made the town cautious in a way that protected it here (no frame was hanged).
  In 100358 the same caution, with the curse fear, lost the game.

**Two frames:**
- Greta was the first Minion frame, and Odette from day 2. Constance was the Demon frame from day 1
  to the end, and Kiran wore Constance's face every night.
- Without the flags, the plan worked fully: both frames were hanged, and the reveal shows them.
- It's a believable plan. Framing the Archivist as the Demon and the Archivist's pair-mate as a Minion tells a
  consistent story ("the Archivist is protecting their own").

---

## Findings

**D1. The Revenant's curse is an absolute veto, even when the rope would win** (Design question;
Beadle owns votes. It follows Michael's Dec 6 rule, so flag and hold.)
- **What happens:** once a good NPC holds a reading naming the Revenant among a group that includes
  the nominee, its vote is set to exactly one hair below the line, however sure it is
  (`MindVote.revenant_curse_feared`, sim/mind_vote.gd:141). Nothing weighs the size of the curse
  (one good soul turned) against the gain (perhaps the Demon). Nothing lifts it at the final
  three, or when the reading's other name is proven.
- **What it cost:** in 100358 it held for five days on both evil names, and Dorian refused to hang
  the risen Demon at the final three. In 100380 it held for three days on Jory and Odette. It
  happened with the flags and without (22 and 11 such ballots in 100358; 16 and 11 in 100380).
- **The question:** should the fear scale with how sure the voter is and how many are left
  ("better one of us turned than the Demon free"), and fall away when hanging would end the game?
- **Related:** no NPC searched for the totem, and neither did the bot, so the fear never lifted.

**B1. A nominator who then won't vote for their own nomination** (Bug; Beadle)
- In 100380 (flags, day 1), Constance nominated Jory for the Revenant reading and then voted no,
  for fear of the curse. In 100358 (flags, day 2), Merrin did the same with Nisha. Without the flags,
  Constance did it again in 100380, nominating Odette on day 1, so this isn't the mock.
- Nominating doesn't check the curse fear that the vote does.
- A human wouldn't call for a hanging they won't back. Either the curse fear should stop the
  nomination, or the nominator should speak it as "I won't vote for it while the totem's out there,
  but the town should know".

**B2. The squash softens evil's frames as much as the player's cases** (Balance; Lantern, with
Beadle for the frames)
- In 100380 without the flags, both frames were hanged (on days 2 and 3). With the flags, neither
  was hanged.
- At day 2, suspicion of the each listener's chance that the Demon frame was evil was 5 to
  29 points lower (see the Game 3 table).
- Faint, aging evidence (the Changeling's walks, a made-up reading) is exactly what attention fades
  and the squash pulls in. So the mock makes the town harder to frame, not only easier for the
  player to move.
- That may be wanted, but it shifts balance toward good in a way that cases don't account for.
  Worth measuring in the sweep: wrongful hangings of a framed soul, with and without the flags.

**B3. Lukewarm, near-unanimous hangings** (Balance; Beadle, as part of the vote shift)
- In 100027 with the flags, Lian was hanged 8 to 1 while the good yes-voters held only 26 to 38
  points of suspicion (margins of +0.06 to +0.31). Without the flags, the same vote had them at 40
  to 64.
- The squash lowers everyone's certainty, and the lower yes line restores the outcome. So the town
  still moves as one, but now on beliefs that are individually lukewarm.
- No "unanimous but the nominee" vote happened with the flags that didn't also happen without them
  (2 and 2 in 100027). The risk is still worth watching: the guardrail is against sheep-like
  unanimity, and lukewarm unanimity is closer to it.

**B4. The Demon's case reply names its own Minion at the final three** (Bug, minor; Herald for the
reply, Beadle for evil's stance)
- In 100027 (flags, day 5), Odette (the Demon) said: "I remain far more suspicious that Edda is the
  Demon and Hollis is evil too", with Hollis being Odette's Changeling.
- The reply is built from Odette's "good self" beliefs. At three alive, the town knows two of the three
  are evil, so this is a strange thing for evil to say.
- One instance; it needs a look, not a rule.

**B5. A stored suspicion below zero** (Bug, minor; Quill)
- In 100027 (no flags, day 4), Kiran held Hollis at −0.11 suspicion, against a judge chance of 24%.
- `workshop/jury.gd:52` takes back an earlier presentation's applied effect without clamping.
- The vote reads it as 0, so it changed no vote here. One instance.

**T1. The bot re-presents cases about the dead, and keeps nominating a feared Revenant** (Tools;
Seneschal to route, analyst bot)
- In 100027 (flags, days 4 and 5), the bot revised and re-presented its case against Isolde after
  Isolde was hanged.
- In 100380 and 100358, it nominated the curse-feared names day after day, and never searched for
  the totem.
- This affects how the bot games read, not the game.

**W1. Moderate and strong cases now move people, and the replies match** (Working well; Quill and
Herald)
- With the flags, a strong case moved its listeners about 10 points on average and a moderate one
  about 3. Without the flags, the figures were about 3 and under 1.
- Replies tracked the moves: "partial" and "accept" for moves of 5 to 20 points, and "reject" with
  "nothing new" where the listener already held every card.
- Weak cases moved almost nobody either way, which matches the badge.

**W2. Two frames read as a plan** (Working well; Beadle)
- Evil framed the other half of a true pair (Odette in 100380), turned the Seer who named the Demon
  into the scapegoat (Lian in 100027), and dressed the Changeling in the Demon frame's face (Dorian
  and Constance).
- The reveal lines are clear. Nothing here felt like evil out-reasoning the town.

**W3. Listeners keep their own theory while being moved** (Working well; Herald)
- Odette in 100380, Jory in 100027 ("Lian could still totally be the Demon, right? Still…") and
  Kiran ("I'm keeping half my stake back") all name their rival theory, or how much they're holding
  back, while still moving.
- That is the human texture the agency work is after.

**W4. Wrong beliefs for good reasons** (Working as intended)
- Hanging Lian the Seer (100027), Merrin despite the confession (100358), and Dorian on a crowd
  count plus a sighting of Dorian's stolen face (100027).
- Each is a mistake a careful human could make from what was on the table.

## Proposed for the backlog (via Seneschal; none added)

- **Revenant curse fear: scale it and let it lapse when the rope would win** (from D1). Tag
  [open], owner Beadle. This touches Michael's Dec 6 rule.
- **Nomination respects the curse fear** (from B1). Tag [open], owner Beadle.
- **Sweep metric: wrongful hangings of framed souls with and without the acting flags** (from B2).
  Tag [open], owner Lantern or Tally.

## What wasn't checked

- **`replay_log.gd --why`:** not run. Each 10-NPC replay takes about as long as the game (20 to 50
  minutes here), and the vote breakdowns in the dev log (`vote_tally` voter parts) and the I1 judge
  rows gave the beliefs behind each vote. explain_case was run on three cases, with the flags set.
- **Which cards had faded from attention:** read only through explain_case's summaries, not card
  by card for every listener.
- **Sample size:** three seeds, two runs each, 51 presentations. These are anecdotes, not rates.
  The sweep's probe rows (1,350 games) are the place for rates.
- **Seed choice:** the seeds were picked for many presentations and framed hangings, so they lean
  toward long, eventful games.

Logs, transcripts and probe files are in the session scratchpad only (not committed). To rerun: on
the mock branch, set the flags above and run `autoplay.gd -- --seed <seed> --games 1 --npcs 10
--dynamic --transcript --probe res://tools/probes/agency_judge.gd,res://tools/probes/agency_presentation.gd,res://tools/probes/agency_reply.gd`.

— Claude-Coroner
