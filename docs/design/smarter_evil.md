# Smarter evil (design note)

**Status (Dec 19): the decided pieces are built**: fake self-doubt, avoid only (#1097); bare
accusations (#1106); the Revenant as the Minion frame (#1107); truth when the lie gains little
(#1111), whose reveal line Michael approved on Dec 19. The surveys are in
[docs/notes/smarter_evil_surveys.md](../notes/smarter_evil_surveys.md) (#1098, #1104). Still open:
the Warden save rework (3.4).

**Update (Dec 22): everything in section 3 is built,** the Warden save rework that goes with 3.4
included (Lantern). The Changeling's Demon
face, the Revenant follow-ups and the totem search moved to BACKLOG_EXPLORATION.md, still tentative
(Michael, Dec 21). Owner: Beadle, with Lantern and Quill.
Written by Claude-Vicar, Dec 18; updated Dec 22.

Related notes: [two_frames.md](two_frames.md) (evil's Demon and Minion frames),
[evil_truth_timing.md](evil_truth_timing.md) (when evil tells the truth),
[evil_frames_questions.md](evil_frames_questions.md), and
[docs/notes/changeling_loose_ends.md](../notes/changeling_loose_ends.md).

---

## 1. Already built

From the Dec 11 Priority slate, under this item:

- **Two frames:** a false Demon beside the scapegoat Minion, chosen from readings, with brakes.
  Steps 0–3 are in #939, #941, #955, #972 and #974. The Dec 12 decisions are in
  [two_frames.md](two_frames.md).
- **No broken reading clears the Demon frame:** #953, #970 and #987.
- **Frames and the Changeling's faces on the reveal:** #992.
- **A surviving strong claimant as the Demon frame** (spared suspicion): #1014.
- **Evil's alibi lie:** a Minion on its Demon's block may say it saw the Demon stay in. #1004.
- **Bussing, one way only** (Michael, Dec 15): a Demon may name its own Minion in a reply, but a
  Minion never names its own Demon (#1045), nor speaks against it from the floor (#1080).

## 2. The older ideas, with Michael's rulings (Dec 18)

| Idea | Ruling | Tag |
|---|---|---|
| **Evil sometimes tells the truth.** An evil source's made-up reading is true some share of the time, set from play; the real wish is evil smarter about *when* it lies ([evil_truth_timing.md](evil_truth_timing.md)). | Surveyed (#1098). **Build "tell the truth when the lie gains little"** (option C). Considered and not chosen (Dec 18): weighing whether a counter-claimer could check the lie, and "earn trust first, lie later". The Clerk's evil blend stays at a fixed 0.35, so a Clerk bluffer mostly covers a teammate (Michael, Nov 18 on #264; kept Dec 18, reversing an earlier Dec 18 call to use `blend_chance`). | `[decided]` |
| **Throw a teammate under the bus.** A pressured Minion distances itself from the Demon; the Demon goes along with the town to build trust. | Surveyed (#1098). A Minion voicing doubt about its own Demon *in private* is left as is: it isn't naming its Demon, and needs no guard. Whether a bus should earn evil trust is left for now: Lantern's sweep found it buys almost none. Revisit after Lantern's bot-game half and a playtest. | `[decided]` |
| **The Revenant seeks execution, and NPCs search for totems.** The Revenant is often invisible (playtest 55774). | Evil picks the Revenant as its **Minion frame**. While the curse is ready, evil switches its Minion frame to the Revenant outright, every time, with no new constant. No lie names it as the Revenant, nor does the Archivist bluff. The Revenant behaves as now, still defending itself and giving alibis. "Stops defending" and "provokes" aren't chosen yet, pending how the frame plays. Beadle is building it. | `[decided]` |
| **Evil's fake self-doubt and the Poisoner nudge.** A reader's self-doubt points the town at whoever was seen on its block that night as the Poisoner (Nov 20). Evil's fake doubt does the same, even toward its own team. | **Avoid only:** evil stays quiet about its fake doubt on a night a teammate was seen on its block. It doesn't time the doubt to frame an innocent. | `[decided]` |
| **Fewer bare accusations.** Evil should make about 10% fewer accusations with no evidence behind them (Michael, Nov 22). | Measured (#1098): evil makes them about 2.2 times as often as good (42% of its accusations against 28%). Evil first borrows a reason from the town's talk about its frame; otherwise it accuses less, aiming for about 1.5 times good's rate. Replaces the Nov 22 "about 10% fewer". | `[decided]` |
| **The Changeling wears the Demon's face on purpose,** when the Demon is under suspicion, to be "seen" far from the kill. Needs a rule for when it pays, and a logged reason. | Moved to tentative (Dec 18), then to BACKLOG_EXPLORATION.md (Dec 21). | `[tentative]` |
| **Evil coordinates the Demon's type** on scripts with more than one Demon type. | Moved to its own backlog item, "Multi-demon script buildout" (section 4). | `[open]` |

## 3. New ideas (Michael, Dec 18)

Each notes what already exists nearby.

**Where they stand (Michael, Dec 20–21):**
- **3.1, spare the Delusional:** built as the flat spare (−3.0, approved; #1180, merged).
- **3.2, poison rather than kill:** built, with its four values approved (#1187, merged).
- **3.3, a reading invented for the dead:** built (#1209, merged), at a 50% chance, the same as good's
  relay. A living soul the dead told otherwise can contest it, and evil may contest true readings
  (#1234, merged).
- **3.4, a faked quiet night:** built (#1243): 2 in 5 on an eligible night, once a game, no trace. A
  rework of the Warden save's 70% goes with it.
- **3.5, reading an unclaimed walker:** built, with no guardrails (#1206, merged).
- **3.6, corroborating a teammate's walking claim:** built, for the Demon's claims only to start with.
- **The cap on doubted readings** is held.

### 3.1 Spare the Delusional

When evil works out that someone is likely Delusional, it avoids killing them. This is usually
noticeable on gifts that track evil, because evil knows who else is evil, so a reading that names an
innocent as evil, or clears a teammate, gives the Delusional soul away.

- **Exists today:** evil already spares a soul who has *publicly claimed* a Burden, Delusional
  included, because that soul helps evil while alive (`Evil._hangable_lead`, Michael, Dec 6).
- **New:** extend it to Delusion evil infers, not only Delusion that has been claimed.
- **To settle:** how sure evil must be, and whether a Poisoner in play muddies the inference, since a
  poisoned reading looks the same.
- **Built (Michael, Dec 20; Beadle):** `Evil.inferred_delusional`. Evil takes a good soul for
  Delusional after one shared reading it knows is false (Seer, Dowser, Archivist, Magistrate; never a
  sighting, so its own Changeling's borrowed face can't mislead it) that nothing else explains:
  - not once good souls have claimed as many burdens as are in play (one today): the burden is theirs;
  - not a reading its own Poisoner broke that night: a Poisoner makes the inference cleaner, not
    muddier, since evil keeps its own record of whom it poisoned (`evil_plan.poisoned`);
  - not one from the night or day after a claimed Ill-Omened soul was hanged;
  - not an error toward evil with a soul in the reading who has claimed the Mark (the reader goes
    back to a normal kill priority).

  Before the build, the Dec 20 Balanced sweep showed the Demon killing Delusional holders of the
  strong gifts as readily as real ones (34% vs 32% a night once claimed). Michael chose a flat spare,
  not the heat-gated better-hanged rule: `KILL_INFERRED_DELUSIONAL` (−3.0, approved by Michael; #1180, merged) for as long as they live. Sweep counter: `watch.spare_delusional`.

### 3.2 Poison rather than kill a strong ongoing gift

With a Poisoner in play and a good soul who has revealed a strong ongoing gift, evil leans toward
poisoning them night after night instead of killing them. A living Seer whose readings mislead is
worth more to evil than a dead one, and a death would draw attention.

- **Exists today:** the Poisoner poisons a suspected Warden on nights the Demon goes for someone
  prominent, and can poison a claimed Veteran first so the kill lands.
- **Interacts with:** spared suspicion (#1012, #1014). A claimant the Demon keeps sparing draws
  suspicion, which a poisoned-not-killed strategy would feed.
- **To settle:** how strongly to lean, and when evil switches to killing (for example, once the
  claimant's readings start to hurt despite the poison).
- **Built (Michael, Dec 20; Beadle):** `Evil.update_poison_keep`, once a night while a Poisoner
  lives, for each good claimant of a gift that keeps reporting. Two cases, judged from the shared
  readings evil can check against its team:
  - **wrong:** a reading from a night its own Poisoner poisoned them came out false. The town forgives
    one wrong night as poison, but from the second it takes the reader for evil or Delusional and
    weighs their later readings less (Lantern, Dec 20), so more poison compounds it.
  - **clears:** at least `POISON_KEEP_MIN_CLEARS` shared readings, all true and none pointing at
    evil: poisoned, their readings start pointing at good souls.

  The first night a case holds, evil draws once (`POISON_KEEP_CHANCE`) whether to commit, and
  remembers the answer either way. Committed, the Poisoner leans to them (`POISON_KEEP_BONUS`; the
  Veteran combo still comes first, a Warden after) and the Demon spares them (`KILL_KEEP_POISONED`)
  while a Poisoner lives. Evil breaks off when a reading from a poisoned night still came out true
  against it, or the gift is spent. A soul evil takes for Delusional (3.1) is left alone. All four
  values approved by Michael (#1187, merged). Sweep counter: `watch.poison_keep`.

### 3.3 A reading invented for the dead

When someone dies without having shared one or more of their readings, evil has a small chance to
invent a reading it could plausibly have heard from them. It must really have talked with that
person when they would have had the reading.

- **Overlaps with the Medium:** a Medium relays what the dead would have said, and an evil Medium
  bluff already invents relays. The two must not double up or contradict.
- **To settle:** how the town weighs a dead person's reading heard second-hand from one teller, and
  whether a real conversation in the log is enough of a check.
- **Built (Michael, Dec 20; scope Dec 21, #1209 option 2; Beadle):** `Evil.dead_invention`. When an
  evil soul really talked with a dead good soul who never claimed in public, it may say the dead
  confided a gift and a reading in it ("Before she died, she told me she was the Seer, and that …").
  The gift fits: good, with readings, on the script, not claimed by anyone, not evil's bluff
  (`Evil.fitting_dead_gifts`). The reading is one the dead could have told at their last talk
  (`Evil.invention_night`: a day's talk comes before that night's reading; Codex). Not for a dead soul
  that told this evil soul of its gift itself, except as below. Evil draws once per evil soul and dead soul
  (`DEAD_INVENTION_CHANCE`, which Michael set at 0.5) and remembers the result.
  - **Why this scope:** claimants tell the town every reading at the next meeting, so a claimed soul's
    readings left nothing to invent (0 of 52 dead claimants in 28 games; Dec 21).
  - **Same routes as good:** private gossip and the meeting's late relay. The lines, voice keys, card
    (`via`) and weighting are good's own, so only the dev log's lie and its reason set it apart.
  - **Catching it:** a listener the dead told a different reading for that night in that gift notices
    the swap (`Social.dead_reading_swap`). The contest (a living soul answering the relay) follows.
  - **In a gift evil was told of (Michael, Dec 23):** when the dead good soul had told evil its gift in private, to this evil
    soul or to a teammate who has passed it on, evil may invent a reading in that very gift, for a night it hasn't
    heard of. The chance is 30%, or 60% from a Minion who isn't the Scion (Michael, Dec 24; `DEAD_INVENTION_KNOWN_CHANCE`,
    `DEAD_INVENTION_KNOWN_MINION`). Someone else may have been told the truth, and can catch it.
  - **Dropped (Michael, Dec 24):** the same for a teammate the town hanged. It never came up in 20 games: most had a reading against
    them by then, a gift with no reading to invent, or had told theirs.
  - Sweep counter: `watch.dead_invention` (opportunities, fabrications, tellings by route, catches).

### 3.4 A faked quiet night, behind a Warden or Veteran bluff

**Approved (Michael, Dec 21, evening; Beadle):** option (c), with no trace.
- **How often:** a 2 in 5 chance on each eligible night, at most once a game. Michael raised it from 1 in
  5 (Dec 21), because it measured rarer than estimated: about 1 game in 25, against about 1 in 13 at
  2 in 5. Merged as #1243.
- **An eligible night** needs all of these:
  - the ordinary Demon, not another Demon type;
  - night 2 or later, with five or more alive;
  - a living Warden or Veteran bluffer, whose gift no good soul has claimed;
  - nobody evil badly needs dead.
- **The bluffs:** a Veteran bluffer gets a new attack story. A Warden bluffer doesn't name the frame at
  the door.
- **The Demon's role text:** "Can attack someone who is already dead to fake a quiet night." Herald's
  fuller wiki note is approved and merged (#1244).
- **With it: the Warden save rework** (Michael, Dec 22; Lantern; **built, Dec 22**). The flat 70% is gone.
  - **What a save counts for:** whatever the other explanations of the quiet night leave over: a living
    Veteran claimant, the player's ward, a Hexer on the script, or a broken Warden.
  - **Credit for the Warden:** the save also makes the Warden itself up to 1.5 times as likely to be real,
    once per Warden, and less when the save counts for less. Michael's reason: evil fakes quiet nights
    rarely, so an honest Warden should earn something.
  - **No special rule for a quiet first night,** though evil can't fake one. It's sharper reasoning than
    most townsfolk would manage. Left out on purpose, so it needn't be proposed again.
  - This replaces the Dec 21 outline, which left out the player's ward because both of its outcomes are
    announced at the next meeting.

When an evil soul is bluffing the Warden or the Veteran, the Demon has a small chance to fake a quiet
night. As in Clocktower, it still uses its ability: it leaves home, chooses someone and visits their
block, but "kills" someone already dead.

- **The bluffs it backs:**
  - a Veteran bluffer can claim the attack and point toward the Demon frame's block;
  - a Warden bluffer can claim whom it guarded.
- **A Poisoner bluffing the Warden** is out at its target's block and can only claim a door there, so
  the Demon visits a dead soul's home on another block, or kills as usual if there's none.
- **Considered and not chosen (Michael, Dec 21):** an extra trace from the visit, and a Warden bluffer
  naming the Demon frame as a night sighting.
- **Interacts with:** the Warden's quiet-night credit and the delayed-kill logic of the
  Breathstealer (see "Breathstealer integration and support"), and the judge's reading of quiet
  nights.

- **Built (Michael, Dec 22; Beadle):** `Evil.fake_quiet_target`.
  - **Chance:** 2 in 5 on each night it could (`FAKE_QUIET_CHANCE`; raised from 1 in 5, Michael, Dec 21), at most once a game.
  - **When:** night 2 or later with a dead soul to "attack"; five or more alive; the bluffer alive and
    its gift claimed by no good soul; and nobody evil badly needs dead.
  - **Who:** the ordinary Demon only. A Hexer never walks, a hunting Maniac leaves the Demon at home,
    and the Breathstealer waits for its own backlog item.
  - **Warden bluffer:** claims the night as its save, as it does any quiet night. When the bluff is a
    Minion's, the door isn't on the block the Demon walked to; when it's the Demon's own, it is. It
    drops the save once it hears the player's ward stood at that door. It doesn't name the frame there.
  - **Veteran bluffer:** tells a real Veteran's reading, from the block evil's frame lives on, and
    only for a faked night.
  - **Sweep counter:** `watch.fake_quiet`.

### 3.5 Reading an unclaimed walker

When evil sees an unclaimed, non-evil soul out at night, in a street or window sighting, it narrows
their likely gift and adjusts its kill and poison priorities. At least a Lamplighter; possibly a
Night Watch, Confessor or Medium.

- **To settle:** the weights for each candidate gift, and whether a secret that puts people out
  (the Unrequited) is considered first.
- **Built (Michael, Dec 20; Beadle):** `Evil.walker_gift_value`. An unclaimed good soul the Demon has
  seen out at night with its own eyes (not its Changeling's borrowed face, not hearsay) gets a kill
  bonus: the average claim worth (`public_claim_value`) of the walking good gifts on the script it
  could hold, less evil's bluffs (not in play), gifts good souls have claimed, and spent gifts. The
  Unrequited counts in at nothing, weighed by how likely it is the burden in play; a soul that has
  claimed it is explained and gets nothing. No scale-down and no seen-twice rule (Michael, Dec 20:
  the Night Watch is that dangerous to evil, and games are too short to wait for a second sighting).
  No new constant. Sweep counter: `watch.walker_read`, which Michael will watch.

---

### 3.6 Corroborating a teammate's walking claim (Michael, Dec 21)

Evil backs a teammate's walking bluff with a made-up sighting. For example, a Demon bluffing the
Night Watch says it watched the Square while really killing on the Docks, and a Minion who lives on
the Square says "yes, I saw them on the Square".

- **Built (Michael, Dec 21-22; Beadle; `Evil.back_walking_claim`):** for the Demon's claims only, to
  start with. The alibi lie's rule: the Minion's Insight times the pressure on the Demon, no new
  constant and no new wording.
  - The Minion lives on the block the Demon told the town it walked, and was home that night.
  - Not at that night's murder block, not if its own gift would have it out or blind at its window, and
    not if the Demon has said it was home.
  - It's the Minion's one sighting for that night, and it's logged as a lie.
- **Beadle's test:** a day-2 meeting, with the Demon claiming the Night Watch. Suspicion of the Demon:

  | | Before the claim | After the claim | Once backed |
  |---|---|---|---|
  | Main test | 14% | 17% | 10% |
  | With an honest witness | 18% | 27% | 18% |

  The Minion's own suspicion rose about 3 points.
- **An honest neighbour who saw the Demon elsewhere** catches the lie, loses nearly all trust in the
  Minion, and says so at the meeting if the town knows they walk. They may instead put it down to a
  Changeling. The rest of the town still comes down on the Demon. A neighbour who was home and saw
  nobody has nothing the town can weigh, only a spoken answer.
- **Not tested:** Warden claims, and win rates. A Lamplighter's claim names no one block, so it isn't
  backed.
- **Nearby today:** evil's alibi lie (#1004), where a Minion on its Demon's block may say it saw the
  Demon stay in, and the existing catches for a sighting a listener can contradict.

### 3.7 The Night Watch bluff's block, and backing it (Michael, Dec 22)

- **Built: the split.** Anyone evil bluffing the Night Watch says it watched the murder block on about half
  the nights with a kill, else the frame's home block (`WATCH_BLUFF_AT_KILL` 0.5). In 30 passive
  10-NPC games on main at `588a1808`, the town heard the murder block on 15 of 33 kill nights with it, and 16 of
  32 without it. The share was already about half, by way of the planter's later rewrites, which fell from 12 to
  1. What changed is that the night's own draw now decides it.
- **Tested: a backed-up murder-block sighting.** Seven real day-2 deals, the Demon bluffing the Night Watch,
  mean suspicion among the living good:

  | | Framed soul | Bluffer | Minion backer |
  |---|---|---|---|
  | Before the report | 10% | 18% | 24% |
  | After the report | 30% | 17% | 17% |
  | Minion: "I saw the Night Watch there" | 32% | 14% | 18% |
  | Minion: "I saw the framed soul there too" | 35% | 16% | 19% |
  | Honest soul: the Night Watch there | 32% | 14% | - |
  | Honest soul: the framed soul there | 37% | 16% | - |

  - **A witness who contradicts it** (six deals, on main with #1252): a neighbour saying the framed soul never
    left home halves it, 25% to 12%, and the bluffer rises from 18% to 26%. "I saw them on another street"
    takes back only about 3 points, since it still puts them out at night.
  - **Afterwards, backing costs the Minion about 3 points** more than staying quiet, whether the bluffer is
    proven evil or the framed soul proven good.
- **Left out (Michael, Dec 22): any extra Minion backing for this bluff.** Neither the Demon claiming a Minion's
  own block so it can be backed, nor a Minion seconding "I saw the framed soul there too". Backing adds only 2 to
  5 points to a report that already adds 20, and one neighbour's alibi undoes it. 3.6 stays as built, though it
  hardly ever comes up: no Minion had a night it could back in any of these games, since backing never puts the
  Demon at the murder.

### 3.8 "You never left your house" (Michael, Dec 24)

- **Decided:** it's testimony. The player gets a card for it, and the town hears it and weighs it.
- **Evil may use it to frame a true night walker,** "very carefully": only on day 3 or later, and only if no other sighting of
  that person is in public testimony. It should be very rare.
- **Listeners suspect the witness as well as the accused** (Michael: "Suspecting both seems ideal").
- **Status:** built: how listeners weigh it (#1442), the honest line (#1437) and evil's version (#1465).

## 3a. Rulings from playtest 35941 (Michael, Dec 21)

- **Built: the planter's cooldown** (Beadle; #1226, merged). Evil waits at least a
  day before planting another sighting on someone who publicly denied the last one. The Demon can
  still plant. When an evil soul lives on the night's murder block, evil leans toward it doing the
  planting.
- **Declined:** Gravedigger frames choosing the Revenant less often. It stays possible; in 35941,
  Lian had a good chance to avoid that lie.
- **Not pursued for now:** making the "they must be Delusional" excuse wear thin when false readings
  keep helping evil. Telling in the moment what helps evil is too hard.

## 3b. Rulings from playtest 79944 (Michael, Jan 1)

Approved for Beadle to build, through Seneschal. [The review](../playtests/79944.md) has the reasons.
- **Evil changes a bluff that a Town Hall record shows up,** once the town has heard the record. How that fits with someone it has already told in private
  is in [private_and_public_claims.md](private_and_public_claims.md), which is still a proposal.
- **Its made-up readings respect a record the town has heard.** In that game a false Gravedigger named a gift the record had ruled out.
- **It picks a believable second target.** When it eases off the person it's framing, it asks whether the town would believe the next one.
- **Its votes weigh your recent cases against a teammate** (Michael, Jan 1 evening), by how far each would have moved its good self. Beadle, in #1802.

## 4. Before any build

- **Done:** the two surveys and the bare-accusation measurement (#1098), with Michael's rulings
  above (Dec 18).
- **Also (Michael, Dec 22):** evil's bare accusations get another nudge toward 1.5 times good's rate
  (Beadle; section 2).
- **Moved out (Michael, Dec 21):** the Changeling face, the Revenant follow-ups and the totem search are
  in BACKLOG_EXPLORATION.md, still tentative.
