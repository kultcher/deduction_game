# Gainsayer

**Status:** an experimental role, built (Dec 24, 2026). Michael's rulings and the leads' answers, as he adopted
them, are in. The leads answered from the draft (collected by Claude-Seneschal), but haven't checked the build.
The idea is from [general_roles_brainstorm.md](../design/general_roles_brainstorm.md#excisor), where it was the
Excisor; the person fact replaces its optional "one gift not in play" (Michael, Dec 24).
Written by Claude-Vagabond.

- **Part 1 is how it should work:** Michael's rulings, dated, including the leads' suggestions he adopted (marked
  with whose they were). Sections marked *(proposed)* are suggestions he hasn't ruled on.
- **Part 2 is how it works today,** read from the code on `claude/excisor` (Dec 24).
- **Part 3 is where the two differ.** Nothing there has been settled in either direction.

The rules every role shares are in [general_rules.md](general_rules.md).

| | |
|---|---|
| **Side and kind** | Good; information, first night only |
| **In game** | "Starts knowing one minion and one burden that aren't in play, and one person who isn't the Demon." (Herald's wording, approved by Michael, Dec 24) |
| **Walks at night** | No |
| **Code** | `sim/roles/gainsayer.gd`; the judge's side in `SolverKernel.ContentGainsayer`; values in `Tuning.Roles.GAINSAYER` and `Evil.KILL_GAINSAYER_HELD_SHARE`, the broken rate in `Storyteller.SEER_BROKEN_WRONG` |
| **On a script** | Experimental (confirmed by Michael, Dec 26): on custom scripts, and on Dynamic ones with experimental Townsfolk allowed ([new_case_flow.md](../design/new_case_flow.md)). |

---

# Part 1. How it should work

*Michael, Dec 24, unless another date is given or it's marked proposed.*

## The reading

The Gainsayer starts knowing three facts, learned together on the first night:
- **A Minion not in play:** one Minion role on the script that wasn't dealt.
- **A burden not in play:** one burden on the script that wasn't dealt.
- **A person who isn't the Demon:** one living person, never the Gainsayer.

**What the Gainsayer knows:**
- The facts are about the start of the case. The Scion can be named, because it isn't the Demon then. If it
  rises later, the fact wasn't wrong, and nothing needs to say so.
- The person named **can be a Minion.** The fact clears them of being the Demon, not of being evil.
- The Minion and the burden are picked from the script, so a role that can't be in play is never named.
- **There's no Red Herring:** the Seer's false Demon registers only to the Seer.
- **A Marked soul can be named, but less often.** It's named only when the Mark doesn't register as the Demon,
  at the Mark's own rates (Quill's suggestion, adopted): about a third as often as anyone else on a neutral lean,
  a fifth leaning evil and half on Friendly.
- It was read before the game began, so nobody had been turned.
- It can still be poisoned: the Poisoner acts on the first night, before anyone learns anything.

## Holding back

**About 2 in 3 keep the burden fact back, and tell it later** (Michael, Dec 31; it was 1 in 3). When it does, it says it's keeping
something, or the late fact would look made up on the spot (Beadle's suggestion, adopted).

**It tells the kept fact when** (Beadle's triggers, adopted; Michael, Dec 31):
- someone claims that burden, or a Rumormonger's shared pair names it;
- someone claims a different burden, or a Rumormonger names one: there's only one in a case, so the fact bears them out;
- it's about day 3, a day sooner in a seven-person town;
- it's nominated, or asked for it outright;
- four or fewer are alive;
- in its last words.

If someone has already claimed that burden before it first speaks, it tells all three at once.

**The town takes the late fact as part of the same reading,** not a changed story, and holding it back doesn't count
against the Gainsayer (Lantern).

## Reading "the Changeling isn't in play"

- One Minion role fewer is possible. The default script has four ready Minions. With one ruled out, a town of seven
  has one of three left, and a town of ten has two of three.
- Nobody good claims a Minion, so this mostly matters through other gifts: an Archivist who says "one of two is the
  Changeling" now contradicts the Gainsayer.
- Or the Gainsayer was poisoned on the first night, or is Delusional.

## Reading "nobody is Marked"

- Everyone knows that one burden is in play. With one of the default four ruled out, it's one of three.
- **Someone who claims the excluded burden:** one of them is lying, or the Gainsayer was poisoned on the first night
  (Quill's correction). A Delusional Gainsayer doesn't help the claimant: Delusional is then the one burden in play,
  so the claimant is still lying.
- A Rumormonger who says "one of two is Marked" now contradicts the Gainsayer.

## Reading "Agnes isn't the Demon"

- Agnes is good, or a Minion.
- In a town of ten, that's one of nine others cleared of being the Demon. In a town of seven, one of six.
- **On a Maniac script** (the Brute), it says little about who has been killing, since the Maniac kills in the
  Demon's place (Quill).
- Or the Gainsayer was poisoned on the first night, or is Delusional.

## How a person named reads it *(proposed)*

**The named person, good:** it tells them nothing new. It gives them an ally, since a Gainsayer they trust has
vouched for them in public, and a reason to back the Gainsayer's claim.

**The named person, a Minion:** cover they didn't have to ask for, and which is true.

**The Demon, named:** the Demon knows the fact is false, so the Gainsayer is poisoned, Delusional or an evil bluffer.
If it isn't a teammate's bluff, the team knows the gift was broken, and remembers it.

**Anyone holding the excluded burden:** they know the Gainsayer's gift was broken, which makes them the person most
likely to challenge it in public.

**Evil, in general,** can check the Minion and person facts against what it knows, and the burden fact whenever the
Ill-Omened is on the script. So evil often knows whether a reading was broken before the town does.

## Choosing whom to read

It doesn't, and the player can't ask it to.

## Hiding and revealing

**When it reveals (Michael, Dec 29):** About day 1 for its Demon and Minion facts. About 2 in 3 hold the Burden fact until about day 3, or until it's relevant (Michael, Dec 31). See [reveal_timing.md](../design/reveal_timing.md). Built in `sim/reveal_timing.gd`.

It comes out early, usually at the first meeting or two. Someone private or calm under pressure takes longer
(Beadle).

## With other readings *(proposed)*

*Strong, moderate and mild are Claude-Vagabond's guesses, to be checked against the real odds.*

| Together | Suggests |
|---|---|
| A claim of the excluded burden | One of them is lying, or the Gainsayer was poisoned on the first night. Everything else about the two decides which (Lantern). |
| An Archivist's pair for the excluded Minion | One of the two readings is wrong or a lie. |
| A Rumormonger's pair for the excluded burden | One of the two readings is wrong or a lie. |
| A Seer's "yes" on a pair with the named person | **Moderately:** it's the other one, or the named person is the Seer's Red Herring. |
| The named person seen out at night, claiming a role that doesn't walk | **Mildly:** they may be a Minion. The Gainsayer never cleared them of that. |

**The three facts share one soundness** (Lantern): if one is proven false, the others lose their weight too.
**Accepted exception (Michael, Dec 25):** a fact told late is weighed as a second reading, so proving one reading false doesn't sink the other.

## The Storyteller

What it chooses, and why, is in [storyteller.md](../design/storyteller.md#gainsayer). In short:

**A healthy reading:**
- **Balanced and Spiteful:** drawn evenly, whatever the lean (Quill's suggestion, adopted). If the lean picked
  Minions, most people it cleared would be Minions, and players would learn to suspect whoever it names.
- **Friendly:** a weighted draw, never a certainty. It favours ruling out the Poisoner and Delusional, and clearing
  a good soul over a Minion (Quill's suggestion, adopted).

**A broken reading (poisoned or Delusional):**
- **Neutral and Friendly:** each fact is wrong three times in four, rolled separately. A wrong fact is always a false
  one: a dealt Minion, the burden in play (Delusional itself, for a Delusional Gainsayer), or the Demon. A Friendly
  reading that falsely rules out a Minion prefers one likely to show itself, the Changeling or the Scion (Quill's
  suggestion, adopted).
- **Balanced and Spiteful, which lean evil on the first night:** two lies and a truth, or two truths and a lie. Each
  fact goes the lean's way 65% of the time, on Spiteful too, so broken readings there aren't all alike (Quill's
  suggestion, adopted):

  | Fact | Usually | Why |
  |---|---|---|
  | **Burden** | **True:** names a burden that isn't in play. | It's the easiest fact to check, since people claim burdens. |
  | **Burden, when Delusional is the real one** | **False:** names Delusional. | Nobody can disprove it, since its holder doesn't know. |
  | **Minion** | **False:** names a dealt Minion that's hard to confirm, the Poisoner and the Revenant first. | A Changeling's stolen faces or a Scion's rising would give it away sooner. |
  | **Person** | **The Demon (a lie) or a Minion (true).** About one time in four a good soul (true), never the one evil is framing as the Demon. | Otherwise proving the gift broken would prove the cleared person evil (Michael). It's drawn last and settles the count. |

- **Always:** a broken reading never clears the good soul evil is framing as the Demon (Dec 12).

## Evil's side

**Bluffing it** (Beadle's suggestions, adopted). Evil only bluffs roles nobody good was dealt, so a real Gainsayer
counter-claiming happens only when a Minion has copied a good person's claim on purpose: about 1 game in 20 per
Minion (Quill's correction).
- **The Minion fact is always true:** evil knows which Minions are in play.
- **The burden fact is safe when the Ill-Omened is in play:** evil knows who holds it, and names any other burden. When it's on the script but
  not in play, a bluffer says "nobody is Ill-Omened" about half the time, and otherwise guesses another burden, at the risk of being
  wrong. Always saying it was a tell (Michael, Dec 25).
- **Otherwise it's a guess,** wrong one time in three. It names Delusional about half the time, since always would
  give bluffers away, and never a burden a teammate has claimed or means to claim. It's settled on the first night,
  so the lie is fixed.
- **The person is mostly a good soul of little worth to the Demon,** such as someone with a first-night gift (Michael, Dec 24), and only sometimes
  the Demon. It's settled when the bluffer comes out, since nobody has claimed on the first night. A Demon bluffing it can't name itself. No evil
  bluff clears the Demon frame.
- **It holds back as often as a real one,** or holding back would prove someone good.

**What catches it:** a real holder of the excluded burden; a later Gravedigger or Coroner reading showing the
excluded Minion was in play.

**Killing it** (Beadle's table, adopted):

| | Worth to the Demon |
|---|---|
| Not claimed | Nothing special |
| Claimed, all three told | Little, below someone who has claimed nothing |
| Claimed, one still held | About half a claimed Seer's, once the Demon has heard there's more |
| It wrongly cleared the Demon | Left alive. The Demon remembers this gift was broken. |

**Poisoning it.** Only the first night matters. Poisoning it later does nothing, even with a fact still held.

---

# Part 2. How it works today

Read from the code on `claude/excisor`, Dec 24.

## Making the reading

`generate_reading`, on the first night only:
1. **Healthy:** the Minion and burden from those on the script that weren't dealt, the person from everyone but
   itself and the Demon. A Marked soul is left out when the Mark registers as the Demon for this reading
   (`Storyteller.marked_check`). Friendly's weighted draw counts its favoured options twice (`friendly_weight`, 2.0).
2. **Broken, not leaning evil:** three separate rolls at `SEER_BROKEN_WRONG` (75%). A right person fact that lands on
   the Demon frame is drawn again.
3. **Broken, leaning evil:** the burden and Minion facts are drawn first, each going the lean's way at `LEAN_SHARE`
   (65%); then the person: a good soul (not the frame) 25% of the time when a truth is allowed; otherwise the Demon
   when a lie is needed, a Minion when a truth is, and either when both are allowed.
4. **Holding back:** with the burden and another fact to tell, it keeps the burden back 67% of the time
   (`hold_back_chance`). The kept fact waits in `dialogue_memory["gainsayer_held"]`, in no reading at all, so no way
   of sharing a reading can let it out early. Its reading says "There's a third thing. I'm keeping it for now".

*Measured (`tools/test_gainsayer.gd`, one 10-person deal, 300 to 400 readings each):* broken on a neutral lean, each
fact false 75% to 78% of the time; leaning evil on Spiteful, the burden false 24%, the Minion false 91%, and a good
soul named 24%; Friendly, a good soul cleared 84% of the time against an even 71%.

## Telling a kept fact

- **For most reasons,** it's checked each morning (`World._day_gifts`) and at the meeting before it speaks (`on_public_update`, and
  `on_bluff_public` for a bluffer).
- **Asked outright** (the podium, a Call on, or the player asking again in private), **defending itself, and in its last words,** it's told there and
  then (`tell_kept`), if the town, or the player, has heard there's a third thing.
- **What the town has said that bears on it** is `sim/burden_relevance.gd`. If it comes up after the Gainsayer has spoken at a meeting, it speaks up again.
- **If nobody has heard the first two yet,** it joins them and all three are told at once.
- **Otherwise it becomes a reading of its own** from the first night (`release_held`): "There was a third thing. I learned that nobody is Marked". It can
  be told in private to someone who heard the first two (`Gifts.telling_key`).
- **A bluffer who takes another gift** drops it (`drop_kept`).

*Measured with nobody playing, a Gainsayer in every town, 40 games at each size (Jan 1):* at ten people 28 kept it back: 5 told it on day 1, 7 on day 2, 10 on day 3, and 6 died with it. At seven, 24 did: 9, then 8 on day 2, and 7 died with it.

## Against someone who claims that burden

**It calls them out, they object, and it answers** (Michael, Dec 25; `sim/gainsayer_callout.gd`), in each voice's own lines.
- **Always, on the spot, once a claimant:** in the same turn at the meeting, or after a defence and before the vote.
- **If the claim came first,** telling the reading has already contradicted it, so the claimant just objects and is answered.
- **It lets it pass** only when it's silenced, or already takes its own gift for turned.
- **A bluffer does the same** to someone good. Evil never claims a burden its own bluffer has said, or means to say, nobody holds.
- **It's speech only.** The judge already sees that the reading and the claim can't both be true.

## How others take it

- **The judge** (`SolverKernel.ContentGainsayer`) keeps a town only if the person named isn't its Demon and its burden
  isn't the one named. The Minion fact cuts no town by itself: towns don't hold which Minion roles were dealt. But no reading
  that finds that Minion can be true beside it, so an Archivist, Gravedigger or Coroner who names it clashes with a good, sound Gainsayer.
- **A Scion counts until it rises:** where someone evil has been hanged since, today's Demon may have been a Minion when the Gainsayer
  learned they weren't the Demon.
- *Measured (`tools/test_gainsayer_judge.gd`, a 7-person town's listener at the day-1 meeting):* from a good, sound
  Gainsayer, the chance the person named is the Demon goes from 26% to 0.2%, and the chance the burden named is in
  play from 26% to 0.3%. The person can still be a Minion.
- **A reading thought broken says nothing, as a whole** (Michael, Dec 24). A listener who holds the burden named knows
  the reading was broken, so its person fact then says little too.
- **From someone evil,** passed on or as the reader, it changes nothing in the towns where they're evil
  (`test_second_hand_readings`).
- **Hinting at its gift,** it speaks of the town's affairs.

## Evil and the Gainsayer

- **Killing it:** from day 1 its claim is worth nothing and its gift counts as spent, unless the town has heard it's
  keeping something. Then its claim is worth half a claimed Seer's (`KILL_GAINSAYER_HELD_SHARE`), with no spent
  penalty.
- **Taking it for Delusional:** evil judges a shared Gainsayer reading by the Minion and person facts, and by the
  burden fact where the Ill-Omened is concerned (`FabricationCheck.believed_true`), by who its Demon was that night, so a Scion that has
  since risen doesn't make a true reading false. One that cleared its Demon
  falsely is taken for a Delusional soul's, so the Demon spares it (smarter evil 3.1).
- **Bluffing it:** the person is the Demon 20% of the time, a teammate 10%, otherwise someone good (`bluff_demon_share`, `bluff_mate_share`). When it comes
  out, that someone is whoever it knows to hold a spent or harmless gift, then someone who has claimed nothing. The burden guess names Delusional 50% of
  the time (`bluff_delusional_share`), and with the Ill-Omened on the script but not in play, the Ill-Omened 50% (`bluff_omen_share`).
- **Framing whoever it named:** "not the Demon" makes them a poor Demon frame, but no worse a Minion frame. A Seer's "no" still counts against both.

## The values

| Constant | Value | What it does |
|---|---|---|
| `Roles.GAINSAYER.friendly_weight` | 2.0 | Friendly's favoured options, against 1.0 for the rest (Michael, Dec 25, to start) |
| `Roles.GAINSAYER.hold_back_chance` | 0.67 | How often it keeps the burden back ("Make it ~2 in 3", Michael, Dec 31) |
| `Roles.GAINSAYER.kept_until_day` | 3 | The day it tells a burden fact it kept, if nothing has brought it out sooner |
| `Roles.GAINSAYER.bluff_demon_share`, `bluff_mate_share` | 0.2, 0.1 | The bluff's person (Michael, Dec 25, to start) |
| `Roles.GAINSAYER.bluff_omen_share` | 0.5 | A bluffer saying "nobody is Ill-Omened" when it's on the script but not in play (Michael, Dec 25) |
| `Roles.GAINSAYER.bluff_delusional_share` | 0.5 | A guessing bluffer naming Delusional (Beadle, adopted) |
| `Roles.GAINSAYER.broken_person_good_share` | 0.25 | A good soul as a broken person fact, leaning evil (Michael) |
| `Evil.KILL_GAINSAYER_HELD_SHARE` | 0.5 | Its worth while holding back, as a share of a claimed Seer's (Beadle, adopted) |
| `Storyteller.SEER_BROKEN_WRONG` | 0.75 | A broken fact being wrong, shared with the other gifts |
| `Storyteller.LEAN_SHARE` | 0.65 | A broken fact going the evil lean's way, on Spiteful too |

**Tests:** `test_gainsayer` (42 checks), `test_gainsayer_town` (17), `test_gainsayer_judge` (23), and a case in `test_second_hand_readings`.

---

# Part 3. Where they differ

| | Should | Does today | Who |
|---|---|---|---|
| 3 | A broken reading, per fact, is wrong three times in four | No allowance of its own: a reading thought broken says nothing | Lantern |

---

# On a script

These answer the design questions in [new_role_checklist.md](../design/new_role_checklist.md#1-design-questions-answer-in-the-roles-design-note).

| | |
|---|---|
| **Script tags** | `first_night_info`. Not `demon_id`: clearing one person isn't a direct Demon finder, and `demon_id` is capped at one per script. |
| **Start roles** | In `START_ROLES`, with the Archivist, Clerk, Surveyor and Rumormonger. |
| **Hint family** | "The town's affairs", with the Magistrate, Surveyor and Rumormonger (Michael: not the crowded "official business"). |
| **Jinxes** | None. Its overlaps with the Archivist and Rumormonger are contradictions that catch lies, not duplicates. |
| **Script limits** | The script editor warns, each only when it applies (Herald's wording, approved): "The Gainsayer learns a minion that isn't in play, but a 10-person town would deal every minion on this script. Add another." and "The Gainsayer learns a burden that isn't in play, but every burden on this script would be dealt. Add another." Launched anyway, the fact with nothing to name is skipped. |
| **Burdens it can carry** | All four. Delusional makes every fact broken. The others change nothing about the reading. |
| **Strong against** | Burden bluffs, and scripts with few Minions. |
| **Weak against** | The Poisoner, scripts with the Ill-Omened (evil's burden bluff is then always true), and Maniac scripts (the person fact says little about the killer). |
