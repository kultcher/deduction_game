# Poisoner

**Status:** Michael has read it, and his comments are in (Dec 23, 2026). Beadle has checked how it chooses and
behaves. Lantern hasn't checked how the town reckons with it.
Written by Claude-Vicar.

- **Part 1 is how it should work:** Michael's rulings, dated.
- **Part 2 is how it works today,** read from the code at `59d402bb` (Dec 22), with #1300 added.
- **Part 3 is where the two differ.** Nothing there has been settled in either direction.

The rules every role shares are in [general_rules.md](general_rules.md). Evil roles use the same layout, with the
town's side in place of evil's.

| | |
|---|---|
| **Side and kind** | Evil; a Minion |
| **In game** | "Each night, chooses a person and walks to their block. That person is Poisoned until the start of the next night." |
| **Walks at night** | Yes, every night |
| **Code** | `Evil.choose_poison_target` in `sim/evil.gd`; the night's order in `sim/world_night.gd`; values in `Tuning.Evil` |

---

# Part 1. How it should work

## The poison

- **It breaks one gift from that night until the next night begins,** so the next day's gifts fail too.
- **It starts on the first night,** before anyone learns anything. A first-night gift can be poisoned.
- **A broken reading never helps the town on purpose** (Dec 6). It leans evil's way or it's neutral, and it never
  simply becomes the gift working. It keeps a chance of being right, so it can't just be turned around.
- **Poison belongs to the night, not the person.** A wrong reading on the second night says nothing about the third.
- **The victim isn't told.**

## Choosing whom to visit

*Michael, Dec 22, unless another date is given.*

- **It always walks.** "It's not an optional ability."
- **It doesn't waste poison.** A spent gift is a last resort, and so is someone evil takes for Delusional. That
  includes a spent gift it was told about in private (Dec 23).
- **It goes by the gift someone claims,** not by who has turned on evil. Accusing or voting against evil in public
  "doesn't really matter", and a shared reading against evil is "covered approximately by 'claimed information gift'".
- **It ignores a sighting of evil told to the whole town.**
- **What it hears in private counts just as it would in public,** no more and no less (Dec 23). Told a gift in private, it
  weighs that gift as if it had been claimed before the town. Told a suspicion, a sighting or a reading in private, it
  ignores it, as it does in public. The same goes for the Demon's kill, by the Demon's own list. The rule is only about whom to
  target. **Where someone's private claim and public claim differ, evil goes by the private one** (Dec 24; built, Dec 26).
- **It can keep a strong gift poisoned instead of having it killed** (Dec 20). A living Seer who misleads is worth
  more to evil than a dead one.
  This covers a Night Watch and a Confessor too (Dec 23), as well as a Seer, Dowser or Magistrate.

## Working with the Demon

*Michael, Dec 24. All built: the first in #1436, the meetings and the lean away from the cursed place in #1473, and choosing together in #1476.*

- **The Demon passes over whoever was just poisoned,** unless its only other choice is someone it expects to survive.
- **They may meet in the evening** (Dec 25): an even chance, when they have something to plan. With a Hexer, that's any evening the
  Poisoner hasn't heard where today's hex was laid; with any other Demon, any evening someone good claims a gift worth acting on, even if both know of it.
- **When the two have talked that day, they choose their targets together.** For example, they kill the Warden and poison an information role, or poison the
  Warden and kill the Seer.
- **Once evil learns of a Veteran, poisoning and killing them on one night is a priority,** so the Veteran doesn't reach the final
  three or four.
- **It leans away from people it has learned are tied to the Hexer's cursed place,** if the Hexer has told it. The Hexer shares its plan for the next day,
  and keeps to it 7 times in 10 (Dec 25).

## What the town can work out

*The rules are from DESIGN.md; the dated points are Michael's unless they say otherwise.*

- **It's out every night.** Someone seen out with no gift or burden to explain it may be the Poisoner.
- **It goes to its victim's block.** If someone unexplained was seen on a reader's block, and that night's reading
  looks wrong, the two support each other: the reader was poisoned, not lying (Nov 18).
- **A good reader can doubt their own reading.** When one says aloud that their gift may have been turned, it points
  a little at anyone seen going to their block on a night they read (Nov 20).
- **Two wrong readings from one person** make poison a weaker excuse. The town forgives one, and from the second takes
  the reader for evil or Delusional (Lantern, Dec 20).
- **The church bell stops it** for that night and the next day.
- **Once it's dead there's no more poison,** so later wrong readings need another cause.

## Hiding

- **Evil doesn't point its fake doubts at its own side** (Dec 18). A bluffer won't say its gift may have been turned
  when a teammate walked to its block on a night it read.

---

# Part 2. How it works today

## The order of the night

The official order is in [DESIGN.md](../../DESIGN.md#time), under "Night order" (Michael, Dec 24). It's the same on every script. For
the Poisoner:

1. Last night's poison wears off.
2. The Sexton may toll the bell.
3. **The Poisoner chooses and strikes,** unless the bell holds. It doesn't know whom the Demon will choose.
4. The Demon chooses its victim, and passes over whoever was just poisoned (see below).
5. Everyone walks. The Poisoner goes to its victim's block, and can be seen on its way like anyone else. It still walks
   under the bell. **If the Confessor calls someone who is walking anyway, they go to the Confessor's meeting place first,**
   then carry on with their usual walk. That includes the Poisoner.
6. The Warden's guard goes up. A Warden poisoned tonight guards nothing.
7. The night's readings come in, and then the kill.

**The Demon can still kill the person just poisoned** when:
- they're a suspected Veteran who hasn't been attacked: the two agree beforehand that the Poisoner breaks the gift and the Demon kills them;
- they're an Augur the Demon has worked out (Michael, Dec 23);
- nobody else is left to kill, or the only others are people it expects to survive (Michael, Dec 24): an unattacked Veteran, or someone
  the Demonologist promised to ward;
- the Demon is a Hexer, whose victim is drawn from its hexed place.

**A few gifts work differently:**
- **Dowser and Martyr:** a day gift, or a Martyr's save at the next hanging, is broken by the night before.
- **Augur:** its gift is learning at night, so it's broken by that same night's poison (Dec 23; [augur.md](augur.md)).
- **Sexton:** poison can't touch the bell, because it wears off before the bell is tolled.
- **Registrar:** its list of three roles is always sound. Only the checks it makes later can be broken.

**No protection stops poison.** The player's ward and the Warden's guard only stop the Demon.

## Choosing whom to visit

It weighs every living good person except the one the Demon is about to kill, and visits the best.

**On a day the two have talked,** they agree beforehand whom to kill and whom to poison (`EvilTeamwork.agreed`; not with a Hexer, or on a
night a Maniac hunts). Breaking a likely Warden counts for more when the one to die claims an information gift. A Veteran they know of who hasn't been
attacked comes first: poisoned and killed the same night, unless they're the Demon's frame with more than four alive or promised a ward.
If the bell stops a poison the plan rested on, the Demon chooses again.

**Without a talk, one override:** if the Demon is going for someone it believes is the Veteran, it asks the Poisoner to break their
gift first, so that the kill lands.

**Then, two groups.** Anyone the poison would work on comes before anyone it wouldn't, whatever they score. It would
do nothing to:
- someone whose claimed gift has nothing to do tonight: a first-night gift after the first night, a Gravedigger
  with no hanging that day, a Veteran, a Sexton;
- someone evil takes for Delusional.

Evil goes by the gift it knows someone claims: before the town, or to anyone on evil's side who has passed it on. A
reading told in private counts as a claim of its gift. It assumes a gift it hasn't heard of works.

**Within a group:**

| What draws it | Points |
|---|---|
| Evil has committed to keeping them poisoned, and their gift works tonight | 4.0 |
| They claim an information gift | 3.0; Night Watch 3.5; Lamplighter and Psychologist 2.0 |
| That gift can point at evil: Seer, Augur, Dowser, Confessor, Night Watch | 1.0 more; Registrar 0.75 more |
| They claim the Warden | 3.0 |
| They claim the Sexton | 2.0, but always in the last group |
| They're a likely Warden, from the second night on | 1.2 |
| It takes them for one of the people of the place the living Hexer has hexed, or said it would | 4.0 less |
| Luck | 0 to 1.5 |

**On the first night** it knows nothing, so it's luck alone.

*Beadle, Dec 22: over 68 nights in 22 passive ten-person games, it hit a gift that would have worked on 43, up from
37 under the old rules. On 14 nights nobody useful was left. Luck mostly settled ties: 22 of 27 were between people
evil knew nothing about.*

## Keeping someone poisoned

Evil considers this for a good person who has publicly claimed a gift that keeps reporting, in two cases:
- **It's working:** a reading they shared from a poisoned night came out false.
- **They only clear people:** two or more shared readings, all true, and none pointing at evil. Poisoned, they'd
  start pointing at good people.

The first night either is true, evil tosses a coin and sticks to the answer. If it commits, the Poisoner leans to
them (4.0) and the Demon spares them (−8.0) while the Poisoner lives. It gives up when:
- a reading from a poisoned night still came out true and pointed at evil;
- the gift is spent;
- evil starts to take them for Delusional.

**How it tells whether a reading was true.** Evil knows its own team, so it can check a Seer, Dowser or Magistrate outright.
Two others it can check in part (Michael, Dec 23):
- **Night Watch:** by its own people alone. The list is wrong if it misses one of them who was there, or names one who wasn't.
  Evil can't check the good names on it.
- **Confessor:** by whom it names. If it can't remember, the reading is wrong when none of evil's people use that place.
  When one does, evil can't tell.

Neither makes evil take the reader for Delusional.

*Beadle, Dec 24: with a Night Watch and a Poisoner in play, the choice came up in 8 of 24 ten-person games, and evil kept the
Night Watch in 5.*

## Its cover

- **Its bluff is dealt like any Minion's.** Nothing steers it toward a gift that walks at night, though it's out every
  night.
- **Bluffing the Warden,** it can only claim to have guarded a door on the block it really went to. The Demon takes
  that into account when it fakes a quiet night for a teammate to claim.
- **A teammate's fake doubt** is held back on any night the Poisoner walked to that teammate's block. Evil knows where
  it walked, so this holds even if nobody saw.

## How the town reckons with it

- **Every reading might have been poisoned.** Before any evidence, the judge puts the chance at about 5% in a town of
  seven and 7% in a town of ten, on a script with four possible Minions. That's the chance a Poisoner is in play,
  shared among the good people it could have picked.
- **It's zero** when no Poisoner can be in play, or when the listener knows the Poisoner was already dead that night.
- **Unexplained walkers move it.** In a town of seven with a Poisoner certain, one in five becomes about two in five
  if someone was seen on the reader's block, and about one in nine if they were seen where they couldn't have been
  going there. (From DESIGN.md, Nov.)
- **A reading thought broken** [counts as saying nothing](general_rules.md#how-far-people-trust-what-they-learn).
- **A good reader says so aloud** once they're 30% sure their own gift was turned. Listeners then suspect, a little,
  anyone seen going to that reader's block on a night they read, unless something explains the trip.
- **The player can argue it.** Calling a reading mistaken, as poisoned that night, makes listeners doubt the reading
  more the more they believe the player, and points a little at anyone seen going there that night.

## The values

`sim/tuning.gd` is the source of truth. These are as of `59d402bb`. What a claim is worth is shared with the Demon's
kill.

| Constant | Value | What it does |
|---|---|---|
| `Evil.KILL_INFO_CLAIM`, `KILL_IDENTIFIER_BONUS` | 3.0, 1.0 | An information gift, and one that can point at evil |
| `Evil.KILL_CLAIM_BY_ROLE` | see above | The gifts worth something else |
| `Evil.POISON_WARDEN_OTHER` | 1.2 | A likely Warden, who could be in the way of tonight's kill |
| `Evil.POISON_NOISE` | 1.5 | Luck |
| `Evil.POISON_HEXED_PLACE` | −4.0 | Keeping off the hexed place's people |
| `Evil.TEAM_WARDEN_BROKEN`, `TEAM_WASTED_POISON` | 1.3, 10.0 | Agreeing targets: breaking a likely Warden, and never wasting the poison |
| `Evil.EVENING_MEETING_CHANCE` | 0.5 | How often it meets the Demon in the evening, with something to plan |
| `Evil.POISON_KEEP_CHANCE`, `POISON_KEEP_MIN_CLEARS`, `POISON_KEEP_BONUS` | 0.5, 2, 4.0 | Keeping someone poisoned |
| `Evil.KILL_KEEP_POISONED` | −8.0 | How far the Demon spares them |
| `Workshop.SELF_DOUBT_TRIGGER` | 0.3 | When a reader doubts their gift aloud |
| `Workshop.CHALLENGE_POISONER_SCALE` | 0.12 | How far a mistaken reading points at whoever was seen there |

**Tests:** `test_poisoner_choice`, `test_poison_keep`, `test_poison_chance`, `test_poison_outing`,
`test_self_doubt_poisoner`, `test_poison_self_doubt`, `test_hex_shared`, `test_evil_teamwork`.

---

# Part 3. Where they differ

Nothing is listed at present.

*Row 10, on going by a private claim where it differs from the public one, is built with good people's safety lies, the only case where the two differ. Row 9, on leaning away from people tied to the Hexer's cursed place, is built (#1473). So are rows 7 and 8, on choosing targets together and putting a known
Veteran first (Dec 24 and 25).*

*Rows 1 and 2, on town-wide sightings and sparing someone kept poisoned, are built (#1300). So is row 3, on what evil hears in
private (Dec 24, #1380), and row 4, on keeping a Night Watch or a Confessor poisoned (Dec 24).*

*Row 6, on the Poisoner choosing first and the Demon avoiding its victim, is built for every script (Michael, Dec 24).*

*Row 5, on whether its bluff should favour a gift that walks: nothing changes (Michael, Dec 23).*
