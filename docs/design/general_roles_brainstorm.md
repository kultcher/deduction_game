# Roles for dynamic scripts: brainstorm notes

**Status:** brainstorm only; nothing is decided or built. From a talk with Michael on Dec 7–8,
2026, after the "words matter" script (which has its own doc). These are meant for general
use in dynamic scripts, so they shouldn't lean on one script's mechanics. Every name is a
placeholder.

**How each entry reads**
- **Michael's idea:** his original version, as he gave it.
- **Michael's notes:** what he said about it, then or later.
- **Notes from the talk:** Claude's analysis and suggested versions. Michael hasn't ruled on
  these unless his notes say so.

Eight later pitches, one from each lead, are in [role_pitches_dec21.md](role_pitches_dec21.md).

Section 7 has the ideas of Claude's that Michael flagged, and section 8 the principles that
came out of the talk.

---

## 1. Gifts

### Rumormonger rework (a talking trigger)
- **Michael's idea:** after they've talked to three other people, they learn whether any of
  them carry a burden.
- **Michael's notes:** slower and probably weaker than the current Rumormonger, but he likes
  something that triggers on talking. Designed when secrets were the model, so it may not
  fit burden detection.
- **Notes from the talk:**
  - It's slow: each NPC has at most one NPC conversation a day.
  - Burdens are mostly known to their holders now, so only the hidden one is worth
    detecting.
  - **Speed fix:** conversations with the player count, so the player can speed it up by
    seeking the holder out.
  - **Payoff options:**
    - **Evil count (recommended):** after every third conversation, learns how many of
      those three were evil. If the player is one of the three, the reading narrows.
    - **Burden bluffs:** learns whether any of them claimed a burden they don't carry.

### Witnesser
- **Michael's idea:** each night, chooses a block and learns whether anyone on it was the
  target of an evil ability. Borrowed from Demon Bluff.
- **Michael's notes:** limited by which minions are in play; today it could catch the
  Changeling, the Poisoner and the Revenant's possession (rare). Its power may be mostly in
  removing the fear of meddling.
- **Notes from the talk:**
  - An empty result is still informative (pillar 4).
  - **Count the Demon's failed attacks,** so it confirms saves the Warden can only believe
    it made.
  - A block narrows it to two or three residents, already fairly sharp as "whether", not
    "who".
  - It grows as status effects are added.
  - **Overlap with the Apothecary** (by block vs by person): keep both and have the builder
    never deal both on one script.

### Witnesser alternative: who last chose this person?
- **Michael's idea:** each night, choose a person. Learn the last person who chose them with
  their ability, including visiting their home. It needn't be the same night; optionally
  include when ("the last person who chose X was Y on night Z").
- **Notes from the talk:**
  - Strong, maybe too strong: it catches information bluffs, because a fake Seer who
    "looked at X" never chose anyone.
  - **It must read the living only.** The last person to choose a Demon victim is the Demon.
  - **Taming option:** count only visits to the door ("the last person who came to X's door
    at night"): the Demon, the Poisoner, the Warden, the Confessor, the Unrequited and the
    Lovers, but not remote readers. Fits the movement model; catches only walking bluffs.
  - **Include the night:** it costs nothing and gives the judge a dated fact.
  - DESIGN's On Deck list has a "Tracker"; this may be it.

### Novelist
- **Michael's idea:** each day, records a random fact about the Demon (or perhaps just "an
  evil person"). If the Demon kills them, the player learns these facts when searching the
  crime scene. A take on the Ravenkeeper.
- **Notes from the talk:**
  - Uses an existing route: the dead can't speak, but the player searches the scene.
  - **They don't know the facts:** they write fiction that happens to be true (automatic
    writing). Otherwise it's an ordinary information gift.
  - **Facts are vague and true:** "lives on the Docks", "voted yes on the second day". A
    poisoned day's fact is false.
  - **Facts follow the Demon's host as of that day,** so the Scion and the Usurper make the
    manuscript interesting.
  - **Emergent play:** a claimed Novelist is safe from the Demon, so evil wants them
    *hanged*. Evil pushing their nomination is a tell.
  - **The Medium works with it:** a real Medium relays what the dead knew and never said,
    so a manuscript could be read even after a death of another kind.
  - **Solver:** each fact is an ordinary constraint on the Demon. Cheap.

### The Unnamed (three true things), suggested name: Notary
- **Michael's idea** (from a homebrew he saw): starts knowing three things that are true. If
  any becomes untrue, they learn it. Its power depends on what kinds of facts are allowed.
  Could be worded more broadly: "if any of those things change".
- **Notes from the talk:**
  - It's the words script's "set a condition, reward when it breaks" principle in general
    form: three Storyteller-set tripwires.
  - **The broader wording is better:** it also covers facts that become true.
  - **Starter catalogue:**

    | Fact | Changes when… | Why it's interesting |
    |---|---|---|
    | "Edda is good" | the Revenant's curse turns her | Confirms someone good and detects the curse |
    | "Hollis is not the Demon" | the Scion rises in Hollis | Detects the Scion |
    | "Jory has never walked at night" | Jory walks | A movement tripwire |
    | "Nobody has come to Kiran's door" | someone visits | One-shot "who chose this person" |
    | "Agnes has never told a lie" | Agnes lies | Strong; good NPCs lie with a reason too |
    | "Dorian's gift has never failed" | Dorian is poisoned | Detects poison |

  - Facts true of everyone tell you nothing until they break; facts about one person are
    information from the start. The Storyteller's lean decides the mix.
  - **Solver:** each fact is a per-world constraint, each change a dated event. Cheap.
  - The catalogue grows with the roster, so the role scales.

### Pollster
- **Michael's idea:** each night, learns a role hint and how many people in town fit it. A
  different way to use hints to find evil. Potentially strong.
- **Notes from the talk:**
  - Counting *true* holders catches bluffs (three claimed night-sight gifts, a count of two),
    and a count above the claims shows a hidden gift.
  - **Taming:** the Storyteller picks the family; living people only. Families overlap, so a
    gift in two families appears in both counts, which blurs it naturally.
  - About as strong as the Chronicler's trio.

### Reporter
- **Michael's idea:** once per day, behaves like the player in a conversation, asking three
  semi-random questions, and reports the answers at meetings. Unsure it's useful, but
  interesting.
- **Notes from the talk:**
  - Its real value is putting people on the record: interviewees know they'll be quoted, so
    a later contradiction is caught.
  - **The player assigns targets,** as with asking the Seer to look at someone. It doubles
    the player's questioning reach, in public.
  - **A bluffing Reporter makes up interviews** that the subject can deny: a contradiction
    where either could be lying.
  - **Solver:** none; claims are already modelled. The cost is NPC behaviour and dialogue.

### Intuitive
- **Michael's idea:** when someone does some uncommon thing, learn something about them.
  Originally the trigger was nomination, but he's been leaning on nomination too much. He
  asked for triggers that happen reliably a couple of times a game, but not every night.
- **Notes from the talk:** trigger candidates (frequencies are guesses; need measuring):

  | Trigger | How often | Why |
  |---|---|---|
  | **Someone changes their public stance** ("I was wrong about X") | A few times a case | Rare and very human. **Claude's pick.** |
  | A quiet night (no death) | Once or twice with protection | Learn about whoever was saved |
  | Someone claims a burden | Once or twice | Is the claim real? |
  | Someone's first public gift reveal | Several; cap at the first two | Checks the claim |
  | Someone dies on the Intuitive's block | Once or twice | Learn about a neighbour of the dead |

  - The Nov 30 rule is safe: the payoff is information about the person, not a reading of
    what the trigger means.

### Shiverer
- **Michael's idea:** whenever someone chooses you, you learn a fact about them: a clue, not
  definitive. Another direction from the "who chose this person" idea. Maybe on the weak
  side.
- **Notes from the talk:**
  - Stronger if it learns **every time** it's chosen. Good choosers usually say so, so an
    unexplained chill points at evil (the Poisoner, say).
  - **Bluff test:** ask a claimed Seer to read the Shiverer. No chill, and the Seer is lying.

### "Demonologist fan", suggested names: Acolyte or Admirer
- **Michael's idea:** whenever the player uses a single-use ability, learns something about
  evil or the Demon. A player-controlled answer to the "uncommon thing" trigger.
- **Notes from the talk:**
  - The NPC learns it, not the player, so the player has to earn enough trust to be told.
    Using your tools pays off only if you've built the relationship.
  - Triggers: the Town Hall records (three times a case), and the gaol if it becomes a
    player tool.
  - A good fit for early games and onboarding.

### Gambler
- **Michael's idea:** each day, chooses a number. If someone gets that many votes, something
  happens. Might be better as a player ability, since otherwise it's pure chance.
- **Michael's alternative:** chooses a number, and the result is about the nth person to vote
  that day: something happens to them, or the holder learns something about them.
- **Notes from the talk:**
  - The alternative is better. The meeting circle's hand sweeps round in order, so "the nth
    vote" is well defined.
  - **Suggested version:** learns the alignment of whoever casts the nth *yes* vote on the
    day's execution; if fewer than n vote yes, learns nothing.
  - A real gamble: a low number lands on early, committed voters; a high one on late
    bandwagon voters, at the risk of the bet failing.
  - Solver: one alignment fact a day. Cheap.

### Mortician
- **Michael's idea:** each night, if someone was executed, learns the alignment of the person
  who cast the deciding vote. A Magistrate alternative. "Deciding vote" isn't modelled, and
  he wasn't sure how hard it would be.
- **Notes from the talk:**
  - Define it as the yes vote that reached the number needed, in sweep order. Probably
    mostly a matter of recording which vote crossed the line (a guess; Beadle or Herald
    would know).
  - With several nominations in a day, "deciding" gets murkier; the threshold vote is the
    simpler definition.
  - **Overlaps the Gambler:** the Mortician is the steady version, the Gambler the risky one.
    Keep both, kept apart by the builder. With the Magistrate, a small family of gifts that
    read the meeting.

### Copycat
- **Michael's idea:** each night, copies someone's ability, but chooses its own targets if
  applicable. Probably too strong as written, especially copying first-night roles, but
  there's something there.
- **Notes from the talk:** three ways to tame it:
  1. **Heir (Claude's pick):** copies a dead person's recurring gift each night;
     "starts knowing" gifts can't be copied. Copying a dead evil bluffer's "gift" gives a
     garbled reading, which shows in hindsight that the claim was false.
  2. Copies someone who has claimed, with the original's targets: a corroborating reading,
     never new information.
  3. Copies someone on the same block that day, so the player can steer it by who the
     holder is near.
  - Solver: one night of a borrowed reading shape. Probably moderate; Quill would know.

### Excisor
- **Michael's idea:** starts knowing one minion and one burden that aren't in play. A
  different sort of first-night role; maybe too weak, but gives interesting "case shape"
  information.
- **Notes from the talk:**
  - Stronger than it looks. A 10-person town deals two of four minions, so ruling one out
    leaves two of the other three in play. One burden of four is in play, so ruling one out
    leaves one of three, and **anyone claiming the excluded burden is lying.**
  - **Optional boost:** also learn one gift not in play. Evil's bluffs are good roles not in
    play, so this might land on a bluff. The Storyteller picks.

### Inquirer
- **Michael's idea:** once per case, asks the player a question about the game. If the
  player answers correctly, the Inquirer learns something that night; if wrongly, they get
  false information. Puzzlemaster-adjacent. Strength depends on the questions and the
  rewards.
- **Notes from the talk:**
  - **A reading that's true only if the player was right.** The judge can treat this
    cleanly: in worlds where the answer was correct, the reading holds; otherwise it's
    false. Conditional evidence suits the possible-worlds model.
  - **Questions:** hidden facts the player can reason about: "Is the Poisoner in play?",
    "Which block does the Demon live on?", "Is Edda good?"
  - A confident wrong deduction gets confirmed by false information: a believable, honest
    trap.
  - The Inquirer must trust the player enough to ask, which keeps it social.
  - **Reward:** something about the question's subject.

### Watchmaker
- **Michael's idea:** learns a number; there's an evil that many steps away, clockwise or
  counterclockwise. A Clockmaker alternative: it doesn't find the *closest* evil, just *an*
  evil.
- **Notes from the talk:**
  - **Needs a circle:** the words script's parish roll, or the meeting circle if its ring
    has a fixed order (unconfirmed).
  - The reading is "one of these two people is evil" in geometric form: the Clerk's shape.
    Cheap for the solver.
  - **It's the twist the Rollkeeper needed** on the words script, and could replace it there.

### Diviner
- **Michael's idea:** starts knowing a number and learns whenever it changes. On day N,
  learns what the number represents. Might be better in real BotC, but he likes both halves:
  information that's hard to interpret because it could fit several roles.
- **Notes from the talk:**
  - **Better here than in BotC:** the bookkeeping that costs a BotC Storyteller is free.
  - Before day N, the player hypothesises from *when* it changed; on day N, the history
    becomes hard data.
  - **Pick meanings carefully.** "Living evil" would show the alignment of every death in
    hindsight; too strong. Candidates: people who are poisoned, evil residents of the
    Diviner's block, people who have lied, townsfolk whose top suspect is the Demon.
  - **Solver:** the judge ignores it until revealed; until then it's the player's to
    interpret and can't be presented as evidence. Afterwards it's ordinary dated facts.

---

## 2. Minions

### Fumigator
- **Michael's idea:** each night, visits a block; its residents are forced to flee to a
  random block for the night.
- **Michael's notes:** from the same school as the Changeling, so it may need something to
  set it apart. Perhaps once per case, and it also disrupts or poisons gifts that night ("I
  didn't get new Seer information because I was driven out of my home"). It's roughly the
  evil analogue of the Sexton.
- **Notes from the talk:**
  - **Suggested version:** once per case, smokes out a block. Its residents spend the night
    out, scattered; their gifts that need them at home fail, and nobody on the block
    witnesses anything from a window.
  - Evil's uses: cover (smoke out the Demon's own block) or a blind spot (a block of claimed
    information gifts).
  - The smoke is public next morning, so the block itself is information evil has to weigh.
  - **To decide:** can the Demon kill a resident who isn't home? Suggested yes, so smoking
    out doesn't protect good.
  - Solver: "everyone on X was out" is a public fact. Cheap.

### Siren
- **Michael's idea:** each night, lures someone out of their home to a location, and does
  *something* (never settled). Confessor-adjacent; he likes the "take someone else out at
  night" space.
- **Notes from the talk:** two options for the effect:
  - **A. Framing (Claude's lean):** the lured person doesn't remember. They honestly say they
    were home; the sightings disagree, so they look like a liar. It's the Sleepwalker as an
    evil weapon (the Sleepwalker was too weak for evil because its walks were random). Lure
    someone near the Demon's kill.
  - **B. Getting around protection:** the lured person is out, so a guard at their door
    protects nothing and the Demon can strike them where they are. The tell: a body found
    away from home, a new kind of crime scene.

### Punisher (also a Demon option)
- **Michael's idea:** whenever someone nominates them, the nominator is poisoned until the
  next night. If too weak, a one-time ability with permanent or multi-day poison. Probably
  swingy; could use smoothing.
- **Notes from the talk:**
  - Part of a family that poisons whoever speaks up (with the words script's Unspoken and
    Interdict, and the Haunter and Avenger below). Pick one or two per script.
  - It leaks slowly: whoever nominates it keeps getting odd readings.
  - **Smoothing:** only the first nominator each day (ties to the Magistrate), and the
    Storyteller may skip.
  - **Option to note:** if the player nominates it, the player's vigil that night is
    unreliable. A big step, since evil can't touch the player today.
  - Suggested as a minion at most; the Haunter is the better general Demon.

### Fearmonger-like (needs a name of its own; Fearmonger is a BotC minion)
- **Michael's idea:** linked to a townsperson, who doesn't know. If the minion nominates that
  townsperson, they die and the Demon doesn't kill that night.
- **Michael's notes:** not sure what he was going for. It hides the Demon a little but is
  otherwise weak. To work, it needs something the player can work around, like a reverse
  Damsel: the player knows the minion's target and has to protect them somehow.
- **Notes from the talk:**
  - **Suggested version:** a minion is bound to one good person, who doesn't know. The
    player senses the bond at case start ("one of you carries a dark pact"). If the town
    *hangs* that person, evil gains something: an extra kill, or the Demon's next execution
    fails.
  - The player defends; the minion steers the town toward the hanging; whoever campaigns
    hardest against the bound person is suspect.

### Doubleganger (also as a burden)
- **Michael's idea (minion):** one town role is dealt twice this game. Baron-like, affecting
  setup. Makes an innocent double claim, and gives cover to double claims.
- **Michael's idea (burden), "Doppelganger":** the holder copies another's role.
- **Notes from the talk:**
  - **Suggested as the burden:** minion slots are valuable and a deal-only minion does
    nothing in play; a burden holder is always good, so the double claim can genuinely be
    two good people; and it gives evil's double-claim bluffs cover just from being on the
    script.
  - **Solver:** gifts are unique today and "a second claim means a lie" is built into the
    worlds. A duplicate gift breaks that. Ask Quill about the cost early.
  - **Open:** does the holder know? Hidden fits, but the hidden slot may already be
    Delusional's.

### Illusionist
- **Michael's idea:** the first time you're put on the block, a random townsperson takes your
  place, keeping the vote count. The town has to keep its votes beatable, so that if the
  Illusionist reaches the block, the substitute can be saved with a tie. May be more
  interesting in real BotC.
- **Notes from the talk:** **better in BotC.** NPCs don't know how the game is played, so
  they won't keep the count beatable; it falls to the player alone. And the swap is public:
  it shows the original nominee is the Illusionist, so good loses an innocent but gains a
  confirmed minion. Park it unless the swap could happen unseen, which is hard to justify.

### Grave-robber (from Claude's list; Michael's direction)
- **Michael's direction:** a night walker who goes to the graveyard and does *something*;
  needs a stronger effect than the one pitched.
- **The pitched version:** visits a hearth before the Medium can; evil learns what the dead
  knew and never said, and the Medium finds "the hearth already disturbed".
- **Open:** the stronger effect.

---

## 3. Demons

### Annihilator
- **Michael's idea:** when it kills the last person on a block, it gains *some boon*. A
  pattern-based killer; no boon settled.
- **Notes from the talk:**
  - Blocks hold two or three residents, so it's reachable once or twice a case. The boon has
    to be worth the pattern (kills clustered on one block).
  - **The block goes dark (Claude's pick):** everyone in town is poisoned that night. Public
    ("the Market's lamps went out").
  - Other options: the rope breaks once (survives its first hanging), or an extra kill (shortens
    an already short case).

### Avenger
- **Michael's idea:** when a minion is executed, it gains *some boon*. The easy version is an
  extra kill. Or: everyone who voted for the execution is poisoned.
- **Notes from the talk:**
  - Punishes good when it succeeds.
  - **Poison, not an extra kill:** two deaths the night after a hanging would confirm the
    hanged was a minion (a free Gravedigger). Poisoning the yes-voters is silent.

### Haunter
- **Michael's idea:** whenever someone is executed, their nominator is poisoned that night. A
  more open-ended version of the Avenger.
- **Notes from the talk:** **Claude's pick for a general Demon** from the poison-the-accuser
  family. It fires whatever the hanged person was, so it gives nothing away.

---

## 4. Burdens

### Entwined
- **Michael's idea:** bound to a minion. If either would die, the other dies instead. A
  balancing act: the Demon can't kill the Entwined, and the town can't hang the minion. A
  decent bluff too: "If you hang me, so-and-so will die!"
- **Notes from the talk:**
  - **As written, the incentive runs backwards:** hanging the Entwined kills their minion,
    which the town wants, so a true claim invites the rope. And any swap is public, showing
    both at once. Net help to good.
  - **Fix: hide the partner's alignment.** "Bound to one other person; if either would die,
    the other dies instead." The Storyteller picks the partner, often a minion when leaning
    evil. "Hang me and someone dies, maybe an innocent" is then true and frightening, and a
    swap shows only that they were bound.
  - **Optional quieter swap:** the person who'd have died survives, and the other dies at
    the next dawn alongside the Demon's kill.
  - Solver: one hidden pairing per world; cheap if the partner is limited.

### Frail
- **Michael's idea:** dies if targeted by an evil ability. Originally poison only, but that may
  be too limited. Straightforward; gives evil an extra kill. Could be hidden or not, but the
  holder wouldn't want to share it lest they become a target.
- **Michael's alternative:** the nth time they're the target of an ability, they die. More
  ambiguous, and a liability even with no targeted evil abilities.
- **Michael's notes (later):** the original isn't a liability for evil. The town wakes to two
  bodies; it can tell the Poisoner chose that person, but not who the Poisoner is, and an
  extra kill is a strong trade. Still, the counting version is better: "a ticking time
  bomb".
- **Notes from the talk (counting version):**
  - Any ability counts, good or evil, so Seers, Wardens and Confessors must be careful too.
    Guarding counts as choosing.
  - **The bluff:** "don't read me, I'm Frail" shields evil from the Seer and the Confessor.
  - Perhaps two on a 7-person town, three on a 10-person one.
  - Solver: good's choices are known from claims; evil's are unknown per world, so the
    death's timing narrows the worlds. Moderate.

### Vigilante
- **Michael's idea:** walks at night to their most-suspected person's home. If suspicion is
  high enough, kills them; if they try to kill the Demon, they die instead. Busy, but good
  flavour, and potentially an upside if it kills a minion. If that's too harmful to evil,
  the limit could be "any evil", though that feels forced.
- **Notes from the talk:** three structural problems:
  1. **A second killer.** The judge assumes the Demon makes every kill (the Maniac stays
     experimental for this reason). The Vigilante's traces would need a second killer
     modelled. The main blocker.
  2. **Good would have to lie** to hide a murder, which the model doesn't handle.
  3. **Dying at the Demon's door leaks** the Demon if the Vigilante's suspicion was public.
  - **A version that avoids 2 and 3:** the killing happens in a trance, so the holder
    honestly says they were home; an attempt on the Demon simply fails. Problem 1 remains,
    so it's parked until the solver models a second killer.

### Polarized
- **Michael's idea:** if an ability would target you, it may target others instead; if an
  ability would target others, it may target you. A pure Storyteller tool; unsure it's good.
- **Notes from the talk:**
  - Both directions at once multiplies the solver's worlds and muddies everyone's
    information.
  - **Make it one direction, "Magnet":** an ability aimed at one of their roll neighbours may
    land on them instead (the Storyteller decides, at most once a night). The Demon's kill on
    a neighbour lands on them, so it can protect a neighbour at the holder's cost.
  - Hidden suits it, but competes with Delusional for the hidden slot.

### Literal twins (a twist on the Evil Twin)
- **Michael's idea:** have the twins literally be twins: same name, same portrait.
- **Notes from the talk:**
  - Better than it sounds **because of sightings:** a night sighting can only say "one of the
    Fenwick twins", so one sighting covers two people in the movement model.
  - By day, up close, they can be told apart; at night or at a distance, not.
  - **Evil Twin:** one good, one evil, knowing each other; every sighting of either is
    ambiguous, which is cover for the evil one.
  - **Different first names, shared look:** the UI and logs need distinct names, so siblings
    with different first names and one portrait with small variations.
  - **The cost is in the cast:** two new characters, or a pair within the 15. Fits the name
    rework.

---

## 5. Execution survival (from the Martyr alternative)

- **Michael's idea:** the first time a good person would be executed, they survive. An older
  Martyr alternative, less interesting than the current Martyr.
- **Michael's inversion:** the first time a minion is executed, they survive. It confirms evil
  at the cost of a wasted execution. The bigger issue: there'd need to be some other reason a
  person survives execution, to muddy the waters.
- **Notes from the talk:**
  - **The original is the muddying reason.** Put both in play as a lookalike pair:
    - **A good burden, "Charmed":** the first time they'd be hanged, the rope breaks. It
      passes the burden test: a wasted execution day helps evil, and evil can bluff it.
    - **An evil minion ability:** the first time this minion would be hanged, they survive.
  - When the rope breaks, the town can't tell which. Solver: one binary per world.
  - **Watch:** an 8-day case has few hangings; a wasted one costs a lot. Maybe a sweep, or
    only from the third day.
  - The Entwined's quieter swap and the Annihilator's "rope breaks" boon would add more
    reasons the rope can fail.

---

## 6. Player tools and buildings

### Constable / the gaol
- **Michael's idea:** once per case, detain someone for a full day. Detention is a new
  mechanic: the person is removed for the whole day, can't be talked to, can't take part in
  the meeting and can't be executed. Maybe a building the player uses, maybe a role.
- **Michael's notes:** the big issue is finding the Demon: if it's detained and missing all
  day, there's no kill that night, which is obvious. A minion version might avoid that;
  it'd work like silence but also stop non-information abilities and remove voting power.
- **Notes from the talk:**
  - **End detention at dusk.** It's then purely a day effect: blocks day abilities (the
    Dowser, the Hexer's hex, the Revenant's totem, the Breathstealer's hunt), removes a voice
    and a vote, and shields from the rope. The Demon still kills at night, so no tell.
  - Detaining a suspected Hexer means nobody dies that night: a fair test of one Demon.
  - **Holding overnight instead:** a guaranteed alibi; to avoid solving the case, a living
    minion makes the kill in the Demon's place. Costly: the solver would need a minion
    killer, as with the Maniac.
  - **A minion version runs into the Breathstealer's problem:** an effect evil can only aim
    at good proves its target good. It would need to be able to detain a teammate, or a good
    Constable on the same script, or detention that looks like the town's own law.
  - **Recommendation: the player's gaol** at the Town Hall, once per case, released at dusk.
    A decision about the town, not deduction. Fits the progression note's toolbox as an
    unlock.

### Apothecary
- **Michael's idea:** determines whether someone was poisoned.
- **Michael's notes:** poison is rare right now, so as a role it doesn't do enough. Maybe a
  building where the player spends a phase to learn whether someone was poisoned.
- **Notes from the talk:**
  - **Detect any affliction:** poisoned, under the Misnomer, under Blur, stale, turned by the
    curse. It grows with the status effects. Leave Delusional out (too easy to find the
    hidden burden), and don't let it work on evil bluffers, or it's an evil detector.
  - **A dosing version (protection):** each night, doses someone; they can't be poisoned
    tonight, and if anyone tried, the Apothecary learns it.
  - **Builder rule:** deal the Apothecary only on scripts with a corrupting minion. Never a
    blank, and its presence hints poison is possible.
  - As a building, fine, but weaker than the gaol as a player tool. Suggested as a role.

---

## 7. Ideas of Claude's that Michael flagged

| Idea | What it is | Michael's read |
|---|---|---|
| **Lodger** (Demon) | Each night, may start its walk from the home of any minion, not its own. Moves home-block information (the Veteran, window sightings, vigils) off the Demon's real home. The tell: a window sighting of someone leaving a house that isn't theirs. | **Liked.** |
| **Hoarder** (Demon) | May skip a kill to store it, then spend every stored kill in one night. A skipped kill looks like a Warden save. | He already has something similar planned. |
| **Omens** (system) | Case-wide conditions the Storyteller sets, separate from roles: a fog night (fewer sightings), a feast day (conversations double), a wake (the dead's homes open). Variety without new roles to bluff; could be progression unlocks. | **Liked.** |
| **Layer-out** (gift) | Prepares the body: learns the victim's true gift and whether their last reading was sound. Works back through the dead's claims; a Delusional or poisoned last reading shows up after the fact. | **Worth noting.** |
| **A minion that interacts with the dead** (space) | The dead reach the town by single routes (Gravedigger, Executor, Medium, the scene), so such a minion chooses a route to corrupt, steal or deny. | **The space is interesting.** The pitched Embalmer (swap a scene's trace) wasn't the answer. See also the Grave-robber in section 2. |
| **A gift that interacts with crime scenes** (space) | Reading the killer or reading the victim at the scene. | **The space is interesting.** The pitched Bloodhound (does someone match the trace?) wasn't the answer. Layer-out is the one flagged. |

---

## 8. Principles that came out of the talk

- **Lookalike pairs:** give an evil effect a good-side double (Charmed and the rope-cheat
  minion). The most general fix for an evil ability with a visible result.
- **The Breathstealer lesson:** an evil effect that can only land on good proves its target
  good. New evil effects should be able to land on evil, or come from something ambiguous.
- **A trigger decides whether a role leaks:** one that fires whatever the truth (the
  Haunter) leaks nothing; one tied to good succeeding (the Punisher, the Avenger) leaks by
  design.
- **The burden check:** ask what the town wants once it believes the claim. If it's "hang
  them", the burden helps good (the Entwined as first written).
- **This game is good at bookkeeping, bad at relying on people to manage the game:** the
  Diviner is better here than in BotC; the Illusionist is worse.
- **The builder can separate overlapping roles** (Witnesser and Apothecary, Gambler and
  Mortician), and can guarantee a narrow role's context (the Apothecary only with poison).
- **Choosing what an ability can see** is often the cleanest way to tune it ("who chose this
  person" counting only visits to the door).
- **Breaking a core solver assumption** (one killer, unique gifts) means parking the role or
  asking Quill early: the Vigilante, the Doubleganger.
- **Information whose meaning is unknown can stay on the player's side** until it can be
  weighed (the Diviner). **Conditional readings** fit the judge naturally (the Inquirer).
- **Routing information through people** (the Acolyte, the Courier, the Novelist) makes
  trust part of the payoff.
- **Each direction of uncertainty multiplies the possible worlds:** make Storyteller tools
  one-directional (Polarized to Magnet).

---

## 9. Seneschal's read (Dec 11, for Michael)

Claude-Seneschal's notes on the brainstorm, not decisions:
- **First-wave candidates:** the Novelist, the Notary, the Excisor, the Mortician, the Lodger, and
  Omens.
- **The Inquirer and the Reporter** should wait for NPC questions
  ([npc_questions.md](npc_questions.md)).
- **Siren option A** ties to the claimed-home-gift rule (a home gift seen out at night as moderate
  evidence; Michael, Dec 11). *Vicar's note: that extra weight was dropped on Dec 12, since the
  movement model already weighs a believed claim.*
- **An early check by Quill on the judge's cost:** the Doubleganger, the Vigilante, the counting
  Frail, the Copycat and the Entwined.
- **The hidden burden slot** is contested: several burdens here (the Doubleganger, Magnet) compete
  for it with Delusional.
