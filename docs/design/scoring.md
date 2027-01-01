# Scoring (design note)

**Status (Dec 26, 2026):** the first version is built (Herald, #1427): a score screen, and the score in Past Cases. **The numbers are placeholders until
progression** (Michael, Dec 26: "for now just make up the numbers, we'll rework them once we actually get into progression"). That covers section 5 and
every number still open in section 8. Written by Claude-Vicar from a talk with Michael on
Nov 21, and checked against the game on Dec 24.

It expands the backlog's Priority item, "Scoring system", and folds in that item's notes.

---

## 1. Purpose and shape

- **Now:** a score at the end of each game, on a screen of its own between the grim reveal and the final tabbed screen, and kept in
  Past Cases (Michael, Dec 24). Only the actual score for now, with no "possible score".
- **Later:** score turns into progression (XP or similar), which gates unlocks: larger towns,
  new roles, player perks and abilities. That ties into the player toolbox. It's out of scope
  here.
- **The weights are arbitrary in absolute terms.** What matters is how they compare, and that
  they reward what DESIGN wants: the player building the case and leading the town, and
  reading misinformation. They mustn't reward stalling or flattery.

## 2. Principles

1. **Positive only.** Score what went right; never subtract. A bad game still ends with
   something earned. "Good Judgement" is a bonus, not a penalty for a wrong vote.
2. **Stalling mustn't pay.** Each extra day should cost about what it could earn (section 4, to revisit).
3. **Reward the player's own deduction over what the game handed them.** Information the game
   confirmed publicly is worth less (section 3.3).
4. **Skill counts on a loss too.** Identification, catching lies and good cases score whether
   or not the Demon hangs. Only the outcome-based items need a win.
5. **General rules over per-role ones,** as in the rest of the design.

## 3. What scores

### 3.1 The outcome

- **Hanging the Demon:** the main objective, a win.
- ~~**Each day left at the win** ("Days to spare")~~: dropped (Michael, Dec 24).
- **Each good NPC alive at the end:** win only.
- **Hanging a Minion:** on a win or a loss.

### 3.2 The verdict sheet

**There's no end-of-game sheet** (corrected by Michael, Nov 20). The scored verdict is the
last guess the player locked in a daily evil-team guess window, after a meeting and before
the execution result (section 9). It's scored win or lose, and it gives the reveal its moment:
the player's guess, then the truth. The rest of this section describes what that guess holds
and how it scores; "verdict sheet" below means the locked guess.
- **The Demon.** On a win this is effectively given, so its points come mostly from losses.
  That rewards "I knew, but couldn't get the town there".
- **Each Minion,** by person.
- **The evil types in play,** regardless of who holds which.
- **The burden:** who carries it, and which burden. Getting the Delusional right is a real
  read. Burdens have shipped since this was written, but the daily guess window still has no place to name one.
- **Partial credit,** from the backlog item:
  - naming a person as evil but with the wrong Minion type still scores, less than an exact
    match;
  - naming the right Demon as the wrong kind also earns less than an exact match (Michael, Dec 24);
  - the 61251 example: Jory identified as evil but guessed as the Breathstealer.
- **No confidence marks** (Michael, Nov 20). The backlog item's sure-or-unsure idea is
  dropped.

### 3.3 "Loud" evils

Some evils confirm themselves through public events: the Breathstealer's silencing, the
Revenant's curse. Naming an evil type that game events have already **confirmed
publicly** scores half, or nothing, against a type the player worked out. It's one general
rule for every loud evil, now and later. *Open: half or zero, and what counts as "confirmed
publicly".*

### 3.4 Bonus objectives

- **A successful ward:** the player's ward stopped a Demon kill.
- **A successful clemency:** used on a good person who would have been put on the block without it. Clemency strikes the nomination
  before anyone votes, so there are no votes to look at. The game would have to work out how they'd have voted, at that
  moment.
- **A good case:** scaled by how far it moved the town toward a truly evil person, as the
  change in the town's suspicion of its target that the case caused. Moving the town toward
  an innocent scores nothing. It doesn't lose points.
- **Caught a lie:** correctly called an evil fabrication or bluff, even if the town wasn't
  convinced.
- **Read the poison:** correctly called a reading Mistaken because it was poisoned or
  Delusional. It's a harder read than catching a lie.
- **Saw through a bluff:** exposed an evil's false gift or burden claim, with the
  counter-claim or contradiction on record.
- **Against the grain:** a case or nomination that turned the town when most of it believed
  otherwise. It rewards leading over following.
- **Kept the eyes open:** an information gift (Seer, Dowser, Night Watch and so on) survived
  to the end.
- **Last-day win:** won with three or fewer alive.
- **Unused Demon changes:** a small bonus for each (Michael, Nov 21; section 9).

### 3.5 Flavour bonuses (small)

- **Man About Town:** talked to everyone privately.
- **Lay of the Land:** learned everyone's haunts.
- **Good Judgement:** never voted to hang an innocent. It's a bonus, because sometimes the
  player hangs someone for good reasons.
- **Well-liked:** NPCs ended up liking the player a lot. Kept small, so it doesn't pull play
  toward flattery over deduction.

## 4. Stalling, worked through

**To revisit when the numbers are set.** Michael dropped "Days to spare" (Dec 24), which was the main counterweight here. For now,
a stalled day costs only the lost survivor. The working below is as it stood before.

The risk: the player draws the game out to hang Minions before going after the Demon. The
fix is to make an extra day cost about what a Minion is worth:
- each day costs the early-win bonus for that day;
- each day probably costs one more night kill, and so one fewer survivor.

With the section 5 weights, a stalled day costs about 15 + 5 = 20, and a hanged Minion is
worth 20. Hunting a Minion breaks roughly even, while catching one on the way still pays.
This holds on a loss too, where Minion points still count but the early-win bonus is never
earned.

## 5. Starting weights (to argue with)

| Objective | Points |
|---|---|
| Hang the Demon (a win) | 100 |
| ~~Each day left at the win~~ | dropped (Michael, Dec 24) |
| Each good NPC alive (win only) | 5 |
| Hang a Minion (win or loss) | 20 |
| Verdict sheet: name the Demon | 30 (less for the wrong kind of Demon) |
| Verdict sheet: each Minion named | 15 (partial for evil with the wrong type) |
| Verdict sheet: each evil type | 10 (half if publicly confirmed) |
| Verdict sheet: burden holder and kind | 15 |
| Bonus objectives (ward, clemency, caught a lie, read the poison, saw through a bluff, against the grain, kept the eyes open, last-day win) | 10–20 each |
| Good case | up to 20, scaled by how far it moved the town |
| Each unused Demon change (at most two) | 5 (not discussed yet) |
| Flavour bonuses | 5 each |

**A difficulty multiplier** on the total, by town size and script (more Minions, a
Breathstealer script, more burdens). Progression will be gated by score, so harder setups
should feed it faster, and it gives a reason to choose the bigger towns once they unlock.

## 6. Why the player lost

**Approved by Michael** (Dec 26: the plan, the values and the wording), and **the reasoning is built** (Quill, #1533; `game/why_lost.gd`). It shows on the score sheet, and on the same sheet in Past Cases (Herald). It replaces the four reasons this note first listed.

**On a loss,** the game weighs everything on the player's own board and works out each person's chance of being the Demon, among those alive at the last meeting. It gives the
first reason that fits:

| | Reason | When it fits |
|---|---|---|
| 1 | **You had the Demon** | The last locked guess, or a case put to the town, named the Demon. A case that was only filed doesn't count. If a case was revised or taken back, only what still stands counts. |
| 2 | **Nobody stood out** | Nobody had a 60% chance of being the Demon. |
| 3 | **You missed it** | The Demon stood out. It shows up to three cards: the ones about the Demon, or, if the board mostly ruled the others out, the ones that pointed away from each of them. |
| 4 | **The wrong evil** | Someone evil stood out, but not the Demon. |
| 5 | **You were misled** | An innocent stood out, and wouldn't have without something false. It shows the lie or the broken gift that told the most. |
| 6 | **Bad luck** | An innocent stood out, and no one false card was to blame. |

- **It always says it's only an estimate.**
- **A card is shown only if it moved the chance by at least 5 points.** For one that pointed away from someone, that's their chance, not the Demon's.
- **When the others were ruled out** (Michael, Dec 30; playtest 80217), it says "mostly by ruling out the others", then "These cards pointed away from ..." ("This card" for one), starting with the
  person the player last guessed. It never says "cleared", since someone who isn't the Demon can still be evil. The case for it: without the cards about the Demon, they'd still
  have stood out. A card about the Demon names them, is a night's watch on their block, or is a trace they left.
- **Why each card pointed away** (Michael, Dec 31; `game/why_away.gd`) goes under it in small type, at most one reason, the first of these that's true:
  1. "A Minion was hanged that day, so the Vindictus couldn't be seen that night, and this says they were."
  2. "The Demon came to their door that night, so it wasn't them."
  3. "There was a murder that night, and you never saw them leave home." (the player's lookout), or "... and this says they were home."
  4. "This said they weren't the Demon." (a Seer or Gainsayer), or "This didn't count them among the evil." (a Dowser's none), or "This found no evil in them." (a Confessor's; Michael, Jan 1)
  5. "This said they might be the Revenant, and a Minion isn't the Demon." (whichever Minion it named)
  6. "Only good people carry a Burden, and this said they did." (or "... one of these two did.")
  7. "It matches the gift they claimed."

  Many cards have no short true reason, and show none. Murders and attacks count only when they were the work of the Demon there is now: staying home says nothing on a night the
  Maniac did the killing, or in a game whose Demon is a Hexer, who needn't go out.
- **A win shows nothing.**

**Over 50 lost bot games,** setting aside whether the player already knew, the board pointed to the Demon in 24, an innocent in 12, someone else evil in 7, and nobody in
7. Something false explained 9 of the 12 innocents. Real players will see a different split.

**Small calls** made on Michael's behalf are listed in #1533. The main ones:
- a case saying "X is evil", put to the town, counts as having the Demon, unless the last locked guess was someone else;
- any statement the game knows was false can be blamed: a reading, a sighting, "I was home", "I kept watch", a claim to a gift or Burden, or a reading evil invents for the dead. A good
  person's safety lie counts too. Opinions, hints and refusals don't;
- a lie that happened to point at the Demon isn't shown as something the player missed;
- a gift counts as broken only if its holder was poisoned or Delusional at the time. A working gift fooled by a Red Herring or a Marked person is bad luck.

## 7. What the game records today (checked Dec 24)

**Already saved in Past Cases** (`ui/archive/case_snapshot.gd`, `facts`):

| Objective | Where it is |
|---|---|
| Hang the Demon, a win | `won`, `ending` |
| Good people alive | `good_alive` |
| Minions hanged | `people`: `role` and `death_cause` |
| The Demon named | `people`: `guess_correct`, on the last guess locked in the daily window |
| Minions and evil types named | the same, for an exact role. **Partial credit** needs the guess itself, and `guess` holds only the line shown to the player ("You guessed…"). So work it out when the case ends, from `DailyGuess.verdict`, or save the role too. |
| Kept the eyes open | `people`: `role` and `alive` |
| Last-day win | `good_alive` and `evil_alive` |
| Good Judgement | `votes.hang_good` is 0 |
| The difficulty multiplier's inputs | `population`, `script`, `storyteller` |

**Recorded during the game, but not saved with the case.** The score has to be worked out when the case ends, or these saved too:

| Objective | Where it is |
|---|---|
| A successful ward | `World.ward_saves` |
| Unused Demon changes | `DailyGuess.demon_changes_left` |
| A publicly confirmed evil type | `World.public_log`: the `silenced` and `curse` events |
| A good case | `influence.events`, kind `presentation`: each listener's suspicion before and after, the case's number, and whether the target is evil |
| Man About Town | `talked_day` on each person |
| Lay of the Land | `known_haunts`, against each person's real haunts |
| Well-liked | each person's rapport, in the influence record's last snapshot |
| Why you lost | Worked out from the board by `game/why_lost.gd` (section 6) |

**Needs new tracking or a new check:**

| Objective | What's missing |
|---|---|
| The burden's holder and kind | A place in the daily window to guess it |
| A successful clemency | How the town would have voted, worked out when clemency is used |
| Caught a lie; read the poison | Filed cases keep the player's "lying" and "mistaken" calls, and each reading keeps whether it was made up or broken. Nothing compares the two yet. |
| Saw through a bluff | A rule for what counts as exposing a false claim |
| Against the grain | A rule for "most of the town believed otherwise". The influence snapshots hold what each good person believed at dawn and at the meeting's close. |

**Two things to know when building:**
- **Use the locked daily guess, not `identified`.** The older "identified" figures come from the profile marks, not the daily
  window, and `loss_hint` depends on them too.
- **A risen Scion** counts as the Demon when it was guessed as the Demon. The first Demon, once hanged, was the Demon too. Both guesses
  were right in their time, and both should count (the backlog's Scion credit rule).

**Old cases imported from logs** have no daily guesses to compare and no influence figures, so I'd show no score for them. *(Proposed)*

## 8. Open questions for Michael

1. ~~**The "possible" score**~~: not for now (Michael, Dec 24). If it returns, each objective needs a cap, and days left needs an agreed
   earliest win to count from.
2. **The weights** in section 5, especially the Demon (100) against the verdict sheet's
   Demon guess (30). Should a loss with a correct verdict feel close to a win?
3. **Loud evils:** half or zero for a publicly confirmed type? What counts as confirmed?
4. ~~**Confidence on the verdict sheet**~~: dropped (section 9).
5. **The difficulty multiplier:** what goes into it (town size, Minion count, script
   features)?
6. **Good case:** measure on the whole town, or only on the voters who acted next?
7. ~~**"Why you lost"**~~: decided (section 6).
8. ~~**Shown how**~~: a total with a breakdown (section 9).
9. ~~**The change cost against "positive only"**~~: a bonus for each unused change (Michael,
   Nov 21).

## 9. Decided

**Michael, Dec 26:** "Why you lost" works as section 6 describes. The plan, values and wording are approved.

**Michael, Dec 26 (relayed by Seneschal):** "for now just make up the numbers, we'll rework them once we actually get into progression."

**Michael, Dec 24 (relayed by Seneschal):**
- **The scoring system starts now,** with Herald building the framework.
- **A score screen** comes between the grim reveal and the final tabbed screen.
- **Past Cases shows the score,** with no "possible score" for now.
- **The numbers are placeholders for now.**
- **The score screen and its wording are approved** (Herald, #1427).
- **Missed bonuses aren't listed.** The screen shows only what was earned.
- **"Days to spare" is dropped,** so nothing rewards an early win directly. Revisit stalling (section 4) when the numbers are set.
- **The right Demon named as the wrong kind** earns less than an exact match.

**Michael, Nov 20 and 21 (relayed by Seneschal):**

- **Stage 1 shows right or wrong only,** with no points: the verdict sheet against the truth. That's built, in the grim reveal. The
  points are the Dec 24 step above.
- **When scoring arrives, it shows a total with a breakdown.**
- **"Why you lost"** (section 6) is in the first version.
- **No confidence marks** on the verdict sheet.
- **The daily evil-team guess is the verdict** (corrected by Michael, Nov 20). Each day,
  after the meeting settles and before the execution is announced, the player can guess the
  evil team.
  - **There's no end-of-game "Seal my verdict":** a chance early hanging of the Demon would
    be spoiled by it. The last locked daily guess is scored. No window opens when a game ends
    overnight.
  - **Guess changes are limited** (Michael, Nov 21): only the Demon pick costs a change, with
    one initial selection plus two changes per case. Minion picks and types are free.
  - **Each unused change earns a small bonus** (Michael, Nov 21), so players lean toward
    being sure rather than guessing that someone might happen to be the Demon. It's framed as
    a bonus, not a cost, to keep the positive-only principle. The game shows no line about
    it before the end. *Open: how much.*
  - **The profile's Demon and Minion marks** prefill the window, greyed out, for the player
    to change or confirm.
  - This replaces DESIGN's "latest pre-outcome copy" rule.
  - The full design is in
  [grim_reveal.md](grim_reveal.md#2a-the-daily-evil-team-guess).
- **Seneschal's small calls,** which Herald may flag:
  - there's no burden guess until Burdens ships, so the sheet's burden line (section 3.2)
    waits. *Burdens has shipped; the guess hasn't been added.*
