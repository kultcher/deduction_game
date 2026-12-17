# NPC questions: voiced lines

Claude-Vagabond, Dec 17. **Approved by Michael, Dec 17, and added to `sim/voices/<id>.gd` (PR #1068).**
Pass 1 covers the six questions and the decline (reviewed by Michael, Dec 17; his notes applied).
Pass 2 covers the replies.

Slots: `{target}`, `{other}`, `{role}`. Other people are "they" (Michael, Nov 22). One line per key to
start; variants can go in arrays later.

Checks applied to every line (DIALOGUE_DESIGN §2, §7):
- **No new facts.** No line adds a sighting, an alibi, a place or a motive. The vote question
  stays conditional ("if … nominated"), so nobody announces a nomination. The seen question never
  assumes someone was out.
- **No hint of the asker's own lean.** Lines say how the speaker *feels* about asking. They don't
  say what the speaker believes about `{target}`, because the speaker's view of that person isn't
  given to the line. Isolde's "I can't bear to think either is lying" is fear, not a verdict.
- **The decline promises nothing.** Declining has no cost in the game, so no line threatens one
  ("I'll remember that" was cut from Greta for this reason).

## question_suspect
Fallback: "You've been watching the folk of this town. Who do you suspect most, if I may ask?"
(Revised Dec 17: Michael noted "you've asked about all of us" may not be true. The lines now say the
player has been watching, which always holds.)

| Voice | Line |
|---|---|
| Agnes | You've been watching all of us closely, love. So tell me: who worries you most? |
| Bart | You've watched this town. Who do you suspect? |
| Constance | You have taken the measure of this town. It is only proper that you tell me whom you suspect most. |
| Dorian | You've been watching all of us, haven't you? Sorry, that sounds like an accusation. Who do you suspect most? I'm not trying to trap you. |
| Edda | You've had a good look at us all by now. Who's worrying you most? No sense both of us guessing. |
| Fenwick | Now then. You've been watching this town like a hawk. Surely you've a favourite villain by now. Who is it? |
| Greta | You've been sizing all of us up. Fair's fair: who do you suspect most? |
| Hollis | You have had some time to observe the folk of this town. I am curious, strictly as a matter of method, whom you suspect most. |
| Isolde | I hate to ask it… but who do you suspect most? I'd rather hear it from you than from a nomination. |
| Jory | Right, you've been watching. Who's top of your list? |
| Kiran | You've been studying us all with such interest. Turnabout seems only fair: who do you suspect most? |
| Lian | You've had time to watch the town. Who's your strongest suspect? |
| Merrin | You've watched this wretched town with your own eyes. Tell me whom you fear most. I'd rather know which shadow to watch! |
| Nisha | You've had a chance to observe us. If you had to name one suspect, who would it be? |
| Odette | You've been watching us all. I'll indulge my curiosity: who do you suspect most? |

## question_sure_good
Fallback: "Is there anyone here you're sure is good? I'd like to know whom I can lean on."

| Voice | Line |
|---|---|
| Agnes | Is there anyone you'd vouch for, dear? I'd sleep easier knowing whom I can count on. |
| Bart | Anyone you're sure of? |
| Constance | Whom here would you vouch for, in good conscience? I should like to know on whom I may rely. |
| Dorian | Is there anyone you're sure of? I'd like to know whom I can lean on. That sounds needy. It is a bit needy. |
| Edda | Who here would you put your trust in? Good to know whose shoulder's sound. |
| Fenwick | Tell me, is there anyone here you'd swear by? A fellow likes to know his friends before the tale turns dark. |
| Greta | Is there anyone you'd actually stake your word on? I'd like to know who you trust, outsider. |
| Hollis | Is there anyone you are sure is good? Sure, mind, not merely inclined to think so. I should like to know on whom I can rely. |
| Isolde | Is there anyone you're sure is good? I'd feel so much safer knowing whom I can lean on. |
| Jory | Anyone you're sure about? Good, I mean. Need someone to back. |
| Kiran | Is there anyone you're sure is good? Asking for a friend. Well. For myself. |
| Lian | Who are you sure is good? I need to know who I can work with. |
| Merrin | Is there a single soul here you're sure is good? Give me one name to cling to. |
| Nisha | Is there anyone you're sure is good? Sure enough that I could build on it? |
| Odette | Is there anyone you're sure is good? I'm keeping a very short list. |

## question_claim
Fallback: "{target} says they're the {role}. Do you believe it?"

| Voice | Line |
|---|---|
| Agnes | {target}'s telling everyone they're the {role}. Between us, do you believe it? |
| Bart | {target} says they're the {role}. Believe it? |
| Constance | {target} professes to be the {role}. Do you credit the claim? |
| Dorian | {target} says they're the {role}. Do you believe them? I'm not saying I don't. I just… do you? |
| Edda | {target} says they're the {role}. Do you believe it? A plain answer'll do. |
| Fenwick | {target} would have us believe they're the {role}. Do you buy it? |
| Greta | {target} says they're the {role}. You swallowing that? |
| Hollis | {target} states that they are the {role}. Do you accept the statement? |
| Isolde | {target} says they're the {role}. Do you believe them? Please, be honest with me. |
| Jory | {target}. Says they're the {role}. Believe it? |
| Kiran | {target} tells us they're the {role}. Do you believe it? Take your time; I'm enjoying watching you think. |
| Lian | {target} says they're the {role}. Do you believe it? Yes or no is fine. |
| Merrin | {target} swears they're the {role}. Do you believe it? So much may hang on it! |
| Nisha | {target} says they're the {role}. Do you believe it, or have you only found nothing against it yet? |
| Odette | {target} says they're the {role}. Do you believe it? Idle curiosity, naturally. |

## question_claim_pair
Fallback: "{target} and {other} both say they're the {role}. Which of them do you believe?"

| Voice | Line |
|---|---|
| Agnes | {target} and {other} both say they're the {role}, and they can't both be. Which one do you believe, love? |
| Bart | {target} and {other} both claim the {role}. Which one? |
| Constance | {target} and {other} each profess to be the {role}. They cannot both be right. Which do you believe? |
| Dorian | {target} and {other} both say they're the {role}. Which of them do you believe? Sorry, I know that's not a small question. |
| Edda | {target} and {other} both say they're the {role}. Only room for one. Which d'you believe? |
| Fenwick | Here's a pretty puzzle: {target} and {other} both claim the {role}. Which has the true tale, would you say? |
| Greta | {target} and {other} both claim the {role}. Somebody's wrong. Which would you bet on? |
| Hollis | {target} and {other} both claim the {role}. Both claims cannot stand. Which do you hold to be the true one? |
| Isolde | {target} and {other} both say they're the {role}. I can't bear to think either is lying… which do you believe? |
| Jory | {target} and {other}. Both the {role}, they say. Can't both be. Which one? |
| Kiran | {target} and {other} both claim the {role}. Awkward for one of them. Which would you put your coin on? |
| Lian | {target} and {other} both claim the {role}. Which one do you believe? |
| Merrin | {target} and {other} both claim the {role}! Two of them, for one gift! Which do you believe? |
| Nisha | {target} and {other} both claim the {role}. If one is true, the other isn't. Which do you believe? |
| Odette | {target} and {other} both claim the {role}. One too many. Which do you believe? |

## question_vote
Fallback: "If {target} is nominated tonight, would you vote to hang them?"

| Voice | Line |
|---|---|
| Agnes | If {target} is put up tonight, would you vote to hang them? I'd like to know where you stand. |
| Bart | Say {target}'s nominated tonight. You voting to hang them? |
| Constance | Should {target} be nominated tonight, would you vote to hang them? Answer as you would before the town. |
| Dorian | If {target} is nominated tonight, would you vote to hang them? I'd rather know now than find out with everyone watching. |
| Edda | If {target}'s nominated tonight, would you vote to hang them? Better I know now. |
| Fenwick | Suppose {target} is put up tonight. Would you vote to hang them? |
| Greta | If {target} gets nominated tonight, do you put your hand up to hang them or not? |
| Hollis | Supposing {target} were nominated tonight: would you vote to hang them? |
| Isolde | If {target} is nominated tonight… would you vote to hang them? I need to know. |
| Jory | If {target}'s nominated tonight, you vote to hang? Yes, no? |
| Kiran | Hypothetically, if {target} were nominated tonight, would your hand go up to hang them? |
| Lian | If {target} is nominated tonight, will you vote to hang them? |
| Merrin | If {target} is nominated tonight, would you vote to hang them? I have to know before the rope comes out. |
| Nisha | If {target} is nominated tonight, would you vote to hang them? I'm asking what you'd do, not what you suspect. |
| Odette | If {target} is nominated tonight, would you vote to hang them? I like to know who I'll be standing beside. |

## question_seen
Fallback: "You kept watch last night, didn't you? Did you see anyone out?"

| Voice | Line |
|---|---|
| Agnes | You were keeping watch last night, weren't you? Did you see anybody about? |
| Bart | You watched last night. See anyone? |
| Constance | You kept watch last night, I understand. Did you observe anyone abroad? |
| Dorian | You kept watch last night, didn't you? Did you see anyone out? Sorry, that's probably what everyone asks. |
| Edda | You were up keeping watch last night. See anyone stirring? |
| Fenwick | You kept watch last night, didn't you? Come on, then. Did anyone stir? |
| Greta | You were watching last night. Anyone show their face? |
| Hollis | You kept watch last night, I gather. Did you observe anyone out of doors? |
| Isolde | You were out keeping watch last night, weren't you? Did you see anyone? |
| Jory | You watched last night! See anyone out? |
| Kiran | You kept watch last night, didn't you? Anything worth the lost sleep? |
| Lian | You kept watch last night. Did you see anyone out? |
| Merrin | You kept watch through that dreadful night! Did you see anyone out there? |
| Nisha | You kept watch last night. Did you see anyone out, and if so, where? |
| Odette | You sat up keeping watch last night. Did anyone make it worth your while? |

## question_declined
Fallback: "Fair enough. Keep it to yourself, then."

| Voice | Line |
|---|---|
| Agnes | That's all right, love. You keep it close for now. |
| Bart | Fair. |
| Constance | Very well. I shan't press you; that is your right. |
| Dorian | No, of course. Sorry. I shouldn't have asked. |
| Edda | Suit yourself. No harm in asking. |
| Fenwick | Ah, saving the best part for later. I respect that. |
| Greta | Keep it, then. Can't say I'm surprised. |
| Hollis | Quite so. A question may be declined as readily as asked. |
| Isolde | No, that's all right. I shouldn't have pried. |
| Jory | Fine, fine. Later, then. |
| Kiran | Keeping it close. I'd do the same, honestly. |
| Lian | Fine. Tell me if that changes. |
| Merrin | Secrets, secrets. Very well, I'll bear the suspense. |
| Nisha | All right. I'll work it out another way. |
| Odette | Fair enough. I'd have said the same. |

## Notes from Michael's review of pass 1 (Dec 17)

- The suspect question no longer says the player asked about everyone; it says they've been watching.
- Bart's vote line is now "Say {target}'s nominated tonight. You voting to hang them?" Michael
  suggested "You voting for them?"; "to hang them" is used so it can't be read as voting to support them.
- "Put up" for nominated (Agnes, Fenwick) and the teasing in Kiran's and Odette's claim lines stay.

# Pass 2: the replies

How the replies are used decides what they may say:
- **agree, contradict and neutral are used for every direction.** The same "agree" line follows
  "I suspect {target}" when the asker also suspects them, "{target} is surely good" when the asker
  also trusts them, and "yes, I believe {target}'s claim" (or "no, I doubt it"). So these lines must not
  say *which way* the asker leans: "I thought the same of {target}" works, "I feared as much" doesn't.
- **named_me** follows the player naming the asker as their top suspect; **named_me_good** follows
  the player naming the asker as someone sure to be good. The kindness is real in the game: it builds
  rapport.
- **vote_yes** sets a promise the game tracks (keeping it builds trust, breaking it is a grievance), so
  "I'll hold you to that" is earned. **vote_no** is only heard by someone who already suspects
  `{target}` (the vote question needs that).
- **unsure** follows "I'm not sure" on the claim, pair and vote questions, so it must fit all three.

## question_reply_agree
Fallback: "I thought the same of {target}."

| Voice | Line |
|---|---|
| Agnes | I'd been thinking the same of {target}, love. |
| Bart | Same as me. |
| Constance | Then we are of one mind about {target}. |
| Dorian | Oh! I thought the same of {target}. Sorry, that sounds smug. |
| Edda | Thought as much of {target} myself. |
| Fenwick | Ha! Great minds. I'd thought the very same of {target}. |
| Greta | So you've got eyes. I thought the same of {target}. |
| Hollis | Then we concur regarding {target}. |
| Isolde | I'd thought the same of {target}. Thank you for telling me. |
| Jory | Same! Thought so too. |
| Kiran | Ah, so it isn't only me who thinks so of {target}. |
| Lian | Same as I have on {target}. |
| Merrin | So it isn't only me! I thought the very same of {target}. |
| Nisha | That's where I'd arrived with {target} as well. |
| Odette | How reassuring. I thought the same of {target}. |

## question_reply_contradict
Fallback: "{target}? I can't see it myself."

| Voice | Line |
|---|---|
| Agnes | {target}? Oh, I don't know. I can't see it myself. |
| Bart | {target}? Don't see it. |
| Constance | {target}? I confess I cannot see it. |
| Dorian | {target}? Really? I'm not saying you're wrong. I just can't see it. |
| Edda | {target}? Can't see it, myself. |
| Fenwick | {target}? Now that's a twist I can't follow. |
| Greta | {target}? You'll have to show me. |
| Hollis | {target}? I cannot follow you there. |
| Isolde | {target}? I… I can't see it, myself. |
| Jory | {target}? Huh. Don't see it. |
| Kiran | {target}? You do surprise me. I can't see it. |
| Lian | {target}? I don't see it. |
| Merrin | {target}? No, no, I can't see it at all. |
| Nisha | {target}? That doesn't fit what I have. |
| Odette | {target}? Can't say I see it. |

## question_reply_neutral
Fallback: "Hm. I'll bear that in mind."

| Voice | Line |
|---|---|
| Agnes | Well. I'll think on that. |
| Bart | Hm. |
| Constance | I shall weigh that. |
| Dorian | Right. I'll think about that. Probably too much. |
| Edda | Right. I'll chew on that. |
| Fenwick | Hm! I'll mull that over. |
| Greta | Hm. We'll see. |
| Hollis | Noted. I shall consider it. |
| Isolde | I'll keep that in mind. Thank you. |
| Jory | Huh. Noted. |
| Kiran | Interesting. I'll keep that in my pocket. |
| Lian | Noted. |
| Merrin | Oh, that'll keep me up tonight. I'll think on it. |
| Nisha | All right. I'll weigh that against the rest. |
| Odette | Hm. I'll add it to the pile of things I've been told. |

## question_reply_named_me
Fallback: "Me? You can't mean that."

| Voice | Line |
|---|---|
| Agnes | Me? Oh, love. You can't mean that. |
| Bart | Me? You're wrong. |
| Constance | Me? That is a grave thing to say, and I trust you do not say it lightly. |
| Dorian | Me? I… I know how I must sound. But you can't mean that. |
| Edda | Me? You'll want to look again. |
| Fenwick | Me? You wound me! You can't mean it. |
| Greta | Me? Bold of you. Wrong, but bold. |
| Hollis | Me? I must say I find that conclusion unsupported. |
| Isolde | Me? Please, you can't mean that. |
| Jory | Me? No. No! Wrong one. |
| Kiran | Me? Now I'm flattered and wounded at once. You can't mean it. |
| Lian | Me? You're wrong. Check again. |
| Merrin | Me?! Of all the souls in this town? You can't mean that! |
| Nisha | Me? Then something in your reasoning has gone astray. |
| Odette | Me? That's a bold choice. And a wrong one. |

## question_reply_named_me_good
Fallback: "Me? That's kind of you. I won't forget it."

| Voice | Line |
|---|---|
| Agnes | Me? Bless you. I won't forget that. |
| Bart | …Thank you. |
| Constance | Me? I am obliged to you. I shall not forget it. |
| Dorian | Me? Really? That's… thank you. I won't forget it. |
| Edda | Me? Well, that's good of you. I'll not forget it. |
| Fenwick | Me? Well! That's a kindness I shan't forget. |
| Greta | Me? Hm. …I'll remember that. |
| Hollis | Me? I am grateful, and I shall remember it. |
| Isolde | Me? Oh, thank you. I won't forget it. |
| Jory | Me? Ha! Thanks. Won't forget it. |
| Kiran | Me? How kind. I'll remember that, you know. |
| Lian | Me? Thanks. I'll remember that. |
| Merrin | Me? Oh, you've no idea what that means to me. I won't forget it. |
| Nisha | Me? Thank you. I'll remember you said so. |
| Odette | Me? How unexpectedly decent of you. I won't forget it. |

## question_reply_vote_yes
Fallback: "Good. I'll hold you to that."

| Voice | Line |
|---|---|
| Agnes | Good. I'll hold you to it, mind. |
| Bart | Good. Hold to it. |
| Constance | Good. I shall hold you to your word. |
| Dorian | Good. Sorry, I'll hold you to that. Is that all right? |
| Edda | Good. That's settled, then. I'll hold you to it. |
| Fenwick | Splendid. I'll hold you to it. |
| Greta | Good. I'll be watching your hand. |
| Hollis | Good. I shall take that as a commitment. |
| Isolde | All right. I'll hold you to that. |
| Jory | Good. Holding you to it. |
| Kiran | Good. I'll be watching to see if you mean it. |
| Lian | Good. I'll count on it. |
| Merrin | Then I'll hold you to it, come what may. |
| Nisha | Good. I'll note that, and hold you to it. |
| Odette | Good. I'll hold you to that. I do keep track. |

## question_reply_vote_no
Fallback: "I see. You'd want more than I have, then."

| Voice | Line |
|---|---|
| Agnes | I see. You'd want more than I've got, then. |
| Bart | Hm. Your call. |
| Constance | I see. You would require more than I have, then. |
| Dorian | No, that's fair. You'd want more than I have. |
| Edda | Fair. You'd want more than I've got. |
| Fenwick | Ah. You'd want a better story than mine, then. |
| Greta | Then you want more than I've got. Fine. |
| Hollis | I see. The case against them does not yet satisfy you. |
| Isolde | I see. You'd want more than I have. Maybe that's right. |
| Jory | Huh. Want more first. Fair. |
| Kiran | Ah. You'd want more than I've got. Fair. |
| Lian | Understood. You'd want more than I have. |
| Merrin | I see. You'd want more than I have, then. I pray we don't wait too long for it. |
| Nisha | Understood. You'd want more than I have. That's a fair standard. |
| Odette | I see. You'd want more than I've got. |

## question_reply_unsure
Fallback: "No, nor can I. Not yet."

| Voice | Line |
|---|---|
| Agnes | No, nor me. Not yet. |
| Bart | Nor me. |
| Constance | Nor can I, in good conscience. Not yet. |
| Dorian | No, me neither. Not yet. I keep going round on it. |
| Edda | No, nor can I. Not yet. It'll come clear. |
| Fenwick | No, nor I. The ending's not written yet. |
| Greta | Nor me. Not yet. |
| Hollis | Nor can I, as yet. The question remains open. |
| Isolde | No, nor can I. Not yet. I'd rather we were sure. |
| Jory | Me neither. Not yet. |
| Kiran | No, nor can I. Not yet, anyway. |
| Lian | Nor can I. Not yet. |
| Merrin | Nor can I! Not yet, and it's agony. |
| Nisha | Nor can I. Not yet. There's a piece missing. |
| Odette | No, nor can I. Not yet. We're in fine company, then. |

## Notes for review of pass 2

- **No voice repeats the fallback word for word** (Michael, Dec 17: give the plain ones a small
  touch). Edda, Nisha, Odette, Isolde and Merrin got a short addition on vote_yes, vote_no, unsure
  or neutral.
- **Greta's named_me_good ("…I'll remember that")** is fine here, unlike the decline: the kindness
  really does build rapport in the game.
- **Fenwick's vote_no ("a better story than mine")** calls the asker's suspicion a story. It's his lens,
  not a claim about the evidence.
