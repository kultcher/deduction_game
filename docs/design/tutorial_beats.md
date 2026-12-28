# The introductory tutorial: beat map (design note)

**Status: approved by Michael (Nov 29), including §5's open items. Built (Dec 4): `ui/tutorial_steps.gd`, with the narrator's words in `ui/tutorial_text.gd`.** Written by Claude-Herald from
Michael's direction of Nov 29. The case itself (roles, nights, lies) is in
`docs/design/tutorial.md` (Vicar). This note covers what's taught when, what's forced, and what's
left open.

## 1. Decisions (Michael, Nov 29)

- **Guided days 1–2, open day 3.**
  - On days 1–2 each forced step offers only the action it teaches. Other actions are greyed out
    with a one-line reason.
  - On day 3 everything opens up, and the case can be failed there.
- **Turned off for the tutorial:** the ward, Clemency and the daily guess. Searching a place is
  left out too, and gets its own entry in an "advanced concepts" wiki.
- **Forced:**
  - both Vigils;
  - the player's day 2 nomination, of Hollis;
  - the day 1 votes: neither passes, whatever the player votes;
  - the day 2 vote: Hollis hangs, even if the player votes no.
- **Controlled:** what the Town Hall shows.
- **Constance** shares no readings before day 3. She may tell the player privately that she's
  the Seer.
- **The narrator:** the coach marks are a plain narrator voice, in the cutscenes' style. A
  "senior Demonologist" character may come for the full release.
- **Reset, skip and replay:**
  - a wrong hanging on day 3 resets the case to the start of day 3;
  - "Skip tutorial" is offered at the start;
  - "Replay tutorial" lives in the More menu.
- **The script** is custom. It has the roles in play, the two that evil bluffs (Clerk and
  Magistrate), and one extra town role, the Lamplighter. The Lamplighter shows that not every
  role on a script appears in a game. There are no burdens.

## 2. The beats

Each beat says what the player does, what's forced, and what the narrator teaches. The coach
text itself comes later, as one wording pass for Michael.

### Before day 1: the script
- **Taught:**
  - the goal: find the Demon and hang it before evil wins;
  - how a case is won or lost;
  - the script: gifts, Minions, the Demon, and that some listed roles may not be in play (the
    Lamplighter);
  - a hint that later cases bring bigger scripts and burdens.
- **The player does:** reads the script and closes it.

### Day 1

**Morning: forced, talk to Agnes** (Michael, Dec 4; replaces "Agnes or Hollis, the player
chooses").
- **Taught:**
  - blocks and moving;
  - time as the cost of every choice (a phase and three questions);
  - a request: as the talk opens Agnes asks the player to keep a lookout on Hollis (the scripted
    ask), which introduces trust;
  - asking about a gift;
  - asking about others;
  - haunts, in one line only.
- **Afterwards:** a short note on traits, since the talk will have revealed at least one.
- **What it teaches:** a claim and a reading (Agnes, the Archivist: Hollis or Nisha is the
  Poisoner), before the player knows whom to believe.

**Afternoon: free.** The player can talk to Hollis now, if they like.
- **Not available:** the Town Hall (it's taught on day 2).
- **Taught,** if the player talks to anyone: that anyone can lie and a reading can be wrong. Hollis
  claims Clerk around here.

**Evening: forced, listen to the gossip at the tavern.**
- **Taught:** gossip, and what reaches you second-hand.
- **The player hears:** Bartholomew has claimed Warden.

**Meeting**
- **Order:** the player can't nominate until the town's two nominations are done: Agnes
  nominates Nisha, and someone nominates Hollis.
- **The votes:** they end in a tie, whatever the player votes, and the tie clears the block. The
  engine already handles ties ("a tie (no one will be executed)"), so Beadle only has to arrange
  the votes.
- **Taught:**
  - nominations and voting;
  - that a tie clears everyone;
  - that the first meeting often ends without a hanging;
  - claims made at the meeting.
- **End of day 1:** the profile guesses, in one sentence (the role and burden guesses on a
  profile).

**Night: forced Vigil on Hollis's block.**
- **Taught:** the night, the player's Vigil, and the Demon's kill. The kill shows the dawn
  cutscene: Bartholomew dies.
- **How the Vigil is prompted:** an NPC asks, which also introduces trust (see §3).
- **What the player sees:** Hollis leave home.

### Day 2

**Morning: forced, Town Hall.**
- **The set-up:** the player wants to talk to Hollis, but he's busy talking with someone (not
  Dorian). The point is that NPCs talk to each other and can be busy.
- **The player does:** goes to the Town Hall instead.
- **It shows:** the Magistrate or the Warden is in play.
- **Taught:** the Town Hall, and that this result plus Bartholomew's Warden claim already says
  something.

**Afternoon: forced, confront Hollis.**
- **Taught:**
  - "Ask about last night";
  - catching a lie: Hollis says he stayed home, and the player's Vigil saw him leave;
  - the case board, then the Workshop.
- **The player does:** builds a case from the Vigil and Hollis's denial.

**Evening: free.** The ward is off, and nothing open here can break the case.

**Meeting: forced, nominate Hollis with the case.**
- **Order:**
  1. The meeting opens with readings that add to the player's case: Nisha's sighting of Hollis,
     and Dorian's made-up Magistrate reading casting doubt on Nisha.
  2. The player nominates Hollis, presenting the case.
  3. Hollis panics and nominates Nisha. It fails.
  4. Hollis hangs, even if the player votes no.
- **Dorian votes to hang Hollis,** to show that evil sometimes throws a teammate under the bus.
- **Taught:**
  - nominating with a case;
  - trust, when Hollis's panic nomination fails;
  - that evil can turn on its own.

**Night: forced Vigil on Constance's block.** No one asks for it (Michael, Dec 4): the narrator
prompts it, because Constance has been quiet, sharing no readings and claiming her gift only in
private if at all, so the player watches to see if she goes out. She stays home. Dorian kills Nisha.

### Day 3: open

**Morning:** Greta approaches the player, says she's the Gravedigger, and that Hollis was the
Poisoner.

**The rest of the day is free.**
- **At the meeting** Constance gives all three readings, and Dorian lies twice: a made-up
  Magistrate reading and a made-up sighting of Constance.
- **The town makes no nomination until the player has** (Michael, Dec 28). A player who only waits
  goes on to day 4 with nobody hanged, and the three hints stay on offer.
- **Taught, lightly:**
  - a Vigil is always true, while someone else's sighting can be made up;
  - why Constance's first reading was a No: Hollis poisoned her on night 0;
  - crime scenes can be searched to narrow down the Demon, in one vague line pointing to the wiki.
- **Hanging Dorian** wins, and the grim reveal follows.
- **A wrong hanging** resets the case to the start of day 3.

## 3. The Vigil prompt, and a redesign it raises

The Vigil no longer works as the old request assumed.
- **Then:** it saw all movement on the block, so "watch over my block" made sense.
- **Now:** it sees only people leaving their homes.

Michael's two directions for the request:
- **(a)** an NPC asks the player to watch someone it suspects;
- **(b)** an NPC asks the player to watch its own block, because it doesn't trust its neighbours.

He also suggests renaming "Vigil" (for example, "Surveil").

**For the tutorial, (a) is chosen** (Michael, Nov 29). It needs the fewest changes. His
concern: being asked to watch someone may point the player too strongly at evil. If it does,
NPCs ask less often; the tutorial keeps it, since its two nights are forced anyway.
- **Night 1:** Agnes suspects Hollis from her own Archivist reading.
- **Night 2:** no ask (Michael, Dec 4). The narrator prompts the Lookout on Constance's block
  because she's been quiet (§2).

Either way, the request also introduces trust. The redesign and the name are a new mechanic and
new wording, so they go to Seneschal as a backlog proposal. The tutorial can use whatever
lands.

## 4. What each lead needs

- **Herald (UI):**
  - the tutorial controller, a step list in data: each step has a trigger, its coach text, the
    control it highlights, and the commands it allows;
  - greying out disallowed actions, with their one-line reasons;
  - the narrator panels;
  - skip and replay;
  - the day 3 reset: the case dealt again and the player's commands replayed up to the start
    of day 3 (Seneschal, Nov 30, from Bailiff's suggestion);
  - the coach text (Michael approves).
- **Beadle (sim):**
  - scripted claims, readings, lies, walks, kills and nominations;
  - the day 1 tie;
  - the day 2 hanging however the player votes, with Dorian voting yes;
  - Hollis busy talking on the morning of day 2;
  - the Vigil requests;
  - Constance's private Seer claim, with no readings before day 3.
- **Lantern:** that the scripted readings and sightings sit correctly in NPC beliefs and the
  judge.
- **Bailiff:** keeping the fixed case out of golden and sweeps.

## 5. Settled (Michael, Nov 29)

1. **Day 1 morning:** a forced talk with Agnes, who asks for the lookout on Hollis (§2; Michael,
   Dec 4, replacing the choice of Agnes or Hollis).
2. **The Vigil request:** (a), an NPC asks the player to watch someone it suspects (§3). If it
   points at evil too strongly in normal play, NPCs ask less often.
3. **Hollis is "he",** as in the cast. `tutorial.md` now says so throughout (Herald, Dec 4).
