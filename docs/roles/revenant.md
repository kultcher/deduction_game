# Revenant

**Status:** draft for Michael (Jan 1, 2027). Not checked by the leads yet. Written by Claude-Vicar.

- **Part 1 is how it should work:** Michael's rulings, dated. The sections marked *(proposed)* are mine.
- **Part 2 is how it works today,** read from the code (Jan 1), with figures from test games.
- **Part 3 is where the two differ,** with my questions.

The rules every role shares are in [general_rules.md](general_rules.md). Evil roles use the same layout, with the town's side in place of evil's.

| | |
|---|---|
| **Side and kind** | Evil; a Minion |
| **In game** | "Hides a totem somewhere each day it has none in play. If hanged while a totem is hidden, a good soul who voted for it turns evil until the totem is found (not while the Sexton's bell suppresses minions)." |
| **Walks at night** | No |
| **Code** | `sim/roles/revenant.gd` (the totem, the curse and whom it takes); `turn_evil` and `free_turned` in `sim/world_meeting.gd`; `find_totem` in `sim/world_night.gd`; `revenant_fear_cost` in `sim/mind_vote.gd`; `revenant_frame` in `sim/evil_frames.gd` |
| **On a script** | On the default one, and on Lesser Evils |

---

# Part 1. How it should work

## The totem

- **It hides one totem, by day, at a place it visits.** The totem stays there until you find it.
- **Burn one that was there at dawn, and that day's hanging is safe.** The Revenant can't hide another until the next day.
- **It can go back to the same spot** (Dec 21).
- **The totem is caked with something from the Revenant's home street,** so finding it is also a lead.

## The curse

**If the Revenant is hanged with a totem hidden,** one of the good people who voted yes turns evil.

- **The whole town knows it happened.** That proves the hanged person was the Revenant. Nobody is told who turned.
- **The Storyteller chooses who** (Dec 7). Leaning evil, it takes the voter the Demon would most like gone, unless the town already distrusts them.
- **It never takes you,** and it needs a good person's yes.
- **It fails** if the Revenant was poisoned or the Sexton's bell held.
- **Burn the totem afterwards, and the curse lifts.** Whoever it took is good again.

## The person who turned

- **They keep their gift and go on claiming it.** What they say from then on is made up, as any evil bluffer's is.
- **They know the evil team, and the team knows them.**
- **Once freed, they remember nothing of it.** They take back what they said while turned, and can't say who else is evil.

## Being afraid of it

- **Someone who takes a person for the Revenant is wary of hanging them** (Dec 15). A strong case can outweigh it. They say so: "I would name Howell, but I fear they could be the Revenant, and their hanging would turn one of us."
- **The fear goes** at four or fewer alive, on a day a totem was burned, or when they think the person is the Demon.

## Reading the curse *(proposed)*

"Howell hanged, and somebody turned":
- **Howell was the Revenant.** That's proof.
- **One of the good people who voted yes is evil now.** Someone who voted no isn't the one.
- **What the voters said before the hanging still stands.** What they've said since might not.

**A hanging with no curse** tells you a little: they probably weren't the Revenant, unless the totem had been burned, the bell rang, they were poisoned or only evil people voted for them.

## With other clues *(proposed)*

*The strengths are my guesses, to be checked against the real odds.*

| Together | Suggests |
|---|---|
| An Archivist names X or Y as the Revenant, and X is hanged with no curse | **Moderately:** Y is the Revenant. |
| The totem is caked with something from one street, and only one suspect lives there | **Moderately:** they're the Revenant. |
| A voter's readings start pointing away from people they'd accused before the curse | **Weakly:** they're the one who turned. |
| A Confessor read a yes-voter as good before the curse | **It may no longer hold.** They were good then. |
| A Sexton says the bell held that day, and the curse fell | **For certain:** the Sexton was poisoned, mistaken or lying. |

## Evil's side

- **Evil wants it hanged once the totem is hidden** (Dec 18). It pushes its own Revenant in place of its Minion frame, every time.
- **No lie calls it the Revenant,** since people would be afraid to hang it.
- **The Revenant still defends itself,** and doesn't push itself. Giving up its defence, or provoking people, was left open (Dec 18).
- **Its teammates may vote to hang it.**

---

# Part 2. How it works today

It matches Part 1, apart from what Part 3 asks.

## The totem

- **It nearly always hides one on Day 1:** 45% of the time each morning, 60% each afternoon, and always by evening. It's wherever the Revenant is at the time, never in a home.
- **Only you can find it.** Townsfolk never look for it or talk of it.

## What the curse does to a game

**32 ten-person games, nobody playing, a Revenant always in town** (Jan 1, just before the new reveal timing merged):

| | The curse fell | The Revenant wasn't hanged |
|---|---:|---:|
| Games | 17 | 15 |
| Evil won | **14** | 4 |

- **Every time it was hanged, the curse fell.** All 17 times a totem was hidden, and a good person had voted yes.
- **Nobody who turned was ever found out.** All 17 were still alive at the end. The town hanged none of them, and the Demon doesn't kill its own.
- **It was hanged early:** on day 2 or 3 in 11 of the 17.
- **The curse took all sorts,** most often a Rumormonger (5) or a Surveyor (3), whose readings were already told.
- **The totem was usually at the tavern or the bakery,** 16 of 31. One game ended before it hid any.

**The two columns are different games, not the same ones replayed,** so the curse may not explain the whole gap.

**This is the worst case.** With nobody playing, nobody can burn the totem. The test player doesn't look for one either. So I can't say how often a real player gets out of it.

## Evil

- **Teammates vote to hang it a little over half the time,** once someone good has accused or nominated it and five or more are alive.
- **Evil goes back to its innocent frame** the moment the curse isn't ready.

## The values

`sim/tuning.gd` is the source of truth.

| Constant | Value | What it does |
|---|---|---|
| `Roles.REVENANT.place_totem_probs` | 0.45, 0.6, 1.0 | How likely it is to hide the totem each morning, afternoon and evening |
| `Roles.REVENANT.evil_vote_hang_prob` | 0.55 | How often a teammate votes to hang it |
| `Meeting.REVENANT_CURSE_FEAR` | 0.30 | How much the fear of the curse holds back a vote |
| `Evil.TEAMMATE_VALUE_REVENANT_CURSE` | 0.25 | What its life is worth to evil, once the totem is hidden |
| `Workshop.REVENANT_NON_CURSE_WEIGHT` | 0.05 | How far the judge still allows for a Revenant hanged with no curse |

**Tests:** `test_revenant_votes`, `test_revenant_frame`, `test_revenant_non_curse`, `test_totem_evidence`, `test_turned_premise`.

---

# Part 3. Where they differ

**Questions for Michael:**

1. **Should the town help you find the totem once the curse has fallen?** Hanging the Revenant is the right thing to do, and today it mostly loses the game unless you burn the totem. Townsfolk do nothing about it. You left the idea of them searching for totems open (Dec 21). *I'd keep the burning as your job, but have people help.
   Once the curse falls, anyone who saw the Revenant about by day says where: "Howell was at the bakery most of yesterday." It gives you places to search, and the person who turned could point you to the wrong one.*

2. **Should the Revenant ever stop defending itself, or provoke people?** You left this open on Dec 18, until you'd seen how evil pushing it plays. *I'd drop the idea. It was hanged in 17 of 32 games without any help from itself, and if it gave up its defence, that would soon give it away.*

3. **Can it hide a second totem on the same day?** Today it can, if you burn one that it hid earlier that same day. You'd think the hanging was safe, and so would the town, whose fear of the curse goes for the day. *I'd stop that: burn a totem, and that day is always safe.*

4. **What does someone say if you tell them they were turned?** This has been open since Dec 22. Once freed, they remember nothing. *I'd have them admit to a stretch they can't account for, without confirming it. Evil can sometimes say the same once a curse has lifted, so it's a clue and not proof.*

5. **A small wording fix.** When you burn a totem, it says "The Revenant's spirit will seek a new hiding place", but it can use the same one. *I'd say "The Revenant will hide another."*
