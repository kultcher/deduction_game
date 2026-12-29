# Medium

**Status:** draft for Michael (Dec 28, 2026). Not checked by the leads yet. Written by Claude-Vicar.

- **Part 1 is how it should work:** Michael's rulings, dated. How people should *read* a Medium was never written up, so the sections marked
  *(proposed)* are mine.
- **Part 2 is how it works today,** read from the code at `2d7b9a64` (Dec 28). I read the code; I didn't run any games.
- **Part 3 is where the two differ,** with my questions.

The rules every role shares are in [general_rules.md](general_rules.md).

| | |
|---|---|
| **Side and kind** | Good; information, every night after the first murder |
| **In game** | "Each night after the first Demon kill, visits an unvisited Demon victim's hearth, or revisits the most recent victim. Learns something they knew but never shared, if anything new remains." |
| **Walks at night** | Yes, from home to the hearth |
| **Code** | `sim/roles/medium.gd` (the gift, the broken message), `Evil._fake_medium_item` in `sim/evil.gd` (evil's bluff) |
| **On a script** | On the default one, not on Lesser Evils |

---

# Part 1. How it should work

## The reading

Each night it sits at the hearth of someone murdered at night, and learns one thing they knew and never told the town.

- **It can be a reading, a sighting, a door they guarded, or whom they distrusted.** If nothing new is left, it learns that.
- **Only people murdered at night.** The hanged have no hearth to visit.
- **It's what the dead person believed,** so it carries their mistakes. A murdered Seer's "yes" can still point at the Red Herring, and a poisoned reading is still wrong.
- **An evil person's hearth can lie.** Someone the Revenant turned, and then murdered, still speaks for evil.
- **It's a relay, not a second witness.** It counts as the dead person's own reading, from the night they took it.
- **It can be seen** on the way and at the hearth.
- **It doesn't count for the [Coroner](coroner.md),** because it comes after the death.

## Reading "the late Seer read A and B, and one is the Demon" *(proposed)*

Read it as you would the Seer's own word, with two people to doubt instead of one:
- **the dead person** may have been poisoned or Delusional, or misled as any Seer can be;
- **the Medium** may be poisoned that night, Delusional, or an evil bluffer.

**Their murder helps it a little.** The Demon tends to kill people it fears, though it may have had other reasons.

**A distrust is only an opinion.** "They distrusted Nisha" is worth what it would have been from the living.

## How a person named reads it *(proposed)*

- **A, good, said to have been out on a night they stayed home:** the message is false. The Medium is lying or broken. The dead person can't have lied, because they never said it to anyone.
- **A, good, who really was out:** the message is probably honest, and A may have to explain the walk.

## Hiding and revealing *(proposed)*

- **It has nothing to tell before a murder.**
- **What the dead knew is worth telling soon,** because nobody else can. A Medium who is murdered with it takes it along, though a second Medium's gift could find it.
- **It must account for its walks,** and names the hearth when it does.

## With other readings *(proposed)*

*The strengths are my guesses, to be checked against the real odds.*

| Together | Suggests |
|---|---|
| The dead person told a friend the same thing in private | **Strongly:** the Medium is honest. |
| They told a friend something different | **Strongly:** the Medium is lying or broken. |
| It relays a gift the dead never claimed, and someone living claims that gift | **Moderately:** one of the two is lying. |
| Someone watched the hearth's street, and never saw the Medium | **Moderately:** it didn't go. |

## When it's poisoned or Delusional

- **Its message is always false,** but one the dead could have learned while they lived (Dec 27). A sighting is on a street they were really on.
- **Leaning evil,** it says what the dead would have said as an evil bluffer (Dec 7).
- **It never clears the person evil is framing as the Demon** (Dec 12).

What the Storyteller chooses, and why, is in [storyteller.md](../design/storyteller.md#medium).

## Evil's side

- **Evil's bluff draws on the same kinds of message as a real Medium,** so that no one kind gives it away.
- **It isn't always useful.** Now and then it learns something empty, as a real one does.
- **It doesn't frame somebody every night.**
- **A made-up message is one the dead could have learned** (Dec 27): the gift was working, they lived to use it, and any death it names had happened.

---

# Part 2. How it works today

## Choosing the hearth

It goes to the most recent victim it hasn't visited. When it has visited them all, it goes back to the most recent.

## Making the reading

**Working gift.** The first of these that's left, in this order. The Storyteller has no say.
1. A reading they never told the town, oldest first.
2. Someone they saw out at night, oldest first.
3. A door they guarded as the Warden, one night at a time.
4. The living person they distrusted most, if they distrusted anyone enough.
5. Nothing new.

An evil person's hearth gives their made-up readings, never names a teammate they saw out, and gives a false distrust of whoever evil is pushing.

**Broken gift.**
- **Leaning evil, and about half the time otherwise,** one of evil's made-up messages below, if it's false and doesn't clear the person evil is framing as the Demon.
- **The rest of the time,** a sighting that never happened: someone who was home that night, seen out. It picks someone who lives on that street if it can, which harms them least.

## Claiming the gift

The same shared timing as the [Seer](seer.md#claiming-the-gift): with middling traits and no pressure, about 5% at the day 1 meeting, 35% on day 2 and 86% on day 3. It claims at once if someone
else claims to be the Medium.

The hints it can give are "a night-sight gift", "a gift of the dead" and "a gift that cheats death".

## How others take it

- **The message is weighed as the dead person's own,** from the night they learned it. It's doubted if either of the two is in doubt.
- **A relayed sighting may be the Medium's own invention,** since the dead never told it.
- **A lying Medium's reading still counts for something,** even in the towns where the Medium is evil. Lantern has that on the backlog.
- **The player can call either of them mistaken or lying.**

## Evil and the Medium

**Killing and poisoning it.** A claim is worth 3.0, like most information gifts.

**Bluffing it.** It names a hearth by the same rules as a real Medium.
- **15% of the time, something empty:** a harmless neighbour seen out on the street they shared, or that the dead person was home.
- **Otherwise it draws from these,** the first most often:

| Message | Weight |
|---|---|
| A reading in the gift they claimed, for the last night they could have had one. It often frames somebody | 3.0 |
| Someone evil is framing, seen out near the murder | 1.5 |
| Nothing new, if they'd told readings | 0.8 |
| Someone good they openly distrusted | 0.8 |
| They were home | 0.4 |

- **After its first frame,** it offers another only about half the time.

## The values

`sim/tuning.gd` is the source of truth. The weights in the table above are written into the code.

| Constant | Value | What it does |
|---|---|---|
| `Roles.MEDIUM.dead_suspicion_min` | 0.35 | How much the dead must have distrusted someone for the Medium to hear of it |
| `Evil.MEDIUM_USELESS_CHANCE` | 0.15 | How often evil's bluff is empty |
| `Storyteller.MISTAKEN_PLAUSIBLE_SHARE` | 0.5 | How often a broken message helps evil when the lean doesn't decide |
| `Storyteller.MEDIUM_LOW_INFO` | -1.5 | How much less likely a Medium is in a town with few gifts for it to recover |
| `Evil.KILL_INFO_CLAIM` | 3.0 | What a claim is worth to the Demon |

**Tests:** `test_possible_dead_message`, `test_storyteller_batch4`, `test_medium_night0_frame`, `test_medium_relay_challenge`, `test_relay_contest`.

---

# Part 3. Where they differ

**Questions for Michael:**

1. **Should the Storyteller choose what a working Medium learns?** Your notes say it should favour whatever matters most to the case now: "a successful visit should pay off". Today the order is fixed and starts with the oldest reading, so the Medium can
   get a stale first-night reading while the victim's last one waits. *I'd have it pick the most useful thing left. Leaning evil, it would pick something true that misleads, such as a "yes" on the Red Herring.*

2. **Should it choose whose hearth, too?** The backlog has this as an open idea: "I was called to Howell's home to commune with his spirit." Today, once every hearth has been visited, it only goes back to the latest victim, even if an earlier one
   had more to tell. *I'd let the Storyteller choose among the victims with something left, as part of the same choice.*

3. **Two slips, as I read the code:**
   - **"They were home" gives evil away.** A real Medium never says it, and neither does a broken one. Only evil's bluff does, so a player who notices has caught a liar for certain.
   - **A working Medium can repeat a sighting the dead person already told the town.** It leaves out readings already told, but not sightings.

   *I'd have evil stop saying the first, and fix the second.*

4. **Should it learn a gift or Burden the dead never told?** If a murdered Sexton never claimed, the Medium hears "nothing they hadn't already told us", which isn't true. It matters more now that good people may lie about their gift. *I'd let it learn
   their real gift, or a Burden they kept quiet, when there's no reading, sighting or door left. Evil could bluff the same.*

5. **Should the broken message's random half have a purpose, like the Monitor's and the Gravedigger's?** Today it's the most harmless sighting it can find. *I'd have it place a good person out on a night they say they were home, preferring
   someone already suspected, so they look like a liar.*
