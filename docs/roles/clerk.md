# Clerk

**Status:** Michael's comments are in (Dec 26, 2026). Not checked by the leads yet. Written by Claude-Vicar.

- **Part 1 is how it should work:** Michael's rulings, dated. How people should *read* a Clerk was never written up, so the sections marked
  *(proposed)* are mine, following the Seer, the Surveyor and the Registrar.
- **Part 2 is how it works today,** read from the code at `fde9333d` (Dec 26). I read the code; I didn't run any games.
- **Part 3 is where the two differ.**

The rules every role shares are in [general_rules.md](general_rules.md).

| | |
|---|---|
| **Side and kind** | Good; information, on the first night only |
| **In game** | "Starts knowing that one of two people holds a particular gift." |
| **Walks at night** | No |
| **Code** | `sim/roles/clerk.gd` (the gift and evil's bluff), `Evil.blend_clerk_readings` (`sim/evil.gd`) |
| **On a script** | On the default one |

---

# Part 1. How it should work

## The reading

On the first night it learns one good role and two people: "One of Agnes and Bart is the Warden." One of them really is. The Clerk doesn't learn which.

- **The role is always good,** always on the script and never the Clerk's own.
- **The other person can be anyone,** evil included.
- **The Storyteller chooses** whose role is named and who stands beside them. Leaning evil, it names a role that's slow to claim early, beside
  someone with their own reason to hide, so the pair can't quickly confirm itself (Dec 6).
- **The Martyr is rare** in either seat and as the role named, about a tenth as likely as anyone else. That holds for broken readings too (Dec 10).

## Reading "one of A and B is the Warden" *(proposed)*

- One of them is the Warden, and so is good. **Nothing is said about the other.** They could be the Demon.
- The Warden is in play, so anyone outside the pair who claims it is lying, or the Clerk is wrong.
- Or the Clerk was poisoned on the first night, or is Delusional. Then neither of them is the Warden.
- Or the Clerk is an evil bluffer, usually backing a teammate's claim.

It's a reading about roles, so it can't point at evil by itself. It only does so once a claim clashes with it.

## How a person named reads it *(proposed)*

A, good, knows their own role, so they learn more than the Clerk did.

**A is the Warden:** the reading is true. A should trust the Clerk more, though an evil Clerk can blend in by confirming a claim already made. A still
knows nothing new about B.

**A isn't the Warden:**
1. B is the Warden, and good.
2. The Clerk was poisoned or is Delusional, and B isn't the Warden.
3. The Clerk is an evil bluffer, and B may be the teammate it's covering for.

A is well placed to ask B about it quietly.

## Choosing whom to read

It doesn't, and the player can't ask it to.

## Hiding and revealing

**When it reveals (Michael, Dec 29):** Day 1 or 2, unless the role it names is one the Demon badly wants. Always once one of its two people claims that role, or both have claimed something else. See [reveal_timing.md](../design/reveal_timing.md). Built in `sim/reveal_timing.gd`.

- **It has little to lose.** Once its reading is out, the Demon has no reason to come for it. So it's likely to reveal on day 1 *(proposed)*.
- **The pair has something to lose.** Telling the town gives the Demon two leads on a role it may want dead.
- **So a cautious or sharp Clerk holds back in public when the role named is one that hides,** such as the Warden, and speaks to the pair first. A careless one
  blurts it out, which is a fair way for the Demon to gain (Dec 26).

## With other readings *(proposed)*

*The strengths are my guesses, to be checked against the real odds.*

| Together | Suggests |
|---|---|
| A claims the named role **before** hearing the reading | **Moderately:** A is telling the truth. B could still be the real one. |
| A claims it only **after** hearing the reading | **Mildly:** anyone in the pair could say that. |
| B claims a different role, and is believed | **Moderately:** A holds the named role, whether or not A has said so. |
| A and B both claim the named role | **Strongly:** one of them is lying. |
| Someone outside the pair claims the named role | **Strongly:** they're lying, or the Clerk is wrong or lying. |
| Neither claims it, and both claim something else | **Strongly:** one of the two is lying, or the Clerk is wrong or lying. |
| A Gravedigger finds that A held the named role | **Strongly:** the Clerk was right, and B is unproven. |
| A Martyr's save, when the pair names the Martyr with them in it | **Proven:** the Clerk was right (Dec 10). |
| The Clerk on a [Coroner's](coroner.md) list | The Clerk is real, its gift worked, and the dead person was one of its pair. |

## When it's poisoned or Delusional

- **Neither person holds the role named.** A broken Clerk is always wrong (Dec 26), unlike the yes-or-no gifts, which are wrong three times in four.
- **Leaning evil, it backs a bluff:** it names an evil person with the role they're planning to claim, beside someone who doesn't hold it.
- **It never clears evil's Demon frame** (Dec 12), unless nobody else is left to name.

What the Storyteller chooses, and why, is in [storyteller.md](../design/storyteller.md#clerk).

## Evil's side

- **A bluffer usually covers for a teammate,** naming them with their bluff.
- **A Scion or Demon sometimes blends in instead,** by confirming a good person who claimed early (Nov 18; kept Dec 18).
- **The Demon uses a Clerk's pair as a lead** (Dec 26). Once it has heard the reading, each of the two who could be a gift it wants dead is worth a bit more to
  it.
- **No evil bluff clears the Demon frame** (Dec 12).

## Good people claiming it falsely

The Clerk is one of the first gifts a good person should hide behind for safety. They should prefer to avoid giving a reading, but make one up under
pressure (Dec 26). This isn't built yet. It belongs to [good_lies.md](../design/good_lies.md).

---

# Part 2. How it works today

## Making the reading

**Working gift.** The Storyteller picks the person whose role is named from the good people other than the Clerk, then the other person from everyone left.

| Lean | The role named | The other person |
|---|---|---|
| Evil | The one slowest to claim on day 1: a gift that hides from the Demon, or one that reads every night | A good person who's just as slow |
| Good | One quick to claim | Someone evil, or quick to claim |
| Neutral | Any | Anyone |

With the Storyteller on its usual setting, a lean decides about two choices in three. The rest are drawn evenly. The order of the pair is shuffled, so it
gives nothing away.

**Broken gift.** It's always wrong. Leaning evil, it backs an evil person's planned bluff if there's one it can name. Otherwise it does that about half the time, and the rest of
the time it names two people at random and a good role from the script that neither holds.

## Claiming the gift

The same timing as the [Surveyor](surveyor.md#claiming-the-gift): with middling traits and no pressure, about 45% at the day 1 meeting, 89% by day 2 and 99% by day 3.

**A careful Clerk speaks to its pair first.** When the role named is a gift that hides (one that protects, or one that learns something every night) and either of the two hasn't been told, a Clerk with more than middling Privacy or
Insight is slower to tell the town, the more so the further above. It's likelier to fall into talk with the two, and tells each of them when it does. That stops once those still alive have been told, the gift is claimed, or four or fewer people are
left. A careless Clerk isn't slowed. In 47 ten-person games with nobody leading, 4 careful Clerks of 30 told the town on day 1, against 13 before; 13 careless ones of 17 did, as before. An evil Clerk is slowed the same way, so its timing gives
nothing away.

The hint it can give is "a gift of official business", shared with the Archivist, Chronicler and Registrar.

## How others take it

- **The judge asks whether the roles could be dealt that way:** one of the pair must hold the named role. It reads claims alongside it. If Jory claims Surveyor, "Greta or
  Jory is the Psychologist" in effect names Greta.
- **It clears the pair less than it could.** On its own, the judge weighs it as if it only said that at least one of the two is good. It stays that way, because putting it right would
  clear people more (Seneschal, on Lantern's advice, Dec 26; [second_evening_sources.md](../design/second_evening_sources.md)).
- **It wins trust only from someone who knows it's true** (#877, #880). That means they hold the named role and are in the pair, or their own reading, such as a Gravedigger's,
  shows it, or the whole town has seen it proven. Before that, almost any pair seemed to "hold", because someone in it was good, so a bluffing Clerk gained trust for nothing.
- **It's a known lie to someone whose own readings disprove it** (Dec 8).
- **Shown to one of the pair, it presses them gently.** It costs none of their trust in the player, and they think again about revealing. If the named role is
  theirs, they open up one step further. A bluffer does the same if it names their bluff.

## Evil and the Clerk

**Killing and poisoning it.** Before its reading could have come out, a claim is worth 3.0, like most information gifts. From day 1 it's worth nothing, because its knowledge is
already out, and a spent gift takes 2.0 off as well (Michael, Dec 22). So one who has claimed is less likely to be killed than someone who has claimed nothing.

**Using its reading.** Once evil has heard the reading, in public or in private, each of the two who could hold the named gift is worth a bit more to the Demon: a quarter of what claiming that gift would be worth, or half once the other of the two
is ruled out. It counts for nothing once a good person claims the gift or the Clerk takes the reading back, and evil ignores its own Clerk's. In the same 47 games the Demon had such a lead on 14 nights of 94. On those nights its first choice was one of
the pair 7 times, against 4 without the lead.

**Choosing around it.** Evil drops a Lamplighter bluff if a Clerk's pair puts a Night Watch in play.

**Bluffing it.** The reading is made up on the first night:
- **Usually** it names a teammate with their bluff, beside a good person picked at random.
- **A Demon or Scion** plans to blend in 35% of the time. It prepares the usual lie, then changes it the first morning a good person has a public claim standing, so that it confirms
  that claim instead. It can't if it has already told anyone.
- **If the lie looks weak,** it can swap either person for a bystander.

**Faking a dead Clerk.** An evil Medium can invent a late Clerk's reading that backs a teammate's public claim.

## The values

`sim/tuning.gd` is the source of truth.

| Constant | Value | What it does |
|---|---|---|
| `Storyteller.SETUP_LEAN_SHARE` | 0.65 | How often a lean decides a choice made at setup |
| `Storyteller.MISTAKEN_PLAUSIBLE_SHARE` | 0.5 | How often a broken reading backs a bluff when the lean doesn't decide |
| `Storyteller.PROVES_ITSELF_WEIGHT` | 0.1 | How often the Martyr is left in as a choice |
| `Roles.ONE_SHOT_GIFT_CLAIM` | 0.3 | How much readier a first-night gift is to claim |
| `Evil.BLUFF_BLEND_PROB` | 0.35 | How often a Demon or Scion's Clerk blends in |
| `Evil.KILL_SPENT_INFO_CLAIM` | 0.0 | What its claim is worth to the Demon once its reading is out |
| `Evil.KILL_GIFT_SPENT` | -2.0 | What a spent gift takes off |
| `Evil.KILL_CLERK_PAIR_SHARE` | 0.5 | What someone a pair names is worth, as a share of claiming the gift; half of it while either could be the one |
| `Roles.CLERK.pair_first_claim` | 1.6 | How much slower the most careful Clerk is to tell the town first |
| `Roles.CLERK.pair_first_talk` | 2.0 | How much likelier the most careful Clerk is to fall into talk with its pair |

**Tests:** `test_storyteller_batch1` (the readings under each lean), `test_storyteller_self_proving` (the Martyr), `test_bluff_blend` (evil's Clerk), `test_clerk_pair` (the Demon's lead, and speaking to the pair first).

---

# Part 3. Where they differ

*Michael answered all three of the draft's questions on Dec 26.*

Both rows are built (Beadle, Dec 29): the Demon uses a pair it has heard of as a lead, and a cautious or sharp Clerk speaks to the pair before the town. Part 2 says how.

*Row 3: a broken Clerk is always wrong. It already is, so nothing changes.*

**One more thing to check, with no decision needed:** one list in the dialogue code (`MARKED_PING_ROLES`, in `sim/dialogue_presentations.gd`) counts the Clerk among the readings a Marked person can
upset. A Clerk only ever names good roles, so being Marked can't affect it. Herald can confirm whether it ever shows.
