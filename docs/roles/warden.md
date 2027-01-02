# Warden

**Status:** Michael's comments are in (Dec 31, 2026). Not checked by the leads yet. Written by Claude-Vicar.

- **Part 1 is how it should work:** Michael's rulings, dated. How people should *read* a Warden was never written up in one place, so the sections marked *(proposed)* are mine.
- **Part 2 is how it works today,** read from the code at `f2e9405a` (Dec 31). I read the code; I didn't run any games.
- **Part 3 is where the two differ.**

The rules every role shares are in [general_rules.md](general_rules.md).

| | |
|---|---|
| **Side and kind** | Good; protection, every night from the first kill night |
| **In game** | "Each night (not Night 0), chooses one person and walks to their block. That person is safe from the Demon that night." |
| **Walks at night** | Yes, to the block of whoever it guards |
| **Code** | `sim/roles/warden.gd` (the pick, saves, and evil's bluff); `World._warden_credit` in `sim/world_night.gd`; `Evil.fake_quiet_target` in `sim/evil.gd` |
| **On a script** | On the default one and on Lesser Evils |

---

# Part 1. How it should work

## The guard

- **It guards one other person each night.** If the Demon comes for them, they live. It can't guard itself.
- **Not on the night before you arrive,** when there's no kill to stop (Nov 13). The exception is a script with a Breathstealer, whose first visit that night is worth guarding against.
- **It isn't told whether the Demon came.** All it sees is that nobody died.
- **The player's ward comes first** (Dec 12). If the ward stopped the Demon at that same door, the save is the ward's.

## Believing it made a save

**A quiet night is a clue, not proof.** The Warden takes one as its own save, unless something else it knows of explains it as well, such as two Veteran claims or a ward that stopped the Demon elsewhere.

## Reading "nobody died, and I was at Agnes's door"

What it's worth depends on what else could explain the quiet night (Michael, Dec 22):
- **a living Veteran claimant,** or a Veteran nobody has claimed yet;
- **a Hexer** on the script, whose hex can find nobody;
- **the player's ward;**
- **the Warden being poisoned, Delusional or lying.**

**Whatever is left speaks for Agnes,** and never against the Warden. It also makes the Warden a little likelier to be real, once, from its best save.

## Reading "I was at Agnes's door, and Agnes died" *(proposed)*

- **A working guard holds.** So the Warden was poisoned that night, is Delusional, or is lying.
- **A liar has little reason to say it.** It's an awkward thing to own up to, so it speaks for the Warden's honesty more than against it.
- **It hints at a Poisoner,** if there's one on the script.

## How the person guarded reads it *(proposed)*

**A, good, is told "I guarded you, and nobody died":**
- A knows they're good, so the save could well be real. It's a good reason to trust the Warden.
- An evil bluffer could say the same to win A over.

## Choosing a door

- **It leans towards gifts with more to learn** (Michael, Dec 31), so a Seer before a Clerk whose reading is spent.
- **A gift confided to it in private counts too** (Michael, Dec 31), as much as one told to the town.
- **Trust and suspicion still weigh,** so it can guard the wrong person.
- **It can be asked,** and agrees by how far it trusts whoever it's asked to guard.

## When the person it guarded dies

**It keeps quiet at first** (Michael, Dec 31), since saying so makes it look like a liar. It owns up in private to someone it trusts, or before the town if it's under pressure. Asked directly, it tells the truth, as today.

## Hiding and revealing

**When it reveals (Michael, Dec 29):** Day 3 at the earliest. It prefers to stay hidden longer than other gifts. See [reveal_timing.md](../design/reveal_timing.md). Not built.

- **A save is a reason to come out:** the town would want to know the Demon came to that door (Nov 20).
- **Coming out, it tells its saves so far,** and each new one at the next meeting (Dec 22).
- **The Demon wants it dead as much as it does most information gifts,** and is less inclined to kill people a known Warden may be guarding.

## With other readings *(proposed)*

*The strengths are my guesses, to be checked against the real odds.*

| Together | Suggests |
|---|---|
| A save, and someone was seen near that door that night | **Strongly:** that person is the Demon, unless they had another reason to be there. |
| A save, and a Veteran who says it was attacked that night | **Strongly:** one of the two is wrong or lying. |
| A save, and a sighting of the Warden on that block | **Moderately:** the Warden is telling the truth about where it was. |
| A save, and a suspect seen on another block | **Moderately:** the suspect isn't the Demon, if the save is real. |
| The guarded person died, and another gift went wrong the same night | **Weakly:** only one of them can have been poisoned, so look for a Delusion or a lie as well. |

## When it's poisoned or Delusional

- **The guard just fails.** It still knows whose door it kept, and says so truthfully (Dec 7). The Storyteller has nothing to choose.

## Evil's side

- **An evil Warden fakes saves** on quiet nights (Nov 20), with the same words as a real one.
- **A fake Warden seldom says it lost the person it guarded:** on a night somebody is killed, 1 time in 30 it says that the victim was the one it guarded (Michael, Jan 1). Verger's limits: the door has to fit where it was that night, and never on a night it claims a save or has already told its door. Not built.
- **The Demon can fake the quiet night** (Dec 22): once a game, behind a teammate's Warden or Veteran bluff, it may walk to a dead person's home and kill nobody. It doesn't when the only save to claim is one evil won't claim, so it fakes one less often than it did: "Yes, keep it" (Michael, Dec 31).
- **It drops a save** where it has heard the player's ward stood (Dec 22).
- **It chooses whose save to claim** (Michael, Dec 31):
  - never either of evil's frames, since a save speaks for the person guarded;
  - a teammate under suspicion 1 time in 4, when it could have guarded them that night;
  - otherwise a good person the town already trusts, whose thanks help the bluff.

---

# Part 2. How it works today

## Choosing a door

The highest score wins, with some chance in it:
- **Whether they've claimed an information gift,** before the town or to it in private, less how far it suspects them. One with readings still to come counts in full, on any day; a first-night gift that's spent counts about an eighth of that, and a Gravedigger's about a third.
- **Trust, for or against.**
- **Suspicion, against.**
- **Your word:** a case that someone is good makes it likelier to guard them.

If you've asked it to guard somebody and it agreed, it does.

## Making and telling a save

- **After a quiet night,** it believes the save unless it knows of two or more other explanations. Each living Veteran claimant is one, and so is a ward of yours that it knows about.
- **Believing it,** it trusts that person a little more. If it already trusts them enough, it tells them in private, and with it the gift.
- **It doesn't allow for a Hexer,** though listeners now do. That's an open item in `BACKLOG.md` (Beadle).

**When its watch fails,** and the person it guarded is killed, it knows only that they died, never why (Michael, Dec 31; built Jan 1).
- **It says nothing of it the next day.**
- **From the day after that, it may own up in private,** to one person in all, somebody it trusts as far as it would to tell of a save. That tells them its gift too. It doesn't if it has promised to tell you first.
- **Before the town, it owns up once it's nominated, on the block or pressed hard.**
- **Asked about its nights,** it says truthfully that it was at that door, as before.

It's rare: the real Warden's guard was on the victim's door on none of 73 nights with a killing, in 40 unled games.

## Claiming the gift

It holds back more than most: about as much on day 3 as on day 2, where other hidden gifts loosen. A save it believes in cancels most of that. It claims at once if someone else claims to be the Warden.

## How others take it

As in Part 1, for a save. A guard on a night with no death also places the Demon at that door, as far as nothing else explains the quiet.

**In the Workshop,** the report of a guard on somebody who died can be challenged as mistaken or a lie, never as a sound reading.

## Evil and the Warden

**Killing it.** A claim is worth 3.0, the same as most information gifts. If an attack fails, the Demon looks for whoever stood at the door.

**Avoiding it.** While a Warden is known, killing anyone with an information gift is worth a little less (0.8). Someone it has failed to kill once is nearly always left alone, until whoever saved them is gone.

**Poisoning it.** From the second night, the Poisoner favours a suspected Warden. It can also plan with the Demon to break the guard and kill an information gift on the same night.

**Bluffing it.**
- **It makes up whose door it guarded,** when it first needs one, on the block where it really was, or anywhere if it stayed in. A night somebody died, that's anyone there.
- **On a night somebody was killed, it says 1 time in 30 that the victim was the one it guarded** (Michael, Jan 1: "1 in 30"), and owns up to it as a real one would. It does so only if that door fits where it was. Otherwise nobody fakes it, and owning up would prove a Warden real.
- **On a quiet night it picks whose save to claim** (Michael, Dec 31): a teammate the town suspects, 1 time in 4 when one fits; otherwise the good person the town has talked against least.
- **It never claims to have saved a frame.** If only a frame or a teammate fits, or you asked it to guard a frame, it says it was at that door but tells of no save. The Demon doesn't fake a quiet night for a save like that.
- **It believes its save as a real Warden would.** Once it has settled a night's story, it keeps to it.

## The values

`sim/tuning.gd` is the source of truth.

| Constant | Value | What it does |
|---|---|---|
| `Roles.WARDEN_SAVE_BELIEF_MIN` | 0.5 | How sure it must be to believe a save |
| `Roles.WARDEN_SAVE_CREDIT` | 1.5 | At most how many times likelier a save makes it a real Warden |
| `Roles.WARDEN_TELL_TRUST` | 0.6 | How far it must trust someone to tell them it saved them |
| `Roles.WARDEN_HIDE_CLAIM_FLOOR` | -0.35 | The least it holds back from claiming, on any day |
| `Roles.WARDEN.save_claim_bonus` | 0.3 | How much a save pushes it to claim |
| `Roles.WARDEN.bluff_save_mate` | 0.25 | How often a bluffer claims to have saved a suspected teammate, when one fits |
| `Roles.WARDEN.bluff_lost_door` | 1 in 30 | How often a bluffer says the person killed was the one it guarded, when that fits |
| `Evil.KILL_CLAIM_BY_ROLE` | 3.0 | What a claim is worth to the Demon |
| `Evil.KILL_LIKELY_WARDED` | -0.8 | How much a known Warden protects information gifts |
| `Evil.POISON_WARDEN_OTHER` | 1.2 | What a suspected Warden adds for the Poisoner |
| `Evil.FAKE_QUIET_CHANCE` | 0.4 | How likely the Demon is to fake a quiet night, on each night it could |

**Tests:** `test_warden_saves`, `test_warden_save_worth`, `test_warden_quiet_route`, `test_warden_challenge`, `test_warden_door_choice`, `test_warden_lost`.

---

# Part 3. Where they differ

*Michael agreed with all three of the draft's suggestions on Dec 31. All three are built: row 2, owning up when the one it guarded is killed, on Jan 1.*

Nothing is open. The 1 in 4 for a teammate's save is a starting point for testing (Michael, Dec 31).

*When it reveals is part of [reveal_timing.md](../design/reveal_timing.md), also Beadle's.*
