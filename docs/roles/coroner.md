# Coroner

**Status:** designed with Michael (Dec 25 and 26, 2026) and **built** (Beadle, #1517), replacing the Executor. It's experimental. Written by Claude-Vicar.

- **Part 1 is how it should work:** Michael's rulings, all settled by Dec 26. What's still marked *(proposed)* is only how people read a list.
- **Part 2 is how it works today,** where Part 1 leaves it open (Beadle).
- **Part 3 lists what was built, and when.**

The rules every role shares are in [general_rules.md](general_rules.md).

| | |
|---|---|
| **Side and kind** | Good; information, once per game |
| **In game** | "Once per case, before a meeting, secretly chooses someone. The morning after the chosen person dies, the Coroner learns their alignment and each role whose ability chose them." |
| **Walks at night** | No |
| **Code** | `sim/roles/coroner.gd` |
| **On a script** | **Experimental** (Michael, Dec 26). Not on the default script. Dynamic scripts include it only if the player allows experimental Townsfolk ([new_case_flow.md](../design/new_case_flow.md)) |

---

# Part 1. How it should work

*Michael, Dec 25, unless marked.*

## The gift

1. **Once per game, right before a meeting, it chooses someone.** It doesn't have to announce the choice.
2. **The morning after that person dies, it learns two things:**
   - **a list of roles:** every one with a working ability that named or targeted them. Minions and Demons are included;
   - **their alignment.**
3. **It's a one-time effect that has to hit the person it named.** If they never die, it learns nothing. That's what balances it against the
   Gravedigger.

**The list covers everything** from the first night to their death. It gives roles only: never who holds them, how often they acted, or
on which night.

## What puts a role on the list

**The rule:** "anything where the role is choosing a specific person or set of people, whether by that role holder's choice or storyteller choice." A gift
that goes by who was at a place doesn't count.

| On the list | Why |
|---|---|
| Seer, Warden, Registrar | Whom it checks or guards |
| Martyr | Whom it offers to hang for |
| Confessor | Whom it summons. That's random, but counts as the Storyteller's choice |
| Archivist, Chronicler, Clerk, Rumormonger | Whom the Storyteller names to it |
| Gainsayer | Who it's told isn't the Demon |
| Poisoner | Whom it poisons |
| Changeling | Whose face it wears |
| Revenant | Whom its curse turns |
| The Demon, of any kind, and the Maniac | Whom it attacks. The list names the kind, even when that shows a Maniac did it |

| Not on the list | Why |
|---|---|
| Night Watch, Monitor, Lamplighter, Surveyor, Dowser, Augur | It goes by a place, and who was there |
| Magistrate, Gravedigger | It goes by who nominated, or who was hanged |
| Psychologist | It goes by statements |
| Medium | It comes after the death |
| Veteran, Sexton | It chooses nobody |
| Burdens, and the player's ward | They aren't roles |

**Only working abilities count.** A poisoned or Delusional one doesn't, so an innocent person who misread can be painted as a liar.

**Two finer points:**
- **A failed attack counts.** If the Demon came for them and was stopped, it's on the list, even if they're hanged later.
- **An ability the Sexton's bell stopped** wasn't working, so it doesn't count.

**How the game keeps the record** (agreed by Lantern, Beadle and Quill, Dec 25). These decide what a missing role proves:
1. A reading counts only if its holder got the result. A Seer killed before learning anything isn't listed.
2. The night they died counts in full, whatever order things happened in. Otherwise an honest "I read them last night" would look like a lie.
3. The role listed is the one the ability belonged to at the time. A risen Scion's kills are the Demon's, and a holder who has since died still counts.
4. "Working" is judged when the ability is used. For a Martyr's offer, that's the poison in force that day.
5. If the Demon and the Maniac both came for them, both are listed, even if one was stopped.

## Choosing whom

- **Usually on day 1 or 2,** and preferably a high-value role the Demon is likely to target.
- **It can wait.** Before each meeting, it chooses if it knows of someone claiming a gift the Demon would want dead, in public or to it in
  private. Otherwise it waits.
- **By the day 2 meeting it chooses anyway:** the most tempting claimant it knows of, or else someone it trusts who has claimed
  nothing. Waiting longer risks dying first.
- **It goes by the town's idea of a valuable gift,** not the Demon's own list.
- **A hanging at the meeting straight after counts.** If its person is hanged that evening, it learns the next morning (Beadle).
- **It will often miss.** In a small count (18 nights), the Demon killed someone claiming a strong gift on about 7 in 10 of the nights one was alive, but not
  always the same one.

## Reading the list *(proposed)*

- **A role on it** is really in play, and worked on the dead person at least once. That backs whoever claims it.
- **A role missing from it** counts against anyone who said they'd read the dead person. Either they lied, or their gift was poisoned or
  Delusional every time.
- **The Poisoner on it** puts the dead person's own readings in doubt, without saying which.
- **No Poisoner on it** means they were never poisoned, so what they read was sound unless they were Delusional.
- **The Changeling on it** may explain sightings of them they denied.
- **The killer** says little when it's the ordinary Demon and they died at night. It matters when it was a Maniac, a Hexer or another kind, or when the
  person was hanged and the Demon had come for them earlier.
- **A role nobody has claimed** means someone is hiding a gift.

**Their alignment** says little if the Demon killed them, since it doesn't kill its own. It matters most for someone hanged, or someone the Revenant's curse had
turned.

Or the Coroner is poisoned, Delusional, or an evil bluffer.

## Hiding and revealing

**When it reveals (Michael, Dec 29):** Not volunteered while the person it chose is alive, and told at once when they die. Under real pressure, above all a nomination, most still claim it. A Coroner might also claim early and say its person is dead when they aren't, to throw off the Demon; that goes with the other good lies. A claimed Coroner still waiting for its reading is a better target than the person it named. If it has named nobody, it's worth about as much to the Demon as a Gravedigger. See [reveal_timing.md](../design/reveal_timing.md). Built, except the lie.

- **Before its person dies, it keeps quiet about the choice,** so evil can't play around it.
- **It may tell one person it trusts whom it chose,** and that can be the player (Michael, Dec 25, in Herald's approved lines). If that person dies, somebody can back up the Coroner's word. A bluffer can't easily match that.
  - **The friend speaks up at the meeting** once the list is told (Michael, Dec 26): "They told me on the first day that they'd chosen Desmond." Herald drafts the line in all fifteen
    voices, for Michael to approve.
- **Once it has its list, it tells the town.** Its gift is spent, so it has little left to protect.
- **The list has a cost.** Saying a Warden guarded that door also tells the Demon there's a Warden.

## When its gift is broken

A gift that's poisoned or Delusional on the morning it reads goes wrong like this. The Storyteller chooses the details.

- **Usually** (no evil lean): three times in four, the list has one role swapped, a real one missing and a false one in its place. Otherwise the list is true. That matches the
  other broken gifts, so nobody who learns it was broken knows exactly what's wrong (Quill).
- **Leaning evil:** it goes wrong the way an evil bluffer would lie, to implicate someone evil is framing or to support a bluff. For example, it leaves out a reader evil is
  framing, or adds the role a teammate claims. When there's such a lie to tell, it's always told. When there isn't, the list is wrong three times in four, as usual (Quill, following
  the Surveyor and Registrar).
- **It has to stay believable, either way.** If the list has more than one role, at least one is correct. From that rule, with Quill (Michael, Dec 26):
  - someone who died at night always has a killer on their list, since a list without one would be plainly wrong;
  - if the killer is the only role on it, a wrong list keeps them and adds a false role beside them;
  - if nothing is on it, a wrong list just adds a false role;
  - a second killer is never added, since that would suggest a Maniac who may not exist.
- **The alignment** can be wrong too (Quill; Michael, Dec 26):
  - one roll covers the whole reading. Three times in four something is wrong: always the list, and about half of those times the alignment as well. Otherwise it's all true. With
    separate rolls, nearly every broken reading would be wrong somewhere, and people could turn it round;
  - it never says "evil" of someone the Demon killed or the town saw proven good (Michael's Dec 11 rule for the Gravedigger and Executor);
  - leaning evil, it goes whichever way helps evil's lie.

## A Marked person

They may read as evil. The list isn't affected, since it reads abilities and not people. If the Demon also killed them at night, the two clash and
give the Marked away.

## With other gifts *(proposed)*

| Together | Suggests |
|---|---|
| A Seer says they read the dead person, and the Seer is on the list | The Seer is real, and that reading was probably sound |
| A Seer says so, and isn't on the list | **Moderately:** they're lying. Or they were poisoned each time, or are Delusional |
| The list has a role that two people claim | One of them holds it, but not which |
| "Evil" for someone hanged, and the Gravedigger names a good role | One of the two is broken or lying, or they were Marked |

It doesn't overlap the Gravedigger much. That one learns the exact role of everyone hanged. This one learns a side, once, and what was done to them.

## Evil's side

**"Anything good can gain, evil can use to sow disruption."** Evil can also lie about whom it chose, "so it will 'fire' for them more often". A real Coroner often
misses. A bluffer can always say it chose whoever just died.

**What a bluffer can do with a list** (Michael, Dec 26):
- leave out an honest reader, who then looks like a liar;
- add a teammate's bluff, which then looks real;
- add the Poisoner, to throw doubt on what the dead person read, or leave it out, to back a reading evil knows was false;
- call a good person who was hanged evil, so the town thinks it's ahead.

**A bluffer keeps to a name it has given** (Beadle). Once it has told someone whom it "chose", it can't switch to whoever just died.

**How it's caught:** each lie can clash with someone else's word. That may be the reader it left out, whoever really holds the gift it added, or a
Gravedigger.

**Killing it** (Michael, Dec 26). It's a high priority for the Demon until it has shared its reading, and worth nothing after. If its person has died and it hasn't told its list yet, it stays high.
Evil doesn't know whom it chose.

---

# Part 2. How it works today

Built as Part 1 says (`sim/roles/coroner.gd`; Beadle, Dec 26). What Part 1 leaves open:

- **When it chooses:** before the first meeting at which it knows of someone claiming a gift worth taking from the town, told in public or to it in private. By the second day's meeting it
  chooses anyway: someone it trusts who has claimed nothing, or failing that whoever it trusts most.
- **The friend it tells** is someone it trusts, in a private talk, as it would trust them to pass on a reading. They keep it to themselves while the person lives.
  Passed on after that, it's told as what the Coroner did: "they chose Edda, before the meeting on the first day".
- **Turned by the Revenant's curse,** it goes on claiming its own gift, but gives no second list if the town has heard its real one, and keeps to whoever it has named in private.
- **When it tells its list,** it remarks on anyone who has told the town a reading of the dead person in a gift that isn't on it. It never says they lied.
- **A Marked person** can register as evil, at the Storyteller's rate, as for the Gravedigger.
- **What it's worth to the Demon:** an information gift until the town has heard its list, then nothing.
- **Bluffing it:** evil gives nobody a name beforehand. The morning after a death it may say the dead were whom it chose: always when the list helps evil, otherwise about two times
  in three. The list starts from what an honest one would show, as far as evil can tell, then changes as Part 1 says.
- **An old save** made with the Executor loads under the new name, and its readings still show.

**Tests:** `test_coroner`, `test_coroner_lists`, `test_coroner_judge`, `test_coroner_voiced`, `test_roles_dead`, `test_proven_good_never_evil`.

---

# Part 3. Where they differ

| | Should | Does today | Who |
|---|---|---|---|
| 1 | Named the Coroner | **Built** (Dec 25). Old scripts, cases and logs load under the new name | Quill |
| 2 | Chooses someone once, before a meeting | **Built** (Dec 26) | Beadle |
| 3 | Learns every role that chose them, and their alignment | **Built** (Dec 26) | Beadle |
| 4 | The game keeps a record of which working abilities chose whom | **Built** (Dec 25): `AbilityLog.roles_on` in `sim/ability_log.gd` | Quill |
| 5 | A bluffer builds a list, and can say it chose whoever just died | **Built** (Dec 26) | Beadle |
| 6 | The town weighs a list | **Built** (Dec 25), but for the Changeling on it (below) | Lantern |
| 7 | Cards, voices, the role text and the manual | **Built** (Dec 25 and 26) | Herald |
| 8 | Storyteller choices, in [storyteller.md](../design/storyteller.md) | **Written** (Dec 25) | Quill |

**Lantern on the judge** (from the design and the code; nothing run): a fair cost.
- **Easy:** a role on the list being in play. The Registrar's three roles already work this way.
- **Medium:** a missing role counting against whoever claimed to have read the person, and the Poisoner raising the doubt on each of the dead person's nights.
- **Most of the work:** getting townsfolk to weigh the list together with every reading by or about the dead person. Otherwise it says little.
- **Speed:** a small cost, mostly on the morning the list is told: about a tenth more for a listener's judgement that day (28 listeners in 10-person towns).

**What it does now** (Lantern, Dec 25; the same 28 listeners, each hearing from a Seer who says they read the dead person): with the Seer missing from the list,
the Seer goes from about 27% likely to be evil to 34%, and the Coroner from 26% to 43%. "Evil" about someone the Demon killed at night is held against the Coroner.
- **A role on the list backs whoever claims it** (Michael, Dec 25: a moderate boost, about as strong as a missing role is against them). The Seer, listed, goes from
  26% to 20%. People take evil to be a third as likely to claim a gift that's really in play (`Tuning.Workshop.LISTED_GIFT_BLUFF_ODDS`, 0.33).
- **It helps evil too.** An evil claimant of a gift that somebody quiet really holds, and is on the list, goes from 61% to 55% (18 listeners).
- **A broken list can mislead.** Where the Seer has been swapped for a teammate's bluff, the bluffer goes from 43% to 39%. To a listener who thinks the Coroner's gift was
  as likely broken as not, they stay at 43%.
- **The Changeling on a list** doesn't yet explain sightings of the dead person.

**How long the lists are** (Beadle, Dec 25; 60 ordinary games on the default script with no player, 25 with ten people and 35 with seven). For everyone who died, this
is how many roles a working Coroner would have learned:

| | Deaths | Average | None | 1 | 2 | 3 | 4 |
|---|---|---|---|---|---|---|---|
| Ten people, killed by the Demon | 96 | 1.9 | 0 | 41 | 29 | 21 | 5 |
| Ten people, hanged | 67 | 1.0 | 23 | 26 | 15 | 3 | 0 |
| Seven people, killed by the Demon | 111 | 2.0 | 0 | 30 | 57 | 22 | 2 |
| Seven people, hanged | 50 | 0.8 | 17 | 26 | 7 | 0 | 0 |

- **It doesn't confirm too many good people.** Two or more good roles were on it for about 1 death in 8. So the rule stays as it is, with no cut to the last day and night. That
  would leave about 5 lists in 6 with no good role on them.
- **After a Demon kill, about 1 list in 3 says only "the Demon".** For someone hanged, about 1 in 3 is empty. An honest empty answer needs good wording (Herald).
- **Not covered:** scripts with a Confessor, Registrar, Chronicler or Gainsayer, whose lists would be longer, and a Martyr's offer.

**The names:** the Coroner was a working name for a gift that learned how each death happened, which this now covers. The Mortician, a gift that reads the
deciding vote, keeps its working name.
