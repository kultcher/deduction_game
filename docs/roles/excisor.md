# Excisor

**Status:** first draft of a new role, for Michael's comments (Dec 24, 2026). Not built, and unchecked by the leads.
The idea is from [general_roles_brainstorm.md](../design/general_roles_brainstorm.md#excisor); the person fact
replaces its optional "one gift not in play" (Michael, Dec 24).
Written by Claude.

- **Part 1 is how it should work:** Michael's rulings, dated. Sections marked *(proposed)* are suggestions he
  hasn't ruled on.
- **Part 2, how it works today,** and **Part 3, where they differ,** follow once it's built. Until then, the open
  questions are at the end.

The rules every role shares are in [general_rules.md](general_rules.md).

| | |
|---|---|
| **Side and kind** | Good; information, first night only |
| **In game** | "Starts knowing one Minion and one burden that aren't in play, and one person who isn't the Demon." (Michael, Dec 24; wording to approve) |
| **Walks at night** | No |
| **Code** | None yet. Would be `sim/roles/excisor.gd`, with `Storyteller.EXCISOR_BROKEN_WRONG` in `sim/tuning.gd` |
| **On a script** | Not on the default one. Starts as an experimental role *(proposed)*. |

---

# Part 1. How it should work

*Michael, Dec 24, unless marked proposed.*

## The reading

The Excisor starts knowing three facts, all learned together on the first night:
- **A Minion not in play:** one Minion role on the script that wasn't dealt.
- **A burden not in play:** one burden on the script that wasn't dealt.
- **A person who isn't the Demon:** one living person, never the Excisor.

**What the Excisor knows:**
- The facts are about the start of the case. The Scion can be named, because it isn't the Demon then. If it
  rises later, the fact wasn't wrong, and nothing needs to say so.
- The person named **can be a Minion.** The fact clears them of being the Demon, not of being evil.
- The Minion and the burden are picked from the script, so a role that can't be in play is never named.
- Under a neutral Storyteller, each pick is at random among those that fit.
- **There's no Red Herring** *(proposed)*: the Seer's false Demon registers only to the Seer.
- **The Mark plays no part** *(proposed)*: a Marked soul can be named like anyone else. The reading doesn't
  check them as the Demon, so there's nothing for them to register against.
- It was read before the game began, so nobody had been turned.
- It can still be poisoned: the Poisoner acts on the first night, before anyone learns anything.

## Reading "the Changeling isn't in play"

- One Minion role fewer is possible. The default script has four ready Minions. With one ruled out, a town of seven
  has one of three left, and a town of ten has two of three.
- **Anyone who claims it is lying,** or the Excisor is broken. Nobody good claims a Minion, so this mostly matters
  through other gifts: an Archivist who says "one of two is the Changeling" now contradicts the Excisor.
- Or the Excisor was poisoned on the first night, or is Delusional.

## Reading "Marked isn't in play"

- Everyone knows that one burden is in play. With one of the default four ruled out, it's one of three.
- **Anyone who claims the excluded burden is lying,** or the Excisor is broken. This is the strongest fact of the
  three, because people do claim burdens, and evil bluffs them.
- A Rumormonger who says "one of two is Marked" now contradicts the Excisor.
- Or the Excisor was poisoned on the first night, or is Delusional.

## Reading "Agnes isn't the Demon"

- Agnes is good, or a Minion.
- In a town of ten, that's one of nine others cleared of being the Demon. In a town of seven, one of six.
- Or the Excisor was poisoned on the first night, or is Delusional.

## How a person named reads it *(proposed)*

**The named person, good:** it tells them nothing new. It gives them an ally, since an Excisor they trust has
vouched for them in public, and a reason to back the Excisor's claim.

**The named person, a Minion:** cover they didn't have to ask for, and which is true. Evil knows it's true, so it
also tells the team that this fact, at least, isn't broken.

**The Demon, named:** the Demon knows the fact is false, so the Excisor is poisoned, Delusional or an evil bluffer.
If it isn't a teammate's bluff, the team knows the Excisor's gift was broken. It would likely rather keep the cover
than expose the Excisor.

**Anyone holding or claiming the excluded burden:** if the claim is real, the Excisor's burden fact is wrong, so
they know it was broken. That makes them the person most likely to challenge the Excisor in public.

**Evil, in general,** can check the Minion fact against what it knows, and also the burden fact if the
Ill-Omened is in play (see "Evil's side"). So evil often knows whether an Excisor's reading was broken before
the town does.

## Choosing whom to read

It doesn't, and the player can't ask it to.

## Hiding and revealing *(proposed)*

Like the Surveyor, it holds one reading, and once that's out it has nothing more for the Demon to fear. So it's
likely to reveal on **day 1.** The burden fact is worth most once burdens start being claimed, so an Excisor who
held back might speak up when someone claims the excluded one.

## With other readings *(proposed)*

*Strong, moderate and mild are Claude's guesses, to be checked against the real odds.*

| Together | Suggests |
|---|---|
| A claim of the excluded burden | **Strongly:** the claimant is lying (most likely evil), or the Excisor is broken or evil. |
| An Archivist's pair for the excluded Minion | One of the two readings is wrong or a lie. |
| A Rumormonger's pair for the excluded burden | One of the two readings is wrong or a lie. |
| A Seer's "yes" on a pair with the named person | **Moderately:** it's the other one, or the named person is the Seer's Red Herring. |
| A Seer's "yes" on the named person and someone else, then a "no" on the other | **Moderately:** the named person is the Red Herring. |
| The named person seen out at night, claiming a role that doesn't walk | **Mildly:** they may be a Minion. The Excisor never cleared them of that. |

## When it's poisoned or Delusional

- **Each fact is rolled separately** (Michael, Dec 24): each is wrong three times in four, like the other gifts'
  broken readings.
- **A wrong fact is always a false one:**
  - **Minion:** names a Minion that is in play. In a town of ten, one of the two, at random.
  - **Burden:** names the one burden that is in play. If the Excisor is Delusional, that's Delusional itself, so a
    broken Excisor may tell itself it can't be Delusional.
  - **Person:** names the Demon.
- **A fact that comes out right** is drawn as for a healthy Excisor.
- **It never clears evil's Demon frame** *(proposed, from the general rule of Dec 12)*: a broken person fact that
  comes out right never names the good soul evil is framing as the Demon.
- **When the Storyteller leans evil:** not designed yet (Michael, Dec 24). Until then it uses the neutral rules.

What the Storyteller chooses, and why, would go in [storyteller.md](../design/storyteller.md); it has no entry
yet.

## Evil's side *(proposed)*

**Bluffing it.** Any evil soul can claim the Excisor, if it's on the script and not in play. What the bluffer
knows decides how safe each fact is:

- **The Minion fact is safe.** Evil knows which Minions are in play, so a bluffer can always name one that isn't,
  and be right.
- **The burden fact is a guess, unless the Ill-Omened is in play.** Evil knows who the Ill-Omened is, so:
  - if the Ill-Omened is in play, evil knows the burden and can name one that isn't;
  - if not, evil knows it's one of the other three and names one of those. It's wrong one time in three, and a
    real holder of that burden can then expose it.
  - **Naming Delusional is the safest guess.** It's just as likely to be wrong, but its holder doesn't know they
    carry it, so nobody can expose the lie until the reveal.
- **The person fact is the prize.** The bluffer can name the Demon as "not the Demon", which is strong cover. It
  can also name a teammate, or a trusted good soul to look honest. Evil's usual rule still holds: **no evil bluff
  clears the Demon frame.**

**What catches it:**
- The real Excisor counter-claiming, since gifts are unique.
- A real holder of the excluded burden.
- A later Gravedigger or Executor reading that shows the excluded Minion was in play.

**Killing it.** Once it has claimed, its gift is spent, so it should be worth little to the Demon, like the
Surveyor. The exception is an Excisor whose person fact named the Demon falsely: keeping them alive keeps the
cover.

**Poisoning it.** Only the first night matters, and nobody has claimed by then, so the Poisoner hits it by luck.

---

# On a script *(proposed)*

These answer the design questions in [new_role_checklist.md](../design/new_role_checklist.md#1-design-questions-answer-in-the-roles-design-note).

| | |
|---|---|
| **Script tags** | `first_night_info`. Not `demon_id`: clearing one person isn't a direct Demon finder, and `demon_id` is capped at one per script (the Seer or the Augur). |
| **Start roles** | Join `START_ROLES`, with the Archivist, Clerk, Surveyor and Rumormonger, so it counts toward the deal's two start-knowledge gifts. |
| **Hint family** | "Official business" (records and reports), with the Archivist, Clerk, Chronicler and Registrar. |
| **Jinxes** | None needed. Its overlaps with the Archivist and Rumormonger are contradictions that catch lies, not duplicates. |
| **Script limits** | It needs at least one Minion and one burden on the script that can't all be dealt. If every Minion on the script is dealt, the Minion fact is skipped, and likewise the burden fact. |
| **Burdens it can carry** | All four. Delusional makes every fact broken. Marked and the Unrequited change nothing about the reading. The Ill-Omened changes nothing either. |
| **Sexton, Scion, Changeling** | The Sexton's bell doesn't matter (it's a first-night reading, and the bell comes later). The Scion is covered above. It doesn't deal in sightings, so the Changeling doesn't matter. |
| **Strong against** | Burden bluffs, and scripts with few Minions. |
| **Weak against** | The Poisoner (a broken fact is three-quarters likely to name the Demon as cleared), and scripts where the Ill-Omened is in play (evil's bluff is then safe). |

---

# Open questions

1. **The name.** The brainstorm doc calls every name a placeholder. Is "Excisor" the one?
2. **Whether a skipped fact should be possible.** A script that lists exactly as many Minions as it deals leaves
   nothing to name. Skipping the fact is simplest, but it tells the town the script was full. The other way is a
   script rule that the Excisor needs at least one spare Minion and one spare burden, which the editor enforces.
3. **The Red Herring and the Mark.** The draft gives neither a part in the person fact. Either could be added: a
   Marked soul registering as the Demon would mean it's never named.
4. **The evil lean.** Deferred by Michael (Dec 24). Obvious options when it's designed: name a good person the
   town already trusts (the clearing adds little), or a Minion the town suspects (the clearing rescues them).
5. **How the judge takes a claimed-burden contradiction.** The draft treats "claims the excluded burden" as
   strong against the claimant. Lantern would need to say how the judge weighs that against the Excisor being
   broken or lying.
6. **Who checks it.** By the checklist, Beadle checks behaviour and evil's side, Quill the Storyteller and broken
   readings, and Lantern the judge. This draft hasn't been through any of them.
