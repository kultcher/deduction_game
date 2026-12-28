# Night Watch

**Status:** draft for Michael (Dec 28, 2026). Not checked by the leads yet. Written by Claude-Vicar.

- **Part 1 is how it should work:** Michael's rulings, dated. How people should *read* a Night Watch was never written up, so the sections marked
  *(proposed)* are mine, following the Seer and the Confessor.
- **Part 2 is how it works today,** read from the code at `d2efcbdb` (Dec 28). I read the code; I didn't run any games.
- **Part 3 is where the two differ,** with my questions.

The rules every role shares are in [general_rules.md](general_rules.md). The Wakeman, an experimental rework, is in
[experimental_roles_dec24.md](../design/experimental_roles_dec24.md).

| | |
|---|---|
| **Side and kind** | Good; information, every night from the first |
| **In game** | "Each night, watches one block and learns who moved through it. Is out on that block." |
| **Walks at night** | Yes, to the block it watches |
| **Code** | `sim/roles/nightwatch.gd` (the gift and evil's bluff), `Evil.watches_the_kill` (`sim/evil.gd`); the judge's side in `LiveActivity._list_mix` (`workshop/`) |
| **On a script** | On the default one and on Lesser Evils |

---

# Part 1. How it should work

## The reading

Each night it watches one block, and learns everyone else who was out there: "I watched the Docks: I saw Agnes and Bart out." It sees whoever passed through on the way somewhere else, too.

- **It sees faces.** A Changeling is seen as whoever it's wearing.
  - If that person was out there as well, it sees the same face twice, and says so (Dec 12).
  - If the face is its own, it says it saw itself, beside the list (Dec 22).
- **A Vindictus's dark night hides everyone.** It just saw nobody, and it isn't told why (Dec 24).
- **It's out itself,** so it can be seen, framed and hunted.
- **It doesn't count for the [Coroner](coroner.md),** because it goes by a place, not a person (Dec 25).

## Reading "I saw A on the Docks" *(proposed)*

- A was out that night, and had a reason: a gift that walks, a Minion's or the Demon's errand, an Unrequited's visit, or a Confessor's summons.
- Or a Changeling was wearing A's face.
- Or the Night Watch was poisoned that night, or is Delusional. The whole list is then worth nothing, not just one name (Nov 18).
- Or it's an evil bluffer, putting a frame on the street.

**Being out isn't guilt.** What matters is whether A has a reason for it, and where the murder was. On the murder block, it's close to an accusation.

## Reading "I saw nobody" *(proposed)*

- Nobody crossed that block. So the killer didn't go that way, and nobody who lives there went out.
- It backs anyone who lives there and says they were home.
- It goes against anyone who says they walked there.
- With a Vindictus on the script, and someone hanged that day, it may have been a dark night.

## How a person named reads it *(proposed)*

**A, good, knows whether they were out.**
- **A was there:** the list is true, and A should trust the Night Watch more. A may have to explain themselves.
- **A was home:** the watch was broken, or lying, or a Changeling had A's face. On a script with a Changeling, A shouldn't be too quick to call them a liar.

**A was on that block and isn't on the list:** the watch was broken, or is lying.

## Choosing where to watch

*Proposed. Michael hasn't ruled on it.*

1. **Wherever the player asks,** if it agrees.
2. **Where its top suspect lives,** to see whether they go out.
3. **Now and then, where someone worth killing lives.** The Demon comes to the victim's door. See question 1.

## Hiding and revealing *(proposed)*

- **It holds back early,** like the Seer. A claimed Night Watch is the gift the Demon most wants dead, and each night adds a list.
- **It has to explain itself sooner than the Seer does,** because people may see it out.

## With other readings *(proposed)*

*The strengths are my guesses, to be checked against the real odds.*

| Together | Suggests |
|---|---|
| A seen on the murder block, with no reason to be out | **Strongly:** A is the killer, or a Changeling had their face. |
| A seen there, and A has claimed a gift that walks to that block | **Moderately:** A is telling the truth about the gift. |
| A seen out, and A says they were home | **Strongly:** one of the two is lying or broken. |
| A seen here, and someone else saw A across town | **Strongly:** a Changeling, or one of the two is wrong. |
| A [Lamplighter](../design/storyteller.md#lamplighter)'s count is lower than the names on the list | **Strongly:** one of the two is wrong or lying. |
| "I saw nobody", and someone was killed on that block | **Strongly:** the watch is broken or lying, or the night was dark, or nobody walked to the kill. |
| Two lists of the same person out, on different nights | **Moderately:** they have a gift that walks, or evil work. |

## When it's poisoned or Delusional

- **The list is never the true one** (Dec 7).
- **It keeps any good person who really passed,** so part of it can be borne out (Dec 7).
- **Leaning evil** (Dec 7 and 12):
  - if the Demon was out and the watch was somewhere else than the murder, it shows the Demon there, which gives them an alibi;
  - on the murder block, it shows evil's Demon frame;
  - otherwise it shows evil's Minion frame, out walking. It never shows the Demon frame away from the murder.
- **It can show the same face twice,** as if a Changeling were about, when none is alive (Dec 12).

What the Storyteller chooses, and why, is in [storyteller.md](../design/storyteller.md#night-watch).

## Evil's side

- **A bluffer watches the murder block about half the time there's a murder,** and sees evil's Demon frame there. Otherwise it watches the frame's home. The murder is the stronger lie, but too obvious
  every time (Dec 22).
- **It never puts a teammate on its list.**
- **Evil can keep a Night Watch poisoned** instead of killing it (Dec 23).
- **Evil drops a planned Lamplighter bluff** once it learns a Night Watch is in play, since a real one could catch its counts (Dec 22).

---

# Part 2. How it works today

## Choosing where to watch

1. The block the player asked for, if it agreed.
2. On the first night, a block at random.
3. After that, always its top suspect's home block. It doesn't mind watching the same one night after night.

## Making the list

**Working gift.** Everyone whose route crossed the block, apart from itself. It includes people who live there and went out.

**Broken gift.** Leaning evil, and about half the time otherwise, it's the list Part 1 describes. The rest of the time it adds someone at random who wasn't there. Good people who
really passed stay on it either way, and evil people who really passed come off it.

The doubled face comes up 35% of the time leaning evil and 10% when neutral, if the script has a Changeling and none is alive.

**A broken list almost never says "nobody".** It always adds a name, unless there's nobody left to add.

## Claiming the gift

The same shared timing as the [Seer](seer.md#claiming-the-gift): with middling traits and no pressure, about 5% at the day 1 meeting, 35% on day 2 and 86% on day 3. It claims at once if
someone else claims to be the Night Watch.

The hints it can give are "a night-sight gift" and "a gift of light against the dark".

It can say where it kept watch and still hold back whom it saw.

## How others take it

- **A list is sound or broken as a whole** (Nov 18). It's doubted only as far as the watcher may have been poisoned or Delusional (Dec 21).
- **If the watcher is evil, the list says nothing,** about the people on it or off it (Dec 21).
- **It's read together with the rest of that night:** sightings, alibis, Lamplighter counts and Confessor readings.
- **Someone on the list who knows they were home** may take the watcher for a liar, though they allow for a Changeling on a script that has one.
- **It isn't weighed by trust in the watcher.** Lantern tried that on Dec 22 for all such reports, and Michael dropped it as too big a hit to evil.

*Lantern, 40 ten-person towns with no player: evil claimed the Night Watch more than any other gift, and 25 of the 55 good people hanged had been named by an evil list.*

## Evil and the Night Watch

**Killing and poisoning it.** A claim is worth 4.5, more than any other: 3.5 for the gift, and 1.0 because it can point at evil.

**Keeping it poisoned.** Evil judges its lists by its own people alone: whether one of them was there and left off, or named and wasn't. In 24 ten-person games with a Night Watch and a Poisoner, it kept one
poisoned in 5 (Beadle).

**Bluffing it.** Each night it makes up a list:

| When | Where it says it watched | Whom it says it saw |
|---|---|---|
| The player asked for a block | That block | Good people it knows were there, and its frame if they live there |
| Half the nights with a murder | The murder block | The same, and evil's Demon frame |
| Otherwise | Its frame's home block | The same, and the frame |
| A dark night evil knows about | Any of those | Nobody |

From the second night on, it nearly always names someone.

**Faking a dead Night Watch.** An evil Medium can say the late watch saw evil's scapegoat on its last night.

## The values

`sim/tuning.gd` is the source of truth.

| Constant | Value | What it does |
|---|---|---|
| `Evil.WATCH_BLUFF_AT_KILL` | 0.5 | How often a bluffer watches the murder block |
| `Storyteller.MISTAKEN_PLAUSIBLE_SHARE` | 0.5 | How often a broken list helps evil when the lean doesn't decide |
| `Storyteller.PHANTOM_CHANGELING_SHARE`, `PHANTOM_CHANGELING_NEUTRAL_SHARE` | 0.35, 0.1 | How often a broken list shows a face twice |
| `Evil.KILL_CLAIM_BY_ROLE`, `KILL_IDENTIFIER_BONUS` | 3.5, 1.0 | What a claim is worth to the Demon |
| `Roles.NIGHTWATCH.req_already_wondering` | 0.3 | How much readier it is to agree to a watch it already had in mind |
| `Workshop.EVIL_SIGHTER_TRUTH` | 0.15 | How often the judge expects an evil watcher to tell the truth |

**Tests:** `test_roles_night_sight`, `test_nightwatch_whole_list`, `test_nightwatch_same_face`, `test_nightwatch_bluff_teammates`, `test_watch_bluff_split`, `test_liars_watch_list`.

---

# Part 3. Where they differ

**Questions for Michael:**

| | Question | Today | I'd suggest |
|---|---|---|---|
| 1 | Should it always watch its top suspect's home? | Yes, every night after the first, even the same block again and again. | Mostly. Now and then, a sharp one watches the home of someone the Demon is likely to come for, such as a claimed Seer. That's where it could see the killer. |
| 2 | A broken Night Watch almost never says "I saw nobody", so an honest one who says it is nearly always sound. Should a broken one sometimes say it? | Hardly ever. | Yes, when someone evil really crossed the block and nobody good did: the list leaves them out and says nobody. |
| 3 | The same goes for evil's bluff. From the second night it nearly always names someone, so "I saw nobody" nearly proves the speaker good. Should a bluffer sometimes say it? | Only on a dark night, or a block the player chose. | Yes, about one night in four. It gives up a frame that night, but its other lists are more believable, and it can cover for a teammate who lives on that block. |
