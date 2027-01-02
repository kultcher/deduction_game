# Changelog

What changed in the game, day by day, newest first. Kept by Claude-Vicar for Michael from main's
merges and the handoff entries. Each bullet gives the change in game terms, the numbers where
there are any, a few words on why, and the PR. "Decided, not yet built" lists the day's design
decisions that haven't reached main.

Dates are Michael's (US Eastern). The log starts on Dec 6, 2026. For earlier work, see
`BACKLOG_COMPLETED.md` and `docs/handoff/`.

## Jan 2, 2027

### The new Dowser (Quill, with Verger, Herald and Lantern)
- **The Diviner takes the Dowser's name and its place on the default script, and the old Dowser is gone** (Michael). It learns whether a Minion is in the crowd, with no count, so a "no" leaves everyone there as likely to be the Demon. On a quiet first day it's only pushed to speak up after a "yes". Evil's bluff
  sounds more like a real one. Golden re-baselined. #1771, #1823
- **It's a good deal harder on the town.** In 40 matched ten-person towns with the gift always dealt and nobody leading, good won 24, down from 32, and 36 good people were hanged, up from 21.

### Evil's behaviour (Beadle)
- **Evil minds what a Town Hall record rules out** (Michael; playtest 79944). If a record and somebody's claim rule out the gift it planned to bluff, it usually picks another when the town trusts that person, and seldom when the town suspects them. Its made-up readings never name a gift ruled out that way. In 40
  matched games no winner changed, and a record spoiled a bluff twice. #1816
- **When evil eases off its main target, it turns only on somebody the town would believe,** or keeps quiet (Michael; playtest 79944). #1816
- **With "Good townsfolk may lie" off, evil never claims one gift in private and another in public** (Michael). #1816

### The Medium (Quill)
From playtest 11604 (Michael). Golden re-baselined, for words only. #1826
- **It says which night or part of the day the dead person's reading was from.**
- **It no longer "learns" what the town has already heard.**

### Speed and tests (Argon, Lantern, Verger)
- **Judging with good lies on is quicker,** with nothing changed in the game. #1817
- **A check on the judge's memory counted a silent Sexton twice,** and no longer does. Nothing was ever judged wrongly. #1822
- **Balance sweeps can play with "Good townsfolk may lie" on,** for the comparison Michael asked for. #1818

## Jan 1, 2027

### Gifts (Quill, Lantern, Beadle, Herald)
- **The Medium can learn a dead person's gift, or a Burden they never told** (Michael), once there's nothing better to learn. From a good Medium whose gift worked, it shows that anyone living who claims the same one lied. Evil's bluff can say such things too. Golden
  re-baselined. #1737
- **Passing on the dead's word no longer makes people forget the Medium claim** (playtest 54238). Isobel had suspected Nisha for being out on a night the gift takes them out. The same sighting now moves Isobel from 31% to 35%, where it went from 32% to 54%.
  Golden re-baselined. #1767

### The protective gifts (Verger)
- **A Warden leans towards gifts with more to learn** (Michael). A first-night gift with nothing left draws it about an eighth as much. #1773
- **Evil's Warden never claims to have saved one of evil's frames** (Michael). It used to on 38% of the nights it could claim a save. It names a teammate the town suspects 1 time in 4, and otherwise the good person the town has talked against least. #1773
- **The Demon fakes a quiet night less often** (Michael), since it won't fake one for a save evil wouldn't claim. #1773
- **Evil's Veteran can claim an attack that a Warden stopped** (Michael), 2 times in 5, unless a Warden the town trusts more has claimed. It comes up in about 1 game in 20 with both. #1772
- **Evil's Martyr makes no offer once it knows it was seen out at night** (Michael), as a real one has no reason to be. A careless one may still offer. #1774

- **A clever Sexton waits for a night that matters** (Michael): somebody it suspects may hang tomorrow, with a Scion or Revenant possible, or somebody it trusts reads tonight, with a Poisoner possible. It rings in 63% of games, where a dull one does in 78%, and more of its rings land on a night
  like that. Evil's fake toll now explains a walk or covers a poisoned reading. Golden re-baselined. #1781

### When people reveal their gifts (Beadle)
Michael's role table, built. Golden re-baselined. #1751
- **Each gift has its own usual day for coming out,** where nearly all used one of two timings. It's about a day sooner in a seven-person town. With nobody playing, a ten-person town has about 2.3 public claims on Day 1, down from 3.3.
- **Gifts that wait for something** (Coroner, Sexton, Chronicler, Gravedigger, Medium, Magistrate and Psychologist) aren't volunteered before they have something to tell. The Warden, Martyr and Veteran hide as long as they can. Pressure wears all that away.
- **A key reading hurries a gift out,** such as a Seer's "yes". A quiet first meeting pushes people harder to speak up, though not those whose gift can't have read yet.
- **People need to tell somebody in private,** more each day their gift stays hidden. Telling you counts. Someone with a gift the Demon wants may ask you for secrecy first.
- **The Demon goes for a claimed Coroner** before the person that Coroner chose, if they've read nothing yet.
- **Evil keeps to all of this** with the gift it's bluffing.

### Evil's behaviour (Verger, Beadle)
- **Evil's Psychologist bluff sounds more like a real one** (Michael). It gives up a teammate who's bound for the gallows 3 times in 4, and otherwise names its frame, says nothing was false, or names two good people. Golden re-baselined. #1747
- **Evil weighs a Rumormonger's word before it claims a different Burden** (playtest 54238). A sharp one minds, and a dull one can still blunder. #1769
- **Evil no longer acts on what only you were told** (Michael), in three places. #1769

### What people say (Herald, Beadle, Verger)
- **Shown a Lookout by itself, people say what they make of who was out** (Michael; playtest 54238): whether it clashes with the gift that person claims, fits it, or they've claimed nothing. They used to talk about "your case" when you hadn't made one. If everyone seen fits, one line covers them all. #1778, #1798
- **Nobody vouches for someone with what the whole town already knew** (playtest 54238). #1769
- **Nobody trusts someone for staying in on a night no Demon could have been out** (Michael; playtest 79944). Odette gave that as a reason to trust Greta, who was the Demon. #1796
- **A Confessor that forgets who came sees nobody else that night** (Michael; playtest 79944). It had seen somebody on 13 of 21 such nights. #1794
- **From playtest 79944** (Michael):
  - a case that someone is good is answered about them, and not about somebody else; #1793
  - a Registrar giving several readings names its three roles once; #1793
  - people own to a friendship before they say they fear or doubt a friend; #1792
  - nobody keeps a promise to you and then sets a new condition. #1792

### What you see (Herald)
- **The meeting's dialogue window matches the daytime one** (Michael), and several reports in one answer are set apart. #1780
- **From playtest 79944** (Michael): a Surveyor's reading says who lives on the block, the meeting's silence has a window of its own, and your good or evil mark colours a townsperson's border instead of the whole panel. #1791

### Voting (Beadle)
Michael approved both. Golden re-baselined. #1802, #1810
- **Tactical voting:** once a vote has enough, someone who'd much rather hang a person not yet nominated takes their hand down. If it's still short, they vote yes, to put somebody on the block. A sharp person does it over a small difference in suspicion. It never saves the nominee. In 21 ten-person bot games,
  hands came down at 8 of 196 votes.
- **Evil's votes no longer give it away for a doomed Minion** (playtest 79944). It asks how odd a no would look and whether they'll hang anyway, and your own cases count in that. In the same 21 games, evil stood nearly alone for a Minion who hanged anyway 11 times before, and never now. It still always tries to
  save the Demon when no Scion could take over.

### Your cases (Lantern)
Golden re-baselined. #1784, #1795
- **A badge strengthens only what tells against the accused** (Michael), and no longer what speaks for them.
- **A case's own overlapping clues never count against it** (Michael). Against whoever it accuses, putting clues together never does less than nothing. In one test town, a good case had taken a listener from 22% to 7% on someone evil.

### More on gifts (Beadle, Verger, Herald)
- **A kept Burden fact or rumour comes out in time** (Michael): about Day 3, or as soon as it would contradict or support something the town has heard. About 2 in 3 Gainsayers keep their Burden fact back, up from 1 in 3. Evil bluffing either does the same. Golden re-baselined. #1788
- **A Veteran who survives an attack always tells the town at the next meeting** (Michael). #1789
- **An excuse has to fit the night** (Michael; playtest 79944). A Medium no longer blames its gift for being out on the first night, when nobody was dead yet. #1790
- **The Changeling skips a face that wouldn't look odd out at night,** and rarely wears the Demon's (Michael): 1 game in 20 where the Demon claims a gift that walks, or a Vindictus's dark night when it has claimed one in public. #1813
- **Burning a Revenant's totem makes that day's hanging safe** (Michael). The message now says "The Revenant will hide another." #1804, #1799
- **Shown a Lookout that saw nobody go out,** people weigh it against what's claimed on that block (Michael). Greta has her own words for fearing a friend. #1805

### Good townsfolk lying (Lantern, Verger, Beadle)
Behind the hidden switch, so nothing changes for players yet.
- **The town allows that a false claim may be a good person's lie** (Michael), which it takes evil to tell 4 times as often. For the Clerk, Rumormonger and Surveyor it's 10 times. #1800
- **Two more gifts to hide behind** (Michael): the Magistrate, who only says that people they trust "shared an alignment", and the Psychologist, who only says that nothing they heard was false. #1808, #1814
- **Someone told one gift in private and another in public suspects the speaker more** (Michael): from 33% to 38% if it looks like hiding, and to about 67% otherwise. The line they say is still to come. #1815

### Speed and tests (Argon, Bailiff)
- **Towns with a Lamplighter are judged a little faster,** with nothing changed in the game. A slow Maniac town took about 7% less time, and ordinary ones about the same. #1803
- **Test runs are shorter** (Michael): three suites at once, a lighter run after a merge, and only the tests that could be affected for a change to screens or art. #1797, #1812

### Tests and playtests (Lantern, Assessor)
- **Playtest 79944 is reviewed.** Good hanged all three evil people in a row, and each hanging came down to one card. Evil gave away two of them by claiming a gift that a Town Hall record had ruled out. #1787
- **Two tests of how cases land were at fault,** not the game: one measured a repeated case against the wrong thing, and one built a case the player couldn't make. #1775, #1776

### Decided, not yet built
- **Good townsfolk lying, the next part** (Michael): a confident Veteran who baits the Demon in about 1 game in 3. The Monitor is left out as a gift to hide behind. Beadle and Lantern.
- **Told two different gifts, people say so** at the meeting, unless they trust the speaker (Michael; playtest 79944). Beadle and Herald.
- **A fake Warden seldom says it lost the person it guarded:** 1 time in 30, on a night somebody is killed (Michael). Verger.
- **A broken Night Watch sometimes says it met its own face** when no Changeling walked (Michael). Quill. #1785
- **The Conspiracist gets a real version** for Michael to review before it merges (Michael): two in a ten-person town, who only see a plot against someone they already suspected, and never give away something told in private. Lantern.
- **The Scion, the Demon and the Maniac stay as they are** (Michael), now that each has its role page.
- **Peer pressure is left out of voting** (Michael), which is finished apart from the voices for its new lines.
- **No new features for the time being** (Michael): good townsfolk lying and the current fixes come first.

## Dec 31, 2026

### What people say (Herald, Lantern, Beadle)
- **Two clues that clash are said to clash** (Michael; playtest 57096). Isobel was moved by two readings that contradict each other, and said "I might have doubted one, but not the two together". Each voice now has a line such as "I can't make the two agree, and I've
  tried." #1714
- **A faint reason isn't given as the real one** (Michael; playtest 80217). If the best clue someone can name did less than a fifth of their suspicion, they usually start with "the reports considered together point toward them". Golden re-baselined; no vote or
  hanging changes. #1719
- **Someone who brings up seeing a person who has since been hanged says so first** (Michael; playtest 90566), so that it doesn't sound like a defence: "Greta is hanged, but I left something out." #1731, #1735
- **Howell's view of someone "shifts",** where it used to be "tempered" even as suspicion rose (Michael; playtest 97629). #1731

### Gossip (Beadle)
- **Nobody comes to you with gossip you've already heard,** from anyone (Michael).
- **The "price of bread" is gone.** If the news goes stale after it's offered, they tell you something small and true instead: where they saw somebody by day, what somebody is like, or where somebody spends their time. #1750

### Evil's behaviour (Beadle)
- **A bluffing Monitor backs a teammate's agreed bluff before it's claimed,** once the two have talked (Michael; playtest 97629). In 34 matched games with such a pair, that teammate was hanged in 6, down from 13, and the Demon was caught in 6, down from 11. The pair comes up
  in about 1 town in 10 on Michael's New Sinners script, and never on the default one. #1728

### Why you lost (Quill)
- **It gives a reason under each card that pointed away from someone,** where there's a clear one (Michael): "A Minion was hanged that day, so the Vindictus couldn't be seen that night, and this says they were." #1741
- **"This card"** when there's only one (Michael). #1726

### Art and tests (Limner and others)
- **The game has an icon:** the Demon's mask on the setting sun (Michael). The version without the art keeps a plain one. Not yet seen on Windows. #1732
- **The full test run's four groups are evened out,** after one hit its time limit. No test was dropped. #1734

### Your cases (Quill, Lantern, Herald)
From playtest 54238.
- **Two joined cards are both in your case if either is,** whichever way the string was drawn (Michael). Before, a card could be left out with nothing on screen to say so. A card joined to "they lied" always backs that up. Cases already filed keep their grade. #1765
- **Your Lookout can contradict a sighting** of someone who lives on that block, if you didn't see them leave (Michael). It records what you mean, and doesn't change how the case lands. #1765
- **A card your case doesn't use looks set aside,** and says so when you hover over it (Michael). #1765
- **A filed case can't be deleted, only hidden** (Michael), since someone passing it on needs its evidence. #1762
- **A townsperson's nomination is judged on everything they cited** (Michael), even a card you've never heard of. It's rare: 1 nomination in 13 over four bot games. #1768

### Gifts (Quill)
- **The Storyteller chooses a Psychologist's pair** (Michael). Beside the false statement goes a true one the town can check. Leaning evil, it's one that nobody can back up, from someone about as suspected. Golden re-baselined. #1730
- **A Psychologist who heard only one statement gets no reading** (Michael), and evil's bluff follows suit. Before, silence on that one statement gave it away as false. #1730

### Evil's Martyr (Verger)
- **Evil only bluffs the Martyr when it's one of its own bluffs, and it chooses its moment** (Michael). One that thinks offers for evil's frames, or for anyone else after a close vote, and usually holds off while a claimed Gravedigger lives. In 43 games where a Minion had the bluff, it
  offered in 7. The town mostly didn't believe it, and suspected the bluffer more each time. #1763

### What people say (Herald)
- **Kiran and Finnegan have new wording,** 47 lines in all (Michael). Golden re-baselined for one line. #1745
- **Someone moved by your case who still won't hang the person says so** in their short answer (playtest 54238). Evil is then held to it, so what it says later, and sometimes its vote, can change. #1757
- **A Town Hall record or your Lookout can be named as the reason** someone changed their mind (Michael; playtest 54238). Odette had named the wrong clue twice. #1760

### Art, speed and playtests (Limner, Argon, Assessor)
- **Torn portraits tear in bends,** and the torn paper follows them (Michael). The Demon's tears start slowly, come faster, and land in a scattered order. A kill takes about 7.7 seconds and can be skipped. #1766
- **Two speed changes,** with nothing in the game different. Playtest 97629 replays in about 4% less time with the first and 3% with the second, each measured alone. #1740, #1758
- **Playtest 54238 is reviewed.** Good won on Day 4. Without Michael's Day 3 case the town hangs its own Medium, and one Town Hall record did nearly all the work. #1756, #1761

### Decided, not yet built
- **The Diviner replaces the Dowser** and takes its name, on the default script too (Michael). It learns whether a Minion is in the crowd, with no count. The old Dowser is deleted, and evil's bluff will sound more like a real one. Quill, with Verger. #1748, #1749 *(Built Jan 2, #1771.)*
- **Evil's Psychologist bluff** usually gives up a teammate who's bound for the gallows (Michael). Verger. #1727, #1746 *(Built Jan 1, #1747.)*
- **The protective gifts** (Michael), built by Verger, Beadle's new helper. Evil's Martyr is above, and the Warden and evil's Veteran are under Jan 1. Still to come:
  - **Warden:** it owns up when the person it guarded dies. #1729
  - **Sexton:** it saves the bell for when it matters, and can confide in one person while it holds. #1739 *(The first half was built Jan 1, #1781.)*
  - **Veteran:** surviving an attack always brings it out. #1742, #1743 *(Built Jan 1, #1789.)*
- **What the player knows never directly affects how townsfolk deal with each other** (Michael): a new rule for everything that's built. #1755
- **The smaller version of reasoning styles isn't going in.** Lantern's test still had evil people hanged one after another. #1738, #1770
- **The Conspiracist, reworked** (Michael): once two people's clues point at someone, half the suspicion moves to the two who gave them. Lantern builds a test version, switched off in the real game. #1770, #1777
- **For the backlog, still open:** an icon for the version without the art (Michael, #1736), and using a filed case as a card in another (#1753, #1759).

## Dec 30, 2026

### Your cases (Lantern)
- **A case freshens only what tells against the person it accuses** (Michael). Citing one old sighting used to bring a whole night's clues back to mind, alibis included, so a case could leave people less suspicious. In 258 reactions from 16 bot games,
  the accused now falls a point or more in 4, down from 7. The average rise is much the same. It counts for the reasons people give when they accuse or nominate, too. Golden re-baselined. #1705
- **How a sighting fits someone's claim is counted once in a case** (Michael). A claim that excused being out, or didn't fit it, counted twice. In 300009, Finnegan's own Warden claim made a case against them backfire: Constance's suspicion fell from 47 to 35, and now
  falls to 42. Some cases land harder and some softer. In 16 bot games and playtest 97629, about 5 votes in 647 would turn. #1720

### Evil's behaviour (Beadle)
- **Evil weighs whether a sighting it made up is worth telling** (Michael; playtest 90566): whether anyone would believe it, what it costs, whether a teammate's story is already lost, and whether it's cornered. A careless liar may not stop to think. It
  stands by what it told you. In 60 games with nobody playing, invented sightings told to the town fell from 84 to 76. Evil won 38, against 39 before. Golden re-baselined. #1706
- **A bluffer who names one of its pair doesn't nominate the other at that meeting** (Michael; playtest 57096). It can change its mind on a later day. #1717
- **Evil can't claim a Burden that proof has ruled out** (Michael; playtest 97629). Once people proven good account for every Burden in play, there's none left to claim. Golden re-baselined. #1710
- **Evil keeps to one story in private** (playtest 97629). It won't tell a neighbour it was home that night and also that it saw something it couldn't have seen from there. #1710
- **Evil and the Magistrate** (Michael): bluffing one over two teammates, evil says they "shared" an alignment, unless the town is nearly sure of just one. Over two good people with nobody to frame, it goes by whether the town suspects one of them, where it was random. A
  sharp evil person lets someone else nominate first once a good Magistrate has claimed, unless it's naming a teammate or saving one. #1722
- **The Demon takes a Clerk's pair for a lead** (Michael). Once it hears "one of these two is the Warden", each is worth half what claiming that gift would be, and less while either could be the one. Golden re-baselined. #1692

### Good people (Beadle)
- **A sharp or private Clerk tells its pair before the town,** when the gift it names is one that hides (Michael). In 47 games, 4 careful Clerks of 30 told the town on the first day, against 13 before. #1692
- **Nobody says "perhaps the Confessor called me" once the Confessor has said who it called that night** (Michael; playtest 57096). That goes for good and evil. Someone who thinks the Confessor is lying can still say it. #1715

### What people say (Beadle)
From playtest 97629. #1710
- **Nobody accuses someone and then says they can't believe it of them** at the same meeting.
- **Evil turning a case down** no longer says it already thought so.
- **"What my gift showed me on two nights points at them"** is only said of readings that do.

### The Medium (Quill)
All Michael's. Golden re-baselined. #1682
- **It learns the most useful thing the dead knew and never told,** not the oldest, and the Storyteller picks whose hearth it visits. Leaning evil, it's something true that misleads.
- **It never repeats a sighting the dead already told the town.** With nothing else left, it can learn that they were home on their last night. Only evil's bluff used to say that, which gave evil away.
- **A broken message** says a good person who was home was out, those already suspected first.

### Playing the game (Herald, Limner)
- **The portraits move during the town meeting** (Michael), as they do in conversation. Only opening testimony has been watched so far. #1700
- **Slow commands and testimony no longer freeze the window** (playtest 97629). They take as long as before, but the window stays alive. #1703
- **The case board has no tray of filed cases, and a one-row bottom bar** (Michael). Filed cases open from the Workshop, and no longer pin to the board. #1707
- **Presenting a card no longer asks how they take it.** Confirmation windows have a border. #1699
- **A Lookout that saw only the night's victim** gets its own reply when you show it in answer to a question. **A claimed Burden is called a claim:** "Constance's claim to be Unrequited", or "false claim" if the speaker doubts it (wording approved by Michael;
  playtest 97629). #1699, #1708
- **A searched crime scene can't be searched again,** which used to waste the phase. The Confessor's card gives the night and the place. #1711
- **On a Lamplighter's card,** roles that couldn't have been out are greyed, with the reason, and "Called to confess" is there from the start. #1711, #1716

### Why you lost (Quill)
- **It says whom your board ruled out,** when that's mostly how it pointed to the Demon (Michael; playtest 80217). The Maniac's traces no longer count as evidence against the Demon. #1718

### Speed (Argon)
- **Reasons are worked out for one suspect at a time.** Playtest 97629 replays in 205 seconds, down from 280, and its slowest wait falls from 33 seconds to 11. Nothing in play changes. #1704

### Playtests and tests
- **Playtest 97629 reviewed** (good won on Day 5): the town knew the whole evil team only at the Day 4 meeting. #1701
- **Playtests 80217 (evil won) and 57096 (good won) reviewed.** Day 1 was quiet in Michael's last three games mostly by luck. The planned change to when people reveal their gifts would probably make it quieter still, which is an estimate. #1712
- **A lasting measure of how early the town knows the whole evil team** (Michael), for any bot game. #1695

### Tried and dropped
- **Not rethinking an old clue until something prompts it** (Michael: "Drop it"). In three of Michael's games, 148 of 149 big rises came with news, so there was little for it to stop. #1709
- **Stopping a case's clues from counting for less together** (Michael). It touched 10 of 247 cases and turned no vote. #1713
- **Reasoning styles are on hold, not shelved** (Michael). See Dec 29 for the results. #1698

### Decided, not yet built
- **For the backlog, still open:** always leaning evil during setup, instead of 65% of the time (Michael). #1702

## Dec 29, 2026

### The new Night Watch (Quill, with Beadle, Lantern and Herald)
The Wakeman's rules replace the old Night Watch's and keep the old name (Michael). Golden re-baselined. #1642
- **Each night it learns one person who was out on a block, or one who wasn't,** and says nothing of anyone else. Nobody is cleared by being left off a list any more.
- **You can still ask it to watch a block.** A Changeling wearing its own face can be the night's whole report.
- **To the Demon it's worth as much as a Seer.** Evil no longer avoids bluffing the Lamplighter beside one.
- **Measured, nobody playing:** with a real one in 100 ten-person games, good won 40, against 41 with the old. When evil bluffed it in 40 games, the bluffer was hanged in 18, down from 26.

### What people say (Lantern, Beadle, Herald)
- **People give the reason that moved them most, and never one that didn't** (Michael). In 161 suspicions, 59 of 224 reasons had hardly moved the speaker, or had moved them the other way. Now none do. Working reasons out takes about 2.5 times as long, which adds a
  few seconds to a whole game. #1654
- **When a case moves someone more on another person than on the accused, they say so** (Michael): "Ah, but the plot turns to Desmond!" In playtest 90566 a case against Jory turned everyone on Desmond, and nobody mentioned it. #1672

### Evil's behaviour (Beadle)
- **Evil lets a Minion go once at least four in five voters are behind hanging them,** instead of nominating somebody else to save them. It still tries to save its Demon (playtest 90566). #1659
- **Nobody who has nominated someone says at the same meeting that they'd rather hang another** (playtest 90566). #1659

- **Evil is warier of blaming a Changeling when there may be a Monitor,** and more so once somebody has claimed one (Michael). A Monitor can easily disprove it. #1681
- **Owning up to a harmless lie costs less** (Michael). Someone 33% suspected goes to about 38%, not 50%. A made-up reading that told a listener nothing new counts as harmless. It's behind "Good townsfolk may lie", which is off. The Clerk, Rumormonger and Surveyor
  are ready as gifts for a good liar to hide behind, but switched off too. #1686

### Watching and reading (Beadle, Quill, Lantern)
- **Your lookout sees someone who goes out and is killed that night** (Michael). They used to be under "You didn't see", which made a true Warden look like a liar in playtest 90566. #1653
- **A Gravedigger says "the Demon" of someone who wasn't only where a Scion could have risen** (Michael). Otherwise everyone could tell the reading was wrong. #1657
- **A lying Medium's account says nothing about the town** (Michael). People used to take the dead person's reading as evidence even while supposing the Medium had made it up. An unlikely account now tells against the Medium instead, honest ones
  included. Golden re-baselined. #1646
- **Nobody takes a surviving Veteran's report for poisoned** (Michael), since a poisoned Veteran dies of its first attack. You can still call it Lying, but not Mistaken. Your last case in 90566 would now read Strong, not Moderate. Golden re-baselined. #1658

- **The Demon must be alive** (Michael; playtest 54667). Nobody takes a dead person for the living Demon any more, on your board either, so that suspicion goes to the living. In 850 matched games with nobody playing, good won 38.9%, up from 35.2%. Golden
  re-baselined. #1670
- **A love told the town, then given again in a defence, is one confession,** not two that both count against them. The same goes for any Burden. #1693

### Broken gifts with a purpose (Quill)
All Michael's. When a poisoned or Delusional gift gives a wrong answer that doesn't help evil directly, it used to be random. Now it casts doubt on somebody good, those already suspected first where it can choose.
- **The Gravedigger** makes a hanged good person look like they lied for good reasons: a low-value claim reads as a valuable gift, and a valuable one as the Veteran. A Minion it names is the one a reading had already tied to them. #1666
- **The Night Watch** says it didn't see a good person who really was there, so they look like a liar when they own up to the walk. #1678
- **The Monitor** backs an evil walker's bluff, names a Minion that fits the night, or makes a good walker look like a liar. A working one prefers to tell of a gift that should have stayed home. A walking Demon now lives on its street in about 1 town in 38,
  where chance would give 1 in 6. #1668

### The Vindictus, experimental (Beadle, Lantern)
- **It hides only itself on the night after a Minion's hanging,** not the whole town (Michael). The old rule was too easy to confirm, which proved the hanged person was a Minion. Hiding all of evil was dropped, since anyone seen out would have been proved good. #1651, #1660

### The Workshop (Herald)
- **A challenge that isn't linked to anything says so:** "Not linked: this challenge does nothing" (Michael; playtest 54667). #1671

### Art and screens (Limner)
- **Plaques, icons and portraits are sharp at 1440p and 4K** (Michael). Nothing changes at 1080p. Not yet seen on a real 4K screen. #1674
- **The exported game shrinks from 317 MB to 185 MB** (Michael), by leaving out art it never shows. Nothing looks different. #1673
- **Finnegan's sad, stern and worried faces** no longer show a second moustache on the cheek (Michael). #1652

### Fixes and tests
- **Leftover code for the old Night Watch list is gone.** Nothing in play changes. #1665
- **A slow test of how cases fade is quicker, and split in two.** It no longer misreads a suspicion below zero. No check was dropped. #1664, #1667

### Being tested
- **Reasoning styles** (Michael): small rules, mixed differently for each person, so that people weigh the same clue differently and argue earlier. The first results came from faulty versions. Measured again over 13 deals, styles make the town less certain
  but don't split it. Good people hanged go from 0.6 a game to about 1, which is too few games to be sure of. Nothing in the game has changed. #1656, #1662, #1675, #1677, #1687, #1694, #1696, #1697

### Decided, not yet built
- **When people reveal their gifts** (Michael): each role gets its own usual day, about day 3 on average, instead of one of two shared timings. Pressure, important news, and a dull or rattled temperament bring it out sooner, and a gift that hasn't fired yet isn't
  volunteered. It's tested against today's timing first, so that reveals and hangings don't slow down too much. Beadle. #1676, #1679, #1683 *(Built Jan 1, #1751.)*
- **The Medium** (Michael): it can learn a gift or Burden the dead never told. Quill, with others. #1676 (The rest of its changes were built on Dec 30.) *(Built Jan 1, #1737.)*
- **A soft goal for wrongful hangings** (Michael): about 1.5 in a ten-person game, starting with 1 on average with the bot playing. It isn't a gate, and it may come down. #1689, #1690, #1691
- **The Night Watch** (Michael): a sharp one sometimes watches the home of someone the Demon is likely to come for. Beadle. #1676

## Dec 28, 2026

### What people say (Quill, Beadle, Lantern, Herald)
- **Everyone at a meeting remembers a Burden told there,** honest or a bluff (Michael). They used to forget it unless you put it in a case, as with Howell's love in playtest 76676. In 80 matched pairs of ten-person games it changed the winner in 9, 6 of them to good.
  Golden re-baselined. #1633
- **A trace at a murder scene is a reason to accuse someone only if it raised the speaker's suspicion** (playtest 69657). In four towns, 9 of 29 traces given as reasons had done nothing against the suspect. #1647
- **Desmond, Isobel and Odette have new and reworded lines** (Michael), the first batch of the voice pass. #1641
- **People say what really made them suspect someone** (Michael). "They said they were home last night, but Bartholomew saw them out" replaces "Bartholomew saw them out at night". If the
  contradicting card isn't public, the speaker only hints at it. Golden re-baselined, spoken words only. #1591
- **"I have my reasons, but I'm not ready to say" no longer proves someone good** (Michael). Evil can say it too, if the gift it's bluffing gives readings, and it gives the same answer
  if asked again. #1596
- **Everyone at a meeting remembers a night sighting told there,** however it came up (Michael). In playtest 54667, one given as a reason to nominate went on your board, but nobody else kept
  it. Golden re-baselined; one game changes. #1579
- **Someone up for hanging answers a night sighting only if they know of it** (Michael). None slipped in 363 defences measured, so it was rare. #1600
- **Someone who gives up an Unrequited love before the town is always taken to have told it freely** (Michael), even if they'd been seen out. Evil never gives a love up. In 13 ten-person towns, 47 of 66
  listeners suspect them less afterwards, up from 34. #1625
- **Pressed before the town about a secret errand at night, a private person owns up more often** (Michael). In one test it went from 18 in 60 to 35 in 60. It comes up about once in ten games. #1623

### Evil's behaviour (Beadle)
- **Evil's Chronicler bluff no longer clears whoever it's framing as the Demon** (Michael). With five alive it did so every time, and with seven about half the time. The three now include its Minion
  frame and somebody good who's known for a Burden, though a dull liar can miss the second. #1630
- **An evil Rumormonger says the Ill-Omened is in play when it is,** and names the real holder beside a teammate (Michael). A teammate given a Burden by an evil rumour is twice as likely to claim it when
  they have something to explain. #1624
- **Evil's made-up lamp count goes one low only to frame someone who claims to walk** (Michael). It will rarely show. #1631
- **A made-up lamp count no longer hides a secretly walking teammate twice,** which could make it "nobody was out" on a night the Demon killed. #1608
- **Evil can say "Someone evil wants me blamed" over a true sighting it has denied,** so the line no longer hints that whoever says it is good. It will seldom show. #1608
- **Evil's Monitor and Gravedigger bluffs never name a role at random** (Michael). A bluffed Monitor accounts for whoever claims to have crossed its street, or names a Minion that isn't in play and fits the night. A bluffed Gravedigger calls a hanged good person the Minion an
  earlier reading tied to them, if there is one. #1643

### The Storyteller (Beadle, Quill)
- **It chooses whom a true rumour names beside the burdened person** (Michael). Leaning evil, it's whoever could best use a claim of that Burden, or a good person evil isn't framing. They're evil
  as often as before. Evil is no longer put off claiming a Burden that a rumour has put on it. Golden re-baselined. #1570
- **It chooses a poisoned rumour too** (Michael). Leaning evil, it says two good people may be Delusional, or gives another Burden to two people without it if there's no Delusional on the script. #1624
- **It chooses a working Chronicler's three** (Michael, built by Quill). Leaning evil, they're a Minion with a Burden claim to hide behind and the ordinary person the town suspects most, beside the real holder.
  In 72 deals with nobody playing there was no sign of a swing either way. #1632

### After the game (Quill, Herald)
- **"Why you lost" is on the score sheet and in Past Cases** (Michael). After a loss it says what your own board pointed to, shows the cards that told the most, and says it's only an estimate. #1533, #1557
- **Past Cases lists a game once** after a Revenant's curse. It could show the same one twice. #1602
- **An honest Coroner's early "I chose X" no longer counts as a lie,** so calling it one is now a wrong pick. #1606
- **The list of evidence that never reached your board** gives the right times and names. #1606

### The Workshop (Herald, Quill)
- **A case's badge says how much of it is old news,** such as "Strong · 82% old news" (Michael). In 30 cases from Michael's playtests the grade alone was a poor guide: Strong cases moved the town 14 points
  on average and Moderate ones 18, while those at least 60% new moved it 24. #1585, #1587
- **A Town Hall record in your case is read beside every claim the listener holds** (Michael, built by Lantern), so once other gifts are spoken for it can point at whoever's left. Usually it changes little. It matters
  most when few people have claimed the record's two gifts. #1629
- **A long note no longer opens as a tall blank sheet** over the cards. #1635

### The tutorial (Herald)
- **On Day 3, no townsfolk nominates until you have** (Michael). A player who only waited used to see Desmond hanged and win. #1595
- **When evil wins with nobody hanged,** the note no longer says "That was the wrong person" (Michael). #1597
- **The case board opens on day 2 where it should,** not on the whole case in tiny print. #1593
- **Leaving it early no longer counts as having played it** (Michael), so the title keeps recommending it. Finishing, winning or choosing Skip tutorial counts. #1619

### Wording (Herald)
- **The approved wording list is in** (Michael): among others, "You granted Clemency.", "Evidence Tools" with "Whereabouts" in it, "Greta says I was out" for someone who may have told only you, the
  manual's section on searching places, and full credits for the sounds. #1618

### Belief (Lantern)
- **Readings of how the case began must agree on who the Demon was then.** Once a Scion could have risen, each was judged against its own past, so an innocent could look as likely as the real
  Demon. #1571
- **A Registrar's "yes" about the Scion is true after it rises too** (Michael). #1589
- **A Registrar's "no" counts against the Town Hall's record** (Michael), when nobody else is left who could hold a gift that's in play. #1592
- **An honest Veteran no longer clears the real Demon after a Scion rises** (Michael). The block their attacker came from is compared with whoever was the Demon that night. Golden re-baselined, in private suspicions only. #1626
- **Claiming an Unrequited love after being seen out counts against someone much less** (Michael). It now leaves a real holder about where the sighting did. #1636

### Experimental roles (Beadle)
None of these was seen in a played game; the maintenance report found them by reading the code. #1607
- **A Diviner's "no Minion"** no longer puts evil off framing those people as the Demon.
- **Nobody defends a nominee with a reading that clears them of only one thing,** such as a Diviner's "no Minion" or a Gainsayer's "not the Demon".
- **A Coroner turned evil by the Revenant's curse** gives one list, not two. A friend who passes on whom a Coroner chose now tells it as something done.
- **The Demon doesn't fake a quiet night** when it knows who the Augur is, since the Augur is meant to be that night's first target.

### Fixes and tests
- **The screen no longer reads the game while a command is changing it,** which could crash a long command. With #1573, both halves are in. Herald. #1583
- **Three slow test suites find a fitting town sooner.** No check was dropped. #1590
- **A change to how Burden claims are weighed was undone the same day.** It made people suspect someone far too much for claiming an Unrequited love after being seen out. #1609, #1613
- **Cases with the Maniac are quicker to work out,** with nothing changed in play. One playtest replay took about 3% less time from the second change. Argon. #1615, #1628
- **A slow test of how cases fade finds its comparison town again.** Tests only. #1639
- **Tidying:** five numbers moved into the tuning file with their values unchanged, and the complete test run has longer before it's cut off. #1604, #1616

### Decided, not yet built
- **The Monitor and the Gravedigger, the rest of it** (Michael): broken readings always have a purpose, and a walking Demon will rarely live on a Monitor's street. Evil's side was built the same day. Quill. #1637, #1640 *(Built Dec 29, #1657, #1666, #1668.)*
- **How the town should reason** (Michael). Two old rules are retired: that every card counts alone, always, and that suspicion adds up to the number of evil people. People give each other's strong clues too
  much credence, and Lantern is testing ways round it. The game hasn't changed. The direction is in `DESIGN.md`. #1586, #1588, #1598

## Dec 27, 2026

### The Coroner replaces the Executor (Beadle, Quill, Lantern, Herald)
It's experimental: custom scripts, and Dynamic ones that allow experimental Townsfolk. #1517
- **Once a case, just before a meeting, it secretly chooses someone** (Michael). The morning after they die, it learns their side and every role whose working ability chose them, and
  tells the town.
- **A friend can back it up.** It may tell one person it trusts whom it chose, you included.
- **A broken list is wrong three times in four,** usually by one role. About half of those have the side wrong too.
- **Evil can bluff it,** saying the dead were whom it chose. The list can leave out an honest reader, back a teammate, or call a good person who was hanged evil.
- **The Demon wants it dead until the town has heard its list,** and not after.

### Evil's behaviour (Beadle)
- **Evil settles its vote before it says how it will vote** (Michael). It used to say "voting to hang anyway" and then vote no: in 55 bot games it went against its word in 8 of 11 such
  votes. Now it says nothing about its vote unless it means it. #1536
- **Evil caught out at night thinks about whether its planned bluff still fits,** if it hasn't yet claimed a gift before the town. A sharp one switches to a gift that walks. A dull one can still
  claim one that stays home, and be caught by it. #1540
- **Before evil blames a Changeling or the Confessor, or claims a Burden, it weighs whether the town has been told that can't be true.** A sharp liar avoids it, and a dull one still
  blunders in. #1564
- **A made-up message from the dead is now something they could have learned.** One of 19 was impossible before, in 40 seven-person games. A broken Medium's false messages are possible
  ones too. #1550
- **A Demon bluffing the Lamplighter counts the killer** an honest one would have met. Leaving itself out hinted that no Demon had walked. Golden re-baselined, with no vote or
  death changed. #1561
- **A bluffing Archivist usually names a Minion that isn't in play,** about two times in three (Michael), so its lie doesn't tell the town which Minion to look for. It says "the Revenant" about one time in ten when another Minion
  is in play, so naming it doesn't prove an Archivist honest. A sharp one can switch to another Minion once a Gainsayer has ruled its first one out. Golden re-baselined, with no vote or death
  changed. #1567, #1575
- **Evil bluffing the Monitor allows for a known Lamplighter's rounds.** #1556
- **Nobody says "I saw nobody" straight after refusing to say where they were.** Only good people who had been out used to leave it off, which was a small tell. #1536

### Good people's gifts (Quill)
- **A broken Archivist's pair holds someone evil one time in three,** unless the Storyteller leans evil (Michael). It used to name two good people every time, so anyone who worked out it was broken
  had two people cleared. #1580
- **An Unrequited's first reading never marks the person they love as evil** (Michael). An Archivist's pair leaves them out, and so does a Seer's first look. It had happened to 7 of
  189 Unrequited people. #1559

### Belief (Lantern, Argon)
- **Owning up to a night out unasked softens the lie** (Michael, playtest 70821). Someone who said "I was home", then claims a gift that walks with a report for that night, is suspected a little
  less. It counts for less than admitting it when confronted, and evil's bluff gets it too. Beadle and Lantern. #1577
- **What a Gainsayer or a Registrar rules out now counts against whoever says otherwise** (Michael). That covers blaming a Changeling, claiming a Burden, finding a Minion, and claiming a gift a
  Registrar denied. Either side may be the liar, so both are suspected a little more. #1553, #1565
- **An Archivist or Chronicler who truly found the Scion isn't taken for a liar once it becomes the Demon.** Golden re-baselined: a few private suspicions, and nothing said or done. #1558
- **Judging a town where someone met their own face is faster.** Playtest 54667 replays about a quarter faster. #1549

### The Workshop and the board (Quill, Herald)
- **Marking a reading as Lying now means "and it isn't so"** (Michael). It moves listeners a little, once for each person called a liar, but not against the very person the case accuses. The grade's tooltip
  also says how the case would stand if the town believed you. #1551, #1578
- **The Lamplighter's card asks who was out by role,** not by face (Michael), including someone called to confess. You can choose more than were counted, and it says so. #1554, #1574, #1581
- **The grade's tooltip names the cards that pull hardest for the case and against it** (Michael). Several older lines are gone from it. #1547, #1562
- **Editing a case the town has heard shows the right grade.** It could be badly wrong before: 11 of 16 edits tried on two real cases. #1560
- **A reading strung to its challenge is always filed as challenged.** It could look like a lie on the board and be filed as support (playtest 54667). #1538
- **You can link a Gainsayer's reading against what it rules out** (Michael), such as "that was a Changeling". #1552
- **The tabs for what the town assumes** no longer run past the bottom of a card. #1555

### Talk and meetings (Herald)
- **Before a vote, nobody speaks against the way they mean to vote** (Michael). They keep quiet instead. Beadle. #1576
- **Someone who turns a case down but still means to hang the person says so** (Michael). Beadle. #1576
- **"Let the town speak" greys out when nobody else will rise,** until something new is said (Michael). #1555
- **Someone a case doesn't move no longer says it moved them** (Michael). They say they'd already taken it into account. Evil that says it wouldn't hang someone then keeps to that. #1542
- **Asking about the same person again is free once,** if it turns up nothing new (Michael). #1548
- **Someone with no more to tell who has never claimed a gift** now says there's nothing they're willing to share, good or evil. #1548
- **The tavern puts fresh rumours before a hint about a gift already claimed in public.** #1548
- **Backing a Clerk's or Rumormonger's reading** now says it "may speak for" someone, since it proves only one of two people good (Michael). Golden re-baselined, wording only. #1537
- **Someone who blames a Changeling** answers every sighting of them that night at once, instead of giving the same excuse twice. Beadle. #1556

### Tests and tools
- **A crash when a command came straight after the last speaker at a meeting** is fixed. Herald. #1573
- **The Workshop no longer works out some lines nothing shows.** #1584
- **The full test run fits its time limit again,** split by up-to-date suite times. #1545
- **Balance sweeps can force a Minion, or keep one Demon type alone on the script.** #1546

### Balance
- **Evil's tailored bluffs (Dec 26) do help evil.** In 850 ten-person deals with nobody playing, good's wins fall from 44% to 37%. Nearly all of that is in towns with a Night Watch
  (56% to 43%). The earlier, smaller checks had shown no difference. #1568

## Dec 26, 2026

### Starting a case (Herald, Limner, Quill)
- **New Case opens on Script Select** (Michael), with four cards: Lesser Evils, The Usual Sinners, Dynamic and Custom. Picking one opens a setup page with only what that script
  needs. "Load from File" is inside Custom now. #1513
- **Lesser Evils is new** (Michael): a smaller script for someone who has just finished the tutorial, for seven people only. It has ten town roles, the Poisoner and Revenant,
  the Marked and Ill-Omened, and the ordinary Demon. The Poisoner is in about half its games on purpose. It's about as hard as The Usual Sinners: good won 37%
  against 34% with nobody playing (100 games each), and 68% against 63% with the test bot (80 each). #1510
- **Dynamic can allow experimental roles** (Michael), with a box each for Townsfolk, Minions and Demons. A tick lets them be drawn, but doesn't promise one. #1506, #1513
- **The Confessor and the Augur now count as experimental** (Michael). Without the Townsfolk box, the Seer is on every Dynamic script, as the only gift left that points at the
  Demon. An old case number can build a different Dynamic script. #1506

### A new player's first games (Herald)
- **The tutorial has Michael's rewritten text,** three new beats, and three optional hints on day 3. Its window stays on screen, stands out more and keeps clear of what it
  points at. #1515
- **A new player is offered the tutorial before their first case,** then told four things once each, when they first matter: Minions, traces, Burdens and the daily guess (Michael). #1521
- **The manual has a "How to Build a Case" page:** four short steps, and five worked examples from Michael's own playtests. #1524, #1532

### New names (Michael; Herald)
- **Five townsfolk and the town are renamed:** Isolde is Isobel, Dorian is Desmond, Merrin is Merritt, Fenwick is Finnegan, Hollis is Howell, and Hollowmere is Vesper's Cross. The
  aim is to get away from names AI writing tends to reach for. Golden re-baselined, with only the names changed. #1502
- **Past Cases' totals use the new names.** Each saved case keeps the names it was saved with. #1507

### Your answers on a case's cards now count (Quill, Herald, Argon)
- **A right answer makes the case land harder, and a wrong one softer** (Michael). That covers who a reading means, who holds the gift it names, and calling it Lying or Mistaken.
  Leaving it blank changes nothing. At most, it moves a listener as much as telling them your top suspect. #1477
- **On a true claim,** answering everything right helped 95% of the time. The likeliest answers helped 78% and hurt 20% (199 cases in 21 towns). #1477
- **A wrong answer costs something even when other cases have earned the full bonus** (Michael), but never more than its own case had won with that listener. A pick counts once, however many cases tell it, and
  showing a case in private first doesn't dodge the cost. #1489, #1493, #1496, #1500
- **Nothing tells you in play whether you were right.** The cards and the manual say it's a gamble, and the reveal says when it won or lost you a vote (Michael). #1480, #1479
- **It still works when a rumour names nobody,** or a Medium says they learned nothing. One such card on the board used to switch the scoring off. #1511, #1529
- **It's quicker to work out,** about seven times faster on the two boards measured. #1488

### Evil's behaviour (Beadle)
- **Evil's bluffs are chosen to suit the case** (Michael). Whenever the deal allows, there's one role that walks at night and another that learns something every night. It leans towards
  a first-night role too, and away from the Lamplighter when a real Night Watch could contradict it. In 437 seven-person deals with nobody playing, evil was hanged as
  often as before (33%), and Lamplighter claims beside a real Night Watch fell from 24 to 5. #1486
- **The Demon is less keen to kill a claimed Monitor or Magistrate** (Michael), about as keen as for a Lamplighter or a Psychologist. On Friendly, either is twice as likely to be
  the Seer's Red Herring. #1499
- **A bluffing Registrar asked to check the person evil is framing says "no"** if they publicly claim a role on its register (Michael). A "yes" backed their claim. #1499

### Good people's gifts
- **Someone who has met the Changeling in their own face no longer blames whoever reports that face** out the same night (Michael). In playtest 70821, Edda's trust in Agnes fell from 54% to 8%
  over a true report. Beadle. #1535
- **An honest Registrar checks a claim it has heard before anyone it merely suspects,** if the role is on its register (Michael). Claims told in private count. Beadle. #1499
- **The Wakeman (experimental) no longer clears whoever evil is framing** every time it saw nobody (Michael). It speaks for them only if the town really suspects them and they live
  there, or the murder was there. Otherwise it names someone who lives there, evil included. It had cleared a framed innocent on 19 such nights of 19, and now does on
  3. Quill. #1490

### Belief (Lantern, Argon)
- **The Maniac (experimental) can now share a script with any Demon** (Michael), the Hexer and two Demons at once included. Beliefs hardly move: no group shifted by more than about
  two points. #1483, #1492
- **On a script with two Demons, someone waking silenced settles that it's the Breathstealer.** People used to go on half expecting the other. #1492
- **Judging a town with a Maniac is faster,** by 5% to 11% in the three towns measured, and a little more since. #1498, #1504
- **"Their claimed duty doesn't fit who was seen there"** is now given only the weight it really had. It changes the reasons people give, not what they believe, and it's
  rare. #1491

### What the player sees (Limner, Artisan, Herald)
- **The town darkens with each death** (Michael). Trees go bare, the grass dulls, flowers wilt, crows gather at the gallows, and the dead have black ribbon on their doors. #1487
- **The board's Process section is merged into Statements** (Michael), with a Meeting column. Each nomination is one card that folds open, and a possible omen is hard to miss. #1530
- **A case can be put right up to the vote** (Michael). After Proceed, the button had stopped offering it. #1528
- **The voter panel hides during opening testimony,** and the reminder of what a hint could mean sits right under the hint. #1523
- **The case board is cork and dyed string** (Michael). String sags between tacks and swings behind the cursor. Right-click a string to cut it, with a snip. #1505, #1509
- **The title screen has Michael's new round logo.** #1514
- **There's a playtest version without the AI art or generated music** (Michael), for players who object to it. The normal game is unchanged. It hasn't been opened on
  Windows yet. #1494

### Groundwork, not in play yet
- **Good people's safety lies** (Michael), behind the hidden switch. Someone good whose gift the Demon would want, pressed before the town, may claim to be the Martyr, Sexton or Veteran instead. They take it back when
  the truth matters more, and tell the truth in private to a Demonologist they trust. With the switch on and nobody playing, someone good lied in 21 of 100 games. Beadle. #1512

### Tests
- **The test that a case still lands on later days** no longer expects it to move someone who had already put the same cards together. #1497

### Decided, not yet built
- **The Demon uses a Clerk's pair as a lead,** and a cautious or sharp Clerk speaks to the pair before the town when the role named is one that hides (Michael). Beadle.
- **More roles for good people to hide behind** (Michael): the Clerk, Rumormonger and Surveyor first, then the Magistrate, then the Psychologist and Monitor. Beadle, after the
  safety lies.
- **The score's numbers stay as placeholders until progression** (Michael).

## Dec 25, 2026

### The Gainsayer, an experimental role (Beadle, Herald, Lantern)
It isn't on a built-in script.
- **What it knows** (Michael): from the first night, one minion and one burden that aren't in play, and one person who isn't the Demon. #1454, #1460
- **It sometimes keeps the burden back,** about a third of the time, and says there's more. It tells when someone claims that burden, when asked, when up for hanging or in
  its last words, or with four or fewer left. If it dies first, someone it told in private can pass the fact on. #1460
- **Evil can bluff it,** and keeps a fact back as often as a real one would. #1460
- **It calls out anyone who claims a burden it has said nobody holds** (Michael). They object, and it answers. A bluffing one does the same to good people. It's
  only words, since the town already weighs the clash. #1472

### Evil's behaviour (Beadle)
- **The Poisoner strikes before the Demon on every script** (Michael), with the Augur learning in between. The Demon passes over whoever was
  just poisoned, so the poison isn't wasted. It makes an exception for a suspected Veteran who hasn't been attacked yet, for an
  Augur it has worked out, and when nobody else is left or it expects everyone else to survive. The Poisoner now goes back to the
  same person on about 3 nights in 10, up from 1 in 6 (24 deals), and people who claim strong gifts live about a night longer. #1436
- **The Demon and the Poisoner choose their targets together** on a day they've talked (Michael). They may break the Warden's gift so a kill can't be stopped, and a
  Veteran evil knows of is poisoned and killed on one night. With no player, they agreed 14 times in 24 ten-person games and 28 times in 40 seven-person ones, and evil's
  wins hardly moved (15 to 16, and 29 to 29). Golden re-baselined. #1476
- **They meet on purpose about half the evenings they've something to plan** (Michael). Anyone there can see them talk. Golden re-baselined. #1473
- **The Hexer tells the Poisoner where its hex is,** and where it means to hex tomorrow (Michael). It usually keeps to that. The Poisoner would rather not poison that place's
  people. #1473
- **"You never left your house"** (Michael). When someone tells the town they were out on a night their neighbour saw them stay in, the neighbour
  now says so, or tells you if you ask in private. You get a card, and the town weighs it. #1437
- **Evil can make up the same line** (Michael) about someone good who says they were out. It's only from day 3, once a game, and only if nobody has
  told the town of seeing that person out. It came up 3 times in 20 ten-person games, and never in 40 seven-person ones. The words
  are the same, so nothing gives it away. #1465
- **A broken Confessor remembers someone evil as good 60% of the time,** whether or not they've claimed a gift (Michael). It used to "forget" those who
  hadn't, which made its reading right. #1462
- **When evil makes up a dead person's reading, it avoids a gift someone living has privately told it they hold,** since they could expose the
  lie. It's rare: evil made up such a reading twice in 60 games. #1461

### The Maniac (Beadle, Quill, Lantern, Herald)
Only on scripts with the Maniac, which is still experimental.
- **It's much less predictable** (Michael). It kills the Demon's own first choice about half the time (47%), down from 93%, over 47 nights with ten
  people. It may kill someone just poisoned, and evil never covers for it. #1459
- **Its scenes can hold a third trace,** left by someone passing by. #1459, #1457
- **The town can weigh a Maniac beside the ordinary Demon** (Michael). It used to take every kill for the Demon's, so a Demon who stayed home was
  cleared. It counts the traces too, once it's been told of them. Across 42 evenings, belief in the Demon after the Maniac was hanged rose from 58% to 63%.
  The Maniac can't share a script with the other kinds of Demon until the town can weigh them. #1450
- **It can now share a script with the Breathstealer** (Michael). A Breathstealer's victim is silenced a day before they die, and the Maniac's isn't, so each killing shows whose it
  was. Across 40 evenings, belief in the Maniac once hanged rose from 72% to 89%. Judging takes longer on scripts with both. #1478
- **It can share a script with the Vindictus too** (Michael). Hanging the Maniac brings a dark night and hands the killing to the Demon that same night, and the town reads the two
  together. Beliefs hardly move: no group shifted by more than a point over 41 evenings. Judging takes longer on scripts with both. #1481
- **The Trace Solver takes its pair of traces** (Michael). Two lit traces in a night are the Maniac's and one is the Demon's. Each person is marked for the nights
  they fit, and a hanged person can be marked as having been the Maniac. #1448, #1458

### Belief (Lantern)
- **A Registrar's "yes" about the Scion stays true after it rises** (Michael). The honest Registrar used to look wrong once the Scion became the Demon. #1463

### What the player sees (Limner, Artisan)
- **The town meets on the hanging green** (Michael), with a gallows in the middle of the ring. The nominee stands on it, leaving their place empty. Torches
  light the green, and the dark closes in as each vote is counted. #1453
- **The town map has weather and chimney smoke** (Michael). It rains about one day in four, never on the first. A chimney goes cold when its owner
  dies. #1451

### Tests and logs
- **Two suites that failed on main are fixed.** One test was out of date. The other found that a bluff evil had taken back looked unused when a case was read from
  its log, which now counts it. #1470, #1474

### Groundwork, not in play yet
- **Taking back a claim** (Michael), behind the hidden switch. Someone evil who's caught in a claim can take it back once a game and claim another gift. Their old
  readings fall with it, and people trust them less, but don't take them for certain liars. In 50 games with the switch on, evil did it 10 times and was hanged
  after 7 of them. #1452, #1468
- **The "Good townsfolk may lie" switch** (Michael) is built but hidden from players until good people can lie for safety. The lines for taking back a baiting
  claim are approved too. #1449, #1455
- **The Coroner,** which will replace the Executor (Michael). The game now keeps a hidden record of which abilities chose whom, and every line is approved in
  all fifteen voices. #1467, #1469

### Decided, not yet built
- **The Coroner** (Michael): once a case it secretly chooses someone. The morning after they die, it learns their side and every role whose working ability chose
  them. Beadle is building it.
- **Good people's safety lies** (Michael): being built, behind the hidden switch. Beadle.

## Dec 24, 2026

### Experimental roles (Beadle, Quill, Lantern, Herald)
None of these is on a built-in script. The names are placeholders.
- **The Vindictus** (Michael), a Demon. If a Minion was hanged that day, nobody can be seen out that night, and nobody is told. It hides
  sightings and nothing else. An empty street now makes people suspect the hanged person was a Minion. In ten games with
  no player it won 5, with six dark nights. #1409, #1411
- **The Diviner** (Michael), after the Dowser: it learns only whether a Minion is in the crowd. #1401
- **The Wakeman** (Michael), after the Night Watch: it learns one person who was out on a block, or one who wasn't. #1408
- **With no player,** good won 13 of 21 games with the Dowser and Night Watch, 13 with only the Diviner swapped in, 12 with only the
  Wakeman, and 8 with both. #1401, #1408
- **A broken Wakeman is wrong three times in four** (Michael), like the Seer and the Diviner, so nobody can simply turn its answer
  round. #1421
- **All three have cards, voices, icons and approved wording** (Michael). The end of the game now names the nights the Vindictus hid
  the town. In ordinary games, only two spoken lines change: Fenwick and Merrin now say they saw nobody, not that nobody was
  out. #1417

### Evil's behaviour (Beadle)
- **The Brute is now the Maniac** (Michael), and never shares a script with the Scion. A custom script with both can't be used, and says why.
  It's still experimental, so normal games don't change. Old saves still load. #1440
- **The Hexer weighs its victims as every Demon does** (Michael). It counts what evil hears in private and who has turned on
  evil, and spares people evil is framing, keeping poisoned or taking for Delusional. In 24 games each way, the places it
  hexed had someone evil was framing among their regulars 73% of the time, down from 83%. With nobody worth going for, it
  keeps to its ordinary day. #1393
- **A Minion bluffing the Confessor blends in** about one time in three (Michael), vouching for a good person the town trusts.
  Its first reading always used to clear its Demon, which gave the Demon away. #1394
- **A bluffing Confessor no longer contradicts itself** when someone says "perhaps the Confessor called me". It won't back a
  teammate against its own reading, or deny that someone came to the very place it named. #1389
- **Evil can keep a Night Watch or a Confessor poisoned** instead of having them killed (Michael), as it can a Seer, Dowser or
  Magistrate. With a Night Watch and a Poisoner in play, it did so in 5 of 24 games. The town heard 17 wrong lists, up from
  13, and wins didn't change. With a Confessor, the choice came up once in 9 games and
  evil passed it up. #1403
- **The Augur's gift works at night** (Michael; Beadle, Lantern). On scripts with an Augur, the Poisoner strikes first, then the Augur
  learns, then the Demon chooses, so poison that lands that night breaks the reading. The Augur reads the first free part of the
  day it spent out in town, even an evening, and one hanged that evening learns nothing. Only a Hot makes a nominee point at the
  others who were there. In 24 games each way with an Augur and a Poisoner, false readings rose from 9 of 47 to 23 of 62, and
  good's wins went from 11 to 7, which could be chance. #1404
- **Evil can invent a reading for a dead good person who told it their gift in private** (Michael), if they never claimed it before the
  town. The chance is 30%, or 60% from most Minions. Anyone the dead person told the truth can catch it. It came up once in
  20 games with no player. #1425
- **Evil stands by its answer when you put the same case to it again.** It used to half-agree the second time, even against its own
  Demon. In 19 repeated tellings where it had turned the case down, it softened 11 times before and never now. #1410

### Belief (Lantern)
- **A reading people only hear second-hand** may be the invention of whoever passed it on (Michael). In one game the Demon
  made up a dead person's reading, and the real Augur blamed the dead person: that suspicion falls from 87% to 1%.
  It's rare, and doesn't shift games. #1376
- **A dead Changeling leaves a little doubt** about later nights (Michael: "Make it softer"). The chance of a stolen face used
  to drop to nothing once one reading said it was dead, even if that gift could have been poisoned. #1405
- **A list or count heard second-hand** can be its passer's invention too (Michael), like any other reading. That covers Night Watch
  lists, Lamplighter counts, Monitor reports and a Confessor's summons. #1406
- **A lying Veteran no longer points at the Demon** (Michael). Someone sure the Veteran was lying still took the lie as strong word of
  where the Demon lives. Two Sextons' readings had the same fault. Golden re-baselined: one game changes from night 2. #1407
- **"I never saw them come out" now casts doubt on both people** (Michael). When someone has told of a walk and a neighbour contradicts it, a
  lying neighbour is suspected too. For an honest walker framed this way, the share of good people ready to hang them falls from 66% to
  48%, and for the liar it rises from 29% to 44%. A real bluffer caught this way is still in deep trouble, at 85%. #1442
- **Only the reader's own word shows the Changeling is dead.** A Gravedigger's or Executor's reading passed on by someone else no
  longer counts. #1413
- **A Lamplighter doubts its own count when it can't be true** (Michael), such as counting nobody out on a night it saw someone out
  itself. It tells the town its gift may have been turned. In 36 games it caught 4 of 25 false counts and doubted no true
  one. #1426

### What the player sees (Herald, Quill)
- **A score at the end of each case** (Michael), on its own screen after the grim reveal, and kept in Past Cases. It counts the
  Demon and Minions hanged, good people alive, your last locked guess, and a few deeds and extras. It shows only what you earned.
  The points are placeholders. #1427
- **Raised hands at a vote** (Michael). People who are sure raise a hand before you vote, the rest as the count nears them, and
  about one person a vote wavers. The screen shows hands up beside votes counted. No vote changes. In 87 test votes there were
  about 1.6 early hands each, and none ended in a no. #1390, #1396
- **"X holds a Burden"** (Michael) is one Workshop premise for any burden on the script. The case's own evidence carries it, and
  backing one claimant tells against anyone else claiming a burden. It replaces "is Marked" and "carries a hidden burden". #1382
- **Replies name what in your case moved them,** or give no reason (Michael). They used to fall back on who was where, even when
  that was a small part of the case. On the same 119 replies, that line drops from 87 to 12. #1400
- **The lookout and the Night Watch say only what was seen** (Michael). The lookout lists who you saw leave home, then everyone
  on the block you didn't. An empty watch says "I saw nobody", not "nobody stirred". #1399
- **The day plaque stays clear of the trail** at the top of the screen on a Steam Deck (Michael). In a conversation, the trail used
  to cover it. #1435
- **Conversation options stay inside the panel on a Steam Deck** (Michael). Long ones wrap, and the dialogue paper gets shorter
  when they need the room. #1434
- **Traces you haven't lit in the Trace Solver can be read.** Their words were dark on near-black. #1445

### Tests and logs
- **Four suites that failed on main are fixed.** The game was right in each. #1395, #1397, #1402
- **A fifth, on how a case holds up on later days, now follows Michael's decision** to leave the case badge as it is. Only the test
  changed. #1430
- **The play log records each card you hide or bring back,** so a playtest review can tell when a case was put away. #1423
- **The sweep report shows which good roles counter which bluffs and Minions** (Michael). Its first find: with the bot playing in towns of
  ten, a Lamplighter bluffer was hanged in 84% of deals with a real Night Watch, and 59% without. #1433

### Speed (Argon)
- **Weighing who was out at night reuses more of its work.** Two of three test games ran 3% and 6% faster, and the third was
  unchanged. Nothing NPCs do changes. #1388

### Decided, not yet built
- **Choosing evil's bluffs to help evil** (Michael) is on hold. In seven-person towns the new rules didn't help evil, so ten-person sweeps come before a
  decision. Beadle. *(Built Dec 26, #1486.)*
- **Good people may lie tactically** (Michael): a Veteran baiting the Demon, or someone under pressure hiding a valuable gift. Good and
  evil can each take back a claim once a game, and that's built first. One switch covers it all, off by default. The design is in
  `docs/design/good_lies.md`. Beadle and Lantern.
- **More Workshop choices will count** (Michael). The rule is in BACKLOG, and isn't cleared to build. *(Built Dec 26, #1477.)*

## Dec 23, 2026

### Evil's behaviour (Beadle)
- **Whom the Demon kills** (Michael). Having shared a reading that points at evil no longer counts, because the gift
  someone claims covers it, and a murder makes the town believe the victim's old readings more. One told to evil in
  private still counted until its owner claimed (ended later that day, #1380). Someone whose gift is used up for good is a poorer victim, except the
  Veteran and Sexton. The Demon spares someone evil is keeping poisoned much more often. Scoring 82 kill nights both
  ways, the victim changed on 7. Golden re-baselined. #1300
- **The Poisoner ignores sightings of evil told to the whole town** (Michael). Ones told to it in private still
  counted, until #1380 the same day. #1300
- **Evil never takes an Archivist for Delusional** while Marked is on the script (Michael), since a Marked soul shown
  as a Minion looks just the same. #1300
- **Evil's Surveyor bluff about a block its frame shares with the Demon** says "same" 65% of the time, up from 35%, and
  always when only those two live there (Michael). #1300
- **Evil drops a planned Lamplighter bluff once it learns a Night Watch is in play** (Michael), since a real one can
  show its made-up counts wrong. A claim, a reading or a Clerk's pair is enough. It prefers a spare gift that stays
  home at night. With no spare, it guesses at a gift it has no sign anyone holds. Not measured in ordinary games. #1308
- **Evil counts a Revenant whose curse fell in front of everyone** when it reckons how many evil souls have hanged.
  Leaving it out gave three of them away in 38229. #1307
- **A Minion doesn't back its Demon's story of a walk** on a night the Demon has already said it was home. #1307 had
  broken this by accident for a few hours. #1353
- **A Seer or Medium bluffer with nobody to frame** no longer hits an error. The Seer makes up a harmless reading or
  clears a teammate; the Medium has nothing that night. Rare: once in about 100 games. #1325
- **What evil hears in private counts as it would in public** (Michael), when the Demon picks a victim and the Poisoner a
  target. It ends the exception for a reading told to evil in private. Over 32 games each way it made almost no
  difference. Golden re-baselined. #1380
- **An Augur evil can work out is the Demon's first target** (Michael). When a Hot on the Demon leaves only one person
  it could be, they come first that night, unless there's a reason to spare them. #1380
- **Evil lets up on a scapegoat once three or more people have accused them in public** since the day before (Michael; 84166),
  its own people counted. It used to guess from the readings told in public, and often stopped too soon. Over 32 games it
  let up 17 times, down from 30. Golden re-baselined. #1359

### Belief (Lantern)
- **A Confessor's reading is weighed with that night's sightings** (Michael; 84166). "I was home" had counted against
  the Confessor twice. In 84166, Fenwick's belief that Odette is evil, after the player's case cleared her, drops from
  88% to 45%. Across 16 ten-soul games, how sure people were
  that a real Confessor is evil fell from 40% to about 33%. #1320
- **Someone who watched a neighbour stay in now believes their own eyes** (Michael; 38229). It counts for them as much
  as for anyone they tell. In 17 games, a watcher's suspicion of a good neighbour fell from 28% to 15%, and of an evil
  one from 50% to 44%. With #1320, an evil Confessor who names someone a neighbour watched stay in can be caught by
  that neighbour. Golden re-baselined: in two games the Demon or the Changeling hangs a day later. #1337

### What people say and do at the meeting (Beadle)
- **Wardens tell the town their saves** (Michael), when they come out and at the next meeting for each new one. Evil's
  Warden bluffers tell made-up ones the same way. #1304
- **Replies say when the vote doesn't match the answer:** "You've moved me. Not enough to hang Nisha", or "Nothing new
  there. I'll still vote to hang Nisha". They're rare, 10 of 171 answers in test games. #1314, #1318
- **A few more voices against a nominee.** Someone speaks against in about 1 nomination in 7, up from 1 in 12, and the
  votes hardly change. Most of the new voices are evil's, or against good nominees. Golden re-baselined: one good win
  on day 3 no longer comes that day. #1323
- **"I'm being framed":** a nominee may say so, naming nobody, when it takes its nominator for evil or has caught a lie
  at the heart of the case. Never when the player nominates it. Golden re-baselined. #1316
- **Blaming a Changeling in public:** someone seen out who says they were home may tell the town that something wore
  their face. It comes up about twice a game, from good and evil about equally, and is no better a defence than a plain
  denial. Golden re-baselined. #1322
- **"I saw my own face"** (Michael; Beadle, Lantern, Herald). Someone who sees the Changeling go by in their own stolen
  face now knows it for one and says so: from a window at the next meeting, on a Night Watch once that list is told, or
  out of doors once they've owned the walk. It helps excuse them for that night as far as people trust them. Evil can
  lie about it, once a game at most and never while its own Changeling lives. In 32 games it was told truthfully 7
  times and as a lie 6 times. Golden re-baselined. #1340
- **Nobody owns up to a walk and then calls the sighting a lie** (84166). Someone whose gift or love takes them out
  every night doesn't deny being seen out at all. A denial of another night says which night it means. #1307
- **A Confessor no longer also reports seeing the person it called out,** and that person no longer takes such a
  sighting for a lie (84166). #1307
- **People only come to you with gossip they can really tell.** #1307
- **Blaming a Changeling twice at one meeting** comes in other words the second time (Michael). Golden re-baselined for
  two lines of speech. #1329
- **A nominee can always be pressed with a reading that calls them evil** (Michael), even once they've told everything. They
  own up to the Mark, or say the reader is lying, the gift was turned or the reading is wrong. Only the Mark is more than
  words, though calling the reader a liar costs them that reader's trust. If it covers a pair or a group, they can point at
  the others, in private too. #1362
- **People can back a reason the town has already heard** (Michael): "I believe Greta's reading. It counts against Jory."
  It comes up about twice a game. Someone now speaks against the nominee in about 1 nomination in 3, up from 1 in 6.
  Golden re-baselined. #1372
- **Nobody spends both free parts of a day at home** (Michael). Someone who stayed in that morning goes out that evening.
  Golden re-baselined: only who talks to whom changes, in one game. #1377

### What the player sees (Herald, Quill)
- **"On the block" has its own section in the meeting view,** with the person's portrait, name and votes. The curse
  line now names the Revenant. #1311
- **"I couldn't follow this case" is said only of a case that's too big** (Michael). Across six playtests it would
  have been said once instead of 19 times. #1313
- **"Already heard" and "Mostly heard"** sit beside a case's badge when the town knew most of it already. In 38229 a
  Strong case barely moved anyone for that reason. #1306
- **"You were there!"** answers a question about a time and place you shared with them. People you'd already seen are
  named like anyone else. #1309
- **The room strip fits at 125% and 150% UI scale,** in two columns, so nobody's short reply runs off the edge. #1315
- **"Night Walker."** in bold leads the script page's text for everyone who goes out at night, and "Night Walker
  (one-time)." the Sexton's. #1303
- **Playtest fixes:** the Case Board's `ward` filter now also shows scorched sigils. A Revenant's curse stands out in
  the text log, in bold red. The Trace Solver opens tall enough to use without scrolling. #1302
- **Workshop Undo keeps what you've done since** (Michael). It brings back only what the last removal took. After a
  clear, the old case comes back beside the new one. #1295
- **Passing on a Confessor's reading** no longer copies the Confessor's own turn of phrase. Tavern gossip had carried
  Odette's "Disappointingly pure, as it happens" word for word, which could give the reader away. #1299
- **Past Cases:** a button on the title screen opens every finished case (Michael). It shows your record, with Best Ally,
  Worst Enemy, Fastest Catch and more, and each case can be played again or have its reveal replayed. Only the first
  try at a case counts toward the record. #1343, #1350
- **"Is not the Demon" and "has readings that don't fit together" are off the premise menu** (Michael). Old cases that
  use them still work. #1348
- **Block signs on the map** are pale gold, bold and a little larger, and three have moved to where Michael put them.
  #1336
- **The Workshop's Fullscreen tooltip** now says Shift+drag selects cards. #1347
- **Workshop tabs** (Michael): one case and one premise to a tab. Tabs can be duplicated, a filed case can be opened again in
  one, and the limit of twelve premises is gone. #1378, #1383
- **The Workshop shows what the town already takes for granted** (Michael), as gray-blue "Assumed" cards: Demon kills, your
  ward's saves, people proven innocent, and public claims. Each says why it's there and can be shrunk to a tab. #1364
- **A gold outline marks choices still to make** in the Workshop, wherever one can matter (Michael). #1357, #1368, #1374
- **The Workshop speaks plainly** (Michael): "Test juror" and similar words are gone from what you read, and there's a
  plain line for each reason a case can't be judged, filed or presented. #1369
- **The Workshop's "Answer / inspect" window is gone** (Michael). What only it could do is on the right-click menu.
  Double-clicking a card opens the tool it was made in, or starts a link. A "?" lists the shortcuts. #1355
- **Past Cases brings in old cases from their logs,** marked as such and without the reveal button (Michael). #1360

### Art (Limner, Artisan)
- **Everyone is now a moving paper puppet in conversations** (Michael): all 15 characters talk, blink, glance and idle,
  cut from their own portraits. Constance and Agnes were recut to match the rest. #1330, #1333, #1341, #1349
- **Bart and Hollis talk with the middle of the mouth,** not one side of it. #1356
- **The papercraft cutter,** the scripts that cut a portrait into moving layers, is in the repo with every character's
  settings. #1331, #1334, #1342, #1351, #1358
- **Puppets show each line's mood** (Michael), in the brows, eyes and mouth, and sometimes nod or raise their brows. #1363
- **The night map has street lamps and lit windows** (Michael). A dead person's cottage stays dark. #1381
- **Firelight in the bakery, forge and tavern** (Michael): it warms the room and the side of whoever is speaking. #1386
- **The hanging and the Demon's kill use sharp portraits.** #1375
- **Four room pictures are repaired:** the bakery, tavern, smithy and mill. #1371

### Speed (Argon)
- **The judge reuses more of its work,** for about 1% off a passive game. No change to what anyone thinks or does. #1319
- **What each role costs in speed is measured:** burdens more than double the judge's work, and the Night Watch is the
  dearest gift. #1317
- **Weighing doubtful sightings and readings is faster.** One golden game ran 6% quicker with the first batch, and two ran
  8% and 17% quicker with the second. No change to what anyone thinks or does. #1338, #1344, #1373; notes restored in #1366

### Tests and logs
- **The end-of-case summary counts every lie told.** Its old figure was a count per listener, not a
  total: 38229 showed 13 where 34 were told. #1312
- **The log shows how far a case's own cards moved each listener.** A Strong case in 38229 had looked as if it did
  nothing. #1301
- **The value-tally suite is fixed.** It had failed since #1308, by relying on who survived one game. #1321
- **Playtest 84166 is now a test:** the town must still see the walls close in on evil, at each of its three deciding
  votes. If it fails, it goes to Michael (Michael). #1332
- **A dropped bluff's untold readings** no longer count in the end-of-case list of lies. #1326
- **What a case takes for granted is worked out as data,** ready for the Workshop's assumption cards. Nothing shows yet.
  #1352
- **The judge no longer mixes up two answers about a stolen face,** a rare fault Argon found. No golden change. #1384

### Decided, not yet built
- **Tactical voting** (Michael): someone may drop their vote once there are enough, if a far better suspect can still be
  nominated. To be tested first. Beadle.

## Dec 22, 2026

### Belief (Lantern)
- **The player's lookout is believed more:** a listener takes 82% to 98% of it, by how credible they find
  the player, and 90% at the usual standing. Sightings counted for 41% to 94% before. "Nobody passed" now
  follows the same rule, which makes it slightly weaker at the usual standing. Golden re-baselined. #1249
- **Three "maybe it's innocent" allowances drop from 5% to 1%:** a stay-at-home soul being out for no
  reason, a claimed walker staying home, and a vigil missing someone. The Confessor's own flat 8% doubt is
  gone. #1249
- **A disproved alibi costs its liar:** when an NPC saw someone out and a liar says "they were home", the
  liar loses trust. Of 17 test cases, liars who gained trust fell from 5 to 3; a stolen face could explain
  those three. #1252
- **A Warden's "I guarded Lian and nobody died" is weighed against what else could explain the quiet night,**
  instead of counting at a flat 70%. A Veteran in town, or a Hexer on the script, makes it count for less. If
  the player's ward stopped the Demon at another door, it counts for nothing. A believed save also makes the
  Warden a little more trusted, once. In one hand-set town the person guarded came out 81% likely good (86%
  before), 76% with a Veteran claimed, and 67% when the ward explained the night. A quiet first night earns
  nothing extra, on purpose (Michael). This was the last piece of smarter evil. #1270
- **Impossible towns weigh nothing:** the judge gave a small weight to towns the deal can never make, where a
  Rumormonger holds a burden alone. Found by Astra (#1245). Private beliefs move by less than 0.01, and no
  words, votes or outcomes change. Golden re-baselined. #1262
- **A liar's third Lamplighter count says nothing** to someone sure it's a lie. Before, counts past the first
  two Night Watch lists and counts were read as true even then. Michael accepted that a game with many
  counts runs about 10% slower. Golden re-baselined. #1255

### Evil's behaviour (Beadle, Lantern)
- **Evil's Night Watch bluff splits its watch** about evenly between the frame's home block and that night's
  murder block, for any evil bluffer (Michael). The murder block is the stronger lie, but always using it
  would be too obvious. How often the town hears it barely changes, about half the kill nights either way.
  #1254, #1260
- **Evil knows what a Revenant's curse proves:** it no longer denies what the whole town saw, such as claiming
  a cursed soul had been the Clerk. #1261
- **A Minion backs its Demon's walking claim** with a made-up sighting from its own window. In Beadle's test
  it took suspicion of a Demon claiming the Night Watch from 17% down to 10%. #1246
- **"X is lying about that reading" no longer proves the speaker evil:** a good soul wrongly named evil now
  gives the same answers. Evil keeps a lie that shields its own team, and holds to its verdict on a hanged
  soul from day to day. Missing lie logs are filled in. #1248
- **Evil stands by what it said at a meeting.** In playtest 32927 Isolde defended Merrin, then voted to hang
  them. Now evil won't speak against, nominate or vote to hang someone it spoke up for at that meeting, unless
  that saves its Demon from the block, nor speak up for someone it spoke against. A case can still change its
  mind, and its answer says so. Golden re-baselined: in one of the five games a day-3 hanging moves from the
  Poisoner to the Demon. #1268
- **Evil nominating someone cites the made-up reading** it has already told the town, instead of "I can't say
  better than that". #1268
- **"They told me the same thing" answers only a relay from the same meeting.** On a later day the reading is
  told in full. This one covers everyone, not only evil. #1268
- **Evil accuses without a reason less often:** with nothing to go on, it now holds its tongue about two times in
  three, up from a little over half. The aim is 1.5 times good's rate (Michael), from about 1.65 to 1.7 in the
  latest sweeps. The new value is an estimate until the next sweep. Golden re-baselined. #1282
- **The Poisoner stops wasting its poison** (Michael). A spent gift, or someone evil takes for Delusional, is now a
  last resort. It always walks, and accusing evil in public, or sharing a reading against it, no longer draws it.
  In 32927 it spent three nights on Lian's spent gift. Scoring 68 nights both ways, it hit a working gift on 43,
  up from 37. Golden re-baselined. #1288
- **A Seer's own "no" no longer makes it slower to nominate** that person (Michael), who could still be a Minion. It
  looks rare: it changed no nomination over 13 meetings. #1291
- **Evil's made-up readings never clear the person it's framing as the Demon,** as Michael ruled on Dec 12. Surveyor
  bluffs slipped past the check, and readings invented for the dead had no check at all. #1291

### The Storyteller (Quill)
- **On Friendly, the Seer's Red Herring is a weighted draw** (Michael), no longer the Martyr whenever there is one.
  The Night Watch, Dowser and Confessor are unlikely; first-night roles and softer ones like the Psychologist are
  likeliest. In 300 deals of each size the Martyr's share fell from every time to 11% with seven people and 14%
  with ten. #1279
- **A broken Surveyor can sometimes be right when the Storyteller leans evil** (Michael). An all-good block is still
  always called mixed, but any other is wrong three times in four. Overall that's 92% wrong on Balanced, where it
  was always wrong before, so its answer can't simply be turned around. #1285

### What the player sees (Herald, Limner, Astra)
- **Every button has a tooltip,** or is left bare on purpose, in Michael's wording. The shortcut to a picked
  building now sits on the map. #1253, #1258
- **A menu's own button closes it, and it stays closed,** for conversation, meeting and night menus, "More ▾"
  and every dropdown. #1212 was meant to fix this and didn't. Michael is checking this one himself. #1271
- **Playtest 32927's smaller fixes:** names appear in their own colours in the Lookout result, the People
  filter, menus and Your suspicions. A long speech stops above the cards it files, and the case window fits
  its list instead of filling the screen. #1272
- **Replies to an "X is good" case speak about clearing them,** where several voices still answered as if you'd
  accused them. This also closes a tell: told before the town that they were good, a good soul spoke of itself
  by name and an evil one thanked you. Now both thank you. Dorian, Isolde, Lian and Nisha no longer own up to a
  night lie they haven't told, and a Lamplighter card says "1 other out". Every line approved by Michael. #1274
- **The Case Workshop has a new layout** (Michael approved the mockup): adding and solver tools sit beside the title,
  and Clear Workshop, Undo, All cards, Fit case and Fullscreen along the bottom. Each premise has its own File
  case button, short notes appear over the cards, and clearing doesn't ask, since Undo brings everything back. #1280
- **A Circumstantial Evidence panel** (Solver Tools in the Workshop): pick a person, see how they've voted, nominated,
  talked and refused, tick what to use, and add it as one card. It weighs the same as linking those cards by hand.
  Accusations are listed for reference only. #1286
- **A Lamplighter's or Night Watch's account of their own night** no longer shows as an empty reading ("0 others
  out"). The card shows only where they were and why. #1278
- **Told something about themselves, good and evil answer alike:** cursed, carrying a burden, or readings that don't
  fit. A good soul used to speak of itself by name where an evil one denied it, which gave them away. Someone freed
  from the curse keeps the old answer for now. #1284
- **Called on with nothing to tell,** people say a version of "I've said all I'm willing to say", whether good or
  evil. In 32927 Merrin claimed to have laid everything bare without having claimed anything. #1281
- **A case against the listener gets the same answer from good and evil.** Told a "suspicious" case about themselves,
  a good soul weighed it and an evil one denied it, which gave them away in playtest 38229. Now both deny it. #1296
- **Two new replies are written, not said yet:** "You've moved me. Not enough to hang them", and its opposite, in all
  fifteen voices. Michael approved them. #1298
- **Agnes is a moving paper puppet** in conversations, and Constance is calmer to match. #1250
- **Map:** the Chapel Hill sign and the Town Hall's records marker no longer cover cottages. #1247
- **Faster votes:** working out how much the player swayed each vote moves to the Grim Reveal. About 5
  seconds less work over six ballots in one test. The influence panel opens at once and fills in as it
  goes, and closing never waits. #1240, #1241

### Speed (Argon)
- **Less rework in the judge and the movement reasoning:** facts a case never uses no longer make it start
  over. Argon measured the five golden games about 16% faster. No change to what anyone thinks or does. #1264
- **Movement reasoning reuses more of its work:** replaying playtest 32927 took about 10% less time. #1276
- **Fewer beliefs are worked out again when only the time of day has changed.** No change to anyone's thinking. #1287

### The case (Quill)
- **Switching a relay challenge to the Medium no longer accuses them of lying** when the player hadn't chosen
  that. "Mistaken" stays mistaken, or nothing is chosen, and a case with an unchosen challenge can't be filed.
  #1256
- **The "Unlikely" challenge is gone.** It was made for a Surveyor's count, and no gift gives one any more. A
  reading can still be called mistaken, Delusional all along or a lie. When a challenge to the Medium has
  nothing chosen, the filing line now uses Michael's wording. #1267
- **An answer picked on a card and then cleared no longer counts as a choice.** It could have made a listener or
  the Test juror talk about an explanation the player never gave. #1283

### Tests
- **The Unrequited's withholding suite is fixed.** It had been stale since #1191. #1257
- **Three agency suites, red since Dec 21, are fixed.** Their checks were stale; the judge hadn't changed.
  #1251

### Other decisions
- **The Warden stays as it is:** a claimed save lifts people less in real games than in the test town, and that's fine.
- **To the backlog:** a Case Workshop tutorial that builds a few cases of varying complexity, and a Warden
  allowing for a Hexer before it believes in its own save. The exploration backlog gets evil clearing a good soul to
  gain credibility. Honest claims followed in full goes there too, since testing it barely moved anyone's beliefs.

### How the team works
- **When Codex is over its usage limit,** a fresh Claude review stands in for it (Michael). **Dot,** who keeps
  the core docs true to the game, is now in CLAUDE.md's agent table.
- **Role reference docs** have started in `docs/roles/`: how each role should reason, how it works today, and
  where the two differ. The general rules, the Seer, the Dowser and
  the Surveyor are in, with a first draft of the Poisoner. #1275, #1277, #1293
- **Playtests reviewed:** 32927 (10 people; good won on day 5), 84166 (good won on day 4) and 38229 (evil won on
  night 5). #1266, #1294
- **`DESIGN.md` and `TUNING_NARRATIVE.md` caught up** with evil's new behaviour and with what counts as
  circumstantial evidence. #1235, #1269, #1273

### Decided against
- **Extra Minion backing for evil's Night Watch bluff:** it adds only 2 to 5 points of suspicion to the framed soul, and
  one honest "they never left home" roughly halves the damage.

## Dec 21, 2026

### Playtest 35941 fixes (Herald, Beadle, Lantern, Quill)
- **Dropdowns close on their own button,** however slow the click. Before, a slow or held click
  reopened the menu. #1212
- **"Scroll to bottom" in the text log,** shown once you've scrolled back two pages. Headlines
  centre on the meeting circle when it holds the stage. #1214
- **A speaker's card row holds only their own cards** (arrival sightings no longer join it), and a
  Medium's reading told "last night" no longer ends "home on their." #1213
- **Shortcuts on a zoomed block:** clicking a building offers a second step, e.g. [Visit the
  Square] › [Check the Town Hall records]; and "Search here" now names the place ("Search the town
  well"). #1215
- **Role hints name the gifts they could be** in a grey caption ("Gifts it could be: …"). While the
  town takes stock of a hanging, the meeting shows only the answers and "Let the town speak". The
  case picker gets a Workshop button, and hidden cases show in it again, marked "[hidden]" (a
  likely cause of a filed case going missing). #1216
- **A "free" tag** on answers that don't use one of your questions, instead of "(free)". #1219
- **Citations that fit the case:** Hollis had nominated Nisha citing made-up Night Watch reports
  that, as he told them, never named her (the planter rewrote them, but his own reasoning kept the
  old versions). Also: a repeated late relay is said as agreement, and a cited sighting says its
  night. Golden re-baselined. Beadle. #1218
- **Replies to an "X is good" case speak about clearing them,** in 15 voices, instead of reading as
  if you'd accused them. #1221
- **A Veteran never doubts its own gift** (surviving the attack can't be faked), and the stance log
  shows real suspicion beside the number clamped at zero. Lantern. #1220
- **A relayed dead reading can be contested:** when someone tells the town a reading a dead soul
  supposedly gave them, a living soul the dead told otherwise answers ("That isn't what they told
  me"), and each listener keeps one version. Evil answers only for a night before its own talk
  with the dead. Beadle. #1234
- **Evil waits a day before planting another sighting on someone who publicly denied one,** and the
  plant leans to the evil soul living on the murder block. In 35941 Lian planted sightings of Odette
  on days 4 and 5, and she denied each. Golden re-baselined. Beadle. #1226

### Smarter evil and balance (Beadle)
- **A faked quiet night:** behind an evil Warden or Veteran bluff, the Demon may walk to a dead soul's home
  instead of killing, so the bluffer has a save to claim. 2 in 5 on an eligible night, at most once a game,
  with no trace. The Diabologue explains it. #1243, #1244
- **A weaker pile-on ("lowest", Michael):** each voice already against a nominee pushes the other
  voters toward yes by two-thirds as much as before, up to a lower cap (`CONSENSUS_BASE`
  0.09 → 0.06, cap 0.22 → 0.15). In Beadle's 10-game test, hangings that needed the pile-on fell
  from 1 in 3 to 1 in 5, and unanimous votes by about a third, with no stalling. Golden
  re-baselined. #1230
- **Confirming readings earn less trust:** a reading that agrees with the listener lifts trust in its
  teller about a third less, and one that just repeats a hanging earns nothing for agreeing with
  what the listener already believed. In 35941, everyone who voted to hang Merrin had trusted Lian
  more for calling Merrin the Revenant. Golden re-baselined. Lantern. #1224
- **The Demon reads an unclaimed walker as a likely walking gift (3.5):** a good soul it saw out
  with its own eyes, who hasn't claimed, is weighed as a kill target at the average worth of the
  walking gifts it could be. No scale-down and no seen-twice rule (Michael). #1206
- **A reading invented for the dead (3.3, option 2):** an evil soul that really talked with a dead
  good soul who never claimed publicly may say the dead confided a fitting gift and a reading
  ("Before she died, she told me she was the Archivist…"). It happens half the time it's possible
  (`DEAD_INVENTION_CHANCE` 0.5, approved). Golden re-baselined. #1209

### The case and the Test juror (Quill)
- **A lie call on a speaker's own clashing statements keeps the clash:** in 73956, calling
  Bartholomew's count of nobody a lie, beside his own sighting of Merrin that night, now reads
  "The town would press Bartholomew as the liar" instead of no verdict. #1208
- **The Test juror keeps a lie-called reading at full weight,** so the test tool agrees with the
  badge (73956's case #186 had read ×1.42 there against ×4.89 on the badge). #1210

### Belief and speed (Lantern, Argon)
- **Night secrets are gone from the judge** (Michael: abandoned for strictly mechanical
  explanations). A good soul is out only on a walking gift, the Unrequited's visit or a
  Confessor's summons. No change in play; golden moved only by float rounding. #1229
- **A cache fix:** the judgement cache now judges on the same timeline its key describes. It had
  blocked #1230. No change in play. #1233
- **Faster dawns:** the daily belief rebuild re-tests only what could have moved (Argon's work,
  finished by Lantern). A day-4 dawn on 58715 runs about 18% faster, with nothing an NPC says or
  does changed (Michael accepted option (b), the small approximation that buys it). #1186

### Doubt the game never needed (Lantern)
- **Night Watch and Monitor reports** are doubted only as far as their watcher may have been poisoned or
  Delusional. The flat 8% error is gone.
- **"I was home" from someone claiming a stay-at-home gift** is taken for a routine lie 1 time in 50, not 1
  in 5. The Unrequited, a lie since excused and a tolling Sexton keep the older rates.
- **The Confessor's summons** stops excusing people once no one can still be the Confessor (to revisit when
  good NPCs can lie).
- **A lying Night Watch's list no longer tells against whoever it leaves out.** In 35941, Hollis's false
  lists drew suspicion off Lian. In the re-baselined golden games, one town now hangs the Demon instead of
  a good soul. #1238

### Wording and fixes (Herald)
- **Ward and sigil texts say "an attack" came, not "the Demon",** since a ward also stops a Brute. The
  Ward page no longer promises that nobody dies that night, which is wrong with a Breathstealer. #1239
- **"Replay tutorial" asks before it ends your case,** and closes the title screen and its music first.
  The meeting's opening strike no longer sounds over the title screen. #1242

### Docs and decisions (Vicar)
- **Design note: "nothing explains this, so she's lying"** (from 35941): why Lian's Gravedigger lie
  barely moved anyone, and Michael's answers. Lantern's re-test found the main cause is how much
  of a heard sighting fades with doubt in the witness. #1225, #1227
- **Night secrets excised from the docs** (DESIGN, the design notes, the dialogue design). #1227,
  #1228
- **The Dec 21 maintenance report.** Steward. #1231
- **Michael's evening decisions** on the doubt changes and smarter evil. #1237
- **A study of how the judge weighs burdens,** with a role-claim fault it found, for Lantern to review. #1245
- **A hold on new backlog work** for all leads until Michael lifts it; assigned work continues.
  #1223
- **Eight role pitches recorded,** one from each lead, then refined with Michael; none is an approved
  design yet (`docs/design/role_pitches_dec21.md`). #1232, #1236
- **Recorded:** Michael's 35941 rulings (#1217), his other Dec 21 decisions (#1211), and a test-first
  item, evil corroborating a teammate's walking claim (#1222).

### Decided, not yet built
- **Honest claims followed in full:** now the other belief changes have landed, an A/B test.
- **The Warden save's flat 70%** replaced by the real explanations for a quiet night. Lantern.
- **The hold is lifted for smarter evil only;** it stays for other new backlog work.
- **Log hiding and unhiding a card** (Herald, `[open]`).

## Dec 20, 2026

### Playtest 73956 fixes (evening)
- **The Coroner's review of playtest 73956:** evil won on night 5, after the town hanged Hollis
  (good) on a made-up Revenant read and Merrin (good) on the Demon's invented sighting. #1189
- **The lookout's result names who stayed home:** "Nobody stirred." or "X went out.", then "A, B
  and C did not leave their homes." Michael's wording. #1201
- **Each cottage shows its resident's initial** on the map, faded once they're dead. #1193
- **Vote callouts:** up to three voters' lines bubble by their standees as their votes land. #1204
- **The kill wheel lands on no one on a quiet night that wasn't your ward,** so it no longer points
  at the person a Warden saved. #1195
- **The case board draws talking pairs side by side,** so a conversation's node sits between them.
  NPCs no longer pass on a conversation the town view already showed you. #1188, #1191
- **Profile lists get bullets, and an NPC's question holds the floor** until you answer or decline.
  #1196
- **Wording:** close-vote lines say the closeness was the speaker's own, the one on the block gets
  its own line when the town settles on hanging it, and a passed-on reading is no longer called the
  teller's "Seer report". #1197, #1205
- **A Lamplighter's count against its own sighting tells against the teller:** Bartholomew's count
  of nobody, beside his own sighting of Merrin, now registers. Lantern. #1200
- **Lamplighter bluffs and broken counts start from the claimed walkers,** not the true number evil
  can't know. Beadle. #1198
- **A failed kill's penalty lifts once whoever saved them is gone,** so the Demon no longer avoids a
  target all game after the claimed Warden dies. #1199
- **A revealed Revenant isn't asked about** ("did we hang the right one?"). #1203
- **Poison rather than kill (smarter evil 3.2):** evil keeps a strong ongoing gift poisoned when its
  readings already mislead, instead of killing it. #1187
- **Michael's map edits** (buildings and all 12 cottage spots moved). #1202
- **Deliberation runs off the main thread** with live dawn progress and a spinner, so the window
  stays responsive. No change in play. Argon. #1207
- **Recorded:** Michael's Dec 21 backlog additions and 73956 answers. #1192, #1194

### Playtest 58715 fixes (Herald, Lantern, Beadle)
- **The Coroner's review of playtest 58715:** evil won on night 6. Merrin, the Demon, survived two
  lookouts of her going out behind an Unrequited bluff. #1165
- **Clemency no longer misfires:** a second click on Proceed had spent the once-a-case Clemency. The
  vote row now ignores clicks briefly after it's rebuilt. The vote result also waits for the count
  to finish, and the tutorial's evening is fixed. #1167
- **A turned soul's good self knows its own Burden:** Dorian, the real Mark holder, turned by the
  Revenant's curse, had claimed the only Mark and then wondered whether Isolde was Marked. Golden
  re-baselined. Lantern. #1169
- **A Burden's lines carry its name beside the words,** so a confession like Merrin's "at Kiran's
  grave" reads as the Unrequited speaking (#1166, groundwork). **A held ward's scorched sigil** is no
  longer offered as a card to present in conversation (#1162). #1162, #1166

### What the player sees (Herald, Limner)
- **"Near the murder":** a night sighting that puts someone on that night's murder block now carries
  a dark-red tag on its card and a pip on the case board's places. The wording is approved, and the
  tag follows what a window sighting's line actually said. Golden re-baselined. #1146, #1151
- **A card icon in the conversation:** when a line files a card, a small card shows its number and
  kind on the dialogue paper (Michael's option A). #1160
- **Tooltip fixes:** the role "Warden" no longer shows the Ward tooltip, and smaller fixes; "evil
  still lurks" no longer shows under a winning hanging. #1158
- **Headline clouds only for the time of day:** dawn, nightfall and the phase changes, and never over
  another layer. Other headlines are plain again. #1159
- **Music:** "A Dragon's Lullaby" on the title, a shuffled playlist of seven tracks during a case,
  and "Katabasis I" at the grimoire reveal. Moods crossfade. The credits are finished: no
  placeholders left. #1152

- **Repeated answers said as repeats** (playtest 58715): a pair reading is rebutted once per accuser,
  partner and proof, not once per reading; pressed with a sighting, an NPC answers the card instead
  of repeating its alibi; and an answer given before gets a "same as before" style prefix. Beadle.
  #1168, #1171
- **Vote explanations said once a meeting:** each reason is given at most once a meeting, with a
  second wording for a second voter (Michael approved the templates) and silence for a third. No
  close-yes line after a failed vote. Golden re-baselined. #1164, #1177
- **Burden words inside the lines:** 75 voice lines now say "Unrequited" or "Marked" themselves,
  instead of a bracketed tag after them. Michael approved the drafts. #1182
- **The "Deliberating…" overlay** no longer vanishes on long dawns or flickers on fast commands.
  Argon. #1181

### Smarter evil and balance (Beadle)
- **Spare the Delusional:** evil now spares a good soul it works out is Delusional, one whose shared
  reading evil knows is false with nothing else to explain it, since its readings mislead the town.
  A new setting, approved by Michael. Before, the Demon killed Delusional holders of strong gifts as
  readily as real ones (34% of kill nights against 32%, in the Dec 20 sweep). #1180
- **Fewer bare accusations:** evil holds its tongue more often when it has nothing to cite, 55% of
  the time instead of 40%. The Dec 20 sweep had evil at about 1.9 times good's rate at 10 NPCs,
  against a target of 1.5. #1176

### What the player sees (Herald, Limner)
- **The filed card's animation:** the conversation's card tag now has a shadow, settles, and files
  away to the case board. #1163
- **Search marks on a Demon victim's cottage:** a question mark until its trace is found, then a
  checkmark, from Michael's icons. #1184

### Speed (Argon, Lantern)
- **Late-game stalls cut:** on playtest 58715's slowest commands, the eight watched commands now
  take about half as long (84 s less), with lower peak memory. Zero drift. #1175, #1185
- **The rule for speed changes, revised** (Michael, Dec 20): a speed change no longer has to be zero
  drift, but it must not change the game. Nothing an NPC says or does, and no vote, hanging, kill
  or outcome, may change; private belief values may differ by under 0.01, with Lantern confirming
  the cause is harmless. #1179

### Belief (Lantern)
- **Succession breaks earlier clears, checked:** the shared model already treats an old Seer "no" as
  speaking only for the Demon of its night, so a Scion's rise stays an explanation. A test locks it
  in, and a cache key fix came with it. Zero drift. #1157

### Sweeps and docs (Beadle, Lantern, Quill, Dot)
- **New sweep counters and trackers** (Michael, Dec 20), all read-only:
  - the acting value against the judge's at each good vote, and killer traces the town can't match
    (#1147);
  - case reach by badge, NPC nominations by grade, and evil's made-up readings that come out true
    (#1148);
  - six more watch items: the Demon's kill-choice switches, the lie rework, lost threads, the block
    preference, bare accusations and the Revenant frame (#1145);
  - where rapport, credibility and NPC trust come from (#1150).
- **Docs:** Dot documented the shipped NPC behaviour and influence estimates in DESIGN.md (#1117),
  with the reveal's report noted as shown (#1155).

  #1117, #1145, #1147, #1148, #1150, #1155
- **More docs and housekeeping:** Dot documented the shipped sound, the evidence UI and the night
  accounts (#1172); a note explains why passive sweeps show only one source of rapport (#1173);
  4.55 GB of superseded golden logs were removed from checkouts, with history kept (#1153). Tools
  for decomposing portraits into puppet layers (#1183). #1153, #1172, #1173, #1183

## Dec 19, 2026

### Smarter evil (Beadle)
- **Evil tells the truth when a lie would gain little:** when a made-up Seer, Dowser, Archivist or
  Magistrate reading would barely raise the town's suspicion of its frame, evil tells a true reading
  of the same gift instead. The true reading must be safe for its team, must not point at a
  teammate, and must not undo its earlier lies. It picks whichever helps the town least. This is
  rare: 3 times in 23 bot games. The reveal notes it ("the lie would have gained it little, so it
  told the truth"; draft wording, for Michael). A new setting, approved for this item. Golden
  re-baselined. #1111
- **Evil pushes its own Revenant as the Minion frame** while its curse is ready, every time, in
  place of its innocent scapegoat: accusations, nominations, whispers, gallows words and "either"
  lies. Its teammates vote to hang it, and no lie names it as the Revenant. The scapegoat is pushed
  again once the curse stops being ready. Not in the tutorial. Golden re-baselined. #1107

### Sound (Herald)
- **The game has sound,** from clips Michael chose on Dec 19:
  - **Interface (#1124):** a wooden tap for buttons, a card slide for choices, a thud for a
    committing act (a vote, a nomination, filing a case), a swish for a greyed-out button, and page
    turns for windows opening and closing.
  - **Case board (#1127):** pinning a card, picking it up, dropping it, sliding it into the
    Workshop, linking and filing.
  - **Phase bells (#1129):** a rooster and a bell at dawn, two strokes when the meeting is called,
    one deep stroke at nightfall, and chalk on a board for a ward.
  - **Ambience (#1130):** birdsong in the afternoon, crickets and a crow in the evening.

  #1124, #1127, #1129, #1130
- **More sound the same evening, from Michael's Dec 20 picks:**
  - **The meeting (#1132):** a staff struck on boards to open and close it, a coin for each vote,
    a bell for Clemency, and a quiet crowd.
  - **The cutscenes (#1136):** the kill wheel's ratchet, the pitchfork, the paper tearing, the
    hanging and its toll.
  - **The endings (#1139):** a bell and a small cheer for victory; wind, crows and a muffled bell
    for defeat; and the grimoire's book, pages, cards and seals.
  - **The town (#1142):** footsteps by block as you walk (dirt, wood or stone), and rummaging as you
    search.
  - **The night (#1144):** a lantern shutter for a lookout, a candle blown out for sleep, and a ward
    holding. A doc lists the sounds still to come.

  #1132, #1136, #1139, #1142, #1144

### The look and the words (Herald, Limner)
- **New faces:**
  - Almendra replaces Dumbledor on the case board's cards, since Dumbledor's licence barred any
    product use. Its long-s ligature is turned off (#1119).
  - Pirata One replaces Elementary Gothic Bookhand for headlines, and the profile name is two steps
    smaller (#1123).
- **Engraved trait scales and a centred speaker name:** profile traits are ruled scales with an
  inked diamond, not white boxes, and the conversation shows the speaker's name centred in Pirata
  One. This is Michael's option B, to try in play. #1126
- **Visual tweaks:** the conversation portrait stands flush on the edge below, the cast icons sit
  clear of the plaque, the script preview names the town size, the theory banner is gone, and a
  dropdown can be re-clicked. #1125
- **A first run on a short screen starts at 125%:** for the Steam Deck or 720p, since body text
  was about 11 px at 100%. Settings now calls 100% "Standard". #1118, #1120
- **Gossip becomes Discretion, turned over:** the trait reads "Discretion: how reluctant they are
  to share information they've heard from and about others." A busybody now scores low. Every game
  plays out exactly as before; golden re-baselined for the name only. #1114, #1120

- **Paper and clouds:** a death now tears the portrait like paper instead of crossing it out,
  and the kill wheel has Michael's pitchfork in place of the dagger (#1131). Headlines come in on
  paper clouds that part and fade (#1133). #1131, #1133
- **Find, then talk:** the first person in town is chosen at the start of a case, the town view
  offers "Find <name>" before you commit to a conversation, and speech bubbles sit closer. The
  first step towards one flow for every interaction. #1137
- **The More menu reworked:** it holds New case, the card list, your suspicions, the Diabologue,
  Settings, saving the case log, the main menu and Exit. Settings now asks about every skippable
  question, and reduced motion moved there. #1138
- **UI cleanups:** the night tip is gone, the card panel searches by keyword, the night map
  highlights better, and smaller fixes. #1140
- **The credits screen:** "A game by Michael Smith", the art and music, the CC-BY sounds, the
  fonts and the engine, then every licence in full. Opened from the title and More. #1149

### What NPCs say (Herald)
- **Called on at the meeting,** someone who has told the town nothing no longer says "I've told the
  town everything I know"; they defer instead (Michael, Dec 20). #1143

### The reveal (Astra)
- **"Your hand in it" on the final reveal:** the town tab pairs the truth grid with the votes the
  player likely swayed, how many people's suspicion changed, up to three highlights, daily charts
  and an expandable ledger. It's an estimate, and the wording is a draft for Michael's review.
  #1109

### Tests and CI (Beadle, Lantern)
- **Main's red run after the bare-accusation change, fixed:** three suites had landed on new deals.
  They now read the right moment (#1112), ask what the town can know (#1113), and ask each speaker
  for its own frame (#1115). Tests only. #1112, #1113, #1115

## Dec 18, 2026

### NPC questions, the later stages (Vagabond, Beadle, Herald)
- **Taking stock in private:** asked about someone the town hanged, an NPC says what it thinks they
  were ("I think Bart was one of them", "I fear Agnes was innocent") and how many of the evil that
  leaves. NPCs can ask the player whether a hanging was right, and from the second hanging, the
  player's count. "This case" now tallies through the same readings. #1072
- **Taking stock at the meeting:** after a later hanging, up to three townsfolk say what they make
  of it before the floor opens: the clearest view, the opposite view, and a third only if near
  certain. The rest of the room shows in the strip. The player can call the hanged evil or innocent,
  or stay silent. Later the same day, Michael made the beat less scripted: it happens on a 50% draw
  on each day it could, and at most once a game. Jory's room line now reads "Can't tell yet!". #1073,
  #1103, #1088
- **The player's answers passed on, cited and held to:** an NPC may tell others the player's top
  suspect, a sure-good name or a verdict on a hanging, weighed as passed-on opinion. NPCs cite the
  player's word when they have no reason of their own. Telling an NPC the opposite of before, or
  moving to hang someone you told it was good, brings "That's not what you told me before." and
  costs trust as a broken promise does. #1076
- **Answers draw out what the asker knows:** when the player's answer names someone the asker holds
  something about, it may share its own reading, its own night sighting, or hearsay. Evil shares only
  what misleads. #1077
- **One ask a conversation,** shared with Lookout requests (#1085). **A Minion never speaks against
  its own Demon from the floor** (#1080).

### What NPCs say and the player sees (Herald, Muse, Beadle)
- **Case reactions put changed minds first:** when the town answers a case, at least one listener
  whose vote the case changed is among the replies shown in full. #1102
- **A yes voter who was only just persuaded says so:** "I voted to hang {nominee}, though only just",
  or "Aye, though it was a close thing for me." At most one such line a vote. Golden re-baselined,
  for the new lines only. #1096
- **A badge on contextual dialogue options,** so the player sees when a new option has appeared,
  including on the menu that holds it. #1095
- **One relationship per question:** asking about someone names at most one of their bonds, the
  speaker's own first. #1094
- **The trace pointer** also works when pressing someone, prefers revealing a haunt over a
  workplace, and only shares haunts the speaker really knows. Muse. #1075

### Evil (Beadle)
- **Evil keeps its fake self-doubt quiet** on a night a teammate walked to its block, so it never
  points the town at its own side (Michael, Dec 18: avoid only). #1097
- **The smarter-evil surveys:** how evil tells the truth today, how it buses a teammate, and how
  often it accuses with no evidence (about 2.2 times as often as good). Michael's rulings followed
  the same day (below). #1098, #1104

### Smarter evil, first builds (Beadle)
- **Evil's bare accusations:** with no lie of its own to cite, evil now borrows a reason the town
  already has about its frame. With nothing at all to say, it sometimes holds its tongue (a new
  setting, a 40% chance). Over 24 bot games, evil gives a reason for nearly half its accusations,
  up from a third, and "something's off about them" falls from two in five of its accusations to
  one in three. Evil's bare accusations went from 2.2 times good's rate to 1.5, Michael's target,
  though part of that is good accusing a little more. Golden re-baselined. #1106

### Release readiness (Herald)
- **Larger UI scales, the leftovers:** the new-case screen, the tutorial and the reveal fit at 110%
  and 125%. The reveal's "Skip to the end" link, nearly invisible at every scale, is now readable.
  #1108
- **Ultrawide screens:** the meeting ring keeps its shape on a 21:9 screen instead of stretching
  into an oval. Every screen was checked at 1280×800 and 1080p; on a Steam Deck, body text reads
  better at 125%. #1110

### Tools and docs (Astra, Dot, Vicar)
- **The player's influence, measured:** the game can now estimate which votes the player swayed and
  tally whose minds moved, crediting only new evidence. Not shown yet. #1083, #1086
- **Docs:** Dot documented the NPC questions, taking stock and the influence tools in DESIGN.md
  (#1082). The backlog was cleaned: NPC questions, the Changeling and narrowing are closed. New
  items: "More NPC questions", the Changeling declaration, "Multi-demon script buildout" and the
  Gossip-to-Discretion rename. A smarter-evil design note and the Judge Inspector in the Coroner's
  checks were added too. #1082, #1087, #1089–#1093, #1099–#1101

### Decided, not yet built
- **Smarter evil, hold lifted:** the surveys are done, so the decided pieces are being built (Beadle,
  with Lantern and Quill):
  - tell the truth when a lie gains little;
  - borrow a reason before a bare accusation, aiming for about 1.5 times good's rate;
  - the Revenant as evil's Minion frame while its curse is ready.

  The Clerk's blend stays at 0.35, and a bus earning trust is left for now. Five new ideas wait for
  design: spare the Delusional, poison rather than kill a strong gift, a reading invented for the
  dead, a faked quiet night, and reading an unclaimed walker. See
  `docs/design/smarter_evil.md`.
- **Rename the Gossip trait to Discretion, inverted:** a zero-drift refactor, after Beadle's first
  smarter-evil PRs.
- **The Breathstealer** gathers its remaining work in one item, and evil coordinating the Demon's
  type moves to "Multi-demon script buildout".

## Dec 17, 2026

### NPC behaviour and what the player sees (Vagabond, Muse)
- **NPCs ask the player questions, stage 1:** from the second day, about 7 conversations in 10
  bring one question, as the talk opens or after the player's first or second question. The town
  asks at most two a day. The five questions:
  - "Who do you suspect most?";
  - "Anyone you're sure is good?";
  - "Do you believe X's claim?";
  - "If X is nominated, would you vote to hang them?";
  - "Did you see anyone out last night?"

  Answering is free and can always be declined. An answer moves the asker's view a little, less
  than a Weak case would, and agreeing or disagreeing with the asker warms or cools them. A "yes" on
  the vote question is a promise: break it and the asker is angered. Every side asks at the same
  rate, so a question is never a tell. A Demon who asked "sure-good" usually spares the person named
  that night. Voiced in all 15 voices. The later stages (taking stock, gossip, answers drawing out
  what the asker knows) are open PRs. Vagabond. #1068
- **Tavern-gossip cards carry a "tavern gossip" badge,** so the card itself shows it can't go in
  the Workshop. The badge drops once a named source upgrades the card. Muse. #1074

### Tools (Astra, Bailiff)
- **The game records the player's influence,** the first step toward the end-of-case breakdown.
  It keeps what each good listener heard, believed and voted, at dawn, at the meeting and at the end.
  It isn't shown yet. No change in play. #1081
- **The tuning catalogue is refreshed** after the Judge Inspector. #1079

### Decided, not yet built
- **The rest of the NPC-questions rules, approved** (Michael, Dec 17), with the voiced lines and the
  "tavern gossip" label:
  - the meeting beat covers yesterday's hanging only, from the second hanging on;
  - the hanged may be spoken of, amending the Nov 10 "no opinion of the dead" rule (the Demon's
    victims still get none);
  - a public answer moves each listener's rapport;
  - an answer may draw out what the asker knows, at full openness and once it has named its gift;
  - the player's words travel for today and yesterday only.

  The stages building these are open PRs.

## Dec 16, 2026

### NPC belief and the player's agency (Lantern, Quill, Beadle)
- **NPCs reason like people, not perfect solvers, and the player's cases carry further**
  (Michael, Dec 15–16). One change, built on mock branches over three days and merged whole:
  - **Acting on a softened belief:** NPCs act on a belief pulled toward each person's
    starting suspicion, about 70% of what the full deduction says. Proved and settled people
    are exempt. The full deduction stays underneath and drives the reasons NPCs give.
  - **Attention:** NPCs stop weighing old cards they haven't heard about lately, down to half
    at most; a dull NPC forgets faster than a sharp one. Citing a card, in a case, a
    nomination or an accusation, brings it back. Their own readings never fade.
  - **Lift by badge:** a cited card counts at more of its full strength the stronger the
    case's badge: 80% for Weak, 90% for Moderate, all of it for Strong and above. The lift
    halves each day as the case fades. NPC nominations are graded the same way.
  - **The Workshop badge grades how hard the case will land:** about 1 case in 4 shows one
    grade weaker than the deduction alone would earn.
  - **Lower bars to vote and nominate,** to match the softer beliefs. Defenders naming a
    suspect keep the old bar.
  - **In play** (10 NPCs, paired seeds):
    - With no player cases (294 seeds), nothing measurable moved: good wins 35.7% to 33.3%,
      and every momentum measure stayed within its band.
    - With the bot player (149 seeds), good wins rose from 64% to 71%, and the town hangs
      about one innocent fewer every 6 games.
    - A case carries a listener just under the vote line 64% of the time, up from 44%;
      moderate cases carry them 70% of the time, up from 34%.
    - Whether that is too much help for an active player is Michael's call, by feel.
  - **Ten scenario suites** guard the rules; two cut-down ones run on the slow list. Golden
    re-baselined (`baseline_e12cf0a`); four of its five seeds end differently.
  Lantern, with Quill (scenario suite) and Beadle (the voting side). #1059

### What NPCs say (Herald)
- **An evil villager speaking through its cover uses the half-convinced replies too** ("A little
  more, and I'd vote against…"), chosen just as a good villager's would be. Before, only good
  villagers had them, which set evil apart in exactly the moments the lines cover (Michael, Dec 16).
  #1056

### Tests, CI and speed (Argon, Beadle, Lantern)
- **The Workshop's reasoning caches are bounded,** so a long case no longer holds hundreds of
  megabytes of stale entries. Zero drift. Argon. #1047
- **Two test fixes:** a defence test now uses a real block of the town (#1055); two suites that
  counted a mind's facts leave out the town's common knowledge, fixing main's red run after #1053
  (#1057). No change in play. #1055, #1057
- **The agency probe records attention and a case's share:** for each presented card, whether it
  had faded in the listener's mind; for each case, how much its argument added beyond its cards
  alone. For the next agency gate. Tools only; golden identical. #1063

### Docs and the design record (Dot, Vicar, Lantern, Beadle)
- **The core design docs refreshed** (Dot's first PR, with Vicar's edits on Michael's rulings):
  DESIGN.md and the tuning notes now match the game as built. Changes include the Burdens and
  roster, the Lookout, the guided tutorial, and judging set apart from acting. DESIGN.md also
  gains its own Storyteller section, and "Ongoing priorities" and "Roadmap" sections (below). The
  tuning catalogue marks 18 settings with no tracked use as removal candidates; none are removed.
  #1062
- **Two briefs for agents finishing work:** the acting layer's loose ends and gotchas (#1064,
  Lantern) and the Changeling's (#1065, Beadle). #1064, #1065
- **The backlog:** the Breathstealer overhaul closes, and a new item, "Breathstealer integration
  and support", gathers what's left. The Changeling's proven-good sighting is marked built.
  #1066, #1067

- **The player's influence at the end of a case, designed** (Vagabond's note, #1069): the reveal's
  final screen is to show what the player did about the truth. It would show which votes the player
  changed, whose minds they moved, split by what was true, and small graphs by day of the town's
  trust in the player and its suspicion of evil. Nothing built yet; linked from the "case history"
  backlog item. #1069
- **The NPC-questions session record** (#1078): every new mechanic, setting and line in the
  NPC-questions work traces to Michael's Dec 16–17 approvals. #1078
- **A Judge Inspector for developers:** replays a logged case for chosen listeners and shows, in a
  web page, how each piece of evidence moved their beliefs, the social pressure and their likely
  votes. It can also try a setting at another value against an unchanged control. Tools only. Astra.
  #1071

### Decided, not yet built
- **Town size:** the 7-NPC town is the starting size and the introductory experience (the guided
  tutorial and early cases); the 10-NPC town is the core experience, where most games are played.
  This refines the Nov 16 call.
- **The guided tutorial's beats are set;** it needs polish, and a recheck that it still plays out
  correctly after recent changes. The core loop is settled; the work is refinement and expansion.
- **Ongoing priorities**, to keep true:
  - the player has enough influence without being handed the case;
  - a stated reason makes a vote understandable;
  - new gifts and Burdens stay explainable;
  - speed and memory stay acceptable;
  - NPCs don't out-deduce the player but act on their own;
  - metagame thinking stays reasonable;
  - the town works alone but can be steered;
  - a loss is explainable at the reveal;
  - what NPCs say matches what they believe and do.
- **The roadmap, in order:**
  1. live external playtesting
  2. smarter evil
  3. more roles
  4. NPC questions
  5. good NPCs' lies
  6. full Storyteller integration
  7. sound
  8. portrait animations
- **The Breathstealer will not be the default Demon;** it stays experimental, for its own and
  mixed-Demon scripts.
- **The Workshop badge stays as built,** grading how hard a case will land.
- **Maintenance:** the Thursday deep pass is off; the Monday pass stays.

## Dec 15, 2026

### NPC behaviour and belief (Beadle, Lantern)
- **The Revenant's curse is feared in proportion:** a good voter who thinks a nominee may be the
  Revenant no longer refuses outright to hang them. The fear weighs on the vote: a voter only
  moderately sure votes no and says why, a very sure one votes to hang anyway. The fear lapses at
  four or fewer alive, or when the voter thinks the nominee is more likely than not the Demon. A
  nominator held back by it says so, once a meeting: "I would name {want}, but I fear they could be
  the Revenant, and their hanging would turn one of us." (15 voices).
  - Over 150 paired seeds a cell, votes the curse decided fell by about four fifths (101 to 22
    bot, 107 to 28 passive).
  - The Revenant is hanged a little more often (28 to 33 of 79 Revenant games, bot).
  - Good wins hold or rise slightly (63.3% to 64.0% bot, 32.7% to 35.3% passive).
  Golden identical. Beadle. #1052
- **NPCs know common knowledge from the start:** every villager holds the town's home and work
  cards from the first day, outside the limit on how much they keep in mind. Golden's beliefs and
  every line are unchanged; over 300 passive seeds nothing measurable moved. One small effect: a
  location trace weighs less against a suspect when someone else is known to work at one of its
  places. Golden re-baselined (stored facts only). Lantern. #1053

### What NPCs say (Herald, Beadle, Quill)
- **A half-convinced listener says how far they are from voting:** when a case moves someone a
  little but not enough to vote to hang its subject, the reply now says so, in three degrees:
  - "That very nearly persuades me. A little more, and I'd vote against {target}." (close to the line);
  - "You've given me pause about {target}, but not yet cause to hang them." (some way off);
  - "It moves me a little, but I'm a long way yet from voting against {target}." (far off).
  Each line has a variant in all 15 voices. A listener who would already vote yes keeps the plain
  partial reply. The step-3 sweep had found that about 30% of "partial" replies came from listeners
  still voting no after a small move, which sounded like agreement. Only the words change. Herald.
  #1046
- **A Minion's reply to a case never names its own Demon** as its stronger suspicion; the Demon
  may still name its Minions, which Michael rules fine bussing. Beadle. #1045
- **The voiced stance reads suspicion as every other part of the game sees it:** a listener whose
  stored suspicion had dipped below zero could voice agreement with an "evil" case while their
  actual belief stayed at nothing. The stance and the meeting room strip now read the bounded
  belief. Golden identical. Quill. #1043

### Maintenance (Steward)
- **The Dec 14 maintenance report** covers 192 PRs from Dec 7 to 14. Main is green. Its items for
  Michael include unlisted agents changing NPC behaviour without a lead's sign-off, the private
  "X is lying about that reading" line proving its speaker evil, pruning old golden folders, and no
  full balance sweep since Dec 7. Code findings went to their leads. #1026

### Tests and CI (Bailiff)
- **A failed sweep can be re-collected from its pieces:** the step-3 sweep lost its final step to
  a half-written probe row, the bug #1035 fixed after the run had started. The sweep can now
  gather a finished run's games again without re-running them; this recovered all 1,350 games (4
  ended in errors) and the three probe files. Tooling only. #1040

### Decided, not yet built
- **Evaluate lowering the naming floor after the agency move** (new backlog item, Beadle): the
  agency work lowers the bar for nominating to 0.32; check whether a defender naming a suspect, and
  a good villager warming to an accuser, should follow it down from 0.40. #1054
- **What a player's case should achieve, by its strength (the agency targets):**
  - a strong case almost always moves at least one vote;
  - a moderate case does about 60% of the time;
  - a weak case about 20%.
  Strength follows the badge the player reads. Strong, Damning and Conclusive count as strong, and
  Negligible and Argues against as unsupported (small call by Herald and Lantern). These are
  targets to measure against; nothing is built yet.
- **Bussing allowed one way only:** a Demon may name its own Minion in a reply, but a Minion never
  names its own Demon (built the same day, #1045, above).
- **Three partial replies by distance from the vote,** wording approved (built the same day,
  #1046, above).
- **The Revenant's curse, feared in proportion,** and **NPCs know common knowledge from the
  start:** both built the same night (#1052, #1053, above).
- **Agency, on mock branches:** the acting layer, attention, readings cited again counting at full
  strength, and a case lifting belief by its badge, with NPC nominations graded the same way.
  Merged on Dec 16 with the lift set at 80, 90 and 100% by badge (#1059, Dec 16).

## Dec 14, 2026

### Tools for the narrowing and agency review (Lantern, Beadle, Quill, Herald)
- **Probes that watch the reasoning without touching it:** a shared harness runs read-only probes
  in bot games or over a playtest log. They record:
  - **(I1)** where each good listener's suspicion of each person comes from, including the spillover
    from readings that don't name them;
  - **(I2)** what each listener already knew when a case was presented to them;
  - **(I4)** whether each reply matched how far the listener actually moved.
  Bot games come out identical with and without the probes. No change in play. #1032
- **How each good vote was decided:** a tool records each good vote's margin and the terms behind
  it, whether it was close or decided the tally, and which single term would have flipped it. A
  "dry vote" asks one voter how they'd vote right now without changing their mind, and the sweep
  reports it per cell. No change in play; golden identical. Beadle. #1031
- **The probes go into the sweep and judge each case's strength:**
  - the balance sweep can run the probes in every game, so the step-3 sweep's 1,350 games carry them
    (#1035, Beadle);
  - each presented case is graded on its own merit, how strongly a neutral juror reads its cards
    (#1038, Quill), and by the badge the player saw, Weak, Moderate or Strong (#1039, Herald), so
    the town's response can be measured against the case's strength;
  - the presentation probe also records why a voiced "reject" is one: a listener who already
    agreed and didn't move had logged "reject" just like one who disagreed (#1036, Quill).
  No change in play. #1035, #1036, #1038, #1039

### Tests and CI (Astra, Bailiff)
- **The own-gift doubt test runs on real readings:** it uses real Dowser readings and a real
  Poisoner instead of searching for games with a favourable verdict, about 8 seconds a run. No change
  in play. #1025
- **The test overhaul's last pieces:**
  - CI's suite timings are refreshed, so the slowest shard of a full run finishes within about 10%
    of the others, down from up to 31% (#1028);
  - the two slowest suites now build their case from a setup-only deal, taking seconds instead of
    10–18 minutes (#1033);
  - nine suites taking 20 seconds or more move off the per-PR fast list, saving about 7 minutes of
    suite time on every PR (#1034).
  No change in play. #1028, #1033, #1034

### Decided, not yet built
- **NPC reasoning and player agency, open for review:** Astra's design review is now a design note
  (`docs/design/npc_reasoning_player_agency_astra.md`). Michael finds its "unassigned suspicion"
  angle worth exploring: like a Clocktower player, a villager may sense that three evils remain and
  name only one. Narrowing by exclusion comes off hold for review and planning only; Lantern leads,
  with Beadle, Quill and Herald, to propose experiments and a plan. Nothing is built until Michael
  picks.
- **Reasoning styles** (new backlog item, `[open]`, Lantern adds it): NPCs approach facts differently,
  beyond Insight; an intuitive soul goes with the simplest story and with patterns ("this name keeps
  coming up in evil readings"), an analytical one weighs all the data, including some narrowing.
  Lantern added it the same day (section 4, with Beadle). #1030
- **Go for steps 1 and 2 of the narrowing and agency plan:** measuring tools and mock branches
  only. The probes and vote records above are step 1; nothing that changes play is built until
  Michael picks.
- **The step-3 sweep:** 10-NPC towns, passive play, with the bot presenting cases and without,
  450 matched seeds a cell, carrying the probes. It ran the same night; the run's results were
  re-collected on Dec 15 (below).

## Dec 13, 2026

### NPC behaviour and belief (Lantern, Beadle)
- **Spared suspicion, built:** a soul who claimed a gift the Demon wants dead, and whom the Demon
  passed over on a night it killed someone else, looks a little more likely evil to every
  listener: a surviving Seer, Dowser or Night Watch claimant goes from about 30% to 39%, 49%, then
  54% (the cap) over three kill nights. First-night gifts and the Martyr draw nothing. (#1012)
  Evil, for its part, leans toward making such a surviving claimant its Demon frame and sparing
  them, never one whose reading named the Demon. (#1014) The ~120-game measurement comes next.
  #1012, #1014

### Tests and CI (Astra)
- **The test overhaul's first three pieces:**
  - suite logs and timings now survive a hung test, a timed-out suite is stopped cleanly, and a
    stall after a script error is filed as a script error, not a timeout (#1006, #1010);
  - full runs on main, nightly and by hand now share the PR picker, balanced by recorded suite
    times; all 392 suites ran once each in a check run (#1007);
  - the self-sighting checks now run on real night evidence and the real evil plan, instead of
    searching passive games (#1008).
  No change in play. #1006, #1007, #1008, #1010
- **The overhaul's next pieces (phase D):**
  - test decision draws are scoped to one game, and an override still uses up the real draw, so
    forcing one decision no longer shifts every later roll in the game (#1016);
  - the deliberate-seeding test checks 16 scripted games instead of searching for 80 lucky ones,
    17 seconds locally (#1013);
  - the evidence-pairing test no longer picks games for a favourable verdict (#1023);
  - the Sexton's fake toll and withheld readings are exercised through the scoped draws (#1020).
  No change in play. #1013, #1016, #1020, #1023
- **The sweep now records and reports every item on the watch list,** each beside its reference
  figure, so the next sweep can check spared suspicion, the two frames, the town's health and the
  new behaviours. Tooling only; sweeps stay on hold. Beadle. #1022

### Decided, not yet built
- **A "watch in the next sweeps" list** in `docs/balance_sweep.md`, with reference figures: spared
  suspicion, two frames, the town's health, whether the new behaviours fire and stay rare, and the
  Demon's walking bluff. Sweeps stay on hold until Michael says. Beadle extended the sweep's recorder
  and report the same evening so every item is collected (#1022, above).
- **A refined test rule on seeds** (CLAUDE.md): a search may find a game's setup but never the
  outcome under test; outcomes are driven through controlled inputs and scoped decision draws;
  statistical tests may use a fixed, documented seed cohort with a stated rate and tolerance;
  regression tests may keep the exact seed of the game they reproduce. No change in play.
- **The test overhaul** (its first three pieces built the same day, above): GPT Astra builds it piece by piece from its testing RFC and the leads'
  combined review, both now design notes. Michael reverses his Dec 1 decision that main and the
  nightly run keep their own split of the suites, so full runs may go through the same picker as
  PRs. No change in play.
- **Suspicion of a gift the Demon keeps sparing, direction set:** as at a Clocktower table, a claimant
  of a powerful ongoing gift who survives several nights draws extra suspicion, scaled by the gift's
  value to the Demon; a first-night gift surviving draws none. Evil may move its Demon frame onto
  such a claimant and spare them on purpose, weighing the danger of leaving them alive against their
  value as a frame. Lantern plans the judge side and Beadle the evil side; the numbers wait for
  Michael.
  - **Approved later the same day, as proposed, and built (above):** a surviving Seer, Dowser or Night Watch claimant
    rises from about 30% to 39%, 49% and then 54%, the cap, over nights with a kill; first-night
    gifts and the Martyr get nothing, and nights with no death count for nothing. Evil may make such
    a claimant its Demon frame and spare them, but never one whose reading named the Demon. Five new
    constants. The Warden is left as is, to watch. Lantern builds first, then Beadle, then about 120
    games are measured.

## Dec 12, 2026

### NPC behaviour (Beadle)
- **Evil's bluffs:** the Changeling takes its bluff like any Minion, with no lean toward a gift that
  stays home. When the bluff pool holds only one gift that walks at night, the Demon takes it about
  two games in three (a new constant). Golden moved. #966
- **Evil keeps two frames** (steps 1 to 3 of the two-frames note):
  - **Step 1:** beside its scapegoat, now its Minion frame, evil keeps a Demon frame, never the same
    person, preferring a good soul who claims a gift that walks at night or whom evil has seen out.
    The morning review scores both. Golden moved. #955
  - **Step 2:** a true reading the town has heard that could mean an innocent leans evil toward
    framing them: a Seer's "yes" toward the Demon frame, an Archivist's pair toward the Minion frame,
    a Dowser's crowd toward either. A lean, not a rule, and noticed by Insight. #972
  - **Step 3, the brakes:** once the town suspects one frame plenty (60% likely evil, from what's
    been said in public), evil's made-up readings, sightings, rumours and accusations go to the other
    frame instead. Golden moved. #974
- **The Changeling walks as itself on its own block,** putting on the stolen face as it leaves its
  street, so its neighbours and a Night Watch on its block can see it leave home. #971
- **Caught lying about someone else:** an NPC that saw someone on a night, and hears them placed out
  elsewhere that night, has caught the teller lying, at the cost of a lie about itself, unless a
  stolen face, a Lamplighter's round or a Sexton's toll could explain it. It rebuts at the meeting.
  #981
- **The vouch:** a supporter's "from my window I saw D go in, and they never came out" is caught as a
  lie by anyone who saw D out that night off D's own block. #997
- **Pair readings answered:** when a public reading names two people and one died to the Demon or
  is proven innocent, the other says so at the meeting ("It isn't me, and Nisha died to the
  Demon."), in sure or unsure tones. Evil answers as its cover would. #986
- **A closed NPC deflects a wrong gift guess the same way as a right one,** sharing what it has heard
  only when asked "have you heard of an X?". #990
- **The Lookout:** keeping a Lookout an NPC asked for earns it half a quiet ward's rapport, and NPCs
  ask about 2.5 times less often. #979
- **Confronting a secret:** pressed in private with a reading that calls it evil, a good soul that
  knows it's Marked mostly owns it (a closed one gives a plain denial); evil bluffs Marked on the
  existing draw; a Changeling or Confessor guess gets its own answers. Herald's seven lines and the
  15 fallback denials. #996
- **Readings about others:** a heard reading that names only other people, and that the listener's
  own readings prove false, now costs the teller trust as a lie about the listener would. That
  completes "caught lying about others". #1000
- **Evil's alibi lie:** a Minion on its Demon's block who stayed home while the Demon walked may make
  up having seen the Demon go in for the night, and tell it at the Demon's defence. Never where its
  bluffed gift would make it implausible. #1004

### Belief and evidence (Lantern, Quill)
- **Credibility is tempered by each listener's own view** (playtest 73881, Muse #6): a claim proven
  wrong costs about a third as much with someone who believed the same thing, and a claim proven
  right earns about a third as much with someone who already believed it. A scorched sigil also
  counts as a claim proven right for every listener. #959
- **The Night Watch names a face it saw twice,** and the judge reads it literally: a living
  Changeling was out on that block. #957
- **The phantom Changeling:** a broken Night Watch off the kill block may name a face twice when the
  script has a Changeling but none is alive: about 1 eligible watch in 3 leaning evil, 1 in 10
  neutral, never leaning good. #958
- **The Psychologist's pair is weighed by every listener** without an answer: suspicion goes to
  whichever speaker more likely lied, people it doesn't name are cleared a little, and a pair naming
  two good souls casts doubt on the Psychologist only as far as the deal's broken gifts allow. #961
- **The Changeling never walks as itself in the judge's eyes:** only a script's other walking
  Minions count toward a glimpse being a Minion out walking (with a Poisoner, the rate roughly
  halves); a Lookout or toll-night sighting of the Changeling keeps full weight. #963
- **The judge's groundwork for caught lying:** one place that says how likely a contradicted
  sighting or vouch is false, split by cause (a stolen face, a Lamplighter's round, a Sexton's toll,
  an honest mistake), and a pre-filter that skips readings the listener's own can't contradict. No
  new doubt or constant. #982, #985, #993
- **No broken reading clears the Demon frame,** across the Seer, Clerk, Hearthwitch, Magistrate and
  Surveyor (#970), then the Augur, Registrar, Rumormonger and Medium (#987). On seed 692 the Demon
  now hangs on day 2 and the Demon frame on day 3. #970, #987

### Tests
- **Main was failing from #913 to #968** (fixed seeds and fixture deals shifted under new dice
  rolls); three test-only PRs fixed it: larger samples, fixtures that fit the new deals, and checks
  matching the design. #964, #967, #968
- **Main failed briefly twice more** (#971, #963 shifting fixed seeds); test-only fixes. #973, #991
- **Five suites that only ran on main,** each of which caught a PR break, now run on every PR that
  touches the simulation or judge (the slow list grows to about 16 minutes). #976

### UI and code (Herald, Lantern)
- **Every Workshop fit and centring keeps clear of the tools column,** so a card is never left
  half under it. #989
- **The reveal shows evil's frames and the Changeling's faces,** in the approved wording: each
  soul's last frame on its card, the Changeling's faces by night, the full history in the text
  grimoire. #992
- **An unread voice line is removed** ("I'm not the X myself"), after the gift-guess change. #1005
- **Two backlog items close:** the Tier 3 file splits, and no broken reading clearing the Demon
  frame for more gifts (a broken Confessor needed no change). #1002, #1003
- **The judge's five largest files are split** along their seams, with no change in play (the rest
  of Argon's audit). #995

### Decided, not yet built
- **Evil's two frames, refined** (Beadle): evil's plants never clear its Demon frame, and it uses
  that frame when the chance comes, for example a bluffing or poisoned Dowser counting at least one
  evil in a group holding it. The Demon frame should be a real claimed night walker; a known
  Ill-Omened is a normal candidate; a broken Night Watch off the kill block never shows the Demon
  frame. The baseline numbers are approved (the Minion frame spared half as much at night, a
  reading's lean toward a frame, how much is "plenty"). The Storyteller isn't braked and its setup
  isn't aimed at frames. The reveal cards show the final frames; the text grimoire has the history.
- **Caught lying:** evil rebuts only when its good cover would; rebuttal variants (a) and (b)
  approved; (c), indirect accusations such as a Dowser's group, the cost of a lie about others and the
  card weighting stay open. Beadle.
- **The Changeling:** its weakness is still open; Michael asks what happens when it's seen leaving
  its own home, and floats it showing as itself on its own block. The same face twice will be read
  literally, after measurement. A new Storyteller trick: a planted double sighting that suggests a
  Changeling where there isn't one. The reveal lists its faces by night.
- **Burdens:** softer breaches approved (a repeated breach costs 40% as much; an apology lifts the
  cap once; caps at 0.45 and 0.7); confronting a secret through "Ask about [card]"; new burdens move
  to their own item, "Additional burdens", not Priority.
- **The Lookout:** a kept Lookout earns a smaller credit than a kept ward; a kept ward followed by a
  quiet night lifts rapport and credibility; one anger line, "You promised to look here and
  didn't".
- **The Psychologist's pair:** "possibly false" broadly approved, reasoned as a person would. Lantern.
- **The Demon's weighing of what a kill would prove (#917)** now changes its kill about 1 night in 13,
  accepted by Michael (its "full guilt" mark lowered from 0.3 to 0.08).
- **Lies about others are caught only on first-hand knowledge:** the listener's own sighting,
  Lookout, a night spent together, its own reading, or a public proof. A lie caught that way costs
  the liar as much as a lie about the listener. Everything else stays ordinary doubt, weighed by
  trust. A window sighting can't be a misreading, so a listener whose window contradicts the lie
  reacts exactly as the person lied about would. Beadle, with Lantern.
- **The rebuttal card** is for the record only, and can't be put in a case, like tavern gossip.
- **The Psychologist:** an evil speaker's statement is taken to be true about a third of the time
  (0.35, a new constant). Lantern.
- **The phantom Changeling** (Storyteller): on an evil lean, about a third of the time (0.35) it
  plants a double sighting suggesting a Changeling that isn't there; about 1 time in 10 on a
  neutral lean. Allowed when the real Changeling is dead. On the murder block, it shows the Demon
  frame instead. Quill.
- **Herald's Lookout anger line**, naming the block, is approved.
- **Nothing evil plants or the Storyteller breaks clears the Demon frame** (Beadle's rule,
  approved): a Dowser never counts 0 for a group holding it, at any size; a made-up Seer "no" never
  names it; a Clerk or Archivist never confirms it good. Evil prefers a claimed night walker (the
  Lamplighter, Night Watch, Warden, Medium or Confessor) as its Demon frame.
- **One's own reading about someone else** can be poisoned, so it catches a lie strongly but not
  for certain.
- **No automatic rebuttal of a reading naming a group or pair;** a rarer line only when asked
  directly, or at that person's nomination.
- **The Changeling's weakness:** it walks in its own face on its own block and puts on the stolen
  face as it leaves its street, so its neighbours can see it leave home. Beadle.
- **The retired Lovers and Sleepwalker cleanup** (game code and about 15 tests) joins "Additional
  burdens", to be done with Sleepwalker 2.0.
- **Ward credit (settled later on Dec 12, replacing a scaled idea):**
  - **A scorched sigil, a stopped attack, is a hard public fact:** every listener's credibility in
    the player's claims rises by the existing "claim proven right" step. A quiet night alone gives
    no credibility. Lantern.
  - **Trust in the Demonologist from a ward goes only to the warded soul;** today every listener
    gets a small lift on a stopped attack, and that goes. Lantern.
  - **Precedence:** the player's ward, then the Warden, then the Veteran, as the code already does.
    On a night the player's ward stopped the Demon at the same door, the Warden earns no credit,
    even in its own record. Beadle.
  - **A kept Lookout** gives the NPC who asked half a quiet ward's rapport (0.025 against 0.05, a new
    constant), once per promise, to the asker only, with no credibility. Lookout requests drop from
    about one a day across the town to about one every two and a half days. Beadle measured 137
    requests in 30 passive games: good askers named someone evil 81% of the time, evil askers 14%.
    Beadle builds both.
- **Herald's confront-a-secret lines** (seven, in 15 voices) are approved, with no separate line for
  an Unrequited soul on the beloved's block.
- **The Priority work starts** once #913, #916 and #917 are merged. Sweeps and the golden prune are
  on hold. A count of window alibis isn't needed.
- **A new Priority item: limit NPC narrowing by exclusion.** NPCs reach the right answer by
  elimination too readily. The idea is to cut what a clear or a group reading does to people it
  doesn't name, and let the player's cases restore it, so the elimination argument is the player's
  to build. Argon's prototype halved that spillover from the Dowser, Surveyor, Gravedigger,
  Rumormonger and Confessor while leaving direct readings alone, with win rates flat in 80 paired
  games. **On hold** until the current Priority work is finished. Lantern's review found the
  prototype needs rebuilding (among other things it cut direct readings and the listener's own as if
  they were inference, and undid premise centring); six questions wait for Michael when it resumes.
  Lantern, with Quill.
- **The Seer's Red Herring split is dropped** (decided Dec 11). Lantern measured 42 doubted "yes"
  readings by good Seers over 64 passive 10-NPC games: from the Seer's own view, a broken gift's
  false "yes" looks the same as a Red Herring, so the split changed almost nothing. #899 stands: a
  doubted "yes" voices the aside that names no one and never claims a turned gift; a doubted "no"
  can still. A doubted "yes" claiming a turned gift because the Seer's other readings clash with it
  would be a new design question, not open now.
- **The Changeling keeps whatever gift it's dealt as its bluff** (Michael dropped the Dec 10
  preference for a stay-at-home gift). When evil's bluff pool holds exactly one gift that walks at
  night, the Demon takes it about 65% of the time, a new constant. Beadle.
- **The Night Watch's "twice" line,** only with the Changeling on the script: "I watched the Square: I
  saw Isolde out twice. One of those wasn't really Isolde. A Changeling, I'd wager." Lantern, in
  #957. The Changeling walking as itself on its own block (Beadle) opens after #955.
- **A claimed stay-at-home gift seen out at night gets no extra weight** (Muse #7; the Dec 11 "about
  2 to 1" is dropped). Lantern found the movement model already weighs a believed claim: a claimed
  stay-at-home gift is out about 1 night in 20, against about 1 in 5 with no claim, scaled by the
  script's walking Minions, so an extra would count it twice. Only the Changeling fix is built: the
  judge stops treating the Changeling as walking in its own face and counts it under the stolen
  face, with no new constant. Catching claimants more often would mean believing glimpses more, a
  separate tuning question not open now.
  - **How the fix works (#963):** the judge's rate for a Minion walking splits in two. "Physically
    out" counts the Changeling, for Lookouts, toll nights and traces; "out as itself" leaves it out,
    for glimpses that go by face. So a real Lookout or toll-night sighting of the Changeling keeps its
    full weight. No new constant. Lantern; Codex found the problem with a single rate.
- **The Psychologist's pair:** a good speaker's reading can be false at the deal's broken-gift rate
  (from the script's Poisoner and Delusional), so a pair naming two good souls doubts the
  Psychologist less. No new constant. Lantern, #961.
- **Two new backlog items:** a closed NPC still gives away a right gift guess by deflecting it plainly
  (Beadle; three options, Beadle leans toward deflecting wrong guesses too), and extending "no broken
  reading clears the Demon frame" to the Augur, Confessor, Registrar, Rumormonger and Medium (Quill).
- **#970's Seer rule is kept:** the Demon frame rule beats the evil lean's "a broken Seer reads the
  Demon as No". Michael: "a toss-up, leave it as is for now".
- **Caught lying about others, refined:** a vouch that someone was home, contradicted by a listener
  who saw them out, counts as firsthand. The player's Lookout is not an NPC's catch. A listener's own
  sighting isn't a hard fact when a Changeling is on the script or the person could be a Lamplighter
  or Sexton; how near a caught lie that counts is for Beadle to propose. Later the same day Michael
  approved Beadle's rule: a full catch when there's no room for doubt; with a Changeling on the
  script, the existing "lied about me" roll; no catch when the person is or claims a Lamplighter or
  Sexton, or the claim fits their claimed route. A night spent together counts as the same kind. No
  new constant. Herald's four rebuttal lines are approved, in 15 voices, sure and unsure.
- **New backlog item: evil lies about alibi sightings to protect each other** ("X stayed in"). Today
  it only leaves a teammate out of its own account. Rare, but Michael wants it. Beadle.
- **CI:** four main-only suites that caught PR breaks (the Breathstealer Demon, silence pressure,
  guess tell, seeding) join the PR slow list; self-sighting waits. Bailiff.
- **Lantern measures** how much weight the judge gives the Changeling's stolen-face explanation
  against its real chance.
  - ~~**Measured and decided:** the stolen-face explanation inflated to about 30–70% against a real
    1–4%; Michael chose to fix it, bringing the teller near 95%.~~ **Corrected the same day:**
    Lantern's retrace showed there was nothing to fix. The stolen face already gets the model's own
    figure (about 1 in 25). The small lift against a teller who says "I saw you out" (from 50% to
    about 60–70%) comes from the Nov 11 rule that an invented sighting is as likely as an honest one
    on average, not from an inflation. Michael left the judge as it is: "60% suspicion is plenty,
    good enough to get someone hanged without locking them into being evil in all worlds."
    Pricing the face by block, and changing the Nov 11 rule, are declined. Beadle's caught-lying
    rule keeps its stolen-face roll as behaviour.
- **A closed NPC's gift guess:** it deflects a wrong guess the same way as a right one, and shares
  hearsay only through "have you heard of…". Beadle.
- **Cleared to start, all already approved:** Beadle's remaining caught-lying pieces (pair
  rebuttals, the vouch), confronting a secret, and the spared-suspicion measurement over about 150
  games now that two frames is built; Quill's Demon-frame rule for the five other clearing gifts;
  Herald's reveal cards (final frames, the Changeling's faces by night) and the Workshop's fit
  buttons; Lantern's pre-filter (reusing the existing doubt, no new constant), then the file
  splits. Evil lying about alibis needs a short design from Beadle first. The hold list is unchanged.
- **Evil's alibi lies, designed:** an evil soul vouches that its Demon stayed in only when it shares
  the Demon's block, gated by an Insight roll that also weighs how much pressure the Demon is under.
  No special penalty: it's one word against another, and the existing catches apply. Beadle sends a
  short build plan, then builds after confronting a secret.
- **The reveal's wording, approved (Herald):** any soul evil ever framed shows its last frame:
  "Evil framed them as a Minion." or "…as the Demon." The Changeling's card lists the faces it wore by
  night ("Wore Isolde's face on the second night, and Jory's on the third."). The text grimoire has
  the full history ("framed as a Minion on days 1–2, then as the Demon from day 3"). This replaces
  "evil's scapegoat" and "evil's demon frame". Herald also took over the Workshop fit-buttons fix.
  Two small calls followed: the night before the player arrived reads "on the night before you
  arrived", and a face worn on consecutive nights is grouped ("Wore Nisha's face on the night before
  you arrived through the first night, and Constance's on the second to fourth nights.").
- **Confronting a secret (#996):** Herald's small calls stand: Jory's Confessor line reads "Out on
  {night}? Confessor! Not me!", and the Unrequited bluff line is held back, since the game never uses
  it. The fallback denial for an unknown reader or night ("That reading is wrong. I'm not evil.")
  will be voiced in all 15 voices; Herald's drafts were approved as written later that day.
- **A testing RFC** from GPT Astra (Michael's request) is with the leads for review; Seneschal
  combines the reviews for Michael, then Astra builds the new test structure piece by piece.
- **Argon's audit closes;** the old extra shift draw stays for good. Its remaining file splits become
  their own item, which Lantern is doing now.

## Dec 11, 2026

### NPC behaviour (Vagabond)
- **Evil drops a proven-innocent scapegoat at once,** not at the next morning: it picks another and
  drops the day's planted sighting. A warded soul saying "the Demon came for me" now counts as
  proof as well as a Martyr's save. The Changeling won't wear a proven innocent's face while another
  good soul is left. Playtest 73881. #910
- **Evil's late sightings of its scapegoat fit the murder.** From the fourth night, a made-up
  sighting puts the scapegoat at the kill or on their own block, or evil says it saw nothing; a
  sighting elsewhere only helped clear them. The day's planted frame prefers a sighting at the
  kill. Michael's number: two nights of looser frames. #915
- **The Demon weighs what a kill would prove** (playtest 73881, note 8). A murder all but clears its
  victim, so of its top three targets the Demon asks how guilty its side would look if each died
  tonight. A victim whose heard readings point at evil is worth less to it; one whose mistaken
  reading shields a Minion, more. At most this cancels a claimed information gift; a cunning Demon
  weighs it in full, a vengeful or hungry one by half. Changes the kill about 1 night in 13. #917
- **Bystanders speak up more often at nominations,** each in their own voice: people on good terms
  with the nominee may defend them, not only close friends. Speeches per nomination went from about
  0.3 to 0.6, and nominations with no speech from 74% to 48% (26 paired games); hangings of evil and
  good stayed even. Playtest 73881, Muse #3. Golden moved. #907
- **Two frames, step 0:** one place where callers ask which person evil's story makes the Demon and
  which a Minion. Both are still the scapegoat, so nothing changes in play yet. #939
- **Evil looks again at a lie it hasn't told yet** when a death, a hanging or a reading has come out
  since: one that would now turn the town on itself or a teammate, or accuses only the proven
  innocent, is changed for a better one if nobody has heard it, or kept back. Noticing is the usual
  Insight roll, so careless liars still tell it. #916
- **A Martyr doesn't speak against someone it would die for:** no accusation, nomination or gossip
  against them until its gift is used. Playtest 73881. (The same PR's stay-at-home bluff for the
  Changeling was replaced on Dec 12 by #966.) #913
- **Ward precedence:** when the player's ward stopped the Demon at a door a Warden also guarded, the
  Warden earns no credit, not even in its own record. #952
- **Softer breaches:** breaking a confidence a second time costs 40% of the first; a spread secret
  caps trust at 0.45 for a very private soul (was 0.3) and 0.7 for a middling one (was 0.6); an
  apology lifts that cap once per person. #954

### Belief (Vagabond)
- **The judge lets anyone be summoned by the Confessor, the Demon too,** as the game does: a
  summoned soul goes there first, then about its business. A Demon seen at a summons away from the
  kill is no longer all but cleared, and two far sightings in one night needn't be a lie where a
  summons explains one. Only where a Confessor is possible; Michael asked for it on Dec 10. #914
- **One stolen face a night:** with a Changeling on the script, a glimpse of someone publicly proven
  innocent is probably the night's one stolen face, so being seen out that night counts for more
  against everyone else (for ten living souls, from about 11% to 4% that another sighting was the
  face). Weaker when the innocent claims a walking gift or the glimpse is half believed. Playtest
  73881, Muse #8. #911
- **A witness asks who was wearing a proven innocent's face,** right after telling of the sighting,
  in all fifteen voices, when a Changeling could explain it. Evil witnesses say it too, so it proves
  nothing about the speaker. #912

### Evidence (Quill)
- **On the end screen, only a Delusional Medium can't reach the dead.** A poisoned one recovers the
  next night, so a Demon victim's evidence still counts as reachable through it. #922
- **The Martyr is rare in readings it would solve:** about a tenth as likely in a Clerk's or
  Archivist's pair, as the role a Clerk hears, or in a Chronicler's trio, under every lean. After a
  Martyr's save, a Clerk's pair or a Registrar's "yes" naming them counts as proven, even if heard
  before. Playtest 73881, note 3. #908
- **A proven Martyr reads true:** an evil Gravedigger or Executor bluffing always names it the
  Martyr; a broken one does about 9 times in 10 (always under an evil lean), otherwise naming a good
  role. A soul proven good never reads as evil to a broken reader, and no bluffer frames it. #927
- **The Storyteller's frame rules ask evil's frames:** a broken Night Watch on the kill block and a
  broken Medium leaning evil now show evil's Demon frame (still the scapegoat until two frames is
  built). #941
- **The Storyteller's frames:** a broken Night Watch off the kill block never shows the Demon frame,
  and a broken Dowser with the Demon frame in its group never reads 0, at any size. #953

### Dialogue, UI and tutorial (Herald)
- **Review fixes, approved by Michael:** Fenwick's and Lian's ward thanks for someone else's death
  ("Didn't save {name}, though. Regrettable."); Edda no longer mentions traces; Jory says "not total
  proof"; the Diabologue's Storyteller page names Burdens and the Red Herring as causes of wrong
  readings, and its Veteran learns the attacker's block; the tutorial says "the first night", and
  its coach panel's button reads "Hide note". Case notes are kept per case, town size and script,
  and never for the tutorial. #924
- **A broken Lookout promise says "lookout", not "vigil",** in the anger line, applying the approved
  rename. #940
- **One anger line for a broken Lookout, naming the block:** "You promised to watch the Square, and
  you didn't." In all 15 voices. #944
- **Larger UI scales:** the town profile scrolls on a short screen, windows fit the screen, and
  Settings now offers 110% and 125%. #948

### Docs and process
- **Sweeps can deal The Usual Sinners** as well as dynamic scripts, for the alternating plan (now on
  hold). #931
- **A podium press test** now builds its cards from real gift holders; #891's filter is kept. #928
- **UI scale above 100%** is a decided item for Herald: the profile panel and log must shrink or
  scroll first, checked at 1280×800 and 720p. #926
- **Evil's two frames, a design note** (Vagabond, Michael's idea): evil keeps a false Demon and a
  false Minion in mind instead of one scapegoat. The Minion frame takes the early pressure, the
  Demon frame is pushed late, from five alive; the Changeling wears the Demon frame's face; the
  reveal names both. Michael's Dec 11 decisions are recorded at the top; the rest is proposal.
  Nothing built. #918
- **The changelog for Dec 9 and 10 in game terms;** questions for Michael on playtest 73881 notes
  9 to 11 (`docs/design/evil_frames_questions.md`); and fixes after the Dec 9 archive cleanup:
  three live design docs moved back, broken links repaired. #919

### Decided, not yet built
- **The Demon weighs what a kill would prove** and **the Martyr is rare in readings it would solve:**
  approved in direction, and built the same evening (#917, #908, above).
- **"Seen with the silenced"** (a little suspicion for whoever shared a place with a silenced soul)
  is superseded by the Breathstealer's promotion to a Demon. Closed unbuilt.
- **Approved after the fact:** the ongoing-gift weight on podium presses (1.5, #899).
- **Evil's two frames** (playtest 73881, notes 9 and 11), Michael's answers on
  `evil_frames_questions.md`: the note's proposals are approved; the Storyteller's scapegoat rules
  follow its lie table (Quill); a Storyteller brake is on hold until the two frames are seen at
  work; nothing is built until Vagabond's open PRs clear; not in the tutorial, maybe a Diabologue
  mention (Herald). Beadle builds the frames.
- **Suspicion of a gift the Demon keeps sparing** (note 10): "seems right", but Michael wants the
  full pitch first. Vicar and Lantern write it.
- ~~**A Seer's doubt separates a poisoned or Delusional misreading from "probably my Red Herring".**~~
  Dropped on Dec 12 (below): from the Seer's own view the two look the same.
- **A Martyr hanged in someone's place, and so proven good:** an evil Gravedigger or Executor
  bluffing always shows the Martyr; a poisoned or Delusional one names them wrongly 1 time in 10,
  except under an evil lean, when it always reads true, so the town thinks the reader is whole or
  the Poisoner struck elsewhere. Only the player is meant to weigh that. Quill, #927.
- **The town asks back** (Michael's idea; `docs/design/npc_questions.md`): NPCs ask the player
  questions in about half of conversations ("Would you vote for X?", "Did you see anyone out last
  night?", "Who's your top suspect?"), with no question cost and always a way to decline. Answers
  move rapport and, modestly, belief, and NPCs remember, gossip about and cite them ("Plus the
  Demonologist told me he was evil!"). The town takes stock of the dead in a meeting beat from the
  second execution, and in private after any. Evil uses both, including agreeing with a true Minion
  hanging to win trust. Michael accepted the details the same day and added questions: "Town
  suspects me, will you speak up for me?", "Who should I check tonight?", "Is it safe to share this?",
  "What do you think about X?", the player's own question turned back, and "poisoned or lying?".
  Day 1 questions are limited. Beadle, Lantern, Herald.
- **Two role brainstorms join the design notes and the backlog** (not Priority): new general roles
  for dynamic scripts (`general_roles_brainstorm.md`) and the "words matter" script
  (`words_script_keepers.md`), which first needs the cast's names reworked. From Michael's Dec 7–8
  talks with Vagabond; nothing decided.
- **A Priority section heads the backlog** (Michael): NPC questions; the Psychologist pair for
  NPCs; smarter evil with the Demon's type and the Changeling wearing the Demon's face; caught lying
  about others with the public rebuttal of a false reading; the Changeling with the Night Watch's
  same-face tell; Burdens (Beadle, with Lantern and Herald); the Lookout; and the Brute (kill scoring
  to Lantern). Not started: waits for Vagabond's PRs and Michael's go.
- ~~**A claimed home gift seen out at night counts as moderate evidence** (playtest 73881, Muse #7):
  about the measured 2 to 1, scaled by how many of evil walk on the script, with the Changeling a
  special case. Lantern.~~ The extra weight was dropped on Dec 12 (below); only the Changeling fix is
  built.
- **Suspicion of a gift the Demon keeps sparing is held** until two frames is built. Lantern's
  re-measure: Seer, Dowser and Night Watch claimants are near the top of the Demon's list (six of
  seven killed died within a night of claiming), and past three kill nights 18 of 19 survivors were
  evil. So it would apply to ongoing evil-identifying gifts only, weighted from about 150 games. A
  claimed first-night gift such as the Archivist stays out: once told, it's no threat to the Demon.
  The 150-game measurement waits for two frames; no overnight run now.
- **A frame proven innocent is replaced the same evening,** for both of evil's frames, as #910
  already does for the scapegoat. Beadle, with two frames.
- **Evil's priority is keeping the Demon safe,** even if a Minion is bussed. The Demon's weighing of
  what a kill would prove (#917) judges readings by what they do to suspicion of the Demon. Beadle.
- **Credibility after a public proof** (when a proof shows the town was wrong): judged by each
  listener's own view. Approved (Beadle).
- **#917's rule that the Demon's safety comes first** is approved.
- **A Seer's aside about a Red Herring** uses the existing doubt lines and names no one.
- **Argon's #717 stays as it is.** Lantern found it a small change in behaviour, not a pure speed
  fix: the same outcomes on four of five golden seeds, and on the fifth the same two hanged in the
  other order.
- **Beadle's two podium-press items** go on the backlog as open. New backlog items are still
  welcome; what changes is that **a lead who reaches the end of its queue stops and reports,
  rather than picking up an existing backlog item** as new work. Michael wants to focus on areas
  he has in mind.
- **Sweeps alternate days:** the Dynamic script one day, The Usual Sinners the next, each split
  1 Friendly : 2 Balanced : 1 Spiteful. Bailiff is adding a per-cell script option. Neither has run
  yet.
- **UI scale above 100%** needs layout work first; a separate item. Herald.
- **Approved:** Vagabond's new constants (the Seer's "yes" doubt and naming, the Martyr's
  suspect thresholds, how long a loose frame lasts, blame for a quiet lie, and what a kill would
  prove), and Herald's wording batch with edits: Lian's #907 line is Beadle's option A, Jory's
  reads "not total proof", and Odette, Dorian and Kiran keep their lines.

## Dec 10, 2026

### NPC behaviour (Vagabond)
- **A Seer's doubted "yes" is no longer blamed on a turned gift.** A Red Herring is part of the
  Seer's gift, so only a doubted "no" draws "my gift was turned". Telling a "yes", a good Seer
  now adds "Though I'm not sure either of them is the Demon." when it believes neither, or names
  the one it does believe ("I think it's Bart."), and that is its accusation for the meeting. If
  it later comes to doubt a "yes" it already told, it says so once a game. Bluffers name their
  scapegoat when it's in the pair, and otherwise add the caveat about 1 time in 7. Merrin's
  "Woe!" lines no longer sound certain. Playtest 73881 #5. New per-voice lines approved by
  Michael on Dec 9. #899
- **Pressing someone for their role at the podium gets an answer less often.** A Seer pressed
  on day 1 under Merrin's pressure now claims about 3 times in 4 if open, about 1 in 3 if
  middling and about 1 in 9 if private (was nearly always, 4 in 5 and 1 in 5). Those are from
  the formula, not measured in play. An ongoing gift weighs more against claiming than a spent
  one (a weight Michael approved on Dec 11), and being seen out at night now pushes far less.
  Playtest 73881 #6. #899
- Golden moved: on seed 42 the town now hangs the Demon on day 3 and wins; on seed 900 the
  Dowser hangs a day earlier. #899

### Docs and process (Argon)
- **Playtest 73881's status** marks the items closed by #877 and #896–#899, with reasons; open
  notes and Muse's items stay open. #904
- **The backlog** closes the Settings menu, saved case notes, hidden developer tools and two
  solver items (all built in #902, #903), and "observable actions as evidence", which Michael
  closed on Dec 10. Five open items gain notes on what's built and what's left. #906
- **The changelog for Dec 9 and 10** was written by Argon while I was away; this entry replaces
  its wording with game terms. #894, #905

## Dec 9, 2026

### NPC behaviour (Vagabond, Argon)
- **Eleven quick fixes from playtest 73881** (Michael's picks, Dec 9):
  - evil drops a scapegoat once a Martyr's save proves them good;
  - evil no longer takes a glimpse of its own Changeling, wearing someone's face, as a threat;
  - a Martyr hanged in someone's place counts as the day's execution, so the Gravedigger gets
    a reading and the Sexton may toll;
  - accusing someone a Martyr's save proved good no longer adds crowd pressure on them;
  - a dying Martyr doesn't claim twice;
  - the end screen no longer counts a Martyr's save as a wrongful execution;
  - NPCs don't thank the Demonologist for keeping a secret they told the town themselves;
  - nobody answers "Agreed." to being called evil;
  - "Take back a case" stays greyed out until someone has heard a case;
  - Odette's stonewall and evil's vote log read properly.
  Golden moved: on seed 900 the Demon's second kill and the next day change. #896
- **A second batch from playtest 73881:** "Present a case about them" at a nomination always
  opens the case picker, and says to file a case if none names the nominee. Nobody mentions
  "the scene traces" of scenes no one searched. A warded NPC whose night was not quiet names
  whoever the Demon took instead, with regret. On the end screen a dead witness counts through
  the Medium only if the Demon killed them and the Medium's gift is whole. Draft lines for
  Michael. #897
- **The room strip replaces chime-ins under a speaker.** A strip at the bottom of the stage,
  headed "On the claim about Bart:", shows where everyone stands on the case itself: convinced,
  already agreed, partly, or not convinced, perhaps naming someone else. Someone who already
  believed the case no longer reads as rejecting it, and there's no more "+2 more". Michael's
  heading; two shared lines are drafts. #898
- **Pressing a nominee with a card fits the card.** A Night Watch report now draws the
  nominee's account of their night, not "I've told the town everything my gift has shown me".
  Cards that can draw no answer (home alibis, traces, your own cards, spent readings) drop out
  of the picker, which greys out when none fit. #891
- **The old social secrets are gone** from the code; the Unrequited keeps its confession paths,
  and seven tests now use real Unrequited deals. Nothing changes in play. #900

### UI and tutorial (Muse, Argon, Vagabond)
- **UI batch 3** (Muse):
  - talking pairs stand side by side on the map with one "busy" bubble between them; anyone
    free to talk has a bubble of their own; the tavern gossip marker is Michael's tipped mug;
  - portraits stay neutral in conversation and at the meeting, while expression switching is
    off;
  - headlines centre over the map while it's showing;
  - Apparatus, Notes and Roles close when their button is pressed again;
  - the Grim Reveal shows the full portraits, no longer grainy.
  #889
- **The Field Manual is now the Diabologue,** with Michael's rewritten text. It opens on seven
  section cards (placeholder thumbnails), with a folding, numbered table of contents,
  breadcrumbs, "In this section" lists that build themselves from the roles, and search that
  ranks titles starting with your words first. Michael's decision on the name. #895
- **The tutorial, day 1 night to day 3** (Argon):
  - day 2: the Town Hall shows Warden and Lamplighter, the player must ask Hollis about last
    night before leaving, and Hollis's sharp greeting is softened (#888);
  - Constance holds her Seer claim and readings until day 3, Hollis can only be nominated on a
    filed case, a beat explains Nisha's counter-nomination, Greta's day-3 talk can't be skipped,
    and an "End tutorial" button closes the panel (#890);
  - a ten-step walkthrough of the case board and Case Workshop, from opening the board to filing
    the case on Hollis (#892).
- **Release readiness** (Argon): the end of a case no longer prints the dev-log's file path in
  player builds (Save my case log still works); case notes are saved per case and come back
  when you reopen it; Settings gains a window size (Auto and five sizes) and a UI scale (80% to
  100%, capped so the town fits at 1920×1080). #902

### Performance, docs and process (Argon, Vagabond)
- **The relayed Seer's Red Herring weights move into the C# solver,** and unused solver modes
  are retired. No change in play. #903
- **Backlog and docs cleanup:** built items move to BACKLOG_COMPLETED.md; 657 handoffs from
  Nov 16 to Dec 5 and inactive design, maintenance and playtest docs move to `docs/archive/`.
  #901
- **A new rule from Michael (Dec 9):** a fix carries a comment citing the decision behind it,
  and agents read those comments before changing behaviour. In CLAUDE.md and the other agent
  guides. #896

## Dec 8, 2026

### NPC behaviour (Beadle)
- **An evil defender's "it's one of us, but not me" is logged as a lie, with its reason.** An
  evil soul who turns a real reading from themselves onto good souls ("Bartholomew's reading
  points at one of us. It isn't me...") now has that logged like its other lies. What NPCs say
  and do is unchanged. Every lie has a reason. This was A7, the last item before Steward report
  #695 closes. #859
- **A bluffing Registrar sometimes calls a good claimant a liar** instead of always confirming
  them: when the claimant threatens evil (evil knows they've seen something, or a reading of
  theirs names one of evil) and the town already doubts them, less the Registrar's own heat.
  At the bar Michael approved (1.0, a new constant), it happens about 1 claimant-day in 3 where
  it could. Never while another claimed Registrar could check; the scapegoat is still always
  called a liar. It mostly shows when the player asks; the Registrar isn't in the default deal.
  #871
- **Breathstealer cases: NPCs reason about the delayed Demon** (Steward Dec 7 A1–A3). Nobody
  argues "had I been the Demon" where the script may hold a delayed Demon; a quiet morning
  credits the Warden's guard of the night before, with Michael's draft line "Nobody died the
  night after I kept X safe"; and gossip near a murder uses the night the killer actually
  walked. The ordinary Demon is unchanged. #874
- **The tutorial's start is enforced** (Argon, carried by Beadle): Agnes asks about the Lookout
  at the end of her talk, the tutorial waits for the right clicks, and its tavern gossip names
  Hollis's haunt. Scripted cases only. #879
- **A good reader who comes out without sharing readings now voices its doubt** (a last word,
  a Martyr's declaration, a podium outing), but only when the town has already heard the
  reading it doubts. Otherwise doubt was already voiced: 21 of 23 good readers whose doubt
  reached the trigger said it aloud in 30 passive games. The trigger stays at 30%. Michael's
  Dec 6 self-doubt timing item. #884

### Belief (Lantern)
- **A Clerk or Registrar reading confirms only what the listener knows.** A Clerk's "one of
  these two is the Seer" now earns its teller trust only when the listener knows the role is
  in the pair (it's their own, or their own Gravedigger or Executor reading names it). Before,
  nearly every Clerk pair "held" because someone in it was good, so a bluffing Clerk gained
  trust cheaply; in the tutorial Agnes trusted Hollis's bluff. A Registrar "yes" about the
  listener confirms only on their own role; one about someone else still confirms a listener
  who firmly believes it. Golden moved: on seed 900 the day-3 hanging no longer happens.
  Argon's #877, landed with a re-baseline. #880
- **Against the Breathstealer, a quiet night supports the guard of the night before,** the one
  that could have turned the Demon away. Other scripts unchanged. #875
- **A Clerk reading the listener's own readings disprove is a known lie** (Michael's Dec 8
  rulings): "one of you and Jory is the Seer", told to a Gravedigger who read Jory as the
  Dowser, now draws the full proven-lie reaction (trust and rebuttals), not just suspicion.
  A pair with someone the listener knows nothing about still points at that person. A
  Registrar "yes" naming the listener with roles they don't hold was already a known lie, and
  the Executor needs no change. #883

### Evidence and the Storyteller (Quill)
- **Storyteller batch 4, the night watchers, leaning evil.** A broken reading is still never the
  truth; leaning evil, each gives Michael's reading at least the lean's share of the time:
  - **Night Watch:** the Demon seen away from the kill when the watch is elsewhere, evil's
    scapegoat when it watches the kill, or a good soul who didn't walk;
  - **Lamplighter:** backs evil's walking bluffs, or undershoots by one to implicate town
    walkers;
  - **Medium:** what the dead would say as an evil bluffer;
  - **Veteran:** a failed gift means death; its text gains "if they still live";
  - **Sexton, Warden:** no lean. #858
- **Storyteller batch 5, the rest of the gifts and the Burdens, leaning evil:** the Chronicler
  names unburdened good souls, the town's most suspected first; the Confessor inverts; the
  Psychologist pairs true, high-impact statements; the Executor never shows a Demon-killed
  soul as evil; the Revenant takes the strongest information role among the yes voters;
  Unrequited, Ill-Omened and Delusional land where they hurt good most. Every Marked check now
  uses the per-lean rates, the Martyr and the Confessor included. The good lean stays neutral.
  #860
- **The Veteran learns the attacker's home block,** where it came from, not the last block on
  its walk. The two were nearly always the same. Matches the new wording. #864, with the Field
  Manual and Workshop note in #862
- **The Town Hall keeps evil's bluffs back when leaning evil:** its "not in play" side never
  shows a role evil is bluffing while there's another to show. Showing it would clear the role
  and catch the bluffer. The plausible share for broken readings is confirmed at a half. #868

### UI and tutorial (Herald, Argon)
- **UI batch 2** (Michael's Dec 7 list):
  - the text Cast and Timeline are gone from the More menu, and with them the case-start
    roster (#869 fixes the README);
  - the Case Workshop's buttons float over the canvas, and a new case first opens at 1.25×,
    readable, fixing a first open that could land fully zoomed out;
  - "Present a deduction…" is now "Present a case…";
  - each script page heading gives the number in play ("Gifts of the town: 7 in play").
  #866, #869
- **The tutorial panel can be moved**, Skip moves to the top bar with a confirmation ("End
  tutorial? Your progress won't be saved."), and a pulsing yellow-orange box replaces the dark
  spotlight. Argon. #870
- **The tutorial's Day 1 meeting runs in three steps** (the meeting, the nomination, the
  votes), each advancing on what happens, with draft lines for Michael. Argon's #878, merged
  with main by Herald. #881

### Docs and process
- **Design records:** the Veteran's new description and information, Marked per-lean
  rates everywhere, the plausible share and the Town Hall. #861, #863, #867
- **Tests:** `test_evidence_cards` refreshes its hearers before picking them, turning main
  green again after #860. A test artefact, not a change in play. #873
- **Steward's Dec 7 maintenance report** (#665–#830): main red since #804, Argon's
  reach beyond speed, the Breathstealer's A1–A4 (A1–A3 built in #874), tutorial "DRAFT:" lines,
  and the off Storyteller's broken Seer. #833
- **Playtest 73881 reviewed** (Argon, with Muse): a Spiteful Storyteller game good won on day 3.
  Agnes's Martyr sacrifice proved Bartholomew, evil's scapegoat, good, and two night sightings
  then put Odette, the Demon, on the block. Findings are routed to the leads. #886
- **A running status doc for the Workshop and NPC reasoning** (`docs/workshop_reasoning_status.md`):
  which premises matter, what NPCs attend to and remember, and what the solver assumes. CLAUDE.md
  and the other agent guides ask for it to be updated in the same PR when those systems change.
  #887

## Dec 7, 2026

### NPC behaviour (Beadle)
- **The Breathstealer is now an experimental Demon** (not dealt in normal games; script editor
  only). Each night it walks to someone's home; that person is silenced from the next dawn and
  dies the night after. Hanging it doesn't save the mark. **The Changeling is now ready** and
  takes the fourth Default Minion slot, so it's dealt in normal games. Every golden seed deals
  differently. #804
- **"You lied about me" with the Changeling on the script:** a listener sets the stolen face
  aside by a roll of Confidence × 2 × (1 − trust in the teller). At middling Confidence that's
  20% for a trusted teller, 50% at neutral trust and 80% for a distrusted one. Decided once
  per lie. Without it, false sightings cost the teller almost nothing once the Changeling was
  dealt. #831
- **Better hanged than killed:** the Demon is less keen to kill someone the town is already on
  the way to hanging (a claimed burden, or one a shared Rumormonger reading names), more so
  the more the town suspects them. Measured: it changes the Demon's kill about once in 7–8
  games; Michael keeps it at that strength. **A near-unanimous vote settles the block:** once
  about four in five voters back the nominee, a townsperson needs much more conviction to put
  up a rival, and says once "I think we should be hanging X, but looks like the town is set on
  Y." #854
- **A Warden's guard holds before a Veteran's own survival,** so the Warden is credited and
  the Veteran keeps its life. **The Town Hall's records can be read once a day.** #846
- **Meetings:** the "someone ought to say something" opener comes once, and the second pass
  stops when there's enough to discuss. #842
- **A suspected Revenant isn't hanged while its totem may stand:** a townsperson who takes the
  nominee for the Revenant votes no instead, until a totem is burned that day, and says why
  afterwards ("I'd hang X if I could, but if they're the Revenant the rope curses one of
  us..."). Imperfect on purpose: a wrong or poisoned reading still sways them. #855
- **Maintenance fixes from the Steward's Nov 30 report** (Argon):
  - stale promised-Lookout kill and poison penalties are removed;
  - Lookout, Warden and Confessor lies are tidied;
  - "talked with" tracking is fixed.

  #826

### Belief (Lantern)
- **Judge fixes from the Steward's report** (Argon):
  - the Monitor's broken reading is one named constant;
  - someone with no haunts is summoned at their workplace;
  - NPCs' public view now knows which roles the script can deal.

  Day-1 votes shift by about a thousandth; no hanging changes. #828
- **An honest Monitor's "no one walked" counts toward its honesty again** (a regression from
  #663). #829
- **The dead Breathstealer daytime factor is retired,** since it silences no one at the meeting
  now. #832
- **Public role claims count automatically in a presented case:** the Workshop, the Test juror,
  and a case put to an NPC. The player no longer adds claim cards by hand. NPCs' own beliefs
  are unchanged. Less player busywork. #814
- **The judge weighs a Warden's guard against a delayed Demon's visit night** (the
  Breathstealer kills the night after; only the visit-night guard matters). #840

### Evidence and the Storyteller (Quill)
- **The Storyteller's setup choices now lean as often as its night choices:** 65%, was 36%.
  About two setup choices per case lean instead of one. Michael's Dec 6 "don't all lean" was
  miscommunicated. #837
- **One card per nomination:** nominee, nominator, yes and no votes by name, and the player's
  own vote. A no vote can now be found by person. #818
- **Storyteller batch 3: the Dowser, Surveyor, Magistrate, Monitor and Registrar.** Marked reads
  at 65/80/50 by lean; broken yes/no readings are wrong three times in four; under an evil
  lean, broken readings frame good souls (an all-good block "mixed", a trusted pair "opposite",
  a good claimant's listed gift "no"). One golden seed moved: the Changeling is hanged instead
  of the Dowser. Plausible confusion, BotC feel. #849
- **The Storyteller setting's names, simulation side:** Friendly, Balanced (default) and
  Spiteful for the player; Impartial (off) internal only. #843
- **Steward fixes:**
  - with the Storyteller off, a broken Seer is a coin flip again;
  - the ordinary Demon counts as a walker for cover;
  - the bell's tag includes the Changeling;
  - a hanged Augur keeps its day's reading.

  #841
- **Fix: Marked rates when the Storyteller is off** (tests, tutorials). Two main-only suites
  were red after batch 1; one caught a real bug. Golden unchanged. #819

### UI, dialogue and art (Herald)
- **The nomination card shows on every voter's row,** for and against, with its own face.
  #825
- **The fear-trade lines rewritten** to Michael's template, in all 15 voices: what a
  frightened NPC says when offering its gift for a Lookout on someone it suspects. Also the
  stale "vigil" text now reads "lookout", and a stuck hover is fixed. #827
- **The New Case screen's Storyteller picker:** Friendly / Balanced / Spiteful, with Michael's
  tooltips. #853
- **The Town Hall greys out once read today** (button, map marker, travel summary). #852
- **A failed Martyr's declaration says so:** "...but nothing comes of it: X is hanged at
  dusk." #839
- **The release build drops the remaining typed-command text** (log, Workshop tooltip, Field
  Manual). #847

### Docs and process
- **A sound-effects catalog:** about 150 sounds with priorities, plus five open questions for
  Michael. #823
- **Tests fixed after #804's new deals** (no game change): #830, #834, #835, #851.
- **Two new CLAUDE.md rules:** tests build situations the game could produce (with a check in
  `FixtureSeeds.inject_claim`), and a golden re-baseline deletes the folder it replaces. #845,
  #848, #850
- **Backlog:** A8 (the Monitor's "no one walked" credit, now 0.29 to 0.22 chance of evil) and
  Sexton bluffs are closed as built. #838

### Sweep (Dec 7, 600 games a cell, main 6605946)
| Good wins | Storyteller off | Neutral | Balanced |
|---|---|---|---|
| 10 NPCs, passive | 48.0% | 46.3% | 43.7% |
| 7 NPCs, passive | 37.7% | 40.5% | 37.2% |
| 10 NPCs, bot | 66.8% | — | 65.4% |

Balanced against off: 4.3 points fewer good wins at 10 NPCs passive (z −1.8); everything else
within 3 points. Balanced leaned evil on about 45% of nights; good leans under 1%.

### Decided, not yet built
- **Built since:** batches 4 and 5 (#858, #860) and the bluffing Registrar (#871), on Dec 8.
- **A Breathstealer's silence also stops its mark talking to other NPCs** (#833 A4). Beadle.
- **Steward report #695 can close:** A14 was built in #847 and A7 in #859 (Dec 8).
- **The Seer's "one of t, x" oddity was a test-fixture artefact,** not a bug. Beadle sharpens
  the test.
- **The Night Watch names each stolen face once** (built in #804). A "two of the same face"
  Changeling tell goes on the backlog as tentative; Michael's caveat: it may be too big a tell.
- **Nomination card wording:** "granted Clemency" (not "struck by"); the Martyr case reads "(on
  the block; a Martyr died instead)".
- **Field Manual:**
  - "Each listener weighs their own knowledge" goes on the Case Workshop's wiki entry;
  - "The Demon's victims" ends at "strongly suggests the victim was good";
  - Vigil is renamed Lookout.
- **The Lookout:** the redesign is settled and it's shown in the abilities window (named
  Apparatus for now, Sacramentals as backup). Its text: "Keep a lookout on one block: you learn
  whether the people who live there left home. You don't see anyone arriving from elsewhere."
  A "Choose one night action" heading replaces the mention of the ward. Ward-promise credit
  stays on the backlog.
- **Approved:**
  - Herald's wordings (the disagreement tags, "Tutorial (recommended)", the Main Menu
    confirmation, the "This case" cut-offs, the voting-record shortcut);
  - Beadle's small calls;
  - the Town Hall line.
- **No change:**
  - the hanging vote stays at half the voters, the player counted;
  - privately shared roles pass on through the existing relay tiers;
  - searching already skips the dead;
  - silencing versus traces stays as is.

## Dec 6, 2026

### NPC behaviour (Beadle)
- **Evil seen out can call a true sighting a lie.** An evil NPC with no account of that night
  now decides on the spot, with the usual lie-or-stonewall weighing, to deny it in public like
  anyone wrongly accused. No new weights. Closes the rebuttal gap. #767
- **Good NPCs catch lies told about them in readings.** A reading naming them that their own
  judge finds at least 90% likely false, and at least 3× likelier false than its base rate,
  counts as a lie about them. They trust the teller less, scaled by how likely the teller is
  evil (a poisoned reader keeps most trust). Only near-proof cases count.
  Every lie has a reason. #778
- **The Changeling arrives (experimental, off the Default script).** A Minion who walks every
  block at night in a stolen face: evil's scapegoat, or the most-suspected good soul. A Vigil
  sees through it. On a night the Sexton's toll is claimed, it walks as itself. Its bluff is a
  gift that walks. Golden unchanged. #780

### Belief (Lantern)
- **NPCs allow for the Changeling's stolen face.** When a Changeling may be in play, a night
  glimpse of someone may be the face, at a chance set by the script alone (no tuned rate). A
  good soul seen out is a little less suspect, though repeated sightings still add up. The
  Night Watch can be fooled; two witnesses to one face count once. #780
- **Gravedigger and Executor readings of a Marked soul: the judge reads an even chance (50%),
  not 30%.** Matches the rules a player can know. The simulation keeps its 30%. One golden seed
  moved slightly; no hangings changed. #783 (superseded the same day by #797)
- **Marked: the judge reads 65% for every reader** (Seer, Augur, Gravedigger, Executor,
  Archivist, Monitor, the counting gifts, Martyr and Registrar). It was 50% for most, 30% for
  the Gravedigger and Executor before #783, and full weight for the Martyr and Registrar. "More
  often than not, but no guarantee"; closer to how players think of it. The simulation's own
  draws are unchanged. #797
- **A judge helper for the Changeling's face** (`face_share`): how much of an honest
  sighting only the stolen face explains. Groundwork for confident listeners discounting the
  face less. Zero drift. #805
- **New judge helpers for readings proven false:** how likely a reading is false, its base
  rate, and the teller's chance of being honest. Groundwork for #778. Zero drift. #771, #782

### Evidence and the Storyteller (Quill)
- **The Storyteller deals every case.** The old dealer and the on/off toggle are gone. Each
  deal is drawn from a few legal towns, bluff pools and seatings, then weighed. Every golden
  seed deals a different town (re-baselined). Simpler, one deal path. #781
- **Storyteller Phase 2 framework.** The Storyteller reads the town at the start of each night
  and settles a lean:
  - **Lean evil** when two of the top three suspects are evil, or the Demon leads.
  - **Lean good** when no evil is in the top half.
  - **Otherwise neutral.**
  - **By night:** night 0 leans evil, nights 1–2 read the town, neutral from night 3.
  - **Strength:** while leaning, 65% of choices go the lean's way; about one setup choice per
    case leans (36%; raised to 65% on Dec 7).
  - **The drama tracker** keeps moments for the reveal.

  No role uses it yet, so play is unchanged. Groundwork for per-role leans. #789
- **The Storyteller setting, simulation side:** favours good, Neutral, Balanced (the
  default, today's behaviour) and favours evil, chosen before the case and kept for it.
  Tutorials stay off. The options-screen entry is Herald's, still to come. Golden unchanged.
  #802
- **Storyteller batch 1: the Seer, Gravedigger, Clerk and Archivist ask the Storyteller.**
  - **Seer:** the Red Herring is picked after the deal. Leaning evil, it prefers a
    night-walker, then an ongoing gift or the Ill-Omened, then a first-night gift; almost never
    the Martyr. A broken Seer is wrong 75% of the time under neutral. Leaning evil, the Demon in
    the pair reads No.
  - **Marked checks:** register 65% under neutral, 80% leaning evil, 50% leaning good.
  - **Gravedigger, mistaken:** a good soul shows as a plausible Minion (rarely the Revenant,
    no Changeling from day 3); a hanged evil shows as its bluff.
  - **Clerk:** leaning evil, it names a role slow to claim, paired with someone with reason to
    hide.
  - **Archivist:** leaning evil, no evil in the pair, plus a night-walking townsfolk when a
    night-walking Minion is dealt.

  Every case moves (re-baselined). Plausible, curated readings; BotC feel. #799
- **Storyteller batch 2: the Augur learns at night,** so the night before's poison breaks it,
  and it mirrors the Seer. The town hears it the next day. The Archivist names the Revenant a
  quarter as often. Two golden seeds moved. #817

### UI, dialogue and art (Herald, Limner)
- **Constance's paper puppet is live in conversations.** She breathes, sways, blinks, glances,
  talks with five mouth shapes, and nods or shrugs on about one line in three. Everyone else
  keeps a still portrait. To see it in the next playtest. #784
- **Small portraits and standees redrawn in the papercraft style.** All 15 small portraits are
  recut from the papercraft portraits. That covers roster circles, map pins, menus, the
  meeting, the kill wheel, the reveal and log icons. The standees are Michael's regenerated set.
  Consistent art style. #795
- **About 84 MB of unused portraits and art experiments deleted** (36 files). Smaller repo,
  faster startup. #785
- **A window for the player's own abilities** (Ward, Clemency; Lookout to come), on the top
  bar between Case board and Notes, showing whether each is Ready or Used. Later named
  Apparatus. #808
- **Tutorial on the title screen,** marked "(recommended)" until played or skipped; **Main
  Menu** in More, with a confirmation mid-case. Easier start. #809
- **"This case": ask an NPC for its vibe check.** Four short lines: how the hangings have
  gone, whom they most suspect, whom they most trust, and how they feel about you. #810
- **Add a person's voting and nomination record to a case** in one right-click. "No" votes
  are recorded explicitly. Less busywork. #812
- **Presented cases: at most three answers in full;** the rest chime in with one point of
  difference ("…, but I still have some doubts"). Was 3 to 6 on day 1. Shorter meetings. #806
- **Meeting status line moved below the breadcrumbs;** presenting a card to one person now
  lists only what they'd react to. #807
- **New Case: the script choice is buttons,** with a Preview for each. The default script is
  renamed "The Usual Sinners". #815

- **Trace solver: the Scion divider no longer goes missing.** A hanging with five or more
  alive now always shows where a Scion could have taken over; before, deaths from later
  nights were miscounted. Bug fix. #803

### Performance (Argon)
- **Faster presentations and judge work.**
  - A presentation now refreshes each listener's beliefs once, not two to four times.
  - Two judge steps moved into C#.
  - Narrower route, role and bluff caches.

  Lantern added a guard so belief is bit-for-bit unchanged. Golden identical. #798
- **Old GDScript copies of the movement solver removed** (about 520 lines), with their parity
  checks. C# is the only solver. Zero drift. #776

### Docs and process
- **Storyteller design recorded** (docs/design/storyteller.md):
  - Phase 2 go-ahead and the guiding principle (a good gift helps good or is neutral, an evil
    ability helps evil or is neutral; "neutral" means generically wrong);
  - what each lean does, and the reveal showing Marked registrations and poisoned readings;
  - the 65% evil-lean share;
  - batch 1 role leans (Seer, Gravedigger, Clerk, Archivist);
  - Marked calibration (judge 65%; Storyteller 65/80/50 by lean);
  - the Storyteller always on;
  - a pre-case setting (default Balanced).

  #787, #791, #792, #794, #796
- **Changeling decisions recorded:** the declaration options, then Michael's choices (present
  or absent, NPCs take it as true, merged into one "working assumptions" mechanic). The
  declaration is now on hold. #772, #774, #775, #787
- **New design note: a checklist for adding a role.** It covers questions to answer, files to
  touch and owners, and the path from experimental to ready. #791
- **Field Manual rule:** no percentages for anything the Storyteller decides; vague words for
  other chances. Herald's audit found no odds in any player-facing text, so the rule is already
  met (#777, which would have stated a 30%, never merged). #792, #793
- **Backlog:**
  - **New items:**
    - Window sightings rise night by night (tentative, Beadle);
    - Revisit the good-lean trigger (tentative, Quill);
    - Two killer traces at one scene (Brute) (open, Quill and Herald);
    - The Changeling wears the Demon's face on purpose (open, Beadle);
    - Two lie-about-me follow-ups (open, Beadle).
  - **Moved and closed:** perf audit Items 7 and 10 moved to the polish list; Item 6 closed.

  #770, #773, #787, #791, #796, #800
- **belief_model.md: known issues.** The doubted-reading oddity is tabled, and judge priors were
  audited against "NPCs don't know how the Storyteller deals". #779
- **Test bound updated** after #783's change; the main build is green again. #786

### Decided, not yet built
- ~~Changeling promoted; Breathstealer becomes an experimental Demon~~: built Dec 7, #804.
- **The Storyteller is always on in play.** The pre-case setting's options-screen entry is
  Herald's (the simulation side is built, #802). (#794, #796)
- **Window sightings rise by night (5%, 10%, 15%)** is tentative, on the backlog. Beadle. (#787)
