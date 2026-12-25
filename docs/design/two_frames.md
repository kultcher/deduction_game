# Two frames: evil's false Demon and false Minion (design note)

**Status: design agreed, draft numbers to come. Nothing built.** Michael's idea (Dec 11), written up by
Claude-Vagabond. It answers two notes from playtest 73881: note 9 ("scapegoat vs. true frame") and
note 11 ("pump the brakes"). The code facts are read from main at `4810f503`, not run. Nothing here
was measured.

**Decided by Michael (Dec 11):**
- Evil keeps two frames in mind at once, a **Demon frame** and a **Minion frame**.
- Which person is which is looked at again every day.
- The Archivist's lie, and lies like it, target the Minion frame.
- When a misled reading points at innocents (the Seer's Red Herring, say), evil strongly considers
  making one of them the Demon frame.
- Evil considers moving a frame to someone a good gift has named: the other person in a true
  Archivist pair, or someone in a Dowser's crowd of one or more.
- The Demon frame can become a Minion in evil's story later on.
- Evil pushes the Minion frame early, and saves the Demon frame for late.
- If the town turns on the Demon frame early, evil joins in.
- The Changeling wears the Demon frame's face.
- The Demon frame gets the full push at five alive.
- The end-of-game reveal names both: "scapegoat" for the Minion frame, "demon frame" for the Demon
  frame.

**Decided by Michael (Dec 11, later, on [evil_frames_questions.md](evil_frames_questions.md)):**
- Sections 3 to 7 are approved as proposed.
- The Storyteller's rules that name evil's scapegoat follow the lie table in section 3 (Quill).
- A Storyteller brake is on hold: first see whether evil's two frames fix the pile-up alone.
- All of Vagabond's open PRs clear before any of this is built.
- Not in the tutorial; maybe a mention in the Diabologue once built (Herald).
- **Evil's priority is keeping the Demon safe,** even if a Minion is bussed (Michael, Dec 11).
**Decided by Michael (Dec 12, part 3):**
- **Beadle's general rule is approved:** no evil plant and no reading the Storyteller breaks clears
  the Demon frame. The Dowser never shows 0 with the Demon frame in its group, at any size (falling
  back to the true count, or 2). The Magistrate fits; a made-up Seer "no" never names it; the Clerk
  and the Archivist never confirm it good. Full push from five alive. This supersedes the
  three-or-more group size in the block below.
- **Evil prefers a claimed walker** (Lamplighter, Night Watch, Warden, Medium, Confessor) as the
  Demon frame.

**Decided by Michael (Dec 12, on the Priority batch):**
- **Evil's plants must not clear the Demon frame,** and evil uses the Demon frame when the chance
  comes: a bluffing or poisoned Dowser whose group of three or more holds the Demon frame
  registers at least one evil; a Magistrate's reading of a first nomination, where a good NPC
  nominates the Demon frame, reports "different teams". Beadle restates this as a general rule.
- **The Demon frame should be a real claimed night walker** where possible.
- **A known Ill-Omened** is a normal candidate for either frame.
- **Baseline constants approved:** `MINION_FRAME_KILL_SPARE` 0.5, `FRAME_READING_LEAN` 0.3,
  `FRAME_PLENTY` 0.6. (Dec 23: `FRAME_PLENTY` replaced by `FRAME_ACCUSERS`, three people accusing the frame in
  public since yesterday; Michael.)
- **A broken Night Watch off the kill block never shows the Demon frame;** the Minion frame is fine.
- **Fallback** is today's choice of scapegoat. The Storyteller's setup isn't aimed at frames, and
  the two sides don't collaborate.
- **The Storyteller's rules are unbraked** (settling question C).
- **The reveal** puts the frames on the cards (the final frames only); the full history goes in the
  text grimoire.
- **The reveal's wording (Michael, Dec 12, Herald's draft approved):** any soul evil ever framed
  shows the last frame it held, even if evil moved on. Cards: "Evil framed them as a Minion." / "Evil
  framed them as the Demon." The Changeling's card: "Wore Isolde's face on the second night, and
  Jory's on the third." (nights in its own face left out). Text grimoire: "framed as a Minion on
  days 1–2, then as the Demon from day 3", and "faces worn: Isolde (second night), Jory (third
  night)". These replace "evil's scapegoat" and "evil's demon frame" (Dec 11, below).
- **Two small calls on the Changeling's line (Michael, Dec 12):**
  - The night before the player arrived reads "on the night before you arrived", the game's
    existing phrase.
  - A face worn on consecutive nights is grouped. Card: "Wore Nisha's face on the night before you
    arrived through the first night, and Constance's on the second to fourth nights." Grimoire:
    "faces worn: Nisha (night before you arrived through the first night), Constance (second to
    fourth nights)". A single night reads as approved above.

- **A frame proven innocent is replaced the same evening,** not at the next morning's look, for
  both frames, as #910 already does for the scapegoat (Michael, Dec 11).

Everything else below is a proposal.

---

## 1. Where it stands

Evil has one scapegoat (`evil_plan["scapegoat"]`), and nearly everything it does is aimed there:
made-up readings, planted sightings, rumours, accusations, nominations, votes, last words, and the
Changeling's face. That causes three problems.

- **It piles up.** Each morning (`Evil.review_scapegoat`) a candidate scores higher for being
  suspected already, for being named in evil's own lies, and for being the scapegoat already. Public
  clears and a failed vote count against them. Nothing says "that's enough". In 73881 a made-up
  Archivist pair, the Changeling's walks, a Red Herring and an accusation all landed on Bartholomew.
- **The lies don't agree on what the person is.** The Archivist's lie calls the scapegoat a Minion.
  The Seer's says they read as the Demon.
- **It ignores what good readings allow.** Evil never asks who else a reading could mean. When a
  true reading names one of evil beside an innocent, the innocent is a ready-made frame, and evil
  only finds it if the town's suspicion happens to go there.

## 2. The idea

The two frames make one false answer to the case: "they are the Demon and a Minion, so we aren't."
The town has to find a Demon, so a story without one never holds up for long.

| | **Minion frame** | **Demon frame** |
|---|---|---|
| **Job** | Early pressure. A hanging here is a good result. | The answer the town reaches at the end. |
| **When it's pushed** | From day 2 | Quietly at first, then hard at about five alive |
| **If they're hanged** | "That was one Minion." The story holds. | The game goes on, so they weren't the Demon. The story becomes "they were a Minion", and evil needs a new Demon frame. |

That last cell is why the Minion frame goes first: a game that continues proves a hanged Demon frame
wrong, but proves nothing about a hanged Minion frame.

A frame that was hanged stays in the story. Evil doesn't name more Minions than the town could have.

## 3. Which lie goes to which frame

| Lie | Goes to | Why |
|---|---|---|
| Archivist | Minion | It names a Minion's role. |
| Seer "yes" | Demon | It says one of two reads as the Demon. |
| Augur "hot" | Demon | It puts the Demon somewhere the frame was. |
| A sighting on the murder block | Demon | The Demon kills there. This includes the day's planted sighting and rumour. |
| A sighting of someone leaving home | Either | Anyone might walk at night. |
| Dowser, Magistrate, Hearthwitch | Either | They speak of evil, not of which kind. |
| The Changeling's face | Demon | A walk past the victim's block looks like the killer's. |
| Gravedigger | Neither | It reads whoever was hanged. It already calls a hanged innocent a Minion more often the surer the town was, which suits a frame that has been hanged. |

"Either" goes to the frame that needs it more (section 6). Other gifts that aim at the scapegoat
today (the Night Watch, Monitor, Registrar, Chronicler, Psychologist and the Medium's relays) get
the same treatment when this is built.

**Protecting the story:** a made-up Seer "no" never covers the scapegoat today. It should never
cover the Demon frame. Covering the Minion frame is fine, since a Minion isn't the Demon.

## 4. Choosing from readings

Michael's examples come down to one question, asked of each reading evil has heard: **who else could
this mean?** Evil knows its own team, so it knows which part of a reading is true.

| What was heard | What evil sees | Frame it suggests |
|---|---|---|
| Seer "yes" on the Demon and an innocent | The innocent is the only other answer | Demon: the innocent |
| Seer "yes" on two innocents | The reading was misled | Demon: either one |
| Archivist pair with a real Minion | The other is the only other answer | Minion: the innocent |
| Archivist pair with two innocents | The reading was misled | Minion: either one |
| Dowser crowd of one or more | Someone there looks evil | Either: an innocent in the crowd |

- **No special knowledge.** Evil isn't told who the Red Herring is. A "yes" without the Demon in it
  shows that the reading was misled, though not whether by the Red Herring, a Marked soul or a
  broken gift. Evil uses only readings it has heard: those told to the town, and those passed to it.
- **It's a lean, not a rule.** A reading adds to a person's score for that frame. Sharper evil
  (Insight) follows it more often.
- **Proven innocents** are never picked for either frame (Michael, Dec 10).

**73881, as an example.** Odette's made-up Archivist pair named Bartholomew as a Minion. The Seer's
misled "yes" then named Agnes and Bartholomew. Evil would keep Bartholomew as the Minion frame and
make Agnes the Demon frame: two people, and a story that fits both readings. Agnes was the Martyr,
so it might not have lasted.

## 5. The daily look

Each morning evil scores both frames together, as it scores the one now.

- **Never the same person twice.** If one person leads for both, they take the frame their evidence
  fits, and the other frame goes to the next best.
- **Swapping has a limit.** Someone evil itself has called a Minion by role can't become the Demon
  frame while they live, and someone it has called the Demon can't become the Minion frame. Someone
  with only "either" evidence can move freely.
- **Switching costs something,** as now: dropping a person evil has accused would look odd.
- **Frame memory is kept per frame.** Today a liar forgets its whole story when the scapegoat
  changes. Changing one frame shouldn't lose the other.

On the first night there's nothing to go on, so both are picked as the scapegoat is now. The
Archivist's lie is made that night, so it fixes the first Minion frame.

## 6. The brakes

Once a frame has plenty against it, the next lie goes to the other frame. If both have plenty, the
next lie harms nobody, as some already do, and helps its teller pass as honest.

- **What "plenty" means:** how likely the town would think that person evil, from what has been said
  in public. The check on made-up readings already works this out for evil's own team
  (`FabricationCheck`), and can do it for anyone.
- **Voices are braked too.** Evil already waits for a good voice before echoing a teammate's
  accusation. With two frames, two evil members also needn't speak against the same person on the
  same day.
- **Careless evil still overdoes it.** Noticing that a frame is overloaded is an Insight roll, as
  noticing a bad lie is. Some obvious frames should stay in the game for the player to catch.

## 7. The night kill

The Demon avoids killing its scapegoat while more than four are alive. With two frames:

- **The Demon frame** is spared as the scapegoat is now. Evil's late game depends on them.
- **The Minion frame** is spared less. Killing them mostly proves them innocent and wastes the
  lies, but sparing two people completely would narrow the kills and make them easier to read.

This touches note 10, which Michael is saving: if the town comes to suspect people the Demon leaves
alone, a Demon frame who keeps surviving looks guiltier without another lie.

## 8. Michael's answers (Dec 11)

1. **If the town turns on the Demon frame early, evil joins in.** An innocent hangs, the story
   becomes "they were a Minion", and evil picks a new Demon frame.
2. **The Changeling wears the Demon frame's face.** Today it wears the scapegoat's.
3. **The Demon frame gets the full push at five alive,** where a made-up Seer already starts framing
   every night.
4. **The reveal names both.** The Minion frame is "evil's scapegoat", as the reveal says now, and
   the Demon frame is "evil's demon frame".

So the scapegoat doesn't go away: it becomes the Minion frame, and the Demon frame is new.

## 9. Risks

- **A tell the player can read backwards.** If evil always blames the other half of a true pair, a
  push against one person gives away the other. The lean, the Insight roll and the switching cost
  are there to blur it. Good people push those same names for honest reasons, which helps too.
- **Evil gets stronger.** Two frames that fit the readings are harder to see through than one
  overloaded one. A case must stay explainable in hindsight, so every choice of frame is logged
  with its reason.
- **Too clever.** Evil should reason like people with a plan, not like a solver. Sections 4 and 5
  use only simple questions. Section 6 leans on the judge, as the check on lies already does.

## 10. Building it

Three steps, each its own PR, each moving golden:

1. **Two frames.** The plan holds both, the morning look scores both, and each lie, accusation and
   vote goes to the right one. The early and late push, the kill and the frame memory come with it.
2. **Choosing from readings** (section 4). Built by Beadle (Dec 12): `Evil._reading_lean`, a
   "readings" part in the morning scores, `FRAME_READING_LEAN` 0.3.
3. **The brakes** (section 6). Built by Beadle (Dec 12): `EvilFrames.braked`, `brake` and
   `town_chance` (FabricationCheck's neutral listener on the public cards, cached while the record
   stands), `FRAME_PLENTY` 0.6 (since Dec 23, `EvilFrames.recent_accusers` and `FRAME_ACCUSERS` 3 in
   their place), noticed on the Demon's Insight roll once a day per frame; braked
   made-up readings swap to an alternative (`Evil._spare_braked`); a second evil voice turns to the
   other frame (`MindMeeting._mate_accused_today`). The Storyteller's rules call `frame_for(..., true)`.

It should wait for the open PRs that change the same code: 910 (proven-innocent scapegoats), 911 to
913 (the Changeling), 915 (late sightings), 916 (second look at lies) and 917 (what a kill proves).

**New constants** will be needed, and are Michael's to approve: how strongly a reading suggests a
frame, how much is "plenty", and how far the Minion frame is spared at night. The
Demon frame's full push is set at five alive. Draft values come with each step. A scripted case that fixes the scapegoat, as
the tutorial does, needs to fix both, or keep one.
