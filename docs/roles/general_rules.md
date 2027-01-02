# The rules every role shares

**Status:** first draft, for Michael's comments (Dec 22, 2026). Beadle has answered
the first row of Part 3, Quill has checked the Marked rates, and Lantern what the judge
uses. Row 2 of Part 3 is unchecked.
Written by Claude-Vicar. Michael's first comments are in (Dec 22).

This is what every person in town reasons from, whatever their role. Each role's own file starts from
here.

- **Part 1 is how it should work:** Michael's rulings from Nov 21, unless another date is given. It moved
  here from section 1 of [reading_interpretation.md](../design/reading_interpretation.md).
- **Part 2 is how it works today,** read from the code at `a8bf2917` (Dec 22).
- **Part 3 is where the two differ.**

---

# Part 1. How it should work

## 1. What everyone knows about the game

- **The counts:** the exact numbers of good and evil, of Demons and Minions, and, for now, of
  burdens. Later, possibly only the expected number of burdens.
- **The script:** which roles could be in play, and which burdens are possible.
- **That bluffs exist:** evil is given good roles that aren't in play to claim. This is
  today's rule, and it may change.
- **Who is alive and who is dead.**
- **Whether a Demon is alive:** always true while the game goes on. The information is in a
  hanging the game survives: either the hanged person wasn't the Demon, or a Scion took over
  (with five or more alive).
- **How deaths read:** a Demon victim starts at 95:5 odds of being good, rather than a flat
  95%, so a victim the town already suspected comes out lower (Lantern's check, Nov 21). It's
  strong but not certain, since a Demon may one day kill its own Minion.
- **What was said:** every public claim, accusation and case, and what was said to you in
  private. That it was said is certain; whether it's true isn't.
- **The player's public acts:** nominations, votes and presented cases.
- **Public special events:**
  - a Martyr's sacrifice proves both people good;
  - a quiet night means someone was protected, or the Demon attacked someone already dead to fake
    one (Michael, Dec 21).
- **Kill-scene traces are not public.** Only the player finds them. An NPC learns of one when the player
  shows it to them or presents it in a case (Michael, Dec 22; checked in the code).

## 2. What everyone knows about themselves

- **Their own role, alignment and known burdens,** and a known burden's own facts (the
  Unrequited knows their beloved).
- **Their home, work, work schedule and haunts.**
- **Their own whereabouts at all times.** This holds fully now that the old Sleepwalker is
  retired.
- **Their own memory:** what they said, to whom, and whether they've claimed.
- **Their feelings:** trust, suspicion and grievances toward each person.
- **Their dealings with the player:** promises made and whether they were kept, wards and
  clemency.
- **The exception: hidden burdens.** Whoever holds one doesn't know it, and to them everything looks
  ordinary. Delusional is the only one today, but more will likely be added (Michael, Dec 22). A
  Delusional person's readings look to them like anyone's.

## 3. Firsthand and always true

- **Daytime sightings** of others.
- **Night sightings:** a walker is seen 50% of the time by someone out on its route, and 15%
  of the time from a home window on it.
  - **"Not seen out" clears no one.** Only complete watch lists and coverage say someone wasn't out.
    Whether it should count for something is in BACKLOG_EXPLORATION.md, deferred (Michael, Nov 28).
- **Walking every block** (Michael, Nov 21): the Lamplighter walks every block every night, and
  the Sexton does on the night it tolls. A night sighting of either, on any block, on a night
  they walk, can't be wrong because of where it was.
- **Someone called out by another gift goes there first** (Michael, Dec 23). If the Confessor calls a person who walks
  anyway, they go to the meeting place first, then carry on with their usual walk. So they can be seen on either.
- **The witness alibi:** a neighbour at home sometimes notices someone stayed in (20%). It's
  weak, but true.
- **The vote record:** who was nominated, who voted, and how many votes put someone on the
  block or clear it. By design, the judge gives votes no weight on alignment (Lantern's
  check, Nov 21).
- **Silencing:** who was silenced. Today that proves a Breathstealer is in play, since nothing else
  silences. More sources of silence are planned, so it won't always (Michael, Dec 22).
- **The Revenant's curse:** that it happened, and so that the person just hanged was the
  Revenant and evil, and that someone has been turned. Nobody knows who, so it's "one more
  evil", not a named person.
- **The player's promises:** whether the player kept their promise to them.
- **The Veteran's attack:** a Veteran knows it was attacked, and the block the attacker came
  through.

## 4. Firsthand but not always true

- **Their own gift's readings:** they may be poisoned or Delusional.
- **A Warden's "I made the save":** it's an inference, not something seen.

## 5. What can't be known for certain

- **Whether you were poisoned** at any given time. Poison comes from the Poisoner, and also
  from a hanged Ill-Omened holder (Quill's check, Nov 21).
- **How many evil are alive.** The bounds are known: the starting count, plus anyone turned by
  the curse. Which of the dead were evil isn't.
- **Anyone else's role or alignment,** short of proof (a Martyr's sacrifice, the curse).
- **Whether you're the Red Herring.**
- **Whether an unclaimed burden holder exists,** and who it is.
- **Whether you hold a hidden burden,** if the script has one.
- **Whether you were visited by the Confessor:** the visited person never knows (Michael,
  Nov 21).
- **Whether the Sexton's bell held, for good:** never certain under any circumstances (Michael,
  Nov 21). A bluffing evil can claim to have rung it while nothing happens.

## 6. What evil knows for certain

- **Who the Demon is,** its own role, and who is on each team. The turned know the team, and
  the team knows them.
- **Its bluffs.** Today a bluff role is out of play, so a good claim of it is a lie unless the
  claimant is a teammate. The bluff rule may change.
- **Its own actions:** whom the Poisoner poisoned (and so which readings are false that night),
  whom the Demon attacked, and where the totem is.
- **The team's plan:** the scapegoat, and what was agreed at evil meetings.
- **When its abilities fail in an obvious way** (Michael, Nov 21): a Revenant's curse that
  doesn't happen, or a silencing that doesn't land. That can tell it the Sexton's bell held,
  or that a Minion's ability was blocked.
- **What evil does *not* know:**
  - **everyone's roles** (Michael, Nov 21). It can be fairly confident in the claims of people
    it knows are good, since good lies sparingly;
  - who holds a burden;
  - who the Red Herring is;
  - why a reading was wrong, when someone it knows is good reads as evil or as the Demon. It could be
    Marked, the Red Herring or a Delusional teller (Michael, Dec 22).

## 7. Passing information on (Michael, Nov 28)

How information moves when someone other than its source tells it. This applies to every
role, not only the Seer.

- **The source is always hidden.** Whoever passes information on doesn't say where it came
  from, whether in private, to the player or at the meeting. Two exceptions:
  - a dead person's reading, which can be credited to them;
  - anything the source has since said publicly.
- **Deliberate seeding.** Any good holder may pass its information through someone it trusts
  (at least 0.7 trust), so the town is pointed the right way without exposing the holder.
  - It seeds 35% of the time, or half as often again when the reading points at someone it
    suspects of being the Demon.
  - The person seeded passes it on 40% of the time. This is only for a reading passed on quietly like
    this, not for the dead's (below).
- **The dead's readings travel more freely** (as built, Nov 5). What a dead person told someone is no
  longer theirs to keep, so it's passed on readily, and more so the more they trusted the dead.
- **"Ask about <person>" is separate from that person's gossip.** What an NPC brings up goes by
  role:
  - asked "are you the Seer, or have you heard of one", an NPC that has heard a Seer reading
    always gives it, with the source hidden; likewise for each role;
  - asked about a dead person, it always gives their claim and readings, if it knows them;
  - an evil NPC brings such information up only 25% of the time, and never if it incriminates
    the Demon.
- **Later, perhaps:** evil seeding made-up information through a townsperson who trusts it
  (tentative, Michael, Nov 28).

## 8. When to reveal a gift (Michael, Dec 29; built in `sim/reveal_timing.gd`)

Each role has its own usual day, in [reveal_timing.md](../design/reveal_timing.md). These hold for everyone:
- **About day 3 is the rough average** for gifts that keep reading. First-night gifts such as the Archivist and Surveyor come out on day 1 or 2. Seven-person towns run a day earlier.
- **Pressure can push anyone to reveal early,** and so can learning something important or surprising.
- **Duller and less composed people speak up sooner,** even when it puts them at risk.
- **A gift that hasn't fired yet isn't volunteered:** a Gravedigger with no hanging, a Medium with no murder, a Magistrate with no nomination. Most people still claim it under real pressure, above all when nominated. Holding out to the end is rare.
- **The longer someone keeps quiet in public, the more they look for one person to tell in private.**
- **Evil keeps to the timing of the gift it's bluffing.**

---

# Part 2. How it works today

These are the values behind the rules above. `sim/tuning.gd` is the source of truth.

## Seeing people at night

| What | Chance | Constant (`Setup`) |
|---|---|---|
| Someone out on a walker's route sees them | 50% | `NIGHT_SIGHTING_STREET_CHANCE` |
| Someone at home on the route sees them from a window | 15% | `NIGHT_SIGHTING_WINDOW_CHANCE` |
| A neighbour at home notices someone stayed in | 20% | `NIGHT_NEIGHBOUR_ALIBI_CHANCE` |

## How far people trust what they learn

| What | How it's taken | Constant (`Workshop`) |
|---|---|---|
| My own reading | Almost as fact: a 0.2% allowance for error, on top of any doubt about my gift | `OWN_ERR` |
| Someone else's reading | A 1% allowance for error, on top of any doubt about them | `DEFAULT_ERR` |
| The player's own sightings | 82% to 98% of their full weight, by the player's credibility; 90% at average | `PLAYER_SIGHTING_BASE`, `_SLOPE` |
| An NPC's sighting | From about a third of its weight to all of it, by trust in them | `SIGHTING_TRUST_BASE`, `_SLOPE` |
| A Demon's victim | Good, 95% | `DEMON_VICTIM_GOOD` |
| "Am I Delusional?" | 7% before any evidence, when Delusional is on the script; one doubt shared by all my readings (Michael, Nov 22) | `OWN_DELUSION_PRIOR` |
| "Was my gift turned that night?" | Doubted aloud from 30% | `SELF_DOUBT_TRIGGER` |
| A Marked soul checked by name | The judge assumes they register 65% of the time. The real rate is 65% when the Storyteller is neutral, 80% leaning evil, 50% leaning good. | `Setup.MARKED_CHECK_CHANCE`; `Storyteller.MARKED_CHECK_EVIL`, `_GOOD` |
| A good soul out with no gift or burden that walks | 1% of nights | `STAY_HOME_WALK` |
| Votes | No weight on who is evil | none, by design |

**A reading the listener thinks was broken counts as saying nothing.** The judge never turns it round, though a
broken gift is usually wrong, and it doesn't know which way the Storyteller leans.

**A quiet night has one more cause** when a Hexer is on the script: its hex found nobody. A Warden's claimed save
counts only as far as nothing else explains the night (DESIGN.md, "Warden saves").

## When the Storyteller leans

The lean is settled at the start of each night and holds for that night and the next day. It depends on the
player's setting:
- **Balanced:** setup and the first night lean evil, nights 1 and 2 read the town, and from night 3 it's
  neutral. Even while it leans, most choices follow the lean only 65% of the time, and the rest are drawn as if
  neutral. A Marked soul's registration is different: the lean sets its chance directly.
- **Friendly** always leans good, and **Spiteful** always leans evil.

## Passing information on

| What | Chance | Constant |
|---|---|---|
| Trust needed to pass a reading on quietly | 0.7 or more | `Social.SEED_TRUST_MIN` |
| A holder does so | 35% per reading and listener | `Social.SEED_CHANCE` |
| The same, when it points at their suspected Demon | about 53% | `Social.SEED_DEMON_BOOST` (× 1.5) |
| The person told passes it on | 40% per person they talk with | `Social.SEED_RELAY_CHANCE` |
| A reading from someone now dead, in private | No fixed chance: it competes with whatever else they could say, and counts for more the more they trusted the dead | `Social.SHARE_DEAD_RELAY_SLOPE` |
| The same, told to the town at a meeting | About 77% at middling trust in the dead, 94% at 0.7. If not, it may come at a later meeting. | `Meeting.LATE_RELAY_BASE`, `_TRUST_SLOPE` |
| Asked about a gift, evil passes on a reading of it | 25%, and never one pointing at the Demon | `Social.EVIL_RELAY_SURFACE` |

---

# Part 3. Where they differ

I compared the values above, and these two points. I haven't traced every line of Part 1 through the
code, so an entry missing here isn't proof the two agree.

| | Should | Does today | Who |
|---|---|---|---|
| 1 | Evil reasons that a good claim of one of its bluff roles is a lie | Not built (Beadle, Dec 22). When the Demon or Poisoner weighs a public claim, it takes it at face value and never compares it with evil's own bluffs. | Beadle |
| 2 | Agreement with other readings lowers doubt in my own gift | The shared Delusion doubt does this across nights. Confidence built up on earlier days still isn't remembered once its evidence is forgotten. | Lantern |
