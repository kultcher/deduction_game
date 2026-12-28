# Lamplighter

**Status:** draft for Michael (Dec 28, 2026). Not checked by the leads yet. Written by Claude-Vicar.

- **Part 1 is how it should work:** Michael's rulings, dated. How people should *read* a Lamplighter was never written up, so the sections marked
  *(proposed)* are mine, following the Dowser, the other gift that counts.
- **Part 2 is how it works today,** read from the code at `82014a2e` (Dec 28). I read the code; I didn't run any games.
- **Part 3 is where the two differ,** with my questions.

The rules every role shares are in [general_rules.md](general_rules.md).

| | |
|---|---|
| **Side and kind** | Good; information, every night from the first |
| **In game** | "Each night, walks the lamp route and learns how many other people were out." |
| **Walks at night** | Yes, through every block, and home again |
| **Code** | `sim/roles/lamplighter.gd` (the gift, the broken count and evil's bluff), `sim/lamp_bluff.gd` (evil dropping the bluff); the judge's side in `LiveActivity._list_mix` (`workshop/`) |
| **On a script** | On the default one and on Lesser Evils |

---

# Part 1. How it should work

## The reading

Each night it walks the whole town and learns a number: "Walking the lamps, I counted 2 others out." It doesn't learn who they were, or where.

- **It counts everyone who left home that night,** whatever for: the Demon on its way to kill, a Minion's errand, a gift that walks, an Unrequited's visit, or someone called by a Confessor.
- **It never counts itself.**
- **It's a count, not a sighting.** A Vindictus's dark night doesn't spoil it (Dec 24), and a Changeling counts as one person, whatever face it wears.
- **It can be seen anywhere,** since its route crosses every block.
- **It doesn't count for the [Coroner](coroner.md),** because it goes by a place, not a person (Dec 25).

## Reading "N others were out" *(proposed)*

**The count is checked against everyone who admits to being out.**
- **It matches:** everyone is accounted for. That backs all of them a little.
- **It's higher:** someone hasn't owned up. On a night with a murder, one of them is probably the killer.
- **It's lower:** someone who says they were out wasn't. Or the count is wrong.
- **Zero:** nobody else was out. If someone was murdered that night, no killer walked: the Demon is one that kills by day, or the count is wrong.

Any of these can also mean the Lamplighter was poisoned that night, is Delusional, or is an evil bluffer.

**It names nobody.** So it proves nothing alone, and gets stronger with every claim and sighting put beside it.

## How a person reads it who was out that night *(proposed)*

**A, good, was out:** the count should include them. A zero is false, and A knows it at once. That tells A the Lamplighter is lying or broken, though A may have to admit to being out to say so.

**A, good, was home:** the count tells A nothing new about the Lamplighter.

## Choosing where to go

It doesn't. The route is always the whole town, and the player can't ask it to change.

## Hiding and revealing *(proposed)*

- **It holds back early,** like the Seer, but has less to fear. The Demon wants it dead less than most, because it points at nobody.
- **It has to explain itself soon,** because it's out every night, in every street.
- **A run of counts is worth more than one.** It should give all of them when it speaks.

## With other readings *(proposed)*

*The strengths are my guesses, to be checked against the real odds.*

| Together | Suggests |
|---|---|
| The count is one more than the people who say they were out | **Moderately:** someone is hiding a walk. |
| The count is lower than the people a sighting or a list shows out | **Strongly:** one of the two is wrong or lying. |
| A claimed walker dies, and the count drops by one the next night | **Moderately:** their gift was real. |
| Someone claims a gift that walks, and the count leaves no room for them | **Moderately:** they stayed in, and are lying. |
| "Nobody else out", on a night with a murder | **Strongly:** the count is wrong or lying, or no Demon walked. |
| The Lamplighter seen on two blocks in one night | It fits. Only the Sexton and the Changeling can say the same. |

## When it's poisoned or Delusional

- **The count is never the true one** (Dec 7).
- **Leaning evil** (Dec 7):
  - with two or more evil people bluffing gifts that walk, it's high enough to back every walking claim;
  - with one, and two or more good people who claim to walk, it's one too low, so somebody's outing doesn't add up.
- **Otherwise it's close to what a bluffer would say,** and doesn't swing about from night to night (Dec 21).
- **A Lamplighter who can tell its own count is impossible** is sure its gift was turned, and says so (Dec 24).

What the Storyteller chooses, and why, is in [storyteller.md](../design/storyteller.md#lamplighter).

## Evil's side

- **A bluffer counts the people evil can vouch for,** and keeps close to that number every night (Dec 21).
- **The Demon bluffing it counts the killer too,** because an honest Lamplighter would have (Dec 27).
- **Evil drops the bluff once it learns a Night Watch is in play** (Dec 22), and is seven times less likely to be given it then (Dec 24). If the Wakeman replaces the Night Watch, this mostly stops
  mattering. See question 2.

---

# Part 2. How it works today

## Making the count

**Working gift.** The number of people who left home that night, apart from itself.

**Broken gift.** The Storyteller starts from **the walkers people already know about**: living good people who have claimed a gift that walks or the Unrequited, teammates bluffing one, and the Demon if it walked.

- **Leaning evil, and about half the time otherwise,** it uses the evil count from Part 1 if one fits. If not, it takes that starting number, or one more or less, and keeps the same difference on later
  nights.
- **The rest of the time** it's any other wrong number, up to everyone else alive.

## Claiming the gift

The same shared timing as the [Seer](seer.md#claiming-the-gift): with middling traits and no pressure, about 5% at the day 1 meeting, 35% on day 2 and 86% on day 3. It claims at once if
someone else claims to be the Lamplighter.

The hints it can give are "a night-sight gift" and "a gift of light against the dark".

## How others take it

- **The judge weighs it with the rest of that night:** sightings, alibis, lists and Confessor readings. It asks whether that many people could have been out.
- **A count is sound or broken as a whole.** Broken, it says nothing.
- **From an evil Lamplighter, a count says nothing** (Dec 21).
- **A teller's own sightings count against it.** "Nobody else out", beside "I saw Merritt out on my round", means a broken count or a lie (playtest 73956).
- **In the Workshop,** the player says who was out by role, and can name more than were counted (Dec 27). It isn't scored.

## Evil and the Lamplighter

**Killing and poisoning it.** A claim is worth 2.0, less than most information gifts.

**Dropping the bluff.** Before it has claimed, or told anyone a reading, evil gives up this bluff once a good person's claim or reading shows that a Night Watch is in play. It takes a spare that stays
home if it has one, and otherwise guesses.

**Bluffing it.** It starts from the same number of known walkers as the broken gift. Then it adds or takes away one, for the first of these reasons that fits, and keeps to it while the reason holds:

| | When | Why |
|---|---|---|
| One less | Any good person has claimed a gift that walks | To frame a claimed walker |
| One more | The Poisoner or the Changeling is on the script, but not in play | To suggest a Minion that isn't there |
| One more | A teammate is bluffing the Confessor | To back their outings |

If the count would make evil look worse, it can say one more or one less instead.

## The values

`sim/tuning.gd` is the source of truth. The bluffer's one more or one less is written into the code.

| Constant | Value | What it does |
|---|---|---|
| `Storyteller.MISTAKEN_PLAUSIBLE_SHARE` | 0.5 | How often a broken count helps evil when the lean doesn't decide |
| `Evil.KILL_CLAIM_BY_ROLE` | 2.0 | What a claim is worth to the Demon |
| `BLUFF_LAMP_WATCHED` | -5.0 | How much less likely evil is to be given the bluff beside a real Night Watch |

**Tests:** `test_lamplighter_bluff`, `test_lamplighter_count_mix`, `test_lamp_bluff_drop`, `test_lamp_answer`, `test_lamp_picker`, `test_storyteller_batch4`.

---

# Part 3. Where they differ

**Questions for Michael:**

| | Question | Today | I'd suggest |
|---|---|---|---|
| 1 | Should evil's bluff lean high rather than low? A count that's too high is nearly impossible to disprove. One that's too low is caught by a single sighting. | It goes one low whenever any good person has claimed to walk, which is most games by day 3. It only goes high when nobody has. | Yes. Go low only when evil's frame is one of the people who claim to walk, since that's when it pays. Otherwise go one high when there's a reason to. |
| 2 | If the Wakeman replaces the Night Watch, should evil avoid the Lamplighter bluff beside a Wakeman instead? | Only a Night Watch counts. | No. A Wakeman names one person a night, so it rarely shows a count is wrong. The bluff would simply become safer. |
| 3 | Is the gift too easy to confirm? It's an old open question in `DESIGN.md`: an honest Lamplighter is out in every street, every night, and hardly anyone else can be seen on two blocks. | Nothing limits it. | Leave it. Being seen out only shows that they walk. Evil bluffing it gets the same cover for being seen anywhere, and that's what makes it a good bluff. |
