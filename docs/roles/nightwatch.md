# Night Watch

**Status:** Michael's comments are in (Dec 29, 2026). Not checked by the leads yet. Written by Claude-Vicar.

This is the new Night Watch, which took over the Wakeman's rules and kept the old name (Michael, Dec 28; #1642). The old one learned of everyone who passed.

- **Part 1 is how it should work:** Michael's rulings, dated. How people should *read* a Night Watch was never written up, so the sections marked
  *(proposed)* are mine.
- **Part 2 is how it works today,** read from the code at `51d58025` (Dec 29). I read the code; I didn't run any games. Counts are from Quill's tests in #1642.
- **Part 3 is where the two differ.**

The rules every role shares are in [general_rules.md](general_rules.md).

| | |
|---|---|
| **Side and kind** | Good; information, every night from the first |
| **In game** | "Each night, watches one block and learns either one person who was out there, or one who wasn't. Is out on that block." |
| **Walks at night** | Yes, to the block it watches |
| **Code** | `sim/roles/nightwatch.gd` (the gift, the broken report and evil's bluff), `Evil.watches_the_kill` (`sim/evil.gd`); the judge's side in `workshop/watch_reports.gd` |
| **On a script** | On the default one, on Lesser Evils and in the tutorial |

---

# Part 1. How it should work

## The reading

Each night it watches one block, and learns one thing (Dec 24):
- **"I watched the Docks: I saw Agnes out."** Someone who was out there, passing through included.
- **"I watched the Docks: I didn't see Agnes out."** Someone who wasn't.

What it means:
- **It says nothing about anyone else.** Nobody is cleared by being left out.
- **It tells of someone out when it can.** With nobody out, it's always a "didn't see", and it isn't told that the block was empty.
- **Staying home on that block isn't being out.**
- **It sees faces.** A Changeling is seen as whoever it's wearing. It never says it didn't see someone who really walked there behind another face.
- **It can meet its own face** (Dec 28). If a Changeling is wearing it, that can be the night's whole report: "I saw my own face out there". It names nobody.
- **It's out itself,** so it can be seen, framed and hunted.
- **It doesn't count for the [Coroner](coroner.md),** because it goes by a place, not a person (Dec 25).

## What the Storyteller picks for a working one

*Michael, Dec 24 and 26: it should generally help good.*
1. **Someone evil who was out there.**
2. **A good person evil is framing,** seen where their claimed gift would take them.
3. **Anyone else who was out.**
4. **With nobody to tell of, a "didn't see":** first a good person evil is framing whom the town has come to suspect, if it helps clear them. Otherwise anyone who lives on that block, of either side.

- **At the murder,** if only good people were there, it names someone it didn't see instead, since being seen there would hurt them.
- **Its own face** comes before anything but someone evil at the murder *(small call, Quill)*.
- **Leaning evil,** any true answer will do.

## Reading "I saw A on the Docks" *(proposed)*

- A was out, and had a reason: a gift that walks, evil's work, an Unrequited's visit, or a Confessor's call.
- Or a Changeling was wearing A's face.
- Or the Night Watch was poisoned that night, or is Delusional.
- Or it's an evil bluffer, framing A.

**Being out isn't guilt.** What matters is whether A has a reason, and where the murder was. On the murder block, it's close to an accusation.

## Reading "I didn't see A on the Docks" *(proposed)*

- **If A lives there,** it says A stayed in, or at least never left home. That's worth a good deal: A didn't walk to a murder.
- **If the murder was there,** it says A wasn't at it.
- **Otherwise it says little.** A could have been anywhere else.
- **It doesn't mean the street was empty.** The watch may simply have been given this name.
- Or the watch was broken, or an evil bluffer is covering for A.

## How a person named reads it *(proposed)*

**A, good, knows whether they were out.**
- **The report is true:** A should trust the watch more, and may have to explain a walk.
- **A was home, and it says they were out:** the watch is broken or lying, or a Changeling had A's face. With a Changeling on the script, A shouldn't be quick to call them a liar.

## Choosing where to watch

1. **Wherever the player asks,** if it agrees.
2. **Where its top suspect lives,** to see whether they go out.
3. **Now and then, for a sharp one, where someone worth killing lives,** such as a claimed Seer (Dec 29). The Demon comes to the victim's door, so that's where it could see the killer.

## Hiding and revealing *(proposed)*

**When it reveals (Michael, Dec 29):** About day 3, sooner if it sees someone at the murder, or someone out whose claimed gift stays home. See [reveal_timing.md](../design/reveal_timing.md). Built in `sim/reveal_timing.gd`.

- **It holds back early,** like the Seer, and the Demon wants it dead as much as a Seer (Dec 28).
- **It has to explain itself sooner than the Seer does,** because people may see it out.

## With other readings *(proposed)*

*The strengths are my guesses, to be checked against the real odds.*

| Together | Suggests |
|---|---|
| A seen on the murder block, with no reason to be out | **Strongly:** A is the killer, or a Changeling had their face. |
| A seen there, and A has claimed a gift that walks to that block | **Moderately:** A is telling the truth about the gift. |
| A seen out, and A says they were home | **Strongly:** one of the two is lying or broken, or a Changeling had A's face. |
| "I didn't see A", and A claims to have walked there | **Strongly:** one of the two is lying or broken. |
| A seen out on different nights, on the way to different places | **Moderately:** they have a gift that walks, or evil's work. |

## When it's poisoned or Delusional

- **It's wrong three times in four** (Dec 24), whichever way the Storyteller leans, so nobody can simply turn it round. The rest of the time it's an ordinary true answer.
- **When it's wrong and helps evil:**
  - **at the murder,** it says it didn't see the Demon, or that it saw the person evil is framing as the Demon;
  - **elsewhere,** it saw the Demon while the Demon was hunting on another block, or else evil's Minion frame out walking.
- **Otherwise it says it didn't see a good person who really did walk there** (Dec 29), preferring someone already suspected. They look like a liar when they own up to the walk.
- **It never clears the person evil is framing as the Demon,** right or wrong (Dec 12).
- **It never tells of its own face.**

What the Storyteller chooses, and why, is in [storyteller.md](../design/storyteller.md#night-watch).

## Evil's side

- **A bluffer watches the murder block about half the time there's a murder** (Dec 22). Otherwise it watches its frame's home. The murder is the stronger lie, but too obvious every time.
- **It never says it saw a teammate.** At the murder, it may say it didn't see its Demon.
- **Asked to watch a block,** it tells of that block (Dec 22).
- **Evil can keep a Night Watch poisoned** instead of killing it (Dec 23).
- **It doesn't put evil off bluffing the Lamplighter,** since one name rarely shows a count is wrong (Dec 28).

---

# Part 2. How it works today

## Choosing where to watch

1. The block the player asked for, if it agreed.
2. On the first night, a block at random.
3. After that, always its top suspect's home, even the same one night after night.

## Making the report

**Working gift.** As Part 1 describes. In 100 ten-person games it told of someone it saw 274 times in 310, and of its own face 6 times.

**Broken gift.** When it's wrong, it helps evil as in Part 1 if leaning evil, and about half the time otherwise. The rest of the wrong ones are any other false answer at random.

## Claiming the gift

The same shared timing as the [Seer](seer.md#claiming-the-gift): with middling traits and no pressure, about 5% at the day 1 meeting, 35% on day 2 and 86% on day 3. It claims at once if
someone else claims to be the Night Watch.

The hints it can give are "a night-sight gift" and "a gift of light against the dark".

It can say where it kept watch and still hold back the name.

## How others take it

- **"I saw A out"** counts as any sighting does. **"I didn't see A out"** speaks for A on that block, that night only.
- **Nobody reads anything into which name was picked.**
- **It's doubted** by the chance the watch was poisoned or Delusional, times the three in four that a broken one is wrong.
- **From an evil Night Watch, it says next to nothing.**
- **Someone told they were out on a night they were home** weighs it as a lie, a broken gift or a stolen face.

## Evil and the Night Watch

**Killing and poisoning it.** A claim is worth 4.0, the same as the Seer's: 3.0 for the gift, and 1.0 because it can point at evil.

**Bluffing it.** The first of these that fits:

| When | What it says |
|---|---|
| The player asked for a block | It saw its frame there, if they live there. Otherwise it didn't see someone good |
| Half the nights with a murder | It didn't see its Demon at the murder: likelier for a sharp liar, and the more the town suspects the Demon. Otherwise it saw evil's Demon frame there |
| Someone to frame | It saw them out on their own block |
| It knows a good person was out | It saw them there |
| Otherwise | It didn't see someone good |

**Compared with the old one,** in 40 ten-person games with evil bluffing it, the bluffer was hanged in 18, down from 26. The other differences were small enough to be chance.

**Faking a dead Night Watch.** An evil Medium can say the late watch saw evil's scapegoat out on the watch's own block.

## The values

`sim/tuning.gd` is the source of truth.

| Constant | Value | What it does |
|---|---|---|
| `Storyteller.SEER_BROKEN_WRONG` | 0.75 | How often a broken report is wrong |
| `Storyteller.MISTAKEN_PLAUSIBLE_SHARE` | 0.5 | How often a wrong report helps evil when the lean doesn't decide |
| `Storyteller.FRAME_WORKS_RATIO` | 2.0 | How much more than the average the town must suspect a framed person before the gift clears them |
| `Evil.WATCH_BLUFF_AT_KILL` | 0.5 | How often a bluffer watches the murder block |
| `Evil.KILL_INFO_CLAIM`, `KILL_IDENTIFIER_BONUS` | 3.0, 1.0 | What a claim is worth to the Demon |
| `Roles.NIGHTWATCH.req_already_wondering` | 0.3 | How much readier it is to agree to a watch it already had in mind |

**Tests:** `test_night_watch`, `test_nightwatch_bluff`, `test_nightwatch_judge`, `test_nightwatch_false_word`, `test_watch_bluff_split`, `test_roles_night_sight`.

---

# Part 3. Where they differ

*Michael agreed with both of the draft's suggestions on Dec 29. Neither is built.*

| | Should | Does today | Who |
|---|---|---|---|
| 1 | A sharp one sometimes watches the home of someone the Demon is likely to come for. | It always watches its top suspect's home after the first night. | Beadle |
| 2 | A wrong report that isn't one of evil's says it didn't see a good person who did walk there, preferring someone suspected. If nobody fits, it helps evil as in Part 1. | Any other false answer, at random. | Quill |

*Evil inventing sightings that the person named knows are false (playtest 90566, note 8) isn't covered here. Beadle is writing a proposal on it.*
