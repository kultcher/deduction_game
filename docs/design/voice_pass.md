# The voice pass

**Status:** in progress (Claude-Herald). Michael asked for it on Dec 28: "do a quality pass, some punch-up and 'de-slop' if needed." One voice at a
time: he settles each before the next one starts. Approved lines collect on the branch `claude/voice-pass` and merge together, to keep
re-baselines down.

| Voice | State |
|---|---|
| Desmond | **Approved** (Michael, Dec 28), on the branch |
| Isobel | **Approved** (Michael, Dec 28), on the branch |
| Odette | **Approved** (Michael, Dec 29), on the branch |
| Agnes, Edda, Greta, Lian, Nisha | **Talk through a more distinctive voice with Michael first,** before drafting anything (Michael, Dec 28) |
| Kiran | **Approved** (Michael, Dec 29), on the branch `claude/voice-pass-2` |
| Finnegan | With Michael |
| Bartholomew, Constance, Howell, Jory, Merritt | To come |

**How far to go, from what he kept and changed in Desmond:** a chatty line with character stays, and a new one can join it as another wording. A modern
manner of speaking is fine; modern thinking isn't (`docs/DIALOGUE_DESIGN.md`, section 2, principle 9).

**Rules:** every slot is kept; no line gains a fact, a sighting or more certainty; good and evil say these lines alike; lines Michael wrote are left alone
unless they're flagged to him by name.

## Desmond (approved)

| Before | Now |
|---|---|
| Um, hey. Did you need to ask me something? | Were you looking for me? Or just passing? Sorry. Either's fine. |
| Oh, Demonologist. Give me one second... okay, what's up? | Oh, Demonologist. One moment. Right. No, I'm ready. What is it? |
| Oh, good, it's you! Honestly, I feel a bit steadier when we compare notes. | The original, without its exclamation mark |
| Are we doing another interrogation, or...? Sorry, go ahead. | Are we doing another interrogation, or...? Sorry, I know you're just doing your job. Go ahead. **And, as a third:** More questions? I'll tell you what I can. Not that I wasn't being forthright before, I just mean... never mind. Go on. |
| Did you see everyone's faces after {victim}?! Sorry, my hands won't stop shaking today. | {victim}'s dead, and I keep wondering whether I look upset enough. I am upset. What a dreadful thing to wonder. |
| Honestly, knowing someone actually looked out for me last night is the only reason I'm standing upright today. | You put a ward on my door. I've been trying to think how to thank you without making it strange. Thank you. There. |
| I know this sounds paranoid, and I can't put my finger on it, but something's off about {subject}. | The original, **and as another wording:** There's something off about {subject}. I can't say what. I've tried to talk myself out of it, and it won't go. |
| Um, I really don't feel comfortable judging other people, sorry. | I'd rather not say what I think of anyone. I'd only lie awake worrying I'd been unfair. |
| Sorry, I'm still not comfortable talking about {subject}. | I still don't want to talk about {subject}. I know that looks odd. I still don't. |
| I told you what I had before, sorry, and right now I'm not comfortable sharing the rest. | I told you what I had before. I'm less sure of you now, sorry, and I'm keeping the rest. |
| I'd rather not say—which immediately sounds evasive, doesn't it? Sorry, I'm not trying to be difficult, I'm just... still not saying. | I'd rather not say. Which sounds evasive. It is evasive, I suppose. I'm still not saying. |
| I was at home all last night. Alone, obviously, which means I can't prove it—not that I'm assuming you think I'm lying, just... I was in bed. All night. | The original, **and as another wording:** I was at home all last night. Alone, so I can't prove it. It never crossed my mind to arrange a witness. That's a good sign, isn't it? |
| Look, you're just grasping at straws now, and it's making me really nervous! | You're only guessing now. Unless this is some kind of test? Look, I'm not going to say you're wrong. But I'm not saying you're right, either. |
| Why do you keep firing random role guesses at me like that?! | The original, **and as another wording:** You can't just go down the whole list! Well, you can. I'd rather you didn't. |
| Wait—that was me! I'm the one who told them that! | That was me. I'm the one who told them. I didn't expect to hear it back. |
| Okay, listen, I figured you'd want to hear this. | I went back and forth over telling you this. You'd want to know, wouldn't you? |
| Oh, thank you so much for believing me; you have no idea what a relief that is! | You believe me? Oh. I had a whole speech ready in case you didn't. Thank you. |
| Sorry, stringing awkward coincidences together without real proof just feels unfair. | You could do that to anyone. You could do it to me. I'd rather you had proof. |
| Okay, getting caught out like that definitely looks bad and makes me nervous, even if lying about bed isn't proof someone's evil. | Being caught out like that looks terrible. But saying you were in bed when you weren't doesn't make you evil. It makes you a liar. That came out worse than I meant. |
| Looking at the streets definitely makes your version feel likelier, even if it's still circumstantial. | When I think about who was out where, your version does seem likelier. It isn't proof, though. Is it? |
| Wait, doesn't that point away from your take on {target} and look way worse for {rival}? | Wait. Doesn't that go against what you're saying about {target}? It looks far worse for {rival}, if anything. |
| Wait, doesn't that evidence actually cut against your take on {target}? | Wait. Doesn't that go against what you're saying about {target}? Unless I've got it backwards. I don't think I have. |
| Though {subject} getting seen somewhere else {when} makes it way harder for them to be that killer, right? | But {subject} was seen somewhere else {when}. That makes it harder to believe it was them, doesn't it? |
| Sorry, I'm still way more suspicious that {demon} is the Demon, and {accomplice} is probably evil too. | Sorry, I still think it's likelier that {demon} is the Demon, and {accomplice} is probably evil too. |
| Sorry, I'm still way more suspicious that {demon} is the Demon. | Sorry, I still think it's likelier that {demon} is the Demon. |
| You spared {subject}. I hope—really—you know what you've done. | You spared {subject}. I hope you know what you've done. I mean that. I really do hope you know. |
| I heard {name}'s confession at {place}. They're—they're good. Truly good. | I heard {name}'s confession at {place}. They're good. I'm sure of it, and I'm never sure of anything. |
| Someone confessed to me at {place} in the night, but I can't—I can't remember who. I've tried. | Someone confessed to me at {place} in the night, and I can't remember who. I've tried. I'm still trying. |
| If someone saw me at {place} {when}, maybe—maybe the Confessor called me? Nobody remembers it. I don't. | If someone saw me at {place} {when}, maybe the Confessor called me? Nobody remembers it. I know how convenient that sounds. |
| I can see why you'd think {claim}—really, I do—I'm just afraid of jumping too fast. | I can see why you'd think {claim}. I'm just afraid of being the one who jumped too soon. |
| Honestly, {preferred} worries me a lot more right now. | It's {preferred} I can't stop worrying about. |

The third guess now picks between its two wordings by how many questions he's had that day, which rises on a right guess and a wrong one alike, so it
gives nothing away.

## Isobel (approved)

Settled by Michael on Dec 28, with three notes on her character that are now in her entry in `docs/DIALOGUE_DESIGN.md`.

| Before | Now |
|---|---|
| %s was there as well, harmlessly enough. | %s was there too. I'm sorry to bring them into it. |
| Please remember how dear {subject} is to me—it breaks my heart even to weigh this. | {subject} is dear to me, so I'm the wrong one to ask. But you've asked. |
| Thank you from the bottom of my heart for believing me. | Thank you. I'd nearly stopped hoping anyone would believe me. |
| That doesn't match my quiet rounds, at least. | That doesn't match anywhere I go, thank heaven. |
| I hate to point elsewhere, truly, yet {target} often spends quiet hours over at {loc}. | I don't like to point at anyone, but {target} is often at {loc} when they aren't working. |
| Set beside the rest of your proof, those troubling details around {target} are sorrowfully hard to look past. | On their own, I could have explained those things about {target}. Beside your proof, I can't. |
| When you set all of those accounts together, I can't look past them anymore; I believe you're right. | I kept hoping one of those pieces would come loose. None of them did. I believe you're right. |
| My gift led me softly to {hearth} {when}; I wouldn't lie about something so solemn. | My gift led me to {hearth} {when}. I wouldn't lie about that. Not about the dead. |
| When {subject} finishes work, they often spend quiet hours at {places}. | The original, **and as another wording:** When {subject} finishes work, you'll often find them at {places}. |
| Those pieces are too slender to risk a neighbor's neck upon. | It isn't enough. It's someone's neck, and it isn't enough. |
| Please, I can't condemn anyone on the claim that {claim} with so little. | I can't believe that {claim}. Not on so little. |
| Surely it is gentler—and likelier—that {alternative}. | It seems likelier to me that {alternative}. |
| I cannot condemn a neighbor on thin whispers and uneasy company alone. | I cannot condemn a neighbor on whispers and uneasy company alone. |
| May peace keep us today. How can I help your search? | The original, **and as another wording:** You look tired. Is there something I can tell you? |
| I've been praying for {victim}'s soul since dawn... they were so dear to me, I can scarcely bear it. | The original, **and as another wording:** {victim} was my friend. I keep thinking of things I'll never get to tell them. |
| I'm not trying to stir up strife, truly! Please don't ask me to recant what I know: | The original, **and as another wording:** I wish I could take it back. I can't. It's what I know: |
| I was safe at home all last night, truly—I wouldn't set foot out in such dread. | The original, **and as another wording:** I was at home all last night. I wouldn't go out in the dark now for anything. |
| I don't know if this will help your investigation, but {subject} used to spend quiet hours at {places}. | The original, **and as another wording:** I don't know if it helps now, but {subject} was often at {places}. |
| I hate to breathe a word against anyone, and I can't put my finger on it, but something's off about {subject}. | The original, **and as another wording:** Something about {subject} isn't right, and I couldn't tell you what. I hope I'm not being unfair to them. |
| Seeing {executed} led to the rope broke something in me last night. Please let today bring clearer truth. | I keep seeing {executed} on the gallows, the light gone from their eyes. I pray we made the right choice. |
| I did see %s at %s %s, though I'd hate for a simple sighting to bring them any trouble. | I did see %s at %s %s. I must imagine they had good reason to be there. |
| Please don't press me so hard, my heart can scarcely take it! | I'm only doing my best to help. Please don't press me so. |
| I'm sorry, truly—I'd much rather keep my gift to myself, if you can forgive me that. | I know you need an answer from me, but I'd rather keep my gift to myself. Let me have that, for now. |
| Please stop—you're grasping at straws, and it's frightening me how hard you're pressing. | Please stop guessing. All you're accomplishing is to make me nervous. |
| Walking the lamp route through town to keep the dark at bay. | Walking the lamp route through town. I go a little faster between the lamps now. |
| I heard {name}'s confession at {place}. Their heart is pure, I promise you. | I heard {name}'s confession at {place}. Their heart is pure. I promise you, they are good. |
| I care for {subject} so much, and it breaks my heart, but I have my doubts about them. | {subject} is my friend, yet I have my doubts about them. I hate hearing myself say it. |
| Thank you so much for saying that—it truly eases my heart to hear it. | It eases my heart to hear that. Thank you. |
| Turning to the other question, gently: | Oh, and there was something else you'd asked... |
| {target} had close ties around that cottage as well, if you're asking gently. | Well... {target} knew people around that cottage too. |
| Please hear me gently, everyone. I am the {role}. | Everyone? I'd like to share something. I'm the {role}. |
| You've been gentle with me from the start, so I'll be brave and tell you early: I'm the {role}. | I hadn't meant to tell anyone just yet, but I believe I can trust you. I'm the {role}. |
| My gift doesn't tell me secrets about anyone, truly—it only does its quiet work. | My gift doesn't tell me secrets about anyone—it only does its quiet work. |
| All right. You asked gently, so I'll tell you why {target} frightens me. | All right. I'll tell you the truth of why {target} worries me. |
| Please forgive me for speaking on fear alone, yet something about {target} frightens me. | I wish I had a proper reason, but I don't. All I can say is that {target} makes me uneasy. |
| I'm afraid I had already come to that same heavy thought about {target}. | Yes. I confess I've been worrying about {target} myself. |
| I'm glad to say I had already come to that same gentler thought about {target}. | Oh, good. I thought so too about {target}. |
| That troubles me a little more about {target}, forgive me, though my heart isn't ready to call it certain. | What you've said about {target} troubles me, though I can't bring myself to call it certain. |
| It moves me a little, but I'm still a long way from voting against {target}. | That does worry me a little. I'd need a good deal more before I'd condemn {target} to the gallows. |
| That only follows if we first assume the extra choices you picked are true. | That holds if what you assume is true. But you're asking me to take those guesses on faith. |
| Those reports clash so badly that I'm still praying for clarity on which one to doubt. | They can't both be right. I don't know whom to believe and whom to doubt. |
| Where {subject} was seen fits a {role}'s quiet work, though it cannot prove it outright. | Where {subject} was seen fits a {role}'s work. I wish it settled whether or not that work is theirs. |
| I told you that in confidence, and you shared it with everyone. It hurt. | I told you that in confidence, and you shared it with everyone. I thought I could trust you. |
| You voted to hang me. I'm trying, truly, but it's hard to set aside. | You voted to hang me. I try to be forgiving, but how can I set that aside? |
| You pressed me before the whole town with no cause. People will remember that. | I swear I've done nothing wrong. Now everyone looks at me as if I had because of you. |
| You keep guessing at my gift. Please stop; I don't like being guessed at. | More guessing games? It worries me that this is how you choose to spend your time with the town in such peril. |
| What you did earlier hurt deeply, forgive me for saying so... tell me plainly why you've come. | Oh. I thought you'd have the decency to leave me be awhile. Please ask your questions and go. |
| {source}'s reading only said it was one of many of us. Please believe it isn't me, and look gently among the others. | It wasn't me. Please, there were others in {source}'s reading. |

**"Truly" and "forgive me":** Michael asked for half of the 30 suggested trims (Dec 29). These 15 went in; the pleas and prayers kept theirs.

| Before | Now |
|---|---|
| I don't want to argue with you, truly, but I can't in good conscience say otherwise: | I don't want to argue with you, but I can't in good conscience say otherwise: |
| I can only give you the same answer, truly: | I can only give you the same answer: |
| I will share it, {asker}, truly, but when I'm ready, not like this. | I will share it, {asker}, but when I'm ready, not like this. |
| It frightens me to breathe it aloud, truly, but I fear {subject} is what we're hunting. | It frightens me to breathe it aloud, but I fear {subject} is what we're hunting. |
| I hate to accuse a neighbor, truly, but if {source} said that, then {source} is lying! | I hate to accuse a neighbor, but if {source} said that, then {source} is lying! |
| I hear your apology, truly, though the hurt isn't so easily undone. | I hear your apology, though the hurt isn't so easily undone. |
| I daren't say more yet, truly—give me a day or two, and watch {subject} carefully. | I daren't say more yet. Give me a day or two, and watch {subject} carefully. |
| I'm sorry, truly—my gift hasn't shown me anything yet. | I'm sorry. My gift hasn't shown me anything yet. |
| I shared what I had before, truly, but I'm too uneasy now to share the rest. | I shared what I had before, but I'm too uneasy now to share the rest. |
| I'm sorry, I truly couldn't tell you who the {role} is. | I'm sorry, I couldn't tell you who the {role} is. |
| I hate repeating secrets, truly, yet you ought to know {subject} {secret}—that's why they step out at night. | I hate repeating secrets, but you ought to know {subject} {secret}. That's why they step out at night. |
| It pains me to say this aloud, truly, yet I fear {target}. {reason}. | It pains me to say this aloud, yet I fear {target}. {reason}. |
| I wish I had clearer proof to offer you, forgive me, yet I truly don't trust {target}. | I wish I had clearer proof to offer you, but I don't trust {target}. |
| Finding someone out when they said they were home is troubling, forgive me, yet people hide harmless secrets too; it doesn't prove evil. | Finding someone out when they said they were home is troubling, yet people hide harmless secrets too; it doesn't prove evil. |
| I'm sorry, truly, but I fear {source} may not be reliable here. | I'm sorry, but I fear {source} may not be reliable here. |

## Odette (approved)

Settled by Michael on Dec 29. He kept both "Color me mildly moved" lines and the "exact same dossier" line as they were.

| Before | Now |
|---|---|
| You're grasping at straws, Demonologist, and it is becoming rather tedious. | If you're going to guess blindly, you could at least pick something with more flair. |
| I dislike agreeing with town paranoia—I can't put my finger on it, but something's off about {subject}. | There's something weird about {subject}. I'd chalk it up to paranoia, but I'd look awfully foolish if it turns out to be them. |
| {victim} was one of the exceedingly few people here I actually cared for. Do make yourself useful and catch what killed them. | {victim} was one of the few people here I cared for. Nothing clever for me to say. Let's just find who did this. |
| It appears your protective streak actually works. Color me genuinely grateful; ask what you like. | I hate to play the helpless damsel, but you kept me alive and for that I'm grateful. Ask what you like. |
| My nocturnal schedule is not open for public subscription. | If it were anything worth telling, I'd gladly regale you. It wasn't, so my whereabouts will remain a very boring mystery. |
| If you're combing {loc}, do try {target}; they practically live there off the clock. | If you're combing {loc}, do try {target}. They practically live there when they aren't working. |
| I couldn't tell you who the {role} is; people rarely send me their credentials. | The original, **and as another wording:** I couldn't tell you who the {role} is. People so rarely consult me before being interesting. |
| Your theory hangs together well enough to shift my view of {target}, even if I haven't auditioned every rival suspect. | The original, **and as another wording:** Much as I'd like to show off and poke holes in your theory, it holds together. I see {target} differently now, though I wouldn't swear it's the only answer. |
| That conclusion works wonderfully, provided I grant three convenient assumptions you haven't proved. | That conclusion works wonderfully, provided I grant every convenient assumption you haven't proved. |
| {target}, you've claimed the {role} since {when}, and we've heard nothing of what it showed you. Riveting. | {target}, you've claimed the {role} since {when}, and we've heard nothing of what it showed you. I assume you're saving it for an occasion. |
| If you want the thrilling truth: | The plain version, since you insist: |
| I was guarding {target}'s door {when}, glamorous as drafts on a doorstep are. | I was guarding {target}'s door {when}. And their life too, I suppose. |
| I was out tending the street lamps {when}, glamorous or not, and that hasn't changed. | I was out tending the street lamps {when}. The lamps haven't complained, and my answer hasn't changed. |
| The death was on {block}, darling. I was nowhere near it. | The death was on {block}. I was nowhere near it. I trust you can understand the relevance of those facts. |
| A possible story, darling, among several. {target} remains uncleared. | A possible story, among several. {target} remains uncleared. |
| You're joking, right? | Quaint theory, but wrong. |
| Since humans can't keep their own secrets: {subject} {secret}. That's why they wander at night. | Since nobody here can keep a secret, myself included: {subject} {secret}. That's why they wander at night. |

## Kiran (approved)

Settled by Michael on Dec 29. He kept three as they were: the pocket-lint line, "There's still a live read" when it names an accomplice, and "heavy
lifting". His favorites are the two about being clever or only busy, and counting the spoons.

| Before | Now |
|---|---|
| Afternoon's young, or getting old. What's your angle today? | There you are. I was beginning to think I wasn't a suspect. |
| If you're fishing for freebies after how we've gone on, keep expectations low. | After how we've gone on, you'll forgive me if I'm a little less charming than usual. |
| {victim} was one of the good ones in my book... funny how fast the table empties. Ask what you need to nail the killer. | The original, **and as another wording:** {victim} could always tell when I was joking. There aren't many who can. Ask me whatever you need. |
| Losing {victim} overnight raises the stakes considerably. Tell me you're holding better cards this morning. | Poor {victim}. I had a quip ready for you this morning. It can wait. What do you need? |
| {executed}'s off the board after last night's vote. Question is whether the house still holds the Demon. | Well, we've hanged {executed}. Now we find out whether we're clever or only busy. |
| Seems your warding beat the house odds last night. I owe you one, Demonologist; ask away. | Seems I'm alive because of you. I owe you one, but I have a terrible habit of forgetting debts, so do ask now. |
| Call me cynical—I can't put my finger on it, but something's off about {subject}. | Call me cynical, but I'd count the spoons after {subject} came to dinner. |
| I'm not placing a wager yet, but I have my doubts about {subject}. | I'm not sure of {subject}. Lovely manners, I'll grant you. But so have I, and look how far you trust me. |
| Tempting as gossip is, I'll keep my commentary to myself this round. | Well, if there's one thing I have a wealth of, it's opinions. But I'm feeling a bit miserly today, so you'll have to go without. |
| {subject} and I aren't on each other's holiday lists, but I wouldn't bet on them as a killer. | I'd sooner eat off the floor than share a table with {subject}, but I wouldn't take them for a killer. |
| {subject} and I aren't on each other's holiday lists, so do price that in. | {subject} and I can't abide each other, so do price that in. |
| {other} and I aren't on each other's holiday lists. | {other} and I? We're civil. It takes effort on both sides. |
| Come now, you're grasping at straws—it's beneath your talents, and trying my patience. | Is this how you court everyone, or am I special? Either way, my lips are staying sealed. |
| Why do you keep reading the role sheet at me? It's terribly unsubtle. | Do go on. I'm curious whether you'll run out of gifts before I run out of patience. |
| You know, I laughed off {argument} earlier, but the math is starting to amuse me less. | You know, I laughed at {argument} earlier. I'm finding it less humorous by the minute. |
| I've shown you my role card; what it's actually turned up stays up my sleeve for now. | You know what I am. What I've learned is another matter, and I'm keeping it up my sleeve for now. |
| I've shown you my role card; what it's actually turned up stays up my sleeve for now. | You know what I am. What I've learned is another matter, and I'm keeping it up my sleeve for now. |
| Half the parish trades through {places} in a week. Turning up {item} is slender collateral for a murder charge. | Half the parish passes through {places} in a week. If {item} is all it takes to hang a man, you'll need more rope. |
| If your audit runs through {loc}, look to {target}; they spend plenty of spare coin and hours there. | If {loc} interests you, so should {target}. They spend a good many of their free hours there. |
| {target} keeps shop hours at {loc}, which squares neatly with your trace. | {target} works at {loc}. I mention it only in passing, of course. |
| Counted alongside your harder receipts, the awkward company around {target} gets expensive to ignore. | On its own, I'd have called it poor taste in company. Beside the rest of your proof, {target} is getting hard to defend. |
| Thin guilt-by-association is counterfeit coin; bring firmer receipts. | If keeping the wrong company were a crime, I'd have hanged years ago. Bring me something firmer. |
| No hard receipts yet, friends, though if I were reading tells? {target} has one. | I'm not big on feelings, but I've got one about {target} and it's not a good one. Call it a hunch. |
| A quick refresher on the public ledger: {recap}. | Let me remind everyone, since I'm told I've an agreeable voice: {recap}. |
| {subject}'s out of the game now, rest them. | {subject}'s out of the game now, rest them. That one hit me harder than I'd like to admit. |
| Might be a dead card, but {subject} used to spend off hours at {places}. | They can't mind my saying so now. {subject} used to spend off hours at {places}. |
| Every card on the felt backs your call; I'd put my whole stack on it. | The original, **and as another wording:** I was rather looking forward to disagreeing with you. I can't. You're right. |
| Clever parlay, only it depends on extra side-bets you haven't proved yet. | Everything you've explained adds up nicely. But the parts that you haven't explained throw off the math. |
| I didn't try pricing every side-card in that spread at once. | You gave me rather a lot at once. I'll confess I didn't follow all of it. |
| Worth noting {subject} was clocked elsewhere {when}, which cuts against them making that hit. | {subject} was seen elsewhere {when}, which is awkward for anyone who'd like them to be the killer. |
| {subject}'s footwork matches a {role}'s rounds neatly enough, though it's corroboration, not proof. | Where {subject} went would suit a {role} nicely. It would suit a careful liar nicely, too. |
| The street coverage leans the odds your way: strong persuasion, not a cold lock. | Who was out, and where, does favor your side of it. I'm leaning your way, but I'm still shy of falling over. |
| There's still a live read where {demon} is the Demon; even so, the smart money shifts my view on {target}. | I can still picture {demon} as the Demon. Even so, you've changed how I see {target}. |
| Flattered by the defense, though that card's a bit thin to clear the table. | I appreciate the defense, but I'm not sure that argument is doing me any favors. |

## Finnegan (with Michael)

**Does he read as AI? Yes, for much the same reason as Kiran.** Nearly 200 of his 508 lines reach for the theatre: stage, curtain, act, cast,
villain of the piece. More than half have an exclamation mark. His entry in the voice bible has him as a storyteller, not an actor, and says he
drops the performance after a tragedy; his grief lines didn't. The changes move him from the stage to the tavern, telling tales, and let him go quiet
when someone's dead. "Not a single dragon slain before breakfast" is the voice to aim for, and it stays.

| # | Before | After |
|---|---|---|
| F1 | Ah, our investigator enters stage left! What's the inquiry? | Ah, sit, sit! You look like someone who's been listening to dull people all day. |
| F2 | Well met! Gathering threads for the next act? | Well met! Ask me anything you like, and I'll try to keep it under an hour. |
| F3 | Back for an encore, are we? Keep it brisk, then. | You'll get the short version today, my friend. I save the long ones for people I like. |
| F4 | No curtain call for poor {victim}... a dear friend gone in the dark. Help me see this fiend unmasked. | I had a story saved up for {victim}. I'd been looking forward to telling it. Ask me what you came to ask. |
| F5 | A grim dawn after losing {victim}. Even my spirits are hard-pressed to find a light note this morning. | {victim}'s dead. I've a story for most mornings, but not for this one. |
| F6 | Watching {executed} take that final drop... a heavy chapter for this town. Where does our inquiry turn? | We hanged {executed}. I've told a great many stories with a hanging in them. It's another thing when you knew them. |
| F7 | Ah. After the turn you played on me earlier, forgive me if the applause is muted. What now? | Ah. I've been working on the story of what you did to me earlier. You don't come out of it well. What now? |
| F8 | Still drawing breath thanks to good warding! You've earned a front-row seat to anything I can help with. | I'm alive, and it's your doing! I'll be telling that one until they bury me. Ask me anything, my friend. |
| F9 | Call it a storyteller's instinct—I can't put my finger on it, but something's off about {subject}. | Every story has someone in it you oughtn't to trust, and I keep glancing at {subject}. Don't ask me why. |
| F10 | Between us, my friend, I have my doubts about {subject}. | Between us, my friend, I'd believe about half of what {subject} tells me. And I'm generous. |
| F11 | Ah, a gentleman never reviews the rest of the cast unprompted! | Me, with nothing to say about my neighbors? Mark the day, my friend. It won't come again. |
| F12 | Where I wander after curtain-call is my own affair, my friend. | Where I go at night makes a wonderful story, and you're not getting it. |
| F13 | A gentleman's nocturnal itinerary is hardly public property. | Ask me about the goose and the bishop, my friend. Don't ask me about my nights. |
| F14 | Some chapters are not yet ready for publication, my friend. | Even I know when to stop talking, my friend. It's happened twice. |
| F15 | My friend, you're grasping at straws—it quite spoils the suspense, and my patience! | I knew a fellow who guessed at the end of every story. Nobody told him a second one. Leave it be, my friend. |
| F16 | Why do you keep shouting titles from the script at me? | You do know the town's full of people who'd enjoy this game more than I am? |
| F17 | Half our cast parades through {places} every week! Producing {item} is a prop, my friend, not a confession! | Half the town's in and out of {places} every week, my friend! Finding {item} tells you that somebody lives here. |
| F18 | Ah, a clue from someone else's wardrobe entirely! | That's out of somebody else's story, my friend, not mine! |
| F19 | You stitch stray stage-props from half the village into a noose! Any shadow abroad that night could have tracked them in or planted them as a frame-up! | You've picked up every scrap in the village and told a story with me in it! Anyone abroad that night could have tracked them in, or left them there to frame me. |
| F20 | Paired with your main act, those shadowy dealings around {target} are devilishly hard to wave aside! | On its own it was only gossip, and I should know! But beside the rest of your proof, I can't wave {target}'s dealings away. |
| F21 | Atmosphere and side-glances make lively theater, my friend, not a real case. | I've built whole stories out of less, my friend. That's how I know it isn't proof. |
| F22 | Recall the clues already on our stage: {recap}. | Let me tell it from the start, friends: {recap}. |
| F23 | {subject} has taken their final bow, alas. | {subject}'s gone. I keep telling stories about them. It helps, a little. |
| F24 | ...Alas, my grand scoop evaporated into tavern grumbling over the price of bread! | ...And that's all there was to it. The price of bread. I've told better ones, I know. |
| F25 | Every thread ties off cleanly! A watertight third act; I'm wholly convinced. | I kept waiting for the hole in it, and there isn't one! I'm convinced, my friend. |
| F26 | Your telling fits the facts on stage and changes how I see {target}, even if a rival twist could still lurk in the wings. | That's a better story than the one I'd been telling myself about {target}! I'll not swear it's the only one. |
| F27 | The finale only lands if we grant the extra leaps you've written in! | It's a grand ending, but you've skipped the part where you prove it! |
| F28 | A labyrinthine plot! Halfway through the turns you lost me, though perhaps a sharper eye sees it. | I've lost people halfway through a story before. It's never happened to me until now! I won't say you're wrong, mind. |
| F29 | Far from pinning {target}, those clues swing the spotlight straight toward {rival}! | Those clues don't pin {target} at all! If they point at anyone, it's {rival}. |
| F30 | Far from clearing {target}, those clues swing the spotlight straight toward {rival}! | Those clues don't clear {target} at all! If they do anything, they point at {rival}. |
| F31 | Mind you, {subject}'s cameo elsewhere {when} argues strongly against them striking the blow! | But {subject} was seen elsewhere {when}! Unless they can be in two places at once, that's hard to get around. |
| F32 | {subject}'s wanderings suit a {role}'s part nicely, though costume alone isn't proof! | {subject}'s wanderings would suit a {role} nicely! Mind you, I could tell that story about most of us. |
| F33 | The footfalls tilt the story neatly toward your telling, persuasive if not final proof! | Who was out, and where, does favor your telling! I wouldn't call it proof, but it's a good deal more than a story. |
| F34 | I caught that monologue at the meeting! My review stands unchanged. | I heard it at the meeting! You told it well, and I still think what I thought. |
| F35 | We've walked through this very script already, and my verdict stands. | You've told me that one already, my friend. I of all people can't complain, but my answer hasn't changed. |

## About everyone

- **Night Watch and Wakeman lines are left out of this pass.** The two roles are becoming one, so those lines are done with Quill's change. Odette's "thrilling as damp cobblestones are" waits for it.
- **Three lines are nearly the same in all fifteen voices:** "something's off about {subject}", "I have my doubts about {subject}" and "grasping at straws". The last was forced: a test required the phrase from every voice. It no longer does. Each voice gets its own as it comes up.
- **At least 35 spoken lines have only the shared wording,** the same from everyone, such as the answers to "This case" and passing on what someone said before they died. They need new lines for all fifteen, as a batch at the end.
