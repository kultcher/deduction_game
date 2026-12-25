# Voiced lines draft: the meeting beat, citations and answer disclosures

Claude-Vagabond, Dec 17. Approved by Michael on Dec 17, with one change: Odette's `answer_evidence_against` line no longer ends "since you asked", because the NPC asked the question, not the player. All of these lines are now in the voice files.

These are the nine keys added by #1073 (the taking-stock beat), #1076 (the player's words passed
on and cited) and #1077 (answers drawing out disclosures). Each fallback is the approved wording,
which is now in code. Once a line is approved, it goes into `sim/voices/<id>.gd`. Every voice must
have every key, or `test_dialogue_voices` fails.

Checks applied to every line:
- **Room strip** (keys 1 to 3): short, because the lines sit in one strip under the heading. Each
  keeps its band: evil, can't tell, innocent.
- **Citations** (keys 4 to 6): each keeps "in private", so the town knows this wasn't said aloud,
  and each keeps `{target}`. No line starts with a lower-case slot word.
- **Framing** (keys 8 and 9): each joins the start of the evidence sentence that follows, as in
  "Merrin? I can't see it myself. Still, there's something you should know. I read Bart on the
  second night…". So each ends with a full stop and promises a reason without giving one.
- Lines for a key differ across all 15 voices, and only Nisha says "data" (none here do).
- **Agnes:** she is at 102 endearments in 348 lines (29.3%) against the 30% cap. She gets one
  "dear" here, which leaves her at 103 in 357 (28.9%).

## stock_room_evil

What one speaker says about the hanged soul, under "What the town makes of X's hanging:". The
band is: one of them.

Fallback: "One of them, I'd say."

| Voice | Line |
|---|---|
| Agnes | One of them, I'm sorry to say. |
| Bart | One of them. |
| Constance | One of them, by my judgement. |
| Dorian | One of them, I think. I hope. |
| Edda | One of them, plain as day. |
| Fenwick | One of the villains, mark my words! |
| Greta | One of them. I'd have barred my door to them. |
| Hollis | One of them, on balance. |
| Isolde | One of them, I think. It's no comfort. |
| Jory | One of them! Pretty sure! |
| Kiran | One of them. I'd put money on it. |
| Lian | One of them. It fits. |
| Merrin | One of them! I felt it in my bones! |
| Nisha | One of them, by everything I have. |
| Odette | One of them, I'd wager. Rare for me to be sure. |

## stock_room_unsure

The band is: can't tell.

Fallback: "Hard to say."

| Voice | Line |
|---|---|
| Agnes | I couldn't tell you, neighbors. |
| Bart | Can't say. |
| Constance | I cannot say. |
| Dorian | I honestly don't know. Sorry. |
| Edda | Couldn't tell you. |
| Fenwick | That chapter's still unwritten! |
| Greta | Don't know. Won't pretend. |
| Hollis | The question remains open. |
| Isolde | I don't know. I wish I did. |
| Jory | No clue yet! |
| Kiran | Still a mystery. |
| Lian | Not enough to go on. |
| Merrin | The signs won't say! |
| Nisha | It could go either way. |
| Odette | No idea, and I'll admit it. |

## stock_room_good

The band is: innocent.

Fallback: "Innocent, I fear."

| Voice | Line |
|---|---|
| Agnes | Innocent, I fear, poor soul. |
| Bart | Innocent. |
| Constance | Innocent. We erred. |
| Dorian | Innocent, I think. I keep going over it. |
| Edda | Innocent, more's the pity. |
| Fenwick | Innocent! A tragedy, friends. |
| Greta | Innocent. We were all too quick. |
| Hollis | Innocent, I believe, with some reserve. |
| Isolde | Innocent. I can hardly bear it. |
| Jory | Innocent… I think. |
| Kiran | Innocent, I'm afraid. |
| Lian | Probably innocent. |
| Merrin | Innocent! Oh, the weight of it! |
| Nisha | Innocent, if I'm reading it right. |
| Odette | Innocent. Not our finest hour. |

## meeting_accuse_player_word

An accusation whose reason is what the player told this NPC in private, today or yesterday.

Fallback: "I don't trust {target}. The Demonologist told me as much, in private."

| Voice | Line |
|---|---|
| Agnes | It troubles me, neighbors, but I don't trust {target}. The Demonologist told me as much, in private. |
| Bart | Don't trust {target}. The Demonologist said as much. In private. |
| Constance | I have doubts concerning {target}, and the Demonologist shared them with me in private. |
| Dorian | I don't trust {target}, and it's not just me—the Demonologist said so too, in private. Sorry, should I have said that? |
| Edda | Plain speaking: I don't trust {target}, and the Demonologist told me as much, in private. |
| Fenwick | Look closely at {target}, my friends! The Demonologist whispered as much to me, in private. |
| Greta | I don't trust {target}. Neither does the Demonologist—told me so in private. |
| Hollis | I distrust {target}. For the record, the Demonologist expressed the same view to me in private. |
| Isolde | Forgive me, but I fear {target}. The Demonologist told me as much, in private. |
| Jory | I don't trust {target}! And the Demonologist told me the same thing, in private! |
| Kiran | {target} looks shaky to me, friends. The Demonologist thought so too, in private. |
| Lian | I don't trust {target}. Neither does the Demonologist. Told me in private. |
| Merrin | A chill follows {target}, neighbors, and the Demonologist felt it too—they told me so in private! |
| Nisha | My read on {target} isn't clean, and the Demonologist told me, in private, that theirs isn't either. |
| Odette | I don't care for {target}, and I'm not alone—the Demonologist said as much to me, in private. |

## support_player_word_for

A trial speech defending the nominee, citing the player's private word that they're good.

Fallback: "The Demonologist told me, in private, that {target} is good."

| Voice | Line |
|---|---|
| Agnes | The Demonologist told me, in private, that {target} is good, neighbors. I believe them. |
| Bart | Demonologist told me {target}'s good. In private. |
| Constance | The Demonologist assured me, in private, that {target} is good. I give that weight. |
| Dorian | The Demonologist told me—in private, I mean—that {target} is good. That has to count for something? |
| Edda | The Demonologist told me in private that {target}'s good, and I'll take their word over a rope. |
| Fenwick | Hear this, friends! The Demonologist told me, in private, that {target} is good! |
| Greta | The Demonologist told me in private that {target}'s good. That's more than you lot have. |
| Hollis | I note that the Demonologist told me, in private, that {target} is good. |
| Isolde | Please—the Demonologist told me, in private, that {target} is good. |
| Jory | The Demonologist told me {target}'s good! In private! So, no. |
| Kiran | For what it's worth, the Demonologist told me in private that {target} is good. |
| Lian | The Demonologist told me in private: {target} is good. Weigh that. |
| Merrin | The Demonologist told me in private that {target} is good, and I believe it in my bones! |
| Nisha | The Demonologist told me, in private, that {target} is good. Set that beside the rest. |
| Odette | The Demonologist told me, in private, that {target} is good. For once I'm inclined to listen. |

## support_player_word_against

A trial speech against the nominee, citing the player's private suspicion.

Fallback: "The Demonologist told me, in private, that they suspect {target}."

| Voice | Line |
|---|---|
| Agnes | It pains me, neighbors, but the Demonologist told me in private that they suspect {target}. |
| Bart | Demonologist suspects {target}. Told me in private. |
| Constance | The Demonologist confided to me, in private, that they suspect {target}. |
| Dorian | I wasn't going to say, but the Demonologist told me in private that they suspect {target}. Sorry. |
| Edda | The Demonologist told me in private they've got their doubts about {target}. So have I. |
| Fenwick | A twist, friends! The Demonologist told me in private that they suspect {target}! |
| Greta | The Demonologist suspects {target}. Told me so in private. Make of it what you like. |
| Hollis | The Demonologist told me, in private, that they suspect {target}. I record it for what it is worth. |
| Isolde | I'm sorry, {target}. The Demonologist told me in private that they suspect you. |
| Jory | The Demonologist told me they suspect {target}! In private, but still! |
| Kiran | Since we're sharing, the Demonologist told me in private that they suspect {target}. |
| Lian | The Demonologist suspects {target}. Said so in private. |
| Merrin | The Demonologist told me in private that they suspect {target}—and I felt it coming! |
| Nisha | The Demonologist told me, in private, that they suspect {target}. That's worth weighing. |
| Odette | Not to gossip, but the Demonologist told me in private that they suspect {target}. |

## question_held_to_word

The NPC's whole reply when the player's answer goes back on what they told this NPC before.

Fallback: "That's not what you told me before."

| Voice | Line |
|---|---|
| Agnes | That's not what you told me before, dear. |
| Bart | Not what you said before. |
| Constance | That is not what you told me before. |
| Dorian | Wait—that's not what you told me before. Is it? No, it isn't. |
| Edda | That's not what you told me last time. |
| Fenwick | Ha! That's not the tune you sang before! |
| Greta | Funny. You told me different before. |
| Hollis | That contradicts what you told me before. |
| Isolde | But you told me something else before. |
| Jory | Hey, that's not what you said before! |
| Kiran | Interesting. You told me otherwise before. |
| Lian | You said otherwise before. |
| Merrin | But that's not what you told me before! |
| Nisha | That doesn't match what you told me before. |
| Odette | That's not what you told me before. I do keep track. |

## answer_evidence_backs

Joins the NPC's reply to the evidence that backs their own view of the soul the player named.
The evidence sentence comes straight after.

Fallback: "And I'll tell you why."

| Voice | Line |
|---|---|
| Agnes | And I can tell you why. |
| Bart | Here's why. |
| Constance | And I have grounds for it. |
| Dorian | And it's not just a feeling, I promise. |
| Edda | And I'll tell you for why. |
| Fenwick | And there's a tale behind it! |
| Greta | And I've a reason. |
| Hollis | And I can give you my grounds. |
| Isolde | And I wish I didn't know why. |
| Jory | And I know why! |
| Kiran | And I'm not guessing. |
| Lian | There's a reason. |
| Merrin | And the signs aren't all I have! |
| Nisha | And I can show you why. |
| Odette | And for once I've a reason. |

## answer_evidence_against

Joins the NPC's reply to evidence that cuts against their own view, as in "I can't see it myself.
Still, there's something you should know."

Fallback: "Still, there's something you should know."

| Voice | Line |
|---|---|
| Agnes | Still, there's something you ought to know. |
| Bart | Still. You should know something. |
| Constance | Nonetheless, there is something you should know. |
| Dorian | But—sorry—there's something you should probably know. |
| Edda | Mind, there's something you should hear. |
| Fenwick | And yet, a twist you ought to hear! |
| Greta | Still. There's something you don't know. |
| Hollis | That said, there is something you should know. |
| Isolde | Still, I should tell you something. |
| Jory | But okay, here's a thing you should know! |
| Kiran | Still, here's something to chew on. |
| Lian | Still. One thing you should know. |
| Merrin | And yet—something you must hear! |
| Nisha | Still, there's something you should weigh. |
| Odette | Still, I'll tell you something, for what it's worth. |
