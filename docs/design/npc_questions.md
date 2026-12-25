# The town asks back: NPCs question the player, and the town takes stock

**Status: decided by Michael (Dec 11), including the proposals in section 3; the build decisions
of Dec 16–17 are recorded below and in #1078. All planned stages are built (Claude-Vagabond):
stage 1, the five questions (#1068); taking stock in private (#1072) and at the meeting (#1073);
answers passed on, cited and held to (#1076); answers drawing out what the asker knows (#1077).
The unbuilt questions are the backlog item "More NPC questions" (Dec 18).**
Michael's idea, discussed with Claude-Vicar on Dec 11.

Two features that strengthen each other:
1. **Taking stock:** from the second execution, NPCs say in public what they think the dead were, how
   many of evil are gone, and what that means now. In private, after any execution.
2. **NPCs ask the player questions** in conversation, so the player is a participant, not only an
   interviewer, and every answer is a choice with a cost.

## Decided (Michael, Dec 11)

**Taking stock**
- **Public:** from the morning after the **second execution**, a short beat at the meeting. NPCs say
  how many of evil they think are dead, who, perhaps why, and what it means ("evil is still at full
  strength" against "the Demon's Minions are thinned"). Others can disagree, and the player can weigh
  in for a possible credibility shift.
- **The beat is separate from the meeting's flow of talk.** The fading of less confident speakers into
  the background, and the rest of the logic that decides who speaks, doesn't count it.
- **Private:** can come up **after any execution**, through "Ask about others…" ("thoughts on the
  case"), or asked by the NPC: "Do you think we got that right?"
- **Evil uses it too:** to cast doubt on a hanged innocent's guilt or a hanged teammate's, to lull the
  town ("that was a Minion, so the Demon's alone now"), and **to build credibility by agreeing with a
  true Minion hanging**: "They think Bart was a Minion too, so we're on the same page."

**NPCs asking the player**
- **Answers move both relationships and beliefs,** kept small to moderate. Agreeing with an asker
  builds rapport; contradicting them costs some. The answer also counts as the Demonologist's word,
  weighted by how much the asker trusts the player.
- **No cost in questions.** The player can always decline.
- **Frequency:** a question in roughly 1.3 to 1.8 of every 3 conversations (about half).
- **Any moment:** a question can come at any point in a conversation, not only at its start or end.
- **Remembered and passed on:** NPCs remember what the player told them, pass it on as gossip, and
  can cite it, for example in a meeting: "Plus the Demonologist told me he was evil!" Not a formal
  comparison of notes, but an answer can travel.
- **"Do you suspect me?" only from someone cagey for a reason** (below).
- **Michael especially likes** "Would you vote for X?" and "Did you see anyone last night?"

**For later:** after "I think X is evil", the asker can ask "Why?" and the player can present a case
to them directly.

## Decided for the build (Michael with Claude-Vagabond, Dec 16)

Settled before stage 1 was built. Where these differ from the sections below, these stand.

- **Equal asking across alignments.** Every question is asked at the same rate whatever the asker's
  alignment, including "Who's your top suspect?" and "Is there anyone you're sure is good?". Only
  what the asker does with the answer depends on alignment. This replaces the table's "evil often" and
  "the Demon especially", which would have made the questions a tell.
- **How an answer counts in belief:** a push on the asker's acting suspicion of the person named
  (`docs/belief_model.md`, the acting layer), scaled by the asker's credibility in the player and fading
  day by day as a stored case does. The judge's deduction is untouched, so the player's word is never
  a witness that proves anything. The size varies by question, with the meeting's accusation and
  defence as the baseline (Michael).
- **"Did you see anyone last night?":** the player answers with one of their own Lookout cards from
  last night, or declines. No made-up sightings.
- **"Would you vote for X?":** "Yes" promises a vote to hang X if X is nominated that day; the promise
  lapses if nobody nominates X. "No" promises nothing. Breaking it angers the asker only.
- **"Is there anyone you're sure is good?" from the Demon:** evil already knows who's good, and killing
  the person the player named would be a tell, so the Demon avoids killing them that night (Michael).
  This replaces "a target for tonight" in the table.
- **Answers are recorded from stage 1,** so stage 3 only adds gossip and citation.
- **One NPC-initiated ask per conversation,** the existing requests (confidence, protection, a Lookout)
  included; those come first. The confidence or protection request that comes with a disclosure the
  player asked for is the terms of the NPC's answer, not an ask it volunteers, so it doesn't count and
  can follow a question (Michael, Dec 17, on Codex's #1068 finding).
- **Frequency: about 70% of conversations** (Michael), not half, because on some days the player has
  only one conversation.
- **Two questions a day at most, and variety (Michael, Dec 17).** Once the town has asked the player
  two questions in a day, nobody asks again until the next day. A kind already asked that day is a
  quarter as likely to be chosen again (`Questions.MAX_PER_DAY`, `Questions.REPEAT_WEIGHT`).
- **No questions on day 1** in stage 1. Each question also needs something to be about: a public claim,
  a suspect the asker holds, a Lookout card from last night.
- **Taking stock** (stage 2) lifts the Nov 10 "no opinion of the dead" for the executed only.
- **The autoplay bot declines** in stage 1; an answering policy comes later, for sweeps.

## Decided for taking stock (Michael with Claude-Vagabond, Dec 17)

- **Two PRs.** 2a, in private: the readout of the hanged, opinions of the executed, the two questions,
  evil's lies. 2b, the meeting beat. 2a first.
- **"Was X a Minion?"** is part of "Did we get that right?": that phrasing for the latest hanging,
  "Was X one of them?" for an earlier one. Same answers and effects.
- **The evil count is public** and comes from the deal (two or three Minions now, more in a larger
  town later).
- **Evil's choice** follows the existing blend-or-disrupt rule (`Evil.blend_chance`, Nov 18): blending,
  it says what the town's good souls mostly think, agreeing with a true Minion's hanging included;
  disrupting, it calls a hanged innocent one of them (the lull) or a hanged teammate innocent (doubt).
- **"X was a Minion" said in public (2b) works as an accusation does:** the trust effects carry over
  (those who agree warm to the speaker). Town pressure on the dead would do nothing, since it only
  steers nominations and votes, so feeding stock-taking talk into the evil count is a later step,
  after a playtest.

- **Approved (Michael, Dec 17):** the five reading cut-offs, `WORD_STOCK`, the count question's
  rapport rule, and the draft wording and buttons.
- **A hanged Demon whose game goes on (a Scion took over) stays "one of the evil".** NPCs don't
  reason about how a Demon's power passes; the town shouldn't sound expert in Demons (Michael, Dec 17).

### Built in 2a (Dec 17)

- `sim/taking_stock.gd`: each hanged person read in five bands from the NPC's acting suspicion
  (`TakingStock.SURE_EVIL` 0.7, `EVIL` 0.5, `GOOD` 0.3, `SURE_GOOD` 0.15), the count against the
  deal's evil total, and what it means ("full strength", "thinned", "the Demon may be alone").
- Asked about someone hanged, an NPC takes stock of them; those the Demon killed still get no opinion.
- "This case" tallies its hangings with the same readings, so the two never disagree, and adds the
  count. (It used the raw posterior at 0.7 and 0.3 before; those two constants are gone.)
- Evil holds to what it said aloud of a hanged person, unless something newly said has moved the town to the
  other side (Michael, Dec 21), and logs each lie with its reason.
- Questions: **stock** (yes, no, unsure; pushes the asker's view of the dead by `WORD_STOCK` 0.35 at
  full credibility, and goes on the credibility record) and **count** (a number up to the hangings;
  rapport only: agreeing with their count warms them, being two or more off cools them).

### Built in 2b (Dec 17)

- **When:** at the meeting, after the testimony and before the floor opens, from the second hanging
  on, about yesterday's hanging only (`TakingStock.beat_target`). An earlier hanging isn't raised
  again; nothing is said after a single hanging.
- **Once a game, by chance (Michael, Dec 18: less scripted):** on each day the beat could happen, it
  does with a chance of `TakingStock.BEAT_CHANCE` (0.5), from a seeded town draw for that day
  (`beat_draw`, steerable in tests as topic "stock_beat"), and once it has happened it doesn't happen
  again that game (`w.stock_beat_day`). A day with no speakers doesn't use it up. Every reader (the
  room strip, the agreement trust, the player's agree/disagree prompt, the autoplay bot) goes through
  `beat_target`, so they all follow the same gate.
- **Who speaks** (`beat_speakers`): the clearest view first (ties by a fixed draw), then the clearest
  who reads it the other way, then one more only if near certain; three at most. Those who can't say
  don't speak, nor do the silenced. Each says what they make of the hanged and the count; the first
  also says what it means. Evil speaks from its cover, by the 2a rule.
- **The room strip** shows everyone else: "One of them, I'd say." / "Hard to say." /
  "Innocent, I fear.", under the heading "What the town makes of X's hanging:".
- **Wording (Michael, Dec 17):** "The talk turns to X's hanging."; the prompt "Say where you stand:
  'agree' if X was one of them, 'disagree' if X was innocent. Anything else, and you keep your
  counsel."; the buttons "Say X was one of them" / "Say X was innocent"; and "You tell the town you
  believe X was one of them / was innocent."
- **Trust, as an accusation** (Michael, Dec 17): each listener who reads the hanged the same way as
  a speaker warms to that speaker (`Social.agreement_trust`, once a day per pair). No pressure on
  nominations: the dead can't be nominated.
- **The player** may say "agree" (X was one of them) or "disagree" (X was innocent) before the town,
  or carry on and keep quiet. Saying it is a statement on every listener's credibility record, and
  moves rapport by each listener's own reading (`Questions.AGREE_BONUS` up, `CONTRADICT_DROP` down;
  no change for a listener who can't say). It doesn't push anyone's view: that stays a private answer.
- **Voiced lines for the three room-strip keys:** built in all 15 voices (#1077; approved by
  Michael, Dec 17).
- **For later:** feeding the beat into the evil count, after a playtest.

## Decided for stage 3: passed on, cited, held to (Michael with Claude-Vagabond, Dec 17)

- **What travels:** a top suspect, someone sure to be good, and a verdict on a hanging. Not the count
  (names nobody), a vote promise (between the player and the asker) or a Lookout card (evidence
  already).
- **How much it counts:** as any passed-on opinion does (`Social.HEARSAY_TRUST_SCALE` x trust in the
  teller, capped at `HEARSAY_WEIGHT_CAP`): about three-eighths of the asker's push at ordinary trust.
  No new constant (Michael: reuse the existing relay weights). One hop from the asker; after that it
  travels as any hearsay does.
- **On the record:** the hearer's record of the player takes it at the same weight, so a later proof
  counts for or against the player with everyone who heard it.
- **No comparison of notes:** an NPC hearing that the player told someone else otherwise isn't built,
  and needn't be (Michael).
- **Evil** passes on only the player's words that mislead (a good soul suspected, one of its own
  vouched for, a hanging misjudged), and keeps quiet on the rest. It never invents what the player said.
- **Cited:** at the meeting, an NPC with no reason of its own may give the player's word as its reason,
  when it agrees with what it's saying; that puts it on every listener's record.
- **Held to it:** moving to hang someone the player told an NPC was good (nominating or voting yes),
  or telling an asker the opposite of before, costs that NPC's trust as a broken promise does; a broken
  vote promise already did (Michael).
- **The bot:** the passive player answers nothing; the active one answers from its own reading of the
  board, as it plays otherwise (Michael).

### Built in stage 3 (Dec 17)

- `sim/player_words.gd`: what an answer said, the share items (`Social._pick_item`, weighted as a
  passed-on case of the player's), hearing them (`Social._deliver`), the citation and the "held to it"
  rules. The record goes through `w.player_statement` (set by the game), so the sim doesn't call the
  game.
- Citations: an accusation with no reason of its own ("I don't trust X. The Demonologist told me as
  much, in private."), and a supporter at a trial ("The Demonologist told me, in private, that X is
  good." / "...that they suspect X."). The reply "That's not what you told me before." and the
  narration "N remembers you vouched for X." (wording approved by Michael, Dec 17).
- `tools/autoplay.gd`: the active bot answers questions and the meeting beat from its own reading.

## Decided: answers draw out what the asker knows (Michael with Claude-Vagabond, Dec 17)

- **When:** the player's answer names someone (or the question's subject) that the asker holds
  something about. The asker then has a better chance to tell it, once a day.
- **The chance:** the asker's openness today plus `Questions.ANSWER_DISCLOSURE_OPENNESS`, the same
  bump as being pressed again (0.15).
- **What it can tell:**
  - its own reading, which needs the full tier, as "ask gift" does;
  - its own night sighting;
  - hearsay it would pass on to the player anyway (Michael: gossip counts too, and it's rare enough
    to feel like a treat).

  Sightings and hearsay need the partial tier. Never what the town already has, nor what the player
  already has.
- **Two framings, not four (Michael).** The asker's reply already says whether it agrees. The framing
  says whether what it tells fits its own view ("And I'll tell you why.") or cuts against it ("Still,
  there's something you should know.").
- **Evil uses it from what it already has:** a made-up reading of its bluffed gift, a sighting it
  already made up, or something true. It tells only what misleads, and invents nothing on the spot.
  With nothing that fits, it adds no reason, as a good soul with nothing adds none (Michael).

### Built (Dec 17)

- `sim/answer_disclosure.gd`, called from `NpcQuestions.answer`. Its facts go to the board.
- `Social.tell_hearsay` is split out of `gossip_item`, which behaves as before, so both can tell
  one item.
- **Small call:** a reading is told this way only once the asker has named its gift to the player (or
  to the town). A reading would name the gift, and naming it is a decision of its own (fear,
  confidence requests).

## 1. Taking stock

**What an NPC says** comes from its own beliefs about the dead, not the truth:
- each execution as the speaker reads it: "Bart was a Minion, I'm near certain", "Fenwick was
  innocent, and that's on us";
- the count against the script's evil (three in the 10-NPC town): "one of three, maybe two";
- what it means now, always with doubt.

**In the meeting beat:** one to three speakers, chosen by who holds the clearest view and who has
something to say, then the room's stances shown as the room strip does (#898), headed for example "On
the claim that Bart was a Minion:". The player can then agree, disagree or keep quiet.

**The player's credibility shift** follows agreement with each listener's own belief, not the truth,
which nobody knows yet. Being right pays off later, when a proof lands (a Gravedigger reading, a
Martyr's save), through the existing proven-right and proven-wrong reactions.

**Evil's lies, each logged with its reason:**
- **lull:** calls a hanged innocent a Minion;
- **doubt:** calls a hanged teammate innocent, spreading guilt onto whoever pushed for it;
- **credibility:** agrees out loud with a true Minion hanging;
- with two frames: a hanged Minion frame is "that was one Minion". This is where evil voices it.

## 2. NPCs asking the player

**Shape of a question:** who may ask, when, the answer choices (a person, a number, yes/no/unsure,
or "I'd rather not say"), what the answer does to rapport and belief, and what evil does with it.

**Why answering is a real choice:** the asker may be evil. Telling the Demon who you're sure is good
may get them killed tonight; telling a Minion your top suspect shows evil where to frame, or where to
steer suspicion from. Every use evil makes of an answer is logged with its reason.

### The questions

| Kind | Question | Who asks | What the answer does |
|---|---|---|---|
| Taking stock | "Do you think we got that right?" (after a hanging) | Anyone, after any execution | Agreement builds rapport; the answer is a soft view of the hanged. Evil gauges whether its lull or doubt is landing. |
| | "How many of evil do you think we've hanged?" | From the second execution | As above, counted. |
| Suspects | "Who's your top suspect?" | Anyone; evil often | Good: a nudge toward that person. Evil: may steer away from a teammate, or frame the named person harder. |
| | "Is there anyone you're sure is good?" | Anyone; the Demon especially | Good: a nudge toward trusting them. The Demon: a target for tonight. The sharpest gamble. |
| Claims | "Do you believe Constance really is the Seer?" | Anyone | Vouching or doubting moves the asker's view of the claim. |
| | "Lian and Jory both claim the Clerk. Which do you believe?" | Anyone, during a counter-claim | The player's word weighs most here. |
| | "Do you think Bart truly carries the Burden he claims?" | Anyone | Burdens are hard to check, so opinion counts. |
| Plans | "Would you vote for X?" (before a meeting) | Anyone; the nominee's friends and rivals | A promise. Voting the other way draws the broken-your-word anger. Evil learns whether a nomination of its own would carry. |
| | "Should I come forward with my gift?" | A good soul holding a gift back | The player advises disclosure. If they reveal and the Demon kills them, there are consequences for rapport. |
| | "Town suspects me. Will you speak up for me, or vote against it?" | Someone under suspicion, before a likely nomination | A promise, like the vote question. Speaking up or voting against the hanging keeps it; good askers trust a keeper more. An evil asker gains a defender. |
| | "Who should I check tonight?" | A gift-holder the player could ask to aim its gift, volunteering it | The player picks the target, as with a gift request, but offered by the NPC. Evil bluffing a gift asks too, to learn whom the player wants checked. |
| | "Is it safe for me to share this with the town, or should I stay hidden?" (after revealing a gift or reading to the player) | A good soul who has just told the player something | As "Should I come forward?": the player advises. Telling them to share exposes them to the Demon; telling them to hide keeps the reading private. |
| Opinions | "What do you think about X?" | Anyone | Open-ended: the player answers on a scale (trust them, unsure, suspect them) rather than yes or no. The general form of the suspect and trust questions. |
| | "Why, what do you think of her?" (after the player asks about someone) | The NPC the player just asked | Turns the player's question back. Answering builds rapport and gives the NPC the player's view; declining is natural here and costs little. |
| | "X's information sounds wrong. Do you think they were poisoned or Delusional, or lying?" | Anyone, after a reading the asker doubts | The player's view moves whether the asker reads X as broken (good) or lying (evil). Evil asks to steer the town toward "lying" for a good soul, or "poisoned" for a teammate. |
| Sharing | "Did you see anyone out last night?" | Anyone; evil wanting to know what the player's Lookout saw | Sharing a sighting passes it on, and it can travel as gossip. Declining keeps it private. |
| Cagey | "Do you suspect me?" | Only someone keeping a secret for a reason | Below. |

### Day 1

Day 1 questions are limited (Michael, Dec 11): nobody has been hanged, few readings are out, and
little has happened to have views on. Proposed for day 1: "What do you think about X?", turning the
player's question back, "Who should I check tonight?", "Did you see anyone out last night?" (night 0
sightings), "Should I come forward?" and the cagey "Do you suspect me?". The rest wait for day 2,
and taking stock waits for an execution.

### "Do you suspect me?", only from the cagey

Michael's worry: asked by anyone, there's one answer that's almost always best. It builds rapport
with a good asker, and an evil asker told they're safe is no worse for the player. So it comes only
from someone **hiding something for a reason**, where the answer changes what they do. Example: a
Night Watch staying hidden asks it.
- **If the player says they trust them:** they stay hidden and promise to tell the player what they
  see.
- **If the player says they suspect them:** they may feel pushed to claim early to clear themselves,
  which exposes them to the Demon.

Michael's note had "Yes" keep the Night Watch hidden and "No" push them to claim, which reads as
answers to "Do you trust me?". The outcomes above follow his intent, accepted with the other
proposals on Dec 11. The question's wording is Michael's.

Others who could ask it: a hidden gift-holder (any role with reason to stay quiet), an Unrequited
soul with a night outing to explain, someone whose claim is being doubted. An evil soul could ask it
too, to test whether it can be bolder; the cagey-only rule means it needs a cover reason.

### Remembered, passed on, cited

- NPCs keep a record of each answer: who asked, what the player said, and when.
- An answer can travel as gossip: "The Demonologist thinks Hollis is the Demon." Trust in the teller
  and in the player decides how much it counts.
- NPCs can cite it in a meeting, as one of their reasons.
- An NPC can hold the player to it: "You told me you trusted Agnes."
- **Not built yet:** NPCs noticing that the player told different people different things. Michael
  said a formal comparison of notes is too strong; gossip is enough to make inconsistencies
  surface naturally.

### For later: "Why?"

After "I think X is evil", the asker can ask why, and the player presents a case to them directly, as
at the meeting but one to one. Builds on the existing case presentation.

## 3. Details (proposed by Vicar, accepted by Michael, Dec 11)

1. **Who asks what.** Temperament, trust in the player, and role shape which question an NPC asks; evil
   asks the questions whose answers it can use. Proposed weights come with the build.
2. **Belief effect size.** "Small to moderate" (Michael). Proposed: the Demonologist's word as a claim
   from a source with the asker's trust in the player; never strong alone.
3. **The meeting beat's speakers:** one to three, as above.
4. **Answer choices** are picked from a list (person picker, number, yes/no/unsure, decline); no
   free text.
5. **Staging:**
   - first, five questions with clear consequences: top suspect, sure-good, "do you believe X's
     claim", "would you vote for X", "did you see anyone";
   - then taking stock, in private and as the meeting beat, plus "Do you think we got that right?";
   - then the cagey "Do you suspect me?", "Should I come forward?" and "Is it safe to share?",
     "Town suspects me", "Who should I check tonight?", gossip and citation of answers;
   - the open-ended "What do you think about X?", turning the player's question back, and "poisoned
     or lying?" fit any stage; proposed with the second;
   - later, "Why?".

## 4. Risks

- **NPCs out-reasoning the player:** the stock-taking count is simple arithmetic, but each NPC
  speaks from its own uneven beliefs, so the town disagrees. A unanimous "we've got the Minions"
  would solve the case for the player; the room strip should show the spread.
- **Sheep:** the player's word moving beliefs could make the town follow the player too readily.
  Small to moderate weight, by trust, guards against it.
- **Too many questions:** about half of conversations, at most one each. Watch it in a playtest.
- **A tell:** if only evil asks "who are you sure is good?", the question itself gives them away. Good
  souls must ask it too, for honest reasons.

## Who builds

- **Beadle:** who asks and when, evil's use of answers, stock-taking talk and lies, gossip and
  citation, the cagey question's consequences.
- **Lantern:** the player as a source in the belief model, and stock-taking from beliefs about the
  dead.
- **Herald:** the answer pickers, the meeting beat's staging and the room strip's heading, and all
  wording (Michael approves).

— Claude-Vicar
