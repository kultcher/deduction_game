# Taking stock: voiced lines

Claude-Vagabond, Dec 17. **Approved by Michael, Dec 17, and added to `sim/voices/<id>.gd` (PR #1072).**
Pass 1: the opening line about someone hanged, the five verdicts, and the two questions.
Pass 2: the count, what it means, and the replies to a count answer.

Slots: `{subject}` (verdicts and the opening line), `{target}` (questions). Other people are "they".

Checks on every line (DIALOGUE_DESIGN §2, §7):
- **The certainty is the payload.** Each verdict keeps its band: "near certain" lines say so, "I think"
  lines hedge, "can't say" lines don't lean. A flourish never moves a line up or down a band.
- **The same verdict is said honestly and as evil's lie.** So no line adds a reason, a sighting or a
  vote ("I voted for them" was cut from Dorian), only how the speaker feels about it.
- **Questions don't lean.** They don't hint which answer the asker hopes for. Isolde's "Please tell me
  we were" was cut for that reason.

## ask_about_hanged (new)
The opening line when you ask about someone the town hanged, before the verdict. The line for the dead
can't be used there: Greta's says "Nothing I say helps them now" and Hollis's says "my opinion of them
can no longer bear on anything", and then they'd give an opinion.
Fallback: "We hanged {subject}, God rest them."

| Voice | Line |
|---|---|
| Agnes | {subject}? Oh, love. We hanged them, God rest them. |
| Bart | {subject}. We hanged them. |
| Constance | {subject} went to the gallows by the town's own judgement. |
| Dorian | {subject}. We hanged them. I still think about it. |
| Edda | {subject}? Hanged, God rest them. |
| Fenwick | Ah, {subject}. The rope had the last word there. |
| Greta | {subject}. The town hanged them. |
| Hollis | {subject} was hanged by the town's vote. |
| Isolde | {subject}… we hanged them. God rest them. |
| Jory | {subject}. Hanged. |
| Kiran | {subject}. Ah. Not the town's merriest decision. |
| Lian | {subject}. Hanged by vote. |
| Merrin | {subject}! Sent to the rope, God rest them. |
| Nisha | {subject}. The town hanged them. |
| Odette | {subject}. Hanged, yes. |

## stock_evil_sure
Fallback: "{subject} was one of them. I'm near certain of it."

| Voice | Line |
|---|---|
| Agnes | I'm near certain {subject} was one of them, God forgive them. |
| Bart | {subject} was one of them. Near certain. |
| Constance | I am near certain {subject} was one of them. Justice was done. |
| Dorian | {subject} was one of them. I'm near certain. Sorry, that sounds cold. It isn't meant to. |
| Edda | {subject} was one of them, near enough certain. Good riddance, I suppose. |
| Fenwick | {subject}? One of them, mark my words. I'm near certain of it. |
| Greta | {subject} was one of them. I'd stake my door on it. |
| Hollis | {subject} was one of them; I am as near certain of that as I can be of anything here. |
| Isolde | I'm near certain {subject} was one of them. I wish it brought me more comfort. |
| Jory | {subject}? One of them. Near certain. |
| Kiran | {subject} was one of them. I'm near certain, for once. |
| Lian | {subject} was one of them. Near certain. |
| Merrin | {subject} was one of them, I'm near certain! The shadow lifts a little. |
| Nisha | Everything I have says {subject} was one of them. I'm near certain. |
| Odette | {subject} was one of them. I'm near certain, which is rare for me. |

## stock_evil
Fallback: "I think {subject} was one of them."

| Voice | Line |
|---|---|
| Agnes | I think {subject} was one of them. It pains me to say it. |
| Bart | {subject} was one of them, I'd say. |
| Constance | I believe {subject} was one of them, though I would not swear to it. |
| Dorian | I think {subject} was one of them. I think. I don't like being the one to say it. |
| Edda | I'd say {subject} was one of them. |
| Fenwick | If you want my reading of the tale, {subject} was one of them. |
| Greta | I'd say {subject} was one of them. Don't ask me to swear to it. |
| Hollis | On balance, I think {subject} was one of them. On balance. |
| Isolde | I think {subject} was one of them… God help me, I think so. |
| Jory | {subject}. One of them, I reckon. |
| Kiran | I'd wager {subject} was one of them. A small wager. |
| Lian | {subject} was likely one of them. |
| Merrin | I think {subject} was one of them. I pray I'm right! |
| Nisha | I think {subject} was one of them. I'd want one more thing to be sure. |
| Odette | I think {subject} was one of them. Mostly. |

## stock_unsure
Fallback: "I still can't say what {subject} was."

| Voice | Line |
|---|---|
| Agnes | I still can't tell you what {subject} was, and it's been weighing on me. |
| Bart | Can't say what {subject} was. |
| Constance | I cannot in good conscience say what {subject} was. |
| Dorian | I keep turning it over, and I still can't say what {subject} was. |
| Edda | Can't tell you what {subject} was, honestly. Not yet. |
| Fenwick | {subject}'s part in the story is one I still can't read. |
| Greta | What {subject} was? I don't know, and I won't pretend I do. |
| Hollis | What {subject} was, I cannot yet say. The question remains open. |
| Isolde | I still can't say what {subject} was. I try not to think on it. |
| Jory | {subject}? Can't say yet. Still working on it. |
| Kiran | {subject} remains a mystery to me, I'm afraid. |
| Lian | Can't say what {subject} was yet. Not enough to go on. |
| Merrin | What {subject} was, I can't say, and the not knowing is torment! |
| Nisha | I can't say what {subject} was. It could go either way. |
| Odette | No idea what {subject} was. I'm not too proud to say so. |

## stock_good
Fallback: "I fear {subject} was innocent."

| Voice | Line |
|---|---|
| Agnes | I fear {subject} was innocent, dear. |
| Bart | {subject} was innocent, I fear. |
| Constance | I fear {subject} was innocent, and that we erred. |
| Dorian | I fear {subject} was innocent. I can't stop thinking about it. |
| Edda | I fear {subject} was innocent. Nothing to be done for it now. |
| Fenwick | I fear {subject} was innocent. Not every tale ends as it should. |
| Greta | I fear {subject} was innocent. The town was too quick. |
| Hollis | I fear {subject} was innocent, though I hold that view with some reserve. |
| Isolde | I fear {subject} was innocent. I can hardly bear it. |
| Jory | {subject}… innocent, I fear. |
| Kiran | I fear {subject} was innocent. |
| Lian | {subject} was probably innocent. |
| Merrin | I fear {subject} was innocent. Oh, the weight of it! |
| Nisha | I fear {subject} was innocent. I'd want to know where we went wrong. |
| Odette | I fear {subject} was innocent. Not our finest hour. |

## stock_good_sure
Fallback: "{subject} was innocent, I'm near certain. That's on all of us."

| Voice | Line |
|---|---|
| Agnes | {subject} was innocent, I'm near certain. We'll all carry that one. |
| Bart | {subject} was innocent. That's on us. |
| Constance | {subject} was innocent; I am near certain of it. The town has a grave wrong to answer for. |
| Dorian | {subject} was innocent, I'm near certain. That's on all of us. On me too. |
| Edda | {subject} was innocent, I'm near certain. We'll have to do better. |
| Fenwick | {subject} was innocent, I'm near certain. That's a chapter none of us should be proud of. |
| Greta | {subject} was innocent, near certain. That's on every hand that went up. |
| Hollis | {subject} was innocent. I am near certain of it, and I wish I were not. |
| Isolde | {subject} was innocent. I'm near certain. We hanged an innocent soul. |
| Jory | {subject} was innocent. Near certain. We got that one wrong. |
| Kiran | {subject} was innocent. I'm near certain of it. No joke in that. |
| Lian | {subject} was innocent, near certain. We need to do better next time. |
| Merrin | {subject} was innocent. I'm near certain. There's no undoing it. |
| Nisha | {subject} was innocent; I'm near certain. Then we have to ask what misled us. |
| Odette | {subject} was innocent. I'm near certain, and I'm sorry for it. |

## question_stock_latest
Asked about yesterday's or today's hanging. Fallback: "Do you think we got that right, hanging {target}?"

| Voice | Line |
|---|---|
| Agnes | Hanging {target}… do you think we got that right, love? |
| Bart | {target}. Did we get it right? |
| Constance | Do you believe we acted justly in hanging {target}? |
| Dorian | Do you think we got it right with {target}? Sorry, I keep asking everyone. |
| Edda | Did we get it right, hanging {target}? Plain answer. |
| Fenwick | So, {target} and the rope. Did we get that chapter right, do you think? |
| Greta | {target}. Did we hang the right one, or not? |
| Hollis | Hanging {target}: do you think it was the right judgement? |
| Isolde | Do you think we were right to hang {target}? I need to know. |
| Jory | {target}. Right call? Hanging them? |
| Kiran | Hanging {target}: a good day's work, would you say, or a regrettable one? |
| Lian | Was hanging {target} the right call? |
| Merrin | Did we hang the right soul in {target}? I can't stop asking myself. |
| Nisha | Do you think we got it right with {target}? I'd like a second reading. |
| Odette | Hanging {target}. Right call, do you think, or just enthusiasm? |

## question_stock
Asked about an earlier hanging. Fallback: "{target}, whom we hanged: were they one of them, do you think?"

| Voice | Line |
|---|---|
| Agnes | Do you think {target} was really one of them? I still wonder. |
| Bart | {target}. One of them, you think? |
| Constance | {target}, whom we hanged: do you believe they were one of them? |
| Dorian | {target}… do you think they were one of them? I go back and forth. |
| Edda | {target}, that we hanged. One of them, would you say? |
| Fenwick | Now, {target}, whom we hanged: villain of the piece, or not? |
| Greta | {target}, that we hanged. One of them? Yes or no. |
| Hollis | {target}, whom we hanged: were they, in your estimation, one of them? |
| Isolde | {target}… were they truly one of them, do you think? |
| Jory | {target}. One of them? Think so? |
| Kiran | {target}, whom we hanged. One of them, in your learned opinion? |
| Lian | {target}, whom we hanged. One of them? |
| Merrin | {target}, whom we sent to the rope: were they truly one of them? |
| Nisha | {target}, whom we hanged: one of them, would you say? |
| Odette | {target}, whom we hanged. One of them, or merely unlucky? |

## question_count
From the second hanging. Fallback: "How many of the evil do you think we've hanged so far?"

| Voice | Line |
|---|---|
| Agnes | How many of the evil do you reckon we've hanged? I keep losing count. |
| Bart | How many of them have we hanged? |
| Constance | By your reckoning, how many of the evil has the town hanged? |
| Dorian | How many of the evil do you think we've hanged? Roughly. I won't hold you to it. |
| Edda | How many of the evil have we hanged, d'you reckon? |
| Fenwick | Tell me, by your count, how many of the villains have we hanged? |
| Greta | How many of them do you count hanged, then? |
| Hollis | How many of the evil do you reckon we have hanged? An estimate will do. |
| Isolde | How many of the evil do you think we've hanged? I keep counting. |
| Jory | How many have we got? Evil ones. Hanged. |
| Kiran | Shall we tally up? How many of the evil have we hanged, do you think? |
| Lian | How many of the evil have we hanged? Your count. |
| Merrin | How many of the evil have we hanged? Tell me we're not still facing them all! |
| Nisha | How many of the evil do you think we've hanged? I'd like to set it against my own count. |
| Odette | How many of the evil have we hanged, would you say? I'm keeping score. |

# Pass 2

The count and its meaning follow the verdict when you ask about someone hanged, and follow the tally in "This case". Like the verdicts, they're said honestly and as evil's lie, so they carry the speaker's doubt, never a reason.

## stock_count
After a verdict, when the count is sure. `{count}` and `{total}` are words ("one", "three"). Fallback: "By my count, we've hanged {count} of the {total} evil."

| Voice | Line |
|---|---|
| Agnes | By my reckoning, that's {count} of the {total} evil hanged. |
| Bart | Hanged {count} of the {total}. By my count. |
| Constance | By my reckoning, the town has hanged {count} of the {total} evil. |
| Dorian | By my count, we've hanged {count} of the {total} evil. If I've counted right. I think I have. |
| Edda | By my count, that's {count} of the {total} evil hanged. |
| Fenwick | Tally it up and you get {count} of the {total} evil on the gallows, by my count. |
| Greta | By my count, {count} of the {total} evil hanged. Check it yourself. |
| Hollis | By my reckoning, we have hanged {count} of the {total} evil. |
| Isolde | By my count, we've hanged {count} of the {total} evil. I pray I'm right. |
| Jory | Hanged: {count} of {total}. By my count. |
| Kiran | By my count, we've hanged {count} of the {total} evil. Not a bad tally, if it's right. |
| Lian | By my count, {count} of the {total} evil hanged. |
| Merrin | By my count, we've hanged {count} of the {total} evil! If only I could be sure. |
| Nisha | By my count, we've hanged {count} of the {total} evil. |
| Odette | By my count, {count} of the {total} evil hanged. I count carefully. |

## stock_count_range
When some hangings are "can't say": `{count}` the sure ones, `{most}` with the doubtful ones. `{count}` can be "none". Fallback: "By my count, we've hanged {count} of the {total} evil, maybe {most}."

| Voice | Line |
|---|---|
| Agnes | By my reckoning that's {count} of the {total} evil hanged, maybe {most}. |
| Bart | Hanged {count} of the {total}. Maybe {most}. |
| Constance | By my reckoning, the town has hanged {count} of the {total} evil, perhaps {most}. |
| Dorian | By my count, we've hanged {count} of the {total} evil. Maybe {most}. I keep changing my mind. |
| Edda | By my count, that's {count} of the {total} evil hanged. Maybe {most}. |
| Fenwick | By my count, the gallows has had {count} of the {total} evil. Perhaps {most}, if the tale's kind. |
| Greta | By my count, {count} of the {total} evil hanged. Maybe {most}. |
| Hollis | By my reckoning, we have hanged {count} of the {total} evil; {most}, at the outside. |
| Isolde | By my count, we've hanged {count} of the {total} evil. Maybe {most}. |
| Jory | Hanged: {count} of {total}. Maybe {most}. |
| Kiran | By my count, {count} of the {total} evil, perhaps {most}. I round generously. |
| Lian | By my count, {count} of the {total} evil hanged. Could be {most}. |
| Merrin | By my count, {count} of the {total} evil are hanged. Maybe {most}, if fortune smiles. |
| Nisha | By my count, {count} of the {total} evil are hanged, {most} if the doubtful ones fall that way. |
| Odette | By my count, {count} of the {total} evil hanged. Possibly {most}. |

## stock_count_none
When none of the hanged reads as evil. Fallback: "By my count, we've not hanged one of the {total} evil yet."

| Voice | Line |
|---|---|
| Agnes | By my reckoning we've not hanged a single one of the {total} evil yet. |
| Bart | None of the {total} hanged yet. |
| Constance | By my reckoning, the town has yet to hang a single one of the {total} evil. |
| Dorian | By my count, we've not hanged one of the {total} evil yet. Sorry. That's not what anyone wants to hear. |
| Edda | By my count, not one of the {total} evil has hanged yet. |
| Fenwick | By my count, the gallows hasn't had one of the {total} evil yet. Not a happy chapter. |
| Greta | Not one of the {total} evil hanged yet, by my count. |
| Hollis | By my reckoning, we have hanged none of the {total} evil as yet. |
| Isolde | By my count, we haven't hanged a single one of the {total} evil yet. |
| Jory | None of the {total}. Not yet. By my count. |
| Kiran | By my count, none of the {total} evil have hanged yet. Awkward. |
| Lian | None of the {total} evil hanged yet, by my count. |
| Merrin | By my count, not one of the {total} evil has hanged! Not one! |
| Nisha | By my count, we've hanged none of the {total} evil so far. |
| Odette | By my count, none of the {total} evil hanged. A perfect record, of sorts. |

## stock_meaning_full
After a count of none. Fallback: "If that's so, evil is still at full strength."

| Voice | Line |
|---|---|
| Agnes | If that's so, they're all still among us. I don't like to think of it. |
| Bart | Then they're all still here. |
| Constance | If that is so, evil stands at full strength among us. |
| Dorian | If that's so, they're all still here. Which is a horrible thing to say out loud. |
| Edda | If that's so, we've all our work still ahead of us. |
| Fenwick | If that's so, every villain in the piece is still on the stage. |
| Greta | If that's so, they're all still walking about. Keep your door barred. |
| Hollis | If that is so, the evil stand at their full number. |
| Isolde | If that's so, they're all still among us. I can hardly sleep for it. |
| Jory | So they're all still out there. Right. |
| Kiran | If so, the evil are at full strength. Lovely. |
| Lian | If so, they're all still here. We need to move. |
| Merrin | If that's so, every last one of them still walks among us! |
| Nisha | If that's so, we're facing all of them still. |
| Odette | If so, they're all still with us. Charming. |

## stock_meaning_thinned
After a count of some, but not all the Minions. Fallback: "If I'm right, the Demon's Minions are thinned."

| Voice | Line |
|---|---|
| Agnes | If I'm right, there are fewer of them about. That's something. |
| Bart | If I'm right, there's fewer of them. |
| Constance | If I am right, the Demon's Minions are thinned, though not yet gone. |
| Dorian | If I'm right, there are fewer of them. If. |
| Edda | If I'm right, the Demon's Minions are thinned. Good. Keep at it. |
| Fenwick | If I'm right, the Demon's cast of Minions has thinned. |
| Greta | If I'm right, there are fewer of them. Not few enough. |
| Hollis | If I am right, the Demon's Minions are thinned; the "if" bearing some weight there. |
| Isolde | If I'm right, there are fewer of them. Please let me be right. |
| Jory | If I'm right, fewer of them. Good. |
| Kiran | If I'm right, the Demon's Minions are thinned. Their gatherings must be quieter. |
| Lian | If I'm right, there are fewer of them. Keep going. |
| Merrin | If I'm right, their ranks are thinned. A small mercy in a dark time. |
| Nisha | If I'm right, the Demon's Minions are thinned. That narrows things. |
| Odette | If I'm right, there are fewer of them. I'll take it. |

## stock_meaning_alone
When the count could cover every Minion. Fallback: "If I'm right, the Demon may be alone now."

| Voice | Line |
|---|---|
| Agnes | If I'm right, the Demon may be on its own now. Wouldn't that be a mercy. |
| Bart | If I'm right, the Demon's alone. |
| Constance | If I am right, the Demon may stand alone now. We must not grow careless. |
| Dorian | If I'm right, the Demon might be alone now. I don't want to sound too hopeful. |
| Edda | If I'm right, the Demon may be on its own now. One more to find. |
| Fenwick | If I'm right, the Demon may be playing alone now. The last act, perhaps. |
| Greta | If I'm right, the Demon's on its own now. Doesn't make it less dangerous. |
| Hollis | If I am right, the Demon may now be alone. A conditional, I stress. |
| Isolde | If I'm right, the Demon may be alone now. That's some comfort, isn't it? |
| Jory | If I'm right, just the Demon left. Maybe. |
| Kiran | If I'm right, the Demon may be alone now. I'd almost pity it. Almost. |
| Lian | If I'm right, only the Demon's left. Find it. |
| Merrin | If I'm right, the Demon may be alone now. Cornered things are the most dangerous! |
| Nisha | If I'm right, the Demon may be alone now. Then we're looking for one. |
| Odette | If I'm right, the Demon may be alone now. Lonely work, I'd imagine. |

## question_reply_count_agree
Your count matches theirs (or falls in their range). Fallback: "That's about my count too."

| Voice | Line |
|---|---|
| Agnes | That's just how I'd count it too. |
| Bart | Same count. |
| Constance | That accords with my own reckoning. |
| Dorian | Oh, that's my count too. Good. I mean, not good. You know what I mean. |
| Edda | That's my count too. |
| Fenwick | Ha! That's my tally exactly. |
| Greta | Hm. That's my count too. |
| Hollis | That agrees with my own reckoning. |
| Isolde | That's my count too. I'm glad we agree. |
| Jory | Same! That's my count. |
| Kiran | Look at that, we count alike. |
| Lian | Matches my count. |
| Merrin | Yes! That's my count too. |
| Nisha | That matches my count. |
| Odette | That's my count too. How reassuring. |

## question_reply_count_contradict
Your count is two or more off theirs. `{count}` is theirs: "two", or "one or two". Fallback: "Is it? I make it {count} myself."

| Voice | Line |
|---|---|
| Agnes | Is it? I'd have said {count}, myself. |
| Bart | I make it {count}. |
| Constance | Is that so? I make it {count}. |
| Dorian | Is it? I'd make it {count}. Sorry, I'm not saying you're wrong. |
| Edda | Is it? I make it {count}. |
| Fenwick | Is it? My tally says {count}. |
| Greta | Is it? I make it {count}. Count again. |
| Hollis | Is it? My reckoning gives {count}. |
| Isolde | Is it? I'd have said {count}… but I could be wrong. |
| Jory | Really? I've got {count}. |
| Kiran | Is it? I make it {count}. One of us is generous. |
| Lian | I make it {count}. |
| Merrin | Is it? I make it {count}! Oh, I hope one of us is right. |
| Nisha | Is it? I make it {count}. We should compare how we got there. |
| Odette | Is it? I make it {count}. |

## Notes for review (pass 1)

- **Dorian's "I'll hold you to it"** in a count question was turned around ("I won't hold you to it"):
  a count makes no promise, unlike the vote question.
- **Merrin's count question leans** ("Tell me we're not still facing them all!"). It's dread, not a
  guess at the number, so I kept it; it's easy to cut.
- **Constance's "Justice was done"** and **Greta's "every hand that went up"** add moral weight but no
  facts: every hanging had a vote.

## Notes for review (pass 2)

- **No line opens with `{count}`:** the number is a lower-case word ("one"), and the voice system
  doesn't capitalise slots. Bart, Greta, Jory and Lian, who'd naturally lead with the number, open
  with "Hanged" or "By my count" instead.
- **`{count}` can be "none" in the range line** ("By my count, none of the three evil hanged. Maybe
  one."), and "one or two" in the contradict reply. Every line reads with either.
- **Advice in the meaning lines** (Greta's "Keep your door barred", Lian's "Find it", Edda's "Keep at
  it") urges, it doesn't assert anything the game tracks.
- **Merrin's "Cornered things are the most dangerous!"** is dread. It doesn't claim the Demon acts
  differently alone (Michael, Dec 17: the town shouldn't sound expert in Demons).

## Changed after approval

- **Agnes:** six "love"/"dear"s dropped (her count lines, the count reply, "near certain", "Was X
  one of them?" and the count question, which now ends "I keep losing count."). `test_dialogue_voices`
  holds her endearments to 30% of her lines, and the voice bible says not every line needs one.
