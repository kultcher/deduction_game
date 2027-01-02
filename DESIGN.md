# No Saints at Sundown (single-player social deduction)

**Current design (Dec 16, 2026).** No Saints at Sundown is the game's display name;
Demonologist is the player's role and remains the internal project/assembly name. The
playable game has a guided introductory case, the Diabologue in-game reference,
fixed/custom/dynamic scripts, a selectable Storyteller, and a town whose residents reason
from different evidence. The red-string Case Workshop and NPCs share a possible-worlds
judge (C# kernel). Attention, confidence and a separate acting layer determine how much
of that reasoning changes what townsfolk say or do.

This is a system reference, not a changelog. See [History](#history-and-measurements) for
older baselines and `CHANGELOG.md` for individual merges.

**Tags.** Untagged text in a system section = built and current. **[decided]** = direction
agreed, not built yet. **[tentative]** = a proposal awaiting design or tuning review.
**[open]** = path not chosen. **[watch]** = no change planned, keep an eye on it.
**[knob]** = a lever kept for balancing, not planned.

**Companion documents**
- `BACKLOG.md`: the to-do list for core and decided features and fixes, by effort.
  `BACKLOG_EXPLORATION.md` holds open-ended, optional or unproven items and non-urgent balance
  changes, and `BACKLOG_COMPLETED.md` what's built, settled or closed (Michael, Dec 20).
- `TUNING_NARRATIVE.md`: a plain-English account of how the social and evidence systems
  interact. `tuning_catalogue.md`: the code-level companion (where each number lives).
  Shared gameplay tuning lives in `sim/tuning.gd`. The generated catalogue is a starting
  point for finding consumers; see [the tuning usage audit](docs/tuning_usage_audit.md) for
  the Dec 16 removal candidates and indirect usages the index misses.
- `docs/belief_model.md`: the connections belief model (design, in-game spec, results).
- `docs/archive/demon_types_plan.md`: the walking Demon and the Hexer, and the declaration.
- `docs/archive/evidence_catalog.md` (and its `_code` and `_measured` companions): what every
  card says to the judge, and how strongly it measured.
- `docs/balance_sweep.md`: the overnight sweep tooling and record schema.
- `docs/archive/meeting_flow_plan.md`: the meeting trial, slice by slice (M0–M4).
- `docs/archive/orchestration_plan.md`: work zones and their status.
- `docs/golden_baseline.md`: the golden capture that guards against behaviour drift.
- `docs/handoff/`: notes between the agents working on the code, one file per entry (from
  Nov 17). Entries before then are in `docs/handoff_log.md`, now frozen.
- `docs/DIALOGUE_DESIGN.md`: the voice bible and dialogue rules.
- `docs/text_formatting.md`: the shared text system.
- `role_exploration.md`: role ideas, On Deck gifts, relationships, exploratory places.
- `docs/archive/`: finished plans (the legacy retirement, the C# solver migration, the
  evidence rework, the social trust pass, the shadow self, the dialogue prototype), the
  Nov 13 playtest triage, and the claude.ai Project docs (`docs/archive/project-docs/`:
  sweep reports, the role shortlist, the belief-model archive).

---

## Pitch

A single-player social deduction game inspired by Blood on the Clocktower (BotC). Unlike
Demon Bluff / Dupery, information is not handed over up front: a case unfolds over several
days, with night kills, new information, lies and twists. The town is a small simulated
place with schedules, sightings and relationships, not just a grid of claims.

The player is a **Demonologist**, an outsider summoned to a town where a demon has taken a
host. The player has their own tools but is not a townsperson, which sidesteps the "why
doesn't the player follow an occupation schedule" problem.

Movement and "being seen" are a core layer that BotC doesn't have. This is a feature, but
it means the game must teach its own way of thinking and make evidence very readable.

## Pillars

1. **Information arrives over time.** Each day brings new reports, deaths and claims.
2. **Chaos in information, not in outcome.** Misinformation (lies, poisoning) is something
   to reason about. Losing should be explainable in hindsight.
3. **Every lie has a reason.** NPCs lie because they are evil, or for personal motives.
   The dev log always records why.
4. **Choices cost time, failures don't.** Actions spend a phase; empty results should still
   be informative.
5. **The player builds the case.** Deduction is expressed by assembling evidence into
   arguments and persuading the town, not by the game drawing conclusions. NPCs must not
   out-deduce the player.

   **But when the evidence really has closed in on evil, the town should be able to see it**
   (Astra, endorsed by Michael, Dec 23). Playtest 84166 is the example to preserve: "a game where we
   want the solver to be powerful enough to recognize that the walls have closed in on evil. Any
   future changes intended to make the town less independently competent should ideally preserve this
   kind of ending." See [the review](docs/playtests/84166.md). Since the Night Watch began naming one person
   a night (Michael, Dec 28), its test keeps that ending only with one report set by hand: it shows the town reasons well
   when it has the evidence, not that a real game would supply it.
6. **Hindsight reveal.** End of case shows the full grimoire: who was what, who was
   poisoned when, and every lie. (A reading made up for a bluff and dropped before anyone could
   hear it isn't counted; it stays in the dev log, #1326.)

**Rare plays are worth having, for the surprise** (Michael, Dec 25, on evil's very rare double claim when it takes a claim back): "the
game is meant to be replayable and I want the game to surprise people sometimes, make them say, 'Oh, I didn't realize evil can do
*that*'". So a play that seldom comes up isn't cut, or made commoner, for that reason alone. It still needs a logged reason, and to be
explainable in hindsight (pillars 2 and 3).

---

## Structure

- **Run:** a sequence of cases (roguelike). Meta-progression adds variety (new roles,
  demons, modifiers, player tools) and knowledge (bestiary), never raw certainty. **[open]**
- **Case:** one town, chosen in the **New Case** flow: a script's card, then its setup page (case number, town population, Storyteller).
  Two sizes. The 7-NPC town is the starting size and the introductory experience: the
  guided tutorial and early cases. The 10-NPC town is the core experience, where most games
  are played (Michael, Dec 16; refines Nov 16). New Case starts at 7 when no size is saved,
  and remembers the last size.
  - **7 townsfolk:** 5 good (one carries the secret), 1 minion, the demon. 6 days.
  - **10 townsfolk:** 7 good (one carries the secret), 2 minions, the demon. 8 days.
  - Larger towns (12–15) only once the core loop works at 7/10. **[watch]**
- **Past Cases** (#1343, #1350, #1360): the title screen opens a local archive of finished
  cases, with filters, favourites, details, a replay option and aggregate record. A saved
  reveal is a snapshot of the original ending, not a new run of its seed; it is saved before
  the reveal and updated when the influence comparison finishes. Only first attempts count
  toward the record. Finished older play logs are imported once without changing the logs;
  imported cases lack a saved reveal and influence totals. Tutorial, unfinished, test and
  bot cases are excluded.
- **Win:** the demon's host is executed. **Lose:** only two townsfolk remain, or the last
  day ends.
- **Cast pool (15):** persistent characters with fixed personalities (trait baselines in
  `sim/content.gd`) who are dealt different occupations and roles each case, or sit it
  out. Personality must never predict alignment. Agnes, Bartholomew, Constance, Desmond,
  Edda, Finnegan, Greta, Howell, Isobel, Jory, Kiran, Lian, Merritt, Nisha, Odette; each has
  a portrait (with five expressions), a standee, an ink colour and a voice.
  Michael renamed five of them on Dec 26, and the town, now Vesper's Cross (was Hollowmere): Desmond (was Dorian),
  Finnegan (Fenwick), Howell (Hollis), Isobel (Isolde) and Merritt (Merrin). Ids and file names keep the old names, and so do
  older records.

## Time

- Each day: **3 day phases (Morning, Afternoon, Evening) and a Night**.
- The player gets **one action per phase**.
- End of Evening: **town meeting**.
- Night: evil acts, gifts fire, the player takes one night action.
- **Day gifts** fire during the day: the Dowser on its first public block with company,
  the Augur that night, after the meeting (stamped as of that day's evening; that night's poison
  breaks it; Michael, Dec 23), the Coroner's reading in the
  morning after its charge dies.
- **Night order** (Michael, Dec 24: the official list; `World.resolve_night`). It's a fixed order. A new role joins one of
  these steps, or gets its own.
  1. Last night's poison wears off.
  2. The Sexton may toll the bell, which stops Minion powers.
  3. The Poisoner strikes.
  4. The Augur learns.
  5. The Demon chooses its victim.
  6. Everyone else chooses where to go: Warden, Night Watch, Medium, Confessor.
  7. Everyone walks.
  8. The Warden's guard and the player's ward go up.
  9. The other gifts give their readings.
  10. The Demon's kill happens.
  11. People learn what they saw from windows and in the street.
  - **Who steers around whom** (Michael, Dec 24: "We can just invert who steers around who"): the Demon passes over whoever was just
    poisoned, where the Poisoner used to avoid the Demon's victim (`Evil.choose_kill_target`). The exceptions are a suspected
    Veteran who hasn't been attacked yet, whom the two agree beforehand to poison and kill; an Augur the Demon has worked out; and when nobody else is left, or everyone else would survive the
    attack as far as it knows (Michael, Dec 24): an unattacked Veteran, or someone the Demonologist promised to ward.
    If the bell stopped the poison, there's nobody to pass over. A Hexer's victim is drawn from its hexed place, so it can still
    be the one just poisoned. While the Maniac hunts, nobody is passed over: it doesn't care whom it kills (Michael, Dec 24).
    Its choice is also much more random (`KILL_NOISE_MANIAC`; Michael, Dec 25): the Demon's own first choice dies on about half its nights, not nine in ten.
  - **Who hunts** is asked in one place (`World.night_killer`): the Maniac while it lives and no bell holds, otherwise the Demon. Evil's
    cover stories are for the true Demon only: nobody backs its story of a walk for a night the Maniac hunted (Michael, Dec 24).
  - **Readings come before the kill** (`C.INFO_BEFORE_KILL`, true; false gives BotC's kill-first order). Our dead can't
    speak, so a victim's last reading only reaches the town through a Medium.
  - **The list is the order things are decided and take effect.** To the townsfolk a night is one instant: nobody can say
    what came before what.
- Night 0 is "the night before you arrived" in all player-facing text. The demon kills
  from night 1. The experimental Breathstealer can make its first visit on night 0, not
  its first kill. Spoken references to nights use ordinals ("the second night").

---

## World

### Blocks, places, homes, roads

- The town has **four blocks** (the Square, the Market, the Docks, Chapel Hill); each holds
  two **locations** (the tavern and the well; the smithy and the bakery; the wharf and the
  mill; the chapel and the graveyard). Testimony and evidence usually point to blocks.
- The **Town Hall** on the Square is a player-only building: NPCs never visit, work at,
  haunt or search it.
- Each block has a **home material** (straw, forge soot, river mud, chalk dust) that shows
  up in drops.
- NPCs have **homes** (spread evenly: 10 townsfolk 3/3/2/2, 7 townsfolk 2/2/2/1) and
  **occupations** tied to a workplace. Every NPC, including evil's good cover mind, starts
  with everyone's home and workplace as context, not as sightings. The player's
  judgment view gets those cards through unlocked profile receipts
  (`game/workshop_bridge.gd`, `tools/test_common_knowledge_homes.gd`).
- **Every block has a road to every other.** A night walker goes home → destination, so
  a typical walk is seen at home or at its destination. Full-town routes (Lamplighter,
  Sexton, Changeling) and a detour prompted by a Confessor summon are exceptions.
- Occupation and gift are independent for now. Occupations should eventually correlate
  loosely with gifts, for believable bluffs. **[open]**
- **Procedural town** (blocks, buildings and roads generated per case). **[open]**

### Schedules and visibility by day

- Each NPC has **at least one work slot**, known to the player; they can always be found
  and talked to at work then. Free slots are flexible and unannounced; deviation is
  normal, so absence alone is not damning. Nobody spends both free parts of a day at home:
  someone who stayed in that morning goes out that evening (Michael, Dec 23).
- **Haunts:** each person has two favourite idle spots (40% of idle hours). Nobody's haunts
  are known at the start; asking someone about a person may reveal one or both. Searching a
  place names one of its regulars (once per place per game), and seeing someone idle at a
  haunt on 2 different days (3 for the tavern; `Tuning.Setup.HAUNT_SIGHTING_DAYS*`) teaches it.
- **Profile receipts.** Where someone lives, works and idles, their learned traits and
  their known bonds are kept as hidden **profile receipts** rather than board cards. They
  show in the person's profile and enter a case through a **Profile Info** node in the
  Workshop. Receipts are immutable: a later haunt reveal or trait shift adds a receipt.
- **Who you can see.** People at work or deep in conversation are visible from anywhere.
  Anyone else is out of sight until the player picks a block for the phase; then everyone
  on that block shows, including who's home (a lit window). Spots you can't see show a
  count ("someone's there"), never a name. At night everyone is home.
- **Availability.** Idle NPCs may be pre-paired into a visible conversation (busy) only
  while the player keeps at least 3 people to choose from. After the player acts, remaining
  idlers may pair off, partners weighted by trust and news. Each NPC has at most one NPC
  conversation a day.
- **Firsthand records.** Each day phase records people visibly working at their workplace
  as firsthand sighting cards. Conversations you see (each talker gets a sighting card
  too, #152), people you see nearby, and quiet nights also become cards. A sighting of
  someone working or talking at a place you can't see into notes how many more people
  were there that you couldn't make out ("(+2
  people there)", #162).
- Positions the player witnessed are **confirmed** (solid markers); hearsay is
  **tentative** (hollow markers, with source); tavern rumours are **dotted**.
  Observations aren't joined into an implied route.

### Night movement and sightings

- Most NPCs stay home. Evil goes out to act (the demon; the Poisoner). Gifts that choose a
  place put the holder out (Night Watch, Warden at the guarded door, Medium at the hearth,
  Lamplighter on the lamp route). The Unrequited can be out for a private errand even
  without a walking gift. A Changeling can put someone else's face on a real outing.
- A walker can be seen by someone out on their route (50%) or from a home window on it
  (15%). Neighbours at home sometimes notice someone stayed in (20%): a true
  **witness alibi** card, which counts in full. The witness weighs it too, told or not, as much as
  those it tells do (Michael, Dec 22 and 23; playtest 38229).
- **"You never left your house"** (Michael, Dec 24; `sim/stayed_in.gd`). When someone tells the town they were out on a night, for
  any reason, a neighbour who noticed them go in says so to their face: "I saw you go in, and I never saw you come out." At the
  meeting they wait their turn to answer; at the podium, after a defence and when the claimant is called on they answer on the spot. One neighbour, once for each
  night. Asked about the person in private, they tell you. It's ordinary testimony: a card, and the town hears it. Nobody says it of
  a teammate or an Unrequited's beloved, nor against their own account of that night. An honest neighbour only ever
  noticed someone who really stayed in.
  - **Evil may make it up** (Michael, Dec 24: "very carefully"; `StayedIn.framer`), to frame someone good who has told the town they were out.
    Only from day 3, only if nobody has told the town of seeing that person out on any night, only when no honest neighbour could say it, once
    a game, and half the times it could. The evil neighbour lives on the same block, and nothing it has claimed or means to claim has it out
    that night. Evil goes by what the town has heard: a sighting nobody has told is a risk it can't see. An evil witness shares the suspicion
    with the walker (#1442).
- **Sightings are told from where you say you were.** From home: "from my window, I saw X
  leave their house"; out: "I saw X out on the Docks". Someone who claims home won't report
  what they saw on another block (a rattled few let it slip: a catchable contradiction).
  Evil's invented sightings follow the same rule.
- **How night sightings count** (shared judge, `workshop/live_activity.gd`): a movement
  model gives each possible world a likelihood for every sighting and trace. Good people
  are out about 1% of nights with no walking gift (Michael, Dec 21; #1249), almost always on a
  walking-gift duty, and on most nights as the Unrequited (its visit); no other secret takes
  a good soul out (Michael, Dec 21: night secrets abandoned for strictly mechanical solutions); minions about 25%; the Demon goes to the victim's home on
  kill nights by the direct way, never a detour (Michael, Nov 17: the live Demon never
  detours, so inference doesn't allow one). The one exception is a Confessor's summon,
  which can add a stop at a workplace or haunt on a Confessor script, so there an off-route
  sighting isn't always exculpatory. That explanation shrinks for a particular night as its
  living villagers claim other gifts, to zero if none can still be the Confessor; a known
  Confessor for that night preserves the explanation (#1238). The Confessor's reading is
  weighed jointly with that night's movement evidence: a summoned person's home account
  is not counted twice against the Confessor, and a Lookout can corroborate the summons
  (#1320). Otherwise an honest sighting off the possible route
  rules a person out as that night's killer; a sighting can still be a lie or a mistake, so as a
  claim it argues strongly rather than absolutely. Scattered sightings corroborate a
  walking-gift claim; previews and replies name both relationships ("Seen elsewhere",
  "Scattered sightings").
- **Sighter contests** (#135): in a world where a sighter is evil, their sighting (or a
  Night Watch's "I saw X out") counts only `Workshop.EVIL_SIGHTER_TRUTH` (0.15) of the
  time and otherwise as an invented one, as likely on average as an honest one, so a
  sighter's word against a person's own alibi is decided by priors. A sighter converted by
  the Revenant's curse is doubted only for what they told while converted. At most
  `SIGHTER_CONTEST_MAX` (2) sighters a person, the most-cited first. For a Medium's
  relayed sighting the relayer is weighed as a possible inventor too (#140).
- **A sighting places its teller** (Michael, Nov 20): in a world where the teller is good, a
  street sighting says they were out on that block that night, and one from their window
  (their own block) that they were home or out on their own block. So "I saw Edda on the
  Market" from someone with no reason to walk is also "I was out on the Market", and a
  lie about someone who knows they were home weighs fully against its teller. An evil
  teller's word says nothing of where it was. It binds as far as the sighting is heard
  (`LiveActivity.teller_place`; `FlagTellerAt` in the kernel), and is never a hard route.
- **Self-sightings:** a good NPC who knows they were home keeps a false report about
  themselves in the weighing so it can count against the teller. A Night Watch that
  wrongly names them counts against its watcher too. The old Sleepwalker-specific doubt is not a
  live Burden mechanic.
- **Lookout sees who leaves** (Michael, Nov 17 and 19): on one block, you see its
  residents leaving their homes, not arrivals or passers-by. The Lamplighter and Sexton
  count only on their own home block. An empty Lookout is evidence that its residents stayed
  home, not that no one visited. In the judge both positive and empty player Lookouts are
  weighted by credibility, so they are not hard clears (#1249); on a Vindictus script the
  judge also allows for the Demon being hidden from sight after a hanging (#1660). Unlike a window glimpse,
  a Lookout records the Changeling as the real walker, not the face it wore
  (`sim/content.gd`, `sim/roles/changeling.gd`). The result says who was seen leaving and
  who was not seen leaving; someone who walked unseen belongs in the latter list (#1399).
  Someone who goes out and is killed that night was still seen leaving (Michael, Dec 29).
- **Seeing one's own face** (#1340, #1405; `sim/own_face.gd`): a window glimpse or street
  encounter can reveal the Changeling to the person whose face it
  wears. A working Night Watch can meet it on the block it watches, and then
  that can be its one report for the night, naming nobody (Michael, Dec 28).
  They can tell the town when the vantage no longer exposes a hidden walk (from home at
  the next meeting; after sharing the watch or owning the walk). Evil on an unexplained
  outing can fabricate this claim once per team per case, never while its Changeling was
  alive on that night or still lives, or when it knows the Changeling was hanged. Unlike a
  generic Changeling excuse, this is a dated claim the judge weighs by trust, capped in
  how much it explains that night's sightings; it does not itself earn trust. Reliable
  firsthand knowledge of the Changeling's death reduces later-night disguise likelihood
  by the reading's reliability, rather than ruling it out despite possible poison or Delusion.
  This requires the listener's own Gravedigger/Coroner result or one heard directly from a
  publicly proven-good reader, not a relayed result (#1413). Someone who actually met their stolen face does not blame a witness reporting that face on the same night; an evil fabrication gets the same protection once publicly told (#1535).

### Physical evidence

- **Scene traces** (`World._kill`): each murder leaves a trace pointing at places the
  killer frequents (their workplace or haunts): a **token** names two locations ("a
  stamped wooden flour-cask tally; folk carry those around the bakery or the wharf"), a
  **scent** names three. Traces are generated so a match fits roughly 60–85% of the town,
  and later traces avoid repeating or nesting earlier ones. The player reads a trace
  against profile receipts: matches, contradicts or unknown, at a 3:1 likelihood ratio.
- **Second traces:** when another walker passed the victim's cottage that night, 45% of
  scenes carry a second trace from the passer, in random order. The judge scores both
  assignments jointly. The grimoire says who left which.
- **The Maniac's scenes (Michael, Dec 24)** hold its own two traces, and a passer's at the same 45%, so there can be three. All of them
  are in random order, and nothing says which two belong together.
- **Drops: removed** (Michael, Nov 19). Walkers used to drop a home-block material or,
  rarely, a personal item on their route, which `search` found. The materials had been off
  since before Nov 17, and the personal item went with them. `search` still finds the
  Revenant's totem and a place's regulars, and a crime scene still gives its traces.
- Category/connection trace scoring exists, but the family has zero generation weight.

### Decided and open directions (world)

- **Passing through vs. stopping** as sighting wording ("heading toward the Docks" vs "out
  on the Docks"). **[open]**
- ~~**Locations as evidence**~~: closed (Michael, Nov 18). Evil NPCs don't lie the way its
  example needed, and the other daytime roles are covered.
- **Evidence chains:** a trace leads to a second clue at the killer's evening spot.
  Players expect this (playtest 1). Tabled (Michael, Nov 18).
- **NPCs find evidence** (traces). **[decided]**

---

## Roles: the script

Role data lives in `sim/roles/<id>.gd` (one `RoleDef` per role, registered in
`sim/role_registry.gd`); what each reading *says* in general terms (who it points at, who
it speaks for, who it names) is its **shape**, so reasoning keys off a few reading shapes
rather than particular gifts. Every role and secret has an icon
(`assets/ui/roles/<id>.png`). The script window opens when a case begins.

### Scripts

- A **script** (`sim/script_def.gd`) lists the roles that may be in play: town gifts,
  secrets, minions and up to 4 demons. It is public. Evil never bluffs or names an
  off-script role.
- **The Usual Sinners** is the default script: 15 starter gifts, four Burdens,
  the ready Minions (Changeling, Poisoner, Revenant and Scion), and the walking Demon. The
  **script editor** (`ui/script_editor.gd`) adds and removes roles, forces roles in play
  (for debugging and custom games), filters by tag, fills to size and saves to
  `user://scripts/*.json`. **Dynamic scripts** (`ScriptBuilder.dynamic`, the New Case
  screen's dynamic mode, and every balance sweep) are built at random from the ready
  roster plus any opted-in experimental roles, seeded by the case seed and script options. They deal one demon type; a script with several kinds has
  to be built in the editor.
- **Lesser Evils** (`ScriptDef.starter_script`; Michael, Dec 26) is for a player's first cases after the tutorial, with seven people only: ten town roles
  (Archivist, Clerk, Gravedigger, Lamplighter, Magistrate, Night Watch, Rumormonger, Seer, Surveyor, Warden), the Poisoner and Revenant, the Marked and Ill-Omened burdens, and the
  ordinary Demon. A script can name the town sizes it's for (`town_sizes`), and it can't be dealt at another.
- **Experimental roles** (Michael, Dec 26): the Confessor, Augur and Gainsayer, and the Coroner (replacing the Executor); the Maniac; the Breathstealer, Vindictus and Hexer. The
  Usual Sinners has none of them. A Dynamic script has them only where "Allow Experimental?" is ticked, for the Townsfolk, the Minions or the Demons
  (`ScriptBuilder.dynamic`'s `experimental`). A tick lets them be drawn at the same odds as anyone else; it doesn't promise one. With Demons ticked, the script lists one of the
  four kinds, drawn evenly. The script keeps its ticks, because a case number builds the same script only with the same ones.
  - With no ticks, the Seer is on every Dynamic script. It's the one ready gift that points at the Demon, and every script gets one.
- **Constraints are generally soft:** the editor and New Case screen warn when a script doesn't cover
  the suggested tags (first-night info, ongoing info, evil ID, demon ID, role ID,
  protection, night walkers). An undealable script is blocked, as are explicitly incompatible experimental combinations: the Maniac cannot share a script with the Scion. It can share a script with any of the four Demon types, including scripts with several of them (#1483, #1492); only one Demon is dealt.
- **The deal** keeps a little protection: at least two start-knowledge gifts (Archivist,
  Clerk, Surveyor, Rumormonger) and at least one identifier (Seer, Dowser, Gravedigger,
  Augur, Registrar). It retries up to 200 draws and is best effort when a script can't
  meet it. The Storyteller deals every case (Michael, Dec 6): it draws a few legal towns,
  bluff pools and seatings and weighs them (`sim/storyteller_deal.gd`,
  `docs/archive/storyteller_gentle_deal_plan.md`; see [The Storyteller](#the-storyteller)).
- One demon per game. A script lists demon types (up to 4): the default **Demon** (walks
  at night to kill), the experimental **Hexer** (`daykiller`, marks by day), the
  experimental **Breathstealer** (a delayed night kill) and the experimental **Vindictus** (kills as the Demon does, and
  hides everyone the night after a Minion hangs). Multi-Demon scripts are Advanced;
  see the meeting rules for the Walker/Hexer declaration.

### The Storyteller

As at a Clocktower table, a Storyteller shapes the case within the rules: it deals the town
(see the deal, above) and, during play, decides the choices the rules leave open. Design:
[docs/design/storyteller.md](docs/design/storyteller.md).

- **Storyteller and judge are separate.** The Storyteller picks among legal outcomes during
  the deal and in play, including answers for broken gifts; the judge knows only the
  resulting receipts and its public rules, not the hidden lean, ranking or truth. A broken
  reading isn't simply inverted (playtest 90028 showed a player inverting them): under a
  neutral lean it's plausible about half the time.
- **The Storyteller during play** (Phase 2, `sim/storyteller.gd`; design in
  `docs/design/storyteller.md`). Once at the start of each night it reads the town (the living
  good NPCs' suspicion; the player's cases count only through it, Michael, Dec 6) and settles a
  lean: evil when two of the town's top three suspects are evil or the Demon leads (a hanged evil
  counts as one of the three), good when no evil is in the top half, otherwise neutral. Night 0
  leans evil; nights 1 and 2 read the town; from night 3 it's neutral. While leaning, only a
  share of choices go the lean's way (`Tuning.Storyteller.LEAN_SHARE`; setup choices use
  `SETUP_LEAN_SHARE`, the same since Michael's Dec 7 call). It draws from its own random stream, so the rest of the
  case doesn't shift, and keeps each leaned choice and each reading gone wrong for the reveal
  (the drama tracker). The judge knows nothing of it. Roles join in small batches; until a role
  asks the Storyteller, its choices use their fallback draw. See `sim/roles/` for the active choice rules.
  - **Rates:** a yes-or-no choice with a judge rate is set by the lean directly. A Marked soul
    registers at the judge's 65% under neutral, 80% leaning evil and 50% leaning good (Michael,
    Dec 6).
  - **Mistaken readings** (poison, Delusion) are evil's ability, so they never lean good and never
    simply work. Leaning evil, they feed evil's world. Under neutral they are plausible about half
    the time and otherwise wrong but not wildly so. A broken yes-or-no is wrong three times in four.
  - **Batch 1 (Dec 6):** the Seer (Red Herring, Marked, a broken answer), the Gravedigger, the
    Clerk and the Archivist, and the Coroner's Marked check.
  - **Batch 2 (Dec 7):** the Augur mirrors the Seer. It now learns at the start of the night,
    after that night's lean is read, and a broken Augur is wrong three times in four
    (`AUGUR_BROKEN_WRONG`). Leaning evil, a level the Demon made reads Cold and a Marked soul's
    Hot stands. Otherwise the wrong level is a Hot on the crowd when there is one, half the time
    under neutral. A Marked soul at its place reads Hot at the lean's Marked rate. The Archivist
    names the Revenant a quarter as often as any other Minion (`ARCHIVIST_REVENANT_WEIGHT`).
    A broken Archivist's pair holds someone evil one time in three unless the choice leans evil: the Demon, or a Minion other than
    the one named (`ARCHIVIST_BROKEN_EVIL`; Michael, Dec 27).
  - **Batch 3 (Michael, Dec 6–7): the Marked and counting gifts.** For the Dowser, Surveyor,
    Magistrate, Monitor and Registrar, a Marked soul reads as evil (to the Dowser, as a Minion) at the lean's Marked rate. A
    broken yes-or-no (Dowser, Surveyor, Magistrate, Registrar) is wrong three times in four, as the
    Seer's is. Leaning evil, each broken gift gives Michael's answer:
    - **Surveyor:** an all-good block, read as not sharing an alignment. On any other block it's
      wrong three times in four, as under neutral (Michael, Dec 22).
    - **Magistrate:** a trusted good soul and an evil one "share an alignment"; a trusted good
      soul nominating another good soul, or a highly suspected good soul nominating a trusted
      one or an evil one, "do not".
    - **Registrar:** incriminate a good claimant whenever a reading can (Michael, Dec 7). A good
      soul's claim on the register reads "no"; a claim not on it reads "yes" (a listed role, not
      the one claimed); a good soul with no claim reads "yes" when a Minion is listed. An evil
      soul whose bluff is on it reads "yes". Anyone else reads "no".
    - **Monitor:** a broken report backs an evil walking bluff, names an absent Minion that fits the night,
      or contradicts a good walker ("nobody" when they passed, their gift when they did not); the evil lean
      chooses a suspect. It never names Monitor or the actual role of a passer. A working gift favours
      normally homebound roles among the chosen side; the deal disfavors a walking Demon on its block (#1668).
  - **Batch 4 (Michael, Dec 7): the night watchers.** A broken reading is never the truth, except the Night Watch's.
    Leaning evil, each broken gift gives Michael's reading; otherwise that reading about half
    the time and a wrong one at random the rest:
    - **Night Watch** (Michael, Dec 24 and 28): wrong three times in four, and an ordinary true answer the rest. When it's
      wrong: on the kill block, the Demon wasn't there or evil's Demon frame was; elsewhere, the Demon was
      there while it hunted another block, or else evil's Minion frame was out walking. Away from the evil-helping lean,
      a wrong report now favours denying a real good walk, especially a suspected innocent, falling back to the frame if no such walker fits (#1678).
    - **Lamplighter:** with two or more walking bluffs, a count backing every walking claim.
      With one walking bluff and two or more good walking claims, one under, so a claimant's
      outing doesn't add up.
    - **Medium:** an evil-style invented message, or a false sighting of a good person who was home,
      prioritizing suspects without a claimed walking gift and never a proven good person (#1682).
    - **Sexton, Warden, Veteran:** no lean. The bell or the guard just fails, the Warden still
      knows whose door it kept, and a Veteran whose gift has failed dies of its first attack.
      Each is kept for the reveal.
  - **Batch 5 (Michael, Dec 7): the rest of the gifts and the Burdens.** Leaning evil; the good
    lean stays neutral for now.
    - **Chronicler (broken):** three good souls who held no Burden, the town's most suspected
      first. A trusted Demon, or an evil soul bluffing a Burden, takes a seat.
    - **Confessor (broken):** inverted. An evil soul is remembered as good; a good one leaves no
      memory.
    - **Psychologist (broken):** two true statements, the weightiest: gift readings over
      sightings over alibis, and words that point at evil first.
    - **Coroner (broken):** three times in four its list has a real role swapped for a false one, and about half of those times the
      side is wrong too. Leaning evil, it tells a lie that helps evil whenever there is one. One the Demon killed never reads as evil.
    - **Revenant's curse:** the yes-voter the Demon would most like gone (its hunting
      priorities), unless the town strongly distrusts them.
    - **Burdens, where dealt:** Unrequited on a crowded block, with an evil beloved;
      Ill-Omened on a night walker first, then a gift with no readings; Delusional on any gift
      whose readings matter (ongoing, first-night, the Martyr or the Warden), never the
      Veteran. Setup choices, at the setup share.
    - **Marked:** the Confessor's and the Martyr's checks join the per-lean rates.

    Leaning evil, a healthy Monitor reads a good passer rather than an evil one. The Registrar's
    slate doesn't lean. "Trusted" is the town's less suspected half and "highly suspected" its
    top three, by the same ranking as the nightly read.
  - **The player's setting** (Michael, Dec 6; renamed Dec 7), chosen before the case on the
    options screen and fixed for it:
    - **Friendly:** a full good lean all case. The Seer's Red Herring is a weighted draw,
      favoring first-night and soft information gifts, not automatically the Martyr; the
      strongest information gifts are disfavored (#1279).
    - **Balanced:** the nightly read; the default.
    - **Spiteful:** a full evil lean all case.

    **Impartial** (no Storyteller, the old random draws) is internal, for tests, tutorials and
    sweeps; the player doesn't see it. Settings saved before the rename still load
    (`Storyteller.LEGACY_SETTINGS`), and an old "neutral" loads as Balanced.
- **Open:** a solvability check, using the same world enumeration, and Medium visits the
  Storyteller directs ("I was called to Howell's home") (BACKLOG, "Storyteller/director and
  solvability check"). **[open]** The Storyteller today
  doesn't guarantee a unique or solvable case.

### Good gifts (23, including four experimental)

| Gift | Ability |
|---|---|
| Archivist | Starts knowing that one of two people is a particular minion. See [role notes](docs/roles/archivist.md). |
| Augur (experimental) | At the start of each night from day 1, learns how close it came to evil in the first free part of that day it spent out in town, even the evening, at the place it spent it. Hot: the Demon was in the building (the Demon learns of it too). Warm: the Demon was elsewhere on the block, or a Minion was in the building. Cold: neither. One hanged or turned that evening learns nothing. A Marked soul can register as the Demon. The reading names nobody. See [role notes](docs/roles/augur.md). |
| Chronicler | On night 2, learns three other people (living or dead): at case start, one was an ordinary townsperson, one carried a secret, one was a Minion. Never holds a solo secret. See [role notes](docs/roles/chronicler.md). |
| Clerk | Starts knowing that one of two people holds a particular gift. See [role notes](docs/roles/clerk.md). |
| Confessor (experimental) | Each night from night 1, summons one living person to their workplace or one of their two haunts, and learns whether their spirit is good. The person summoned walks there in a trance and believes they stayed home. An evil soul, or a Marked one that registers, leaves no memory of who came, only of where. Is out at night. See [role notes](docs/roles/confessor.md). |
| Dowser | The first time each day they're out in public on a block with two or more others also in public, learns whether at least one of those is a Minion. The Demon and turned townsfolk don't count; a Scion counts only before rising. Marked can register. A day reading, shared with its time. See [role notes](docs/roles/dowser.md). |
| Coroner (experimental) | Once a game, just before a meeting, secretly chooses someone. The morning after they die, learns their alignment and every role whose working ability chose them, including failed attacks. Marked can register as evil; poison or Delusion can corrupt the list. May confide the choice while the person lives. See [role notes](docs/roles/coroner.md). |
| Gainsayer (experimental) | Starts knowing one Minion and one Burden that were not dealt, and one other person who was not the Demon at case start (they may still be a Minion). May hold back the Burden fact until later. See [role notes](docs/roles/gainsayer.md). |
| Gravedigger | Each night after an execution (a Martyr's hanging counts), learns the hanged person's true role. A false Demon result for a Marked or misread soul is possible only with a Scion on the script and at least five alive before that hanging; otherwise a false evil role is a Minion. See [role notes](docs/roles/gravedigger.md). |
| Lamplighter | Each night walks the lamp route through every block (so is out, and can be seen) and learns how many others were out. See [role notes](docs/roles/lamplighter.md). |
| Magistrate | Each night from night 1, learns whether the first townsperson (other than the player or the Magistrate) to nominate that day shared an alignment with their nominee. No nomination, no reading. See [role notes](docs/roles/magistrate.md). |
| Martyr | Once per case, when a hanging is decided, may declare and offer to hang in the condemned's place. If the condemned is good and the gift is whole, the Martyr hangs instead and both are proven good to everyone. Otherwise the condemned hangs. A Martyr cannot offer for someone it voted to hang or nominated. See [role notes](docs/roles/martyr.md). |
| Medium | Each night after the first Demon kill, visits a victim's hearth chosen by the Storyteller and learns something the dead knew but never said publicly, or their hidden gift or a Burden they knew they held if nothing more useful remains. See [role notes](docs/roles/medium.md). |
| Monitor | Each night after the first, learns the role of one person who walked abroad on their home block, or that no one walked by their house. Never receives window night sightings. See [role notes](docs/roles/monitor.md). |
| Night Watch | Each night walks to a block and learns one person who was out there, or one who wasn't. Is out on that block. It tells nothing about anyone else; not seeing someone doesn't prove they stayed home. With nobody out it names someone who wasn't there, never that the block was empty. A Changeling wearing the watcher's face can be the night's report instead. See [role notes](docs/roles/nightwatch.md). |
| Psychologist | Each night after the first, if it heard at least two eligible statements directly that day (gift readings, night sightings or home alibis), learns either two of those statements, at least one false, or that none it heard were false. Fewer than two gives no reading, even for a broken gift or bluff. See [role notes](docs/roles/psychologist.md). |
| Registrar | Starts knowing three roles on the script (at most one Minion, never the Demon), at least one of them in play. Each night from night 1, checks one person and learns whether they hold one of those roles. Marked may register as yes if a Minion is listed. A listed Scion still returns yes after rising. See [role notes](docs/roles/registrar.md). |
| Rumormonger | Starts knowing that one of two people carries a particular Burden. See [role notes](docs/roles/rumormonger.md). |
| Seer | Each night picks two people and learns if either is the Demon. One good soul falsely registers as the Demon (the Red Herring), and a Marked soul may. See [role notes](docs/roles/seer.md). |
| Sexton | Once per case, from night 1, may toll the church bell at the start of night and walk through every block. For that night and the next day the bell suppresses Minion abilities, including poison, a Changeling's disguise, a Maniac's hunt, and the Revenant's and Scion's abilities. The toll is not public. A poisoned Sexton walks and tolls for nothing. See [role notes](docs/roles/sexton.md). |
| Surveyor | Starts knowing whether all the residents of one random block (not their own, with at least two residents) share the same alignment. A Marked resident can register as evil, at the Storyteller's rate (80% leaning evil, 50% leaning good). See [role notes](docs/roles/surveyor.md). |
| Veteran | The first attack fails; they learn the block the attacker came from, its home (Michael, Dec 8). A second attack kills. See [role notes](docs/roles/veteran.md). |
| Warden | Each night from the first kill night (not night 0), guards one other person's door against the Demon. Stands at the door, so can be seen. After a quiet night may believe they made a save. See [role notes](docs/roles/warden.md). |

Players may ask a gift-holder who has told them their gift to use it a particular way
tonight (a Seer to look at someone, a Warden to guard, a Night Watch to watch a block, a
Registrar to check someone). They agree, refuse or counter-propose by trust and their own
plans; evil bluffers answer the same way and fake the result.

**Warden saves.** After a quiet night (Demon alive) on which a good Warden guarded
someone, the Warden believes they made the save with confidence 1 / (1 + living public
Veteran claims other than themselves). At 0.5 or more they believe it: their trust in the
protectee rises, and if they trust the protectee enough they tell them. Coming out before the
town, a Warden tells of the saves so far, and once out tells each new one at the next meeting. An evil
Warden bluff tells its made-up ones the same way (Michael, Dec 22). Whose: a teammate the town
suspects 1 time in 4, otherwise the good person the town has talked against least, and never one of
evil's frames (Michael, Dec 31). Choosing a door, a real Warden leans to information gifts with
readings still to come, told to the town or to it in private (Michael, Dec 31).

**When its watch fails** and the person it guarded is killed, a Warden keeps quiet at first. From the day
after next it may own up to one person it trusts, and before the town it does so once nominated or
pressed hard (Michael, Dec 31). It knows they died, never why. An evil Warden bluff says the victim was
its charge 1 time in 30, where the door fits (Michael, Jan 1).

What a listener makes of a claimed save (Michael, Dec 22; it was a flat 70%) depends on what else
could explain the quiet night:
- **A Veteran.** A living Veteran claimant, good or evil, explains it as well as the guard does. With
  no claimant, the chance that an unclaimed one is in town counts instead, and fades as the living
  claim other gifts (the Confessor's summons' rule).
- **The Demon never came.** On a script with a Hexer, whose hex can find nobody, the chance the Demon
  is one counts too.
- **The player's ward.** If it stopped the Demon that night, everyone hears at the next meeting and the
  save counts for nothing.
- **A broken Warden** is the listener's usual doubt about a reading, **and a lying one** says nothing
  about anyone.

Whatever is left speaks for the person guarded, never against the Warden. It also makes the Warden
themself likelier to be real, up to 1.5 times (`WARDEN_SAVE_CREDIT`), because evil seldom fakes a
quiet night. That's scaled by how much the save counts, and given once per Warden, from their best
save, so telling of more doesn't pile up. **No extra credit for a quiet first night** (Michael,
Dec 22): evil can't fake one before anyone has died, but noticing that is sharper reasoning than most
people would manage.

Protections rank Player Ward > Warden > Veteran (Michael,
Dec 12): on a night the player's ward stopped the Demon at the door the Warden guarded, the save
is the ward's, and the Warden earns no credit, not even in its own record.
The judge also reads the quiet as the Demon's route: any Warden guard report on a night
the Demon killed nobody, whether or not it claims a save, places the Demon's walk that
night at the guarded door in worlds where the Warden and the guarded person are both
good. It's the same route reasoning as the player's scorched sigil, as far as none of the other
explanations above accounts for the quiet (`LiveActivity._quiet_guards`, `quiet_rivals`), and scaled by the listener's own trust in the reading: its honest doubt of it (a poisoned or
misled night) and any challenge that holds (`CaseEval._route_trusted`; Michael, Nov 18).
A quiet night can also be faked (Michael, Dec 22; smarter evil 3.4; `Evil.fake_quiet_target`).
Behind an evil soul's Warden or Veteran bluff, the ordinary Demon may give up its kill once a game
and walk to a dead soul's home instead, unless it knows who the Augur that read it Hot is (#1607). It can be seen on the way, but leaves no trace. The Warden
bluffer claims the save; the Veteran bluffer claims the attack, from the block where evil's frame
lives. An evil Warden drops a save at a door where it has heard the player's ward stood that night.
On a night a real Warden turned the Demon away, evil's Veteran may claim that attack too, 2 times in 5 and never more
than one attack a game: not if the player's ward did it, nor against a claimed Warden less suspected than it is (Michael, Dec 31).
A sighting near that door then counts towards the Demon, and a sighting elsewhere counts
against. The Test juror names the guard when it moves the subject by a reason's weight.

**Hint families** (Michael, Nov 18): eleven families of about four, with deliberate
overlaps, so future roles have places to fit. A hint names a family, never the gift.
1. Official business: Archivist, Clerk, Chronicler, Registrar.
2. The town's affairs: Magistrate, Surveyor, Rumormonger.
3. Night sight: Seer, Night Watch, Lamplighter, Monitor, Medium.
4. The dead: Gravedigger, Medium, Coroner, Martyr.
5. Shelter: Warden, Veteran, Sexton.
6. Reading people: Dowser, Psychologist, Confessor, Augur, Seer.
7. The gallows: Magistrate, Coroner, Gravedigger, Martyr.
8. True callings: Gravedigger, Monitor, Coroner, Registrar.
9. Searching: Registrar, Seer, Confessor.
10. Light against the dark: Night Watch, Lamplighter, Psychologist, Sexton.
11. Cheating death: Medium, Martyr, Warden.

The first-night gifts are spread so a hint at them isn't a giveaway. A gift in several
families hints from whichever has the most gifts on the case's script, so the hint gives
the most cover. A tie is broken by the seed, and the choice holds for the game, for a true
holder and for evil bluffing the gift alike (`C.hint_package`). When every family a gift
is in has only that gift on the script, the holder gives no hint and keeps the gift hidden
or claims it. A possible tell, for playtests to watch: a player who knows the script could
read which of a gift's families was chosen. Keep the families in mind when adding roles.

Benched: **Hearthwitch** (learns how many living lane-neighbours are evil; kept in code,
`status = "benched"`, off every script).

### Evil

- **Demon:** kills each night from night 1. Rolls a **temperament** per case that only
  touches kill choice: *vengeful* (+1.5 on anyone it trusts below 0.4), *cunning* (+1.5 on
  the scapegoat's block), *hungry* (random 0–2.0 per person per night).
- **Hexer** (experimental; `sim/roles/daykiller.gd`, #111): a Demon that never walks at
  night. Once a day it hexes a public place it stands in (likelier as the day goes on, at
  busy places with threats, less at its own workplace or with you watching and too few
  others about); that night a random good regular of the place (who works or idles there)
  is drawn, ignoring wards, and attacked at home, where wards and the Warden apply as
  usual. In free phases it may seek its preferred target's workplace,
  and on an evening it hasn't hexed it goes out. The kill still leaves a trace. The town
  reads it through day presence (who could have been at the victim's places that day,
  `LiveActivity.hex_kills`).
  - **It tells the Poisoner** (Michael, Dec 24): when they talk, it says where it hexed today, or is about to in the evening, and
    where it means to hex tomorrow. It usually keeps to that plan, not always. The Poisoner would rather not
    poison anyone it thinks frequents the place, since the hex may kill them that night, but a strong target still wins (`Evil.told_of_hex`).
- **Evening meetings** (Michael, Dec 24 and 25; `sim/evil_teamwork.gd`): when the Demon and the Poisoner have something to plan,
  they go to the same public place about half the time and talk. With a Hexer, that's any evening the Poisoner hasn't heard where today's hex
  was laid. With any other Demon, it's any evening someone good claims a gift worth acting on, even if both know of it already. It's an ordinary
  conversation, their one of the day, so the player or anyone else there can see it. A Hexer keeps to the place it chose.
- **Choosing targets together** (Michael, Dec 24 and 25; `EvilTeamwork.agreed`): on a day the Demon and the Poisoner have talked, they agree one
  person to kill and another to poison, by what each would want alone. Breaking a likely Warden counts for more when the one to die claims an
  information gift, and a poison that would do nothing is ruled out. A known Veteran who hasn't been attacked comes first, poisoned and killed the same night, unless
  they're the Demon's frame with more than four alive, or evil knows they've been promised a ward. The Demon still weighs what the kill would prove, avoids anyone it expects to survive, and now and then
  does something unpredictable. If the bell stops a poison the plan rested on, it chooses again. Without a talk each chooses alone.
  There is no agreed plan for a Hexer (its victim is drawn), a night the Maniac hunts, a uniquely identified threatening Augur,
  or fewer than two available good targets (#1476).
- **Breathstealer** (experimental delayed Demon, not a Minion): visits a victim at
  night, starting on night 0. A successful visit silences them the following day and
  kills them the following night. Protection is checked on the visit; the death's trace
  refers back to the walker and the visit night. The earlier daytime-silencing Minion is
  historical (`sim/roles/breathstealer.gd`, `sim/world_night.gd`).
- **Vindictus** (experimental; Michael, Dec 24 and 29): kills as the base Demon does. If a Minion was hanged that day, **it can't be
  seen out that night**: not from a window or in the street, nor by the Night Watch or the player's lookout. Nobody takes it to have
  stayed in either. Everyone else is seen as on any night, Minions and a Changeling's faces included ("let's hide only the demon";
  hiding everyone was too easy to confirm, which proved the hanged person a Minion). The kill, its trace, wards, the Lamplighter's
  count, the Confessor's gift and the Monitor's all work. It's never announced. A Marked soul's hanging can bring it, at the
  Storyteller's usual rate, and evil isn't told when that happens. Evil knows when its own Minion hanged, and then frames nobody by
  a sighting of that night: whoever was seen can't have been the Demon, so it would clear them. A hanged Scion counts unless it had
  become the Demon, hanging the Demon doesn't, and the Sexton's bell doesn't stop it. The lookout and the Night Watch say only what
  they saw, on every script (#1399), so their words never give such a night away
  (`sim/roles/vindictus.gd`, `World.hidden_on`, `World.visible_walkers`, `Evil.knows_dark`).
- **Minions:**

| Minion | Ability |
|---|---|
| Poisoner | Each night poisons one person: their gift fails or lies until the next night. Out at night. The Changeling and, on an experimental script, the Maniac can also be out at night. |
| Changeling | Walks every block wearing an innocent's face. It prefers evil's Demon frame, then its Minion frame or another plausible suspect, and goes past anyone who wouldn't look odd out at night, if it's sharp enough to think of it. Rarely it wears the Demon's own face: for one night in about 1 game in 20 where the Demon claims a gift that walks, or on a Vindictus's dark night when the town suspects the Demon and the Demon has claimed a gift that walks (Michael, Jan 1). Face-based sightings can implicate the innocent; Lookout and Monitor track the real walker. |
| Maniac (the Brute until Dec 24, Michael; experimental: custom or opted-in Dynamic scripts; never on a script with the Scion) | From night 1, while alive and not stopped by the Sexton's bell, hunts and kills in place of the Demon, dropping two traces; the Demon stays home. Registers as a Minion, not the Demon. With the Breathstealer, immediate deaths and deaths after a day of silence distinguish the hunters once the Demon type is known; with the Vindictus, hanging the Maniac hands the hunt to the Demon on the very night the Demon itself is hidden from sight (#1660). With the Hexer, the Maniac walks to the victim's door rather than killing by hex; the Hexer resumes its place-based kills when the Maniac hangs or the bell stops it. Townsfolk weigh the possible hunters and Demon types without knowing which is in play (#1478, #1481, #1483, #1492). |
| Revenant | Hides a totem at a location it visits, on any day that began with no totem in play. Once one is burned, it can't hide another that day (Michael, Jan 1). If hanged with a totem hidden (and not poisoned), a random good yes-voter turns evil; the town is warned. `search` at the totem's location burns it (it's caked with the Revenant's home material, a lead). Found before the hanging: no curse. Found after: the turned soul is good again. Teammates often vote to let a Revenant with a totem hang. A good soul that takes the nominee for the Revenant (a reading naming the Revenant among a group with them) weighs the curse against its case while no totem has been burned that day: only moderately sure, it votes no and says why; very sure, it still votes to hang. The fear lapses at four or fewer alive, or when it takes the nominee for the Demon. A good nominator weighs the same fear, says it would name them but fears they could be the Revenant, and names its next suspect only if they clear its bar (Michael, Dec 15; replaces the Dec 6 absolute veto). |
| Scion | If the demon is executed while five or more are alive, the Scion becomes the demon (no double kill). |

- Evil NPCs know each other and receive bluffs (good roles on the script but not in play,
  at least one more than the evil team's size).
  - **Every set has one role that walks at night and one with ongoing info,** as separate bluffs (Michael, Dec 24;
    `StorytellerDeal._curate_bluffs`, [tailored_bluffs.md](docs/design/tailored_bluffs.md)). A Lamplighter fits both but fills only
    one. The rest are wildcards, with a lean towards a first-night role. When the good people hold every role of one kind, the
    nearest set is dealt. Forced bluffs count towards the two.
  - It's the same on every Storyteller setting.
  - An invented Archivist reading usually names an absent Minion on the script. It can still name the Revenant occasionally even with another Minion dealt, so that answer is not an alignment tell. The ordinary pool otherwise favours non-Revenants; a dead Archivist's invented message also follows the rule except when evil wants its Revenant hanged. Untold readings can be revised if a Gainsayer excluded the named Minion (#1567, #1575).
- A demon kill is **strong but not certain** evidence of goodness: future demons may kill
  their own minion. Rules text must not promise otherwise.
- The demon cannot target the player. **(prototype)**

### Burdens (secret modifiers)

One per normal case, in addition to the holder's gift. The Usual Sinners lists all four
current Burdens (`sim/script_def.gd`, `sim/burdens.gd`):

| Burden | Effect |
|---|---|
| Delusional | Hidden from its holder. Their gift fails or returns misleading information; protection can fail too. |
| Marked | May register as evil or as a particular evil role, depending on the gift. For Storyteller-controlled checks the lean affects whether they register. See the Storyteller section for the distinction between a world-generation decision and what the judge assumes. |
| Unrequited | Starts strongly trusting an unaware beloved. Visits their home (or their grave) at night unless already out on other business; a same-block visit still counts as being out. The holder can privately admit the visit; evil can bluff it. An Archivist or Seer carrying this Burden excludes their beloved from the first-night pair, whatever the answer would have been; if an Archivist could not avoid the only Minion, the deal chooses a different beloved (#1559). |
| Ill-Omened | Evil knows the real holder. If the holder restates the Burden at their nomination and is hanged that day, living good townsfolk are poisoned through the following day, until the next night begins. The hanging of a claimant is public; whether the poison landed is not. A bluffer's hanging poisons no one. |

Secret Lovers and Sleepwalker 1.0 are retired, not dealt on current scripts. Their older
behaviour belongs to historical notes, not the live movement or defence rules. **Night
secrets** (a good soul out at night for a private reason no gift or Burden explains: the
flavour secrets, the generic secret errand) are abandoned (Michael, Dec 21: night secrets abandoned for strictly mechanical solutions). On current scripts the
Unrequited is the only Burden that walks; a walking Burden such as Sleepwalker 2.0 is a
mechanic, not a night secret.

### The turned (Revenant's curse)

They keep their gift and keep claiming it; from then on their readings are fabricated the
way evil bluffs are. They know the team and the team knows them. When the totem burns
they're good again, remember nothing of who else was evil, and disown what they said while
turned. Other NPCs still hold what they heard; nobody knows who was turned. A freed soul's
standing is restored. While turned, their cover mind still knows any Burden they
knew before the curse; it doesn't start reasoning as if they had no Burden.

### How the town reads the special events

All of these are facts in the shared judge, weighed per world: a Demon victim is good in
95% of worlds; a public curse proves the executed Revenant evil and makes good yes-voters a
little suspect; a Martyr's sacrifice proves both good; a silenced person was someone evil
wanted quiet; a quiet night supports a Warden or Veteran claim; a Veteran's "came from
X" bears on X's residents; a Medium's report is a relay of the dead source's original
evidence (below).

### Mediums: one menu for real and fake

For a Medium passing on something the dead saw or read, the shared judge treats it as a relay of the dead person's original
evidence: dated to the original night and source, never an independent second origin. Its
reliability depends on doubt about both the Medium and the dead source. In play a held
relay doesn't prove its relayer a good Medium: a world with the relayer evil stays
possible, and the relay is then their bluff (#140), so it says nothing about the town there
(Michael, Dec 28). Passing on the dead's word also declares the Medium's gift to the listener if they haven't heard its claim; an explicit claim already heard remains the movement context (#1767).

**What the dead were** is different: a hidden gift or a Burden they knew they held (including whom an Unrequited loved) is the Medium's own reading, from a good victim's hearth, not the dead's testimony. The judge can weigh it as a Gravedigger's role reading or a one-person Burden reading, subject to doubt about the Medium. A sound one constrains the dead's role or Burden and competing claims; it is a usable Workshop card and appears on profiles (#1737).

**Real Medium** (`World._medium_item`): the Storyteller picks whose hearth, and which thing the dead knew and
never told the town (including a matching reading already relayed to it; a different invented version does not count as the original, #1826; Michael, Dec 29): the most useful one left, or leaning evil something true that misleads.
It can be a reading from any information gift, a night sighting, a door they guarded as the Warden, or a distrust
(real for good dead above 0.35; the scapegoat for evil dead, a lie). With none of those left, their real gift or a Burden
they never told (Michael, Dec 30), then that they were home on their last night, if they were; then "nothing they hadn't already told us". The order is in
[the role](docs/roles/medium.md#making-the-reading). If poisoned or Delusional, it hears a false message.

**Fake Medium** (`Evil._fake_medium_item`) draws from the same kinds of answer: 15%
something empty (`C.MEDIUM_USELESS_CHANCE`), then a weighted pick: an unshared reading in
the dead's **publicly claimed** gift for their last night (weight 3; e.g. a dead Seer's
"yes" on the scapegoat or carried on from an earlier yes, or clearing a publicly named
demon); a sighting of the scapegoat near the death (1.5); "nothing new" (0.8); the dead's
public stance (0.8); a hidden gift or Burden (0.8); "home" (0.4). Evil can tell the truth of a known hidden gift or Burden, use a frame's claim to cast doubt on it, or offer a plausible unclaimed one. It keeps its dead people's stories consistent with teammates' bluffs and earlier invented readings, never assigns the same gift to two of the dead or exceeds the case's Burden count, and cannot name Delusional this way (#1737). After the first frame, framing paths are offered only
about half the time. Both name the hearth ("Communing with the dead at Desmond's hearth").

**A made-up message is one the dead could have learned while they lived** (Michael, Dec 27; playtest 54667), from an
evil Medium, a broken one, or evil inventing a reading for the dead. The gift works at that time, the dead lived to
read it, and any hanging or death it names had happened by then (`Evil.could_have_learned`). A gift that reads a place
or a crowd (Dowser, Augur) uses where everyone saw the dead that day, and frames someone only if they were
there. A Coroner keeps to the one they said they chose. A made-up sighting is on the street the dead were on that night:
where they really were for a broken Medium, where the town knows they were for evil. A broken Medium's message is always
false. When no false reading is possible, the Medium gives one of its other messages.

### Roster directions

- **Roster expansion** **[open]**: On Deck gifts (Tracker, Clairvoyant, Beckon,
  Tallyman, Bellringer…); minions (Framer/Forger with evidence planting, Blackmailer, a
  two-curse Minion, Informant); Debtor secret. Each needs a hint package and solver support
  before it goes live. Lantern's Clocktower shortlist (ideas only):
  `docs/archive/project-docs/role-shortlist-2026-11-11.md`.
- **Script follow-ups** **[decided]**: the off-script tell (a claim to an off-script role
  is a lie, in NPC reasoning and the solver); builder rules ("jinxes"); remembering the
  script restrictions. New Case already remembers the last script choice.
- **More relationship-driven roles and modifiers** beyond the built Unrequited.
  **[open]**
- **Revenant seeks execution** (draws suspicion on purpose), and **NPCs search for
  totems**. Evil already uses the Revenant as its Minion frame (#1107); the rest is in
  BACKLOG_EXPLORATION.md (Michael, Dec 21). **[tentative]**

- **Demon types** with bestiary entries; exorcism / true-name alternate win. **[open]**

---

## The player: the Demonologist

### Day

After choosing a location the player sees who is there and nearby, and gets **one free
move within the same block** before acting (a backup when nobody useful is home, not a
scouting tool). Then one action:

- **Talk** to someone present (see Talking). Leaving before asking anything costs no time
  (except an approach you accepted).
- **Search** the location: crime scenes give traces; searching can also uncover a totem
  or a place's regulars. A searched crime scene stays searched; trying again is refused without spending the phase (#1711).
- **Gossip** (the tavern, Evening only): the evening's NPC conversations finish, then you
  overhear 3–5 anonymised items from the day's shares (yesterday's too, at 0.6× weight), backfilled with unlearned haunts and
  public bonds. These become **rumour** cards: dotted on the
  timeline, not pressable and not usable in the Workshop.
- **Town Hall records** (Morning or Afternoon, 3 times a case): the ledgers name two gifts,
  exactly one of which is in play ("either the Seer or the Augur is in town, not both").
  A concrete card the Workshop can use. One the player presents in a case is read beside every claim the listener holds; by themselves, people read one only beside claims of its two gifts (Michael, Dec 28).
- **Wait.**

**Approaches:** at the start of some phases an NPC asks to talk (news, a frame or probe,
a busybody's gossip, or a fearful NPC asking for your protection in exchange for their
gift). Accepting costs the phase; declining is free. The approach waits for your answer:
no other action is taken until you accept or decline. It plays in the conversation view
(#162): first a passage with no portrait covers the phase change ("You part ways with
Edda as the afternoon sun reaches its zenith. As you cross past the mill, Desmond waves you
down."; in the morning only the second sentence), held on Continue; then the approacher
speaks, with your choices under them. Someone you just talked with doesn't approach you in
the next phase. Someone who came to tell you news,
a frame or their gift shares every sighting they remember in that conversation.

### Night

- **Lookout** (unlimited): choose a block and see which residents leave home. It
  doesn't deter the Demon. Keeping an NPC's requested Lookout earns rapport with the
  asker; it is not the same as protecting someone with a Ward.
- **Ward** (toolbox, below) or **sleep**.

### Toolbox

Two tool slots, each usable once per case. Tools resemble town gifts and become unlockable
through progression.
- **Ward:** at night, shield one person from an attack. A blocked attack leaves a chalk
  sigil on the door, so the Demon isn't made cautious by it. The sigil establishes a
  warded attack, not that the Demon itself walked there or that nobody else died (#1239).
- **Clemency:** used when a nomination is made; that nomination is cancelled (its slots
  stay spent). The spared person's trust rises; others react by how they regard the
  spared. The demon may deliberately leave a spared person alive to be suspected.
- Future candidates **[open]**: Autopsy (a dead person's gift), Séance (question the dead;
  evil dead may lie), Scry (is X the demon? once, foolable at higher difficulty), Binding
  circle (sets up exorcism). Info tools narrow, never settle. Evil should react to the
  loadout; high difficulty may let the Poisoner affect the player's tools.

### Talking

**The town asks back (#1068).** Starting on day 2, an eligible NPC may ask one
question when a private conversation opens or after one of your first two questions.
You can answer or decline for free. They can ask whom you suspect or trust, whether
you believe a gift claim (including competing claims), how you would vote, or what
your Lookout saw. A yes to the vote question is a promise if the nomination comes
up; showing a Lookout card presents that evidence without spending a question.
In answer to "Did you see anyone?", they comment on a living person the Lookout saw leave, prioritizing a clash with a public gift claim, then an unclaimed person, then a compatible outing, and suspicion within each group. Known Unrequited outings and night-specific gift limits count; people not seen leaving are not treated as clears. This is a reply to the sighting, not a case (#1778). If multiple living people seen all claim a gift that explains the outing, a single answer covers them. If nobody was seen, the reply checks residents' known night duties, naming a clash if a living claimant should have walked, a fit if the claims are compatible, or stays noncommittal if unclear (#1798, #1805). Good and evil both ask; being asked is not an alignment tell. The guided tutorial
uses its scripted conversations instead. A request to keep Lookout and a question
share the one unsolicited ask per conversation; terms on a disclosure you requested
(such as keeping it quiet or warding a door) don't use that slot.

**Taking stock in private (#1072).** Ask for an opinion of someone the town executed
to hear how that villager reads the hanging and how many evil they think the town has
hanged. This doesn't apply to the Demon's victims. NPCs can also ask whether you
think an unproved execution was right, and from the second hanging they can ask for
your count. These are opinions, not role reveals; even a hanged Demon is discussed
as “one of them.” An evil soul keeps to the first verdict it gives aloud, unless the town's
view of the hanged has since crossed to the other side (Michael, Dec 21).

**Your answers can travel (#1076–1077).** Recent suspicions, clears and verdicts on
hangings can be passed on or cited at the meeting. NPCs can call you out for reversing
a stance or trying to hang someone you told them was good. Naming someone can also
draw out a sighting, reading or piece of hearsay the asker already holds. See
[NPC questions](docs/design/npc_questions.md).

A conversation opens with a voiced greeting in the daytime conversation view (portraits
with expressions; the greeting changes after a murder, an execution, a friend's death,
friction or protection). It has **3 questions**. The menu:
- **Ask about <name>'s gift…**: their gift, or "are you the X?". A right first guess makes
  them own up a little more readily; a wrong guess costs trust (0.02 × wrong guesses so
  far) and gets the same non-answer an unwilling holder gives, so a guess never eliminates
  anyone.
- **Ask them to use their gift** (once they've told you it): look at, guard, watch or
  check someone tonight.
- **Offer…**: your ward on their door, or a Lookout on someone they suspect,
  tonight. Free (no question). Offered a Lookout, they name a suspect or decline; a less
  confident NPC needs a stronger suspicion. You then agree or not. Trust +0.03 on the
  promise, +0.06 when kept, −0.15 when broken (−0.08 for a Lookout they asked for or named,
  since nobody's safety was at stake); settled when you choose your night work. An evil NPC
  passes your promise to its team. **[watch]** on the numbers.
- **Asked for a Lookout** (Michael, Nov 29; `sim/vigil_suspect.gd`): as a conversation opens,
  an NPC who trusts you and suspects someone may ask you to watch them, on about a quarter
  of days. Evil asks at the same rate, but only about a safe target: never a teammate, never
  a block a walking teammate lives on; the scapegoat first. A scripted case can fix who asks
  about whom on a given day (the tutorial).
- **Ask where they were and who they saw…**: earlier today (not the phase you're in;
  first thing in the morning, that means yesterday), last night, yesterday evening /
  afternoon / morning. Daytime answers start with where they were and are truthful
  (daytime whereabouts are open to anyone's eyes). People you can already see are left
  out. Night answers go through the night account (Lying, below).
- **Ask about others…**: "Opinion on…" a person (may add one of their haunts and recent
  sightings of them, and second-hand gift talk they've heard), or "Heard of a…" gift (who
  claims it, publicly or in private if they'll pass it on; small chance the holder owns
  up). One question reveals at most one relationship; asking again can turn up another.
  Asking about the same person again costs a question when it turns up something more; with
  nothing new, it uses the conversation's one free repeat (Michael, Dec 27).
- **Ask why they suspect X**, after they hinted at the meeting (see Citing reasons).
- **Present a card** (below). A card already shown costs no question, once per
  conversation. The UI offers relevant cards and no longer asks for a for/against choice; a rival claim is relevant, and a card shown in response to a question is treated as an answer (#1699, #1708).
- **Apologise** for a grievance they hold.
- **Leave.**

**Presenting** is the one verb for using the board on someone. The game reads the
direction from the card's structure (does it implicate or clear, and whom) and who it's
about:
- a card or case about the listener **presses** them: pressure rises with the card's
  weight in their own view; a night card makes them account for that night; a card about
  their gift re-runs the disclosure decision (a true Clerk naming opens them up); a rival's
  claim of their gift makes them restate it and turn on the rival. Nerves show with
  probability ~ (hiding ? 0.6 : 0.2) × (1 − Composure) × strength: a hint, not a tell.
  Costs trust unless the card names them favourably.
- a filed case about someone else **argues** it; a plain card about someone else makes a
  case for or against them; multi-person cards apply to the group, split.
- A card with no direction falls flat ("I'm not sure what you're trying to prove"), costs
  no question and is logged.

The meeting's `present` is the same act in public. There, and on a nomination, eligible card answers can strengthen or weaken a single-person accusation or defence (Michael, Dec 25–26; [card choices](docs/design/card_choices.md)). A right answer earns more when less obvious; a wrong one costs more when it was plausible. Blank is neutral, and picks that don't support the premise or can't be judged don't count. The added persuasion lands after everyone's replies, not as evidence; the grade and feedback never show correctness. A wrong answer can undo at most the ground its own case won with that listener, including earlier private showings. Repeated picks count once, and separate cases retain their non-repeated picks; revisions replace the old version. The reveal only credits a vote if the same ballot would have differed without the picks (#1477, #1479, #1496, #1500).

---

## Cards and the case board

### Cards

- Everything learned becomes a numbered card with an **evidence class**:
  - **Speech:** claims, opinions, hearsay, refusals, accusations, alibis.
  - **Circumstantial:** reported sightings, traces, readings reported by others.
  - **Concrete:** player-witnessed events, owner-identifying items, Town Hall records.
- **Terms.** A **claim** is any stated piece of information from an NPC: a **role claim**
  (what someone says their gift is), a **reading** (a gift's result; poison can break it),
  a **report** (a sighting, an alibi, an opinion; poison doesn't touch it). **Evidence**
  is what the player saw or found. A **case** is an argument the player files in the
  Workshop and presents.
- Every card carries **when it happened** (canonical; all views place cards here) and
  **when you learned it** (every disclosure: who told you, public or private).
- **One fact, one card:** the same fact reaching you again (privately, relayed, at a
  meeting) is another disclosure on the same card. The same fact from two witnesses is two
  cards that know about each other (`corroborated_by`, "(also seen by Desmond)").
- **Withholding** is a card too ("X claims the Archivist but won't share what it has shown
  them"), weak speech.
- Hidden cards fade (42% opacity) when shown. Filed cases can be hidden, never deleted: other people can still be passing on their evidence (#1762).

### The case board

- **Views** (exclusive, each with its own filters): **Places & sightings** (rows by place
  or person) and **Statements** (rows by the person a card is about; claims, readings,
  opinions, accusations, Town Hall records, nominations, votes, executions, deaths, quiet
  nights, curses, silences). Process was its own view until Michael merged it into Statements
  (Dec 26). A card may show in two views (a Night Watch report is a statement and a set of
  "ability" markers); it counts once in a case.
- **The Meeting column** (Michael, Dec 26) sits between Evening and Night in Statements and
  holds what was said and done before the town. It's a place on the board only: the day has
  no such phase. Night deaths, quiet nights and a possible omen are in the Night column. The
  town's row comes first, and a night an omen may have spoiled is marked on its heading and on
  its readings ("may be poisoned").
- **A nomination folds up** (Michael, Dec 26). Its card, on the nominee's row alone, holds what
  was filed while it was before the town, the last words and the hanging included. It's closed
  to begin with, and opens by hand, for a search or filter that finds something in it, or when
  a card inside is picked elsewhere. A card inside that's also about someone else leaves a slip
  on their row.
- **One card per nomination** (Michael, Dec 7). It gives who nominated whom, those for and
  those against by name, and the player's own vote. It's about the nominee, the nominator
  and every voter, so a filter by person finds a no vote too. It says how the vote went, and,
  once the meeting closes, how the nomination ended: hanged, failed, or spared (by Clemency
  or a Martyr). The judge weighs a yes against someone the listener trusts, and a no for
  someone they suspect, only when the player presents the card.
- Drawn board with pan, zoom, three levels of detail, paper cards with role icons and the
  speaker's colour; solid/hollow/dotted/ability-ring dots in Places; red strings on hover
  or selection (to speakers, relayers, other appearances, a case's supports); day
  navigation (a day includes the night before); Fit day (rows sized to the days in view) / Fit
  selection / Whole case.
- **Filters** are removable chips with Clear all and a status line ("Showing 4 of 31 ·
  Statements · Filters: About: Agnes"); text filters combine with `+` and exclude with
  `-`. Shared between the grid and the Card List.
- **Overlays** (minimized by default, movable, resizable, from a bottom-left dock): Card
  List, Profile, Notes, Roles. A shared right-click menu on any card offers Add to Case
  Workshop and Hide/Unhide. A filed case can't be deleted (Michael, Dec 31).
- **The Case Workshop** (`ui/workshop_drawer.gd`, `ui/live_case_workshop.gd`) is a sheet
  over the board's right edge: a handle by default, free drag with snaps at half and full
  width. Double-click, drag or right-click adds a card; dragging it back out (or
  right-click) removes it, with one step of undo. Double-clicking a card on the sheet opens the tool
  it was made in, or starts a link; its other actions are on its right-click menu, and a "?" lists the
  shortcuts (Michael, Dec 23). Each case has its own tab, with exactly one premise (`ui/workshop_tabs.gd`;
  Michael, Dec 23): "+" starts another, a tab can be duplicated or closed, and Filed cases opens any filed
  case as it was. On the board, a solid dot marks a card in the open tab and a hollow ring one that's only in
  another. Clear Workshop takes everything off the open tab,
  and Undo restores only what that removal took, preserving cards, links, and filings
  made since (#1295). If a cleared case is restored after starting another in its tab, it
  returns in a separate tab (#1383). Add Profile Info and Evidence Tools (Circumstantial
  Evidence, Trace Solver, Whereabouts) sit beside the title, the view buttons along the
  bottom, and each premise files its own case (Michael, Dec 22).
- **Filed cases** are listed in the Card List, and the Workshop's Filed cases menu opens any of them. The fold-up tray
  that held them is gone, and the bar along the bottom is only as tall as its buttons: Card List, Profile, Notes and
  Roles (Michael, Dec 29). They no longer pin to the grid (Seneschal, Dec 30).
- **Near the murder (#1146, #1151):** the board flags night sightings and
  positive Night Watch readings that place someone on a known murder block that night.
  A window account must put them out in the street, not merely leaving home.
  The player's Lookout is not tagged. A planted or relayed sighting can qualify;
  the marker describes what the card says, not whether it's true. It adds no
  evidence or weight to the judge or Workshop.
- Conflicts are never auto-marked (space for an optional hint system later).
- Code: `game/card_model.gd` (times, views, rows, markers), `game/board_model.gd` (layout
  as data), `ui/case_state.gd` (shared view, filters, selection), `ui/board_view.gd`,
  `ui/case_view.gd`; tests in `tools/test_board.gd`.

### UI directions (case board)

- **Card zoom and rich text on cards** **[decided: extension deferred; renderer approach
  open]**: settle card sizing, clipping, badge slots and zoom/detail transitions before
  extending the shared text system to board cards and the Card List. See
  `docs/archive/text_system_handoff.md`.
- **Long dropdowns in columns** (e.g. long "is the <blank>" lists, grouped by category).
  **[tentative]**
- **Claims/reveals timeline** next to the location timeline. **[open]**
- "Stayed home" vs "none of your business" on the boards. **[watch]**
- Free-floating panels. **[open]**

---

## Cases and how the town judges them

Every presented case, every NPC's belief refresh and every reason an NPC gives come from
**one shared model**. The legacy template-and-weights system was retired between Nov 1
and Nov 3 (`docs/archive/legacy_retirement_plan.md`): there are no link templates, no
`link` / `conclude` commands, and no fallback to the old rules.

### Building a case: the Case Workshop

The red-string Workshop opens from the **Case Board** (`ui/live_case_workshop.gd`). Links are dyed string tacked to
the cards on a cork board (Michael, Dec 26; `ui/workshop_string.gd`): gold supports, red contradicts, teal for the
rest, with an arrow for the direction. The string in hand follows the cursor, and a finished link is tacked down.
Right-clicking a string cuts it, and Undo ties it again (Michael, Dec 26).
- **Premise:** a conclusion about a person or a piece of evidence. Supported types
  (`LiveAssessment.CONCLUSIONS`): evil, good, the Demon, not the Demon,
  suspicious, holds a Burden (any burden on the script; it replaced "is Marked" and "carries a hidden
  burden", Michael, Dec 23), Marked and a hidden burden's holder (off the menu; saved cases still evaluate), doesn't hold their claimed gift (off the menu; saved
  cases still evaluate), lied, truthful, misled, unreliable, and "was turned by the curse"
  (Michael, Nov 20: "these reports conflict" was removed, "is a Minion" folded into "is
  evil" and "holds their claimed gift" merged into "is good"; Dec 23: "not the Demon" and
  "has readings that don't fit together" came off the menu, and old cases with them still
  evaluate). "Was turned by the curse" names
  the Revenant's turning itself: the person was good before the curse, evil only
  while it held, and good again after it, so their earlier and later word stands. "Evil
  during the curse" also allows that they were evil all along. It needs a public curse and
  a surviving yes-voter, and it never shows who was turned: it's weighed over the worlds
  like any premise. For someone already hanged, the Demon premise reads "was the Demon when
  hanged", and holds where the Scion rose after (a hanging with five or more alive). It's
  offered only with a Scion on the script, and never in the negative (Michael, Nov 19).
  Protect and spare are
  preferences, spoken as social speech. "Has a secret" and "red herring" can't be
  presented: nothing the town can weigh establishes them.
- **Cards with inline answers** (who in this Seer pair? which blocks?); the Psychologist pair's default is "At least one", since both may be false. Unknown answers
  stay legal. Lamplighter counts use roles that could have walked that night, with known claimants, evil roles, Unrequited and a named or unnamed person called by a Confessor. The picker shows unplaced walkers or when more were chosen than counted; it is the player's hypothesis, not scored evidence (#1574, #1581).
- **Profile Info** node: a person's unlocked profile facets (home, work, haunts, traits,
  bonds), the premises traces are read against.
- **Circumstantial Evidence** hub: soft patterns (nominating or voting to hang someone the
  listener trusts, voting to spare or talking with someone they suspect, a friend who is a
  suspect or a rival the Demon killed, a refusal to answer, a guarded or easily rattled
  manner) that add at most +0.015 per incident and +0.045 per target across all active
  cases. It needs a premise, can't carry a case alone, and is a separate retractable
  contribution. Accusations and opinions aren't evidence and can't be cited. Its panel
  (`ui/circumstantial_panel.gd`; Michael, Dec 22) lists everything one person has done, by whom
  it was toward and by kind, and adds it as one card that weighs what linking the same
  cards by hand would. Accusations are listed there for reference only.
- **Cards outside the case** are dimmed and marked as unused on hover. Existing filed cases keep their grade after the link-rule update (#1765). Augur cards annotate the reading's place with people the player's own sightings put there, including unknowns; this is not a list the Augur learned.
- **Links** between evidence and the premise; contradicting statements merge into a
  contradiction card that offers the challenges. A sighting contradicts a home alibi, and a Gainsayer's
  reading contradicts what it rules out: a Changeling excuse, or a claim to that burden (Michael, Dec 27). The player's Lookout
  contradicts a sighting of someone it didn't see leave home that night. That only says what the player means: both are still weighed as they
  were (Michael, Dec 31). **The direction a string is drawn doesn't matter** (Michael, Dec 31): a card joined to one that's in the case is in the
  case too, a card joined to a challenge is its grounds, and a walker's claim explains the outing. The judge also reads excluded Minions and Burdens beside conflicting gift results, and Registrar checks beside the checked person's claimed gift; both tellers can become more suspected rather than either being automatically wrong (#1553, #1565). A reading linked to its challenge is filed challenged even if its card was not manually switched to that stance (#1538).
- **Challenges** on a card: Mistaken or Lying. A
  gift reading against an alibi offers both explanations ("the alibi is false" / "the report
  is false"). The reading labels (Michael, Nov 18): **Mistaken**, an honest mistake (the old
  "misled" and "failed gift", merged, since the town can rarely prove a Poisoner; it covers any
  unreliable reading: poison, Delusion, a Marked soul, a Red Herring), doubts the reading
  as the player's word at their credibility (the failed-gift strength), counts as saying the
  reader is good, and points a little at the Poisoner candidates only where a Poisoner is
  possible. **Lying** is the player's claim that the teller is evil and the reading false where falsity can be expressed. The reading itself stays at full reliability; the extra small word counts once per teller, not on an accusation of that same teller. Defending a teller can still cost the case. The conditional grade assumes only this case's lie calls are believed, not all previous calls, and isn't a correctness verdict (#1551, #1578). **Delusional** is
  about a person, not a reading: it doubts all their readings and, the secret being
  good-only, clears them. "misled" stays a valid name for Mistaken in saved cases and NPC
  defences (`ReadingChallenges.canonical`); its label and tip are `HONEST_LABEL` and
  `HONEST_TIP` there. Mistaken is allowed only where a cause the script allows could have
  fooled that gift (`honest_allowed`): poison or Delusion any reading but a Veteran's (Dec 29) or a Registrar's first, a Red Herring only
  the Seer's, Marked any of its gifts' readings but one that only speaks for people. With none, the option
  is off. Switching a relayed-reading challenge from the deceased reader to the Medium
  never silently chooses lying; if no applicable challenge remains selected, filing is
  blocked until the player chooses one or removes it (#1256, #1267).
- **"X holds a Burden"** (Michael, Dec 23; `workshop/burden_case.gd`). The case's own evidence carries it: how far
  its new cards move each listener's chance that X is the holder. The player's word adds a small push, about 3% to 5%
  for a listener at the usual credibility, which is all a case with nothing new brings. Only one burden is in play,
  so backing one claimant tells against the others, and against what their burden would excuse.
- **Premise → card links** mean "this card's line runs through that premise", and the
  canvas labels them "given <premise>" (#159, triage 5.1). Only cases from before Workshop tabs have
  them (Michael, Dec 23).
- **File case** turns it into a presentable case.
- **Strength while building:** doesn't support / weakly / moderately / strongly, from the
  Test juror, an average listener (Michael, Nov 19, juror fix (a)). The juror hears the
  case as a townsperson with credibility 0.5 in the player and trust 0.5 in everyone would,
  through the same path a real listener takes (`Connections.judge_for_profile`,
  docs/belief_model.md). Each card is weighed as heard, and the case's own joining counts at
  the filing day's weight. Its strength is how far that listener's chance of the premise
  moves, against a town that hasn't heard the case's cards: an accusation moves it up, a
  clearing premise down. No full-weight figure is kept anywhere. The grade tooltip names the strongest card pulling each way, or a pair whose evidence counts together, with contradictions and what "old news" means. It reads the same average listener and updates after grading; a case that points the other way still says so (#1547, #1562). Assumed cards show their own provenance. A challenge
  is weighed as the listener weighs it, not assumed to hold. A lie call says the teller is evil and the reading false, on the player's word, for a small push,
  unless the case accuses that same teller (Michael, Dec 27); `WorkshopCanvas.if_believed` gives the grade the case would have if the town believed it. An accepted lie call shows as
  the town pressing the teller as the liar, not as a change in the subject's odds. The juror
  weighs the public claims of everyone the case names (#159). The cut points are being re-set
  from the case slate (docs/case_slate/).
  **The badge grades how hard the case will land** (Michael, Dec 16): the juror reads the
  softened belief NPCs act on (see the shared judge), so about 1 case in 4 shows one grade
  weaker than the deduction alone would earn, never stronger. The same badge sets the case's
  lift with every listener.
- **"82% old news"** (Michael, Dec 28; `game/case_news.gd`): beside the grade, how much of the case the town already knows and still has in mind.
  The grade says how good the argument is; this says how much of it they've weighed before. It takes the share of what the case says about its
  subject that its public cards already said, less what has slipped from mind since each was last said or put to the town, which the case brings back.
  It's worked out for someone who has heard only what's been said before the town, so it gives away nothing anyone knows in private. Nothing in play
  reads it. An all-new case shows no figure, nor does one that says nothing about its subject. On the 30 cases it was chosen on, those at 60% new or
  more moved the town about three times as far as the rest (docs/playtests/case_freshness.md).
  It took the place of "Already heard", "Mostly heard" and "Refresh". **"No new belief"** stays (`WorkshopCanvas.town_note`): a "suspicious"
  repeat on firmly argued cards that still presses X, from 0.15 pressure.
- **Assumed cards** (#1352, #1364): gray-blue cards show the public context the judge
  already uses for the people in the case (Demon kills, player's ward saves, proven good
  and public gift claims), with why a canvas card brought it in. They can be minimised,
  not added or removed, and have no extra evidential weight. Gold outlines flag unmade
  choices that can matter, including required choices that prevent filing (#1357, #1368,
  #1374); the Workshop states why a case cannot be judged, filed or presented (#1369).
- **Canvas controls:** left-drag on empty canvas draws a selection box (the cards inside
  move together; Delete removes them); right-drag or middle-drag pans; the wheel zooms;
  right-click a card for its menu (#162, triage 8.1).

`present` uses it privately or at the meeting. A presentation containing evidence the
model can't read is **blocked with the reason**. A bare belief with no evidence is social
speech. Rumour cards from the tavern can't be used.

### The shared judge

`workshop/case_eval.gd`, reached through `workshop/jury.gd`,
`workshop/shared_ledger.gd` and `game/workshop_ownership.gd`; its hot kernel runs in C#
(`workshop/cs/`). **It judges the
player's case; it doesn't search for theories.**
- **Possible worlds:** every assignment of the evil team, the Demon and the modifier
  holder, enumerated exactly. Each card is a yes/no (or likelihood) fact per world: a
  reading holds or not, a role claim fits, a sighting fits the movement model, a trace
  matches the profile.
- **Listener prior:** each person's odds of evil = exp(1.5 × the suspicion the model
  doesn't own) × a trust factor (full NPC-to-NPC trust halves the odds, none doubles
  them). The outside suspicion is a flat 0.1 seed, so in practice friendships and
  rivalries are what tilt the prior.
- **Readings:** the listener's own readings count nearly as fact (error 0.002), others' at
  error 0.01 (a Night Watch or Monitor report only by its watcher's poison and Delusional
  chance; Michael, Dec 21), each discounted by source doubt (below). The
  Seer's red herring is averaged over every possible herring, including Marked's 50%.
  A surviving Veteran's direct attack report cannot be mistaken through a broken gift, since
  that would have killed them. Lying stays possible; a Medium relaying it may still be mistaken (#1658).
- **Readings heard only second-hand:** where everyone who passed one on is evil, they may have made it
  up, whoever it's about, so the role/reading model does not treat it as its supposed reader's
  word (Michael, Dec 23). Hearing it from the reader too, before or after, makes it theirs again.
  The movement model does the same (#1406): a relayed Night Watch report, Confessor's summons or Monitor's
  quiet night is contested between the reader and whoever passed it on, and a relayed count or a
  Monitor's "someone walked by" says nothing where everyone who passed it on is evil.
  A dead person's role claim or reading passed on by a Medium is likewise invented in worlds
  where that Medium was evil when telling it, so it cannot constrain the town there. Its
  implausibility weighs against the Medium; individual movement reports still use their
  own per-person model (#1646).
- **Soft testimony:** a good source's claims bind; an evil source's role declaration may
  be a bluff (bluff weight 0.92, so bare claims count weakly). One lie never voids every
  world.
- **Public facts:** while play continues, the current Demon must be alive, including after Scion succession;
  the dead may still have been evil or the former Demon. Both the town and the player's board use this
  constraint, and each death is new information about the remaining possibilities (#1670). A Demon victim is good in 95% of worlds; refusals and hints are weak
  (likelihood ratio 1.5); opinions and accusations are not evidence; crowd pressure is
  social; votes are public procedure, never guilt by association.
- **Source doubt** (`workshop/source_doubt.gd`): caught lies and impossible claims in the
  listener's view (a unique gift clash, a false sighting of the listener, a Gravedigger
  report about a cursed Revenant) and accepted honest-error challenges ("misled on night
  N", impaired) lower how much a source's readings count, per night or for every
  night. An accepted "lying" challenge doesn't lower a reading's reliability: its clash with the grounds counts against the reader in worlds where they're good (#123). The distinct player-word effect asserts that the teller lied, as above (#1551). Poison belongs
  to the night, not the person; a good NPC never doubts their own honesty but can accept
  that their own reading was poisoned.
- **Poison evidence from night outings** ("poisoned, not lying", option A, Michael, Nov 18;
  `ReadingChallenges.poison_chance` with a reader). The Poisoner is out every night of play,
  walking to its victim's block, so someone the cards saw out that night with no claimed
  night gift or confided secret may be the Poisoner. If they were seen on the reader's block,
  the chance the reader was poisoned rises: in a seven-person town with a Poisoner certain,
  one in five becomes about two in five. Seen where they couldn't have been going to the
  reader's home, it falls to about one in nine. Seen with no block named, it changes only if
  the Poisoner's presence is in doubt. A "failed gift" or "misled" call on a reading goes in
  the track record as "the teller is good".
- **One consistent past** (#1571, #1589, #1592): the role check weighs every eligible history of a possible town, either its current Demon was always the Demon or a Scion rose after a hanging. Starting-role and later readings must fit the same history, not separate pasts; an impossible past contributes no weight. The original Scion still satisfies a Registrar check after rising; a Veteran's attack report uses the attacker of that night, not today's risen Demon (#1626). A sound Registrar no can also rule out a role assignment required by Town Hall if no other holder is possible, with the normal doubt for poison, Delusion and lies.
- **The connections model** (`workshop/connections.gd`; on in play since Nov 16; full
  design and spec in `docs/belief_model.md`). The limit on an NPC is on *which cards it
  weighs together*, not which cards it reads:
  - **Every card counts alone,** at its single-card value (the rule behind this was retired on Dec 28, and a change is being tested; see
    [the direction](#how-the-town-should-reason-the-direction-michael-dec-28)). Claims, confessed secrets and
    profile cards are context: they explain other cards without joining sets together.
  - **Built-in pairings** are always read together: a night's sightings, alibis, Night
    Watch reports and Lamplighter counts; an Augur day with that day's sightings; a
    Psychologist reading with its statements; a trace with profile cards.
  - **The core:** each NPC weighs its firsthand knowledge (its own readings, the night
    holding its own watch or lamp reports, a night it was wrongly sighted) together with
    whatever is worth enough more next to it than apart: 0.8 log-odds for the dullest
    NPC, 0.1 for the sharpest, in a straight line by Insight
    (`Workshop.CONNECTIONS_CORE_JOIN_DULL`, `_SHARP`). Each candidate is tested against
    the seed only.
    Rebuilt at dawn; a newly heard card is tested when it arrives. What the seed proves
    alone stays proved.
  - **Stored cases:** a presented case (the player's, or an NPC nominator's cited cards)
    is a connection weighed jointly, scaled by trust in the presenter, fading 0.5–0.9 a
    day by how far it moved that listener (buy-in, #153), dropped below 0.05. A case that
    holds every card of an older one of yours takes its place; otherwise shared cards add
    nothing again (#150). Where the nights form one movement connection, it already weighs sightings beside the claims of the people they name. A case citing both does not add that same fit again, for or against the person; their interactions with the case's other cards still count (#1720). A challenge acts only inside its case. Presenting again restores
    the weight.
  - **Lift by badge** (Michael, Dec 16; #1059): a stored case's cards escape the acting
    softening (below) by the badge the case earns: 80% of their full strength for Weak, 90%
    for Moderate, all of it for Strong and above. A player's presentation carries the badge
    the player saw; an NPC's nomination is graded on all of the nominator's cited cards, including evidence not yet on the player's board, where available to the grader. Those cards are not granted to the player (#1768). A citation with no
    graded case behind it (a meeting accusation, a relay) gets no lift and only refreshes
    attention. The lift halves each day as the case fades. For the person the
    case accuses, it strengthens only what tells against them (Michael, Jan 1); everyone else gets all of a night's evidence lifted, as he ruled on Dec 24.
  - **Overlapping clues** (Michael, Jan 1: "Sure, let's fix the overlap"; #1795): a case's own overlapping clues never count against
    the person it accuses, unless the case brings a listener something new that clears them.
  - **The declaration** decides how movement is read: before one, each night alone;
    Walker, all nights as one movement connection; Hexer, each night alone plus the
    Hexer's day connection. On a known Hexer script with a possible Maniac, the nights
    are read together too, since the Maniac walks to its victims; on an undeclared script mixing walking and day-killing Demons,
    each night is still weighed separately. A public silencing identifies the
    Breathstealer, including on scripts without the Maniac (#1483, #1492).
  - **Combining:** each card once, each connection only its interaction, then one common
    shift so P(evil) sums to the evil count (also retired on Dec 28, and still how the game works).
  - **Attention** (Michael, Dec 15: "loosen the perfect solver math"; #1059): a deduction
    from other people's cards counts by how fresh those cards are in the listener's mind.
    An old card it hasn't heard about lately fades, to half weight at the least: a dull NPC
    holds a day-old card at about three quarters, a sharp one at nine tenths. Presenting a
    card, or citing it as the reason for a nomination or accusation, refreshes the evidence.
    For the accused only, old evidence that speaks in their favour retains its faded weight;
    evidence the case actually brings counts even if it favours them. For everyone else the
    full refresh applies (#1705). An NPC's own readings never fade. Insight's card budget and recency also pick
    what an NPC cites and explains. Insight also sets how readily an NPC connects what it hears to what it
    knows firsthand: a sharp NPC links more cards to its own readings and nights, a dull
    one only the glaring ones. It never connects public cards that don't touch its own
    knowledge; that's the player's job. The headline reading, which let a dull NPC take a strong
    reading at its word, was removed in purge phase 6a (Nov 20). The earlier model, where
    attention bounded belief, was removed in purge phase 3 (Nov 18); it's on the branch
    `archive/legacy-belief-final`.
- **Acting on a softened belief** (Michael, Dec 15; #1059): what an NPC acts on (votes,
  nominations, its voiced stance) is its starting suspicion plus 70% of the judge's move,
  in log-odds. People proved or settled keep the judge's full value. The full deduction
  stays underneath: it is what stated reasons are measured on, so an NPC still explains
  itself by what the cards prove. Design and spec: `docs/belief_model.md`, the acting layer.
- **Suspicion change** = 0.45 × the shift from prior to posterior, scaled by how far the
  listener trusts the source of the evidence, then by **directional Confidence**: the
  `1.4 − 0.8 × Confidence` factor applies only to moves against the listener's lean (their
  suspicion at the end of the previous day, centred on their own average); fresh and
  reinforcing evidence comes through at full strength. Hard proof (a posterior at 0 or 1)
  isn't resisted.
- **Execution priority:** a separate input to nomination and voting scores, not another
  belief update. It rewards an actionable lead without raising the evidence's weight.
- **Why it moved them** (Michael, Dec 23; `workshop/reply_reason.gd`). A reply names what really moved the listener:
  the card of the case that did at least half the work, the two that did it between them, or the case beside
  something they know for themselves, which they don't say what. Movements are mentioned only when they were it, and
  with nothing clear to name they give no reason. If the case raises suspicion substantially more on another living person than
  on its subject, the short and full replies identify that person (evil uses its cover and doesn't name a teammate).
  This affects presentation only (#1672). It reads what the judge already kept, so it costs no judgement.
  Evil, saying something its good self didn't think, gives a reason by the same rule.
- **Why they suspect someone, in their words** (Michael, Dec 27; `sim/spoken_reason.gd`, `workshop/suspicion_cause.gd`). An accusation, a nomination or an
  opinion names what the judge's own record says did it, and what it doesn't fit: "they said no one passed their house last night, but I walk the lamps past
  it every night". Only the words: whom they suspect, the cards they cite and every decision still come from `case_against`. Nothing is named that the hearers haven't been told; a card
  of the speaker's own is only hinted at ("but I've cause to doubt it"). A reason that already names something gives way only to a plain contradiction. Where nothing
  stands out it stays vague, and the day after a curse they put it down to that. Asked about someone they don't suspect, they may say what eased their mind.
  The clauses are in [spoken_reasons.md](docs/design/spoken_reasons.md).
- **Two runs per listener:** a belief refresh (everything they hold: how do their
  suspicions move?) and a scoped reply (what they say about this case; its effects are
  never applied). **Replies match beliefs:** the stance they voice comes from how far the
  refresh moved the subject's bounded suspicion (with exceptions for agreement already
  held or the same grounds already known). The scoped reply supplies reasons, not the
  verdict. Partial agreement is not a promise to vote; the reply can say how short the
  case left them. Evil speaking through cover uses the same reply family, with its
  cover's vote margin rather than its real intentions (#1056). An evil listener only announces a definite vote if its actual intended vote agrees; otherwise it gives a plain case reply, and it casts an announced vote as stated (#1536). On an accusation against
  one other living villager, replies can explicitly distinguish agreement without a yes
  vote from rejecting the case while still intending to hang on prior grounds (#1314,
  #1318); both full replies and short public reactions can do this. Non-evidential vote
  reluctance isn't presented as a call for more evidence. During the meeting
  refreshes are held until each speaker's turn. A case that has convinced someone isn't
  called too complicated merely because explanation search ran out; that reply is reserved
  for unmoved listeners overwhelmed by a case beyond their report capacity (#1313).
- **Cost model:** cost ≈ listeners × refreshes × evaluations × cost per evaluation. A
  per-world fact is cheap; new hidden state multiplies everything. Speed budget (user's
  machine): meeting entry and presenting about 2 s, nominations under 1 s.

### Decided and open directions (cases)

- **The premise should matter** **[watch]**: premises steps 1–3 are built (Nov 6), and
  under the connections model people a case doesn't touch don't move by construction.
  The premise type changes what's asked, not how cards are weighed; presented cards are
  heard at the case's agreement (Michael, Nov 13: keep it), so a weaker framing of the
  same facts lands weaker. "Suspicious" is the early-game pressure tool: one basic
  incriminating reading presses about 0.3 at a meeting (#155).
  **Decided (Michael, Nov 18), not yet built:** a case centres on its premise. Cards a
  listener holds only because a case brought them count in full on its subject and at a
  third on everyone else, so the player has to aim evidence at the right person
  (`docs/archive/design/premise_centring.md`).
- **Observable actions as evidence (Stage 1B)** **[decided: the split; details open]**:
  votes, nominations and defences as per-world likelihood factors measured from bot runs.
- The running list of patterns the Workshop can't express yet is in BACKLOG ("Workshop
  gaps").

---

## NPC minds

### NPCs don't know how the game is played (Michael, Nov 30)

> "Wherever possible, we should avoid making decisions like 'the game's logic says that evil
> does this 70% of the time, therefore anytime someone does it they look a little more evil.'
> I'm sure there are some exceptions to that, but we should aim to avoid it where we can and
> assume that our NPCs have no knowledge of 'how the game is played.'"

- **The rule:** an NPC reasons from what happened in its town, not from how often evil or good
  behave a certain way across games. It doesn't count a behaviour as evidence because the
  game's own rules, or measured bot rates, make it likelier for evil.
- **It goes with "a human mind, not an accurate solver"** (CLAUDE.md's guardrails): a person
  in the town has no rulebook statistics, only what they saw, heard and believe about others.
- **Exceptions:** Michael decides them. Lantern is auditing the judge and beliefs for such
  meta-rates (Nov 30), and Michael will rule on each one afterwards. Until then, new work
  shouldn't add any.
- **Already in this spirit:** the withheld-reading cost is alignment-blind (Nov 28), not sized
  from how often good and evil defer.

### Traits

Five **defined traits**, rolled once per case as the cast baseline ± that trait's spread,
then constant (low / mid / high tiers at 0.34 / 0.67):

| Trait | Low | High |
|---|---|---|
| **Privacy** (about self: role, relationships, whereabouts) | shares who they are even at low trust; claims early | withholds as long as possible; reveals under pressure; stonewalls rather than lies |
| **Discretion** (about others; was Gossip, inverted, Michael, Dec 18) | volunteers what they've seen and heard | keeps out of others' business |
| **Confidence** | opinions shift quickly; stonewalls or cracks when pushed; rarely nominates | defends its lean against contrary evidence; lies boldly when pushed; nominates and votes readily |
| **Insight** | cites and explains only part of what they hold; links only the glaring cards to their own readings and nights | cites from everything they hold; links more of what they hear to their own readings and nights |
| **Composure** | attitude cues obvious; strongly affected by pressure and paranoia | almost no cues; resists pressure and paranoia |

Privacy decides **whether** an NPC discloses; Confidence decides **what they do when
pushed** (lie outright vs stonewall or crack).

**Derived state** (changes during the case, hidden):
- **Pressure** (individual): accusations, nominations, presses, circulating evidence.
  Loosens claims and secrets. Decays ×0.6 each night.
- **Paranoia** (per NPC): 0.07 per death, dampened by Composure; lowers nomination and
  vote bars late. It doesn't touch suspicion.
- **Rapport and credibility with the player** (below), and **NPC-to-NPC trust**
  (friends and rivals are rolled per pair; the Unrequited starts with high trust in their beloved).
  Friends of an executed NPC lose rapport with the player if the player nominated or
  voted, and privately resent its nominator and yes-voters (an action-only term that
  fades nightly and clears if the friend is later shown evil).

**Alignment:** traits apply to both. Evil overrides **content** (lies) but **style follows
traits and pressure**.

**Decisions are weighted rolls:** named score parts become a probability through one
sigmoid (`Mind.decide`); every breakdown is logged and shown live in the decision
inspector (Debug ▸ Rolls).

**Trait reveals:** after a private conversation one trait is revealed, with a roll for a
second (Composure lowers it); after each meeting, a chance per attendee. Profiles show
learned traits as continuous bars (filling from the midpoint).

**Showing trust diegetically:** greetings, refusals and small body-language lines change
by trust tier ("What do *you* want?" vs "Ah, Demonologist. Sit."). Composure decides
whether these cues show at all.

### Rapport and credibility

The player has two numbers with each NPC (`game/credibility.gd`):
- **Rapport** (`n.trust`) is how the NPC feels about you. It governs disclosure, requests,
  approaches and confidences. Civil conversation, kept promises, first private
  disclosure, keeping a confessed secret (a bonus that halves each night) and being
  proven right raise it; pressing, question fatigue (beyond 3 questions a day), wrong role
  guesses, accusing someone they trust, nominating them, spreading their secret, breaking
  a confidence or a promise, and a friend's execution lower it. **Trust ceilings:**
  spreading a very private person's secret (0.45; 0.7 for a middling one), or nominating
  someone a good NPC grieves, caps it. An apology for the spread secret lifts that cap,
  once per person (Michael, Dec 12); a grief cap stays. A second broken confidence with the
  same person costs 0.4 of the first, as a second spread secret does. Slights fade: each night a grievance recovers a quarter of its
  drop (a serious one only up to half). Apologising for a specific grievance repairs some
  of it.
- **Credibility** (`n.credibility`, starts at 0.5) is how much your word counts: in the
  shared model's source trust for your cards and presentations, and in your vote, accuse
  and defend terms. It comes from your track record: the conclusions you argued to that
  NPC, checked each dawn against what they now believe from their own evidence (without
  your presentations, so the check isn't circular). Each conclusion keeps what that NPC
  believed when you argued it (Muse #6, playtest 73881; Michael, Dec 11): proven wrong, it
  costs about a third as much with someone who believed the same thing, and proven right, it
  earns about a third as much with someone who already did. A scorched sigil, shown or
  announced, counts for everyone as a claim proven right, in full; its trust goes to the
  warded soul alone (Michael, Dec 12).
- **NPC reading confirmation (#1224):** merely naming as evil a person already hanged,
  or one a listener voted to hang, earns no extra trust for matching that listener's
  belief. The reading can still confirm on its own content.
- **Withdrawing and revising a case** (Michael, Nov 18). You can take back a filed case
  in public ("I take back case #N"): everyone who heard it drops the argument and keeps
  the cards it cited as their own. The board keeps the case, marked withdrawn, and it
  can't be presented or nominated on again. Changing your mind still costs something:
  a withdrawn case's conclusions are judged once more at the next dawn, then leave your
  track record. A revision that cites new evidence clears the old version's conclusions
  at once, because changing your mind for a reason is cheaper than changing it for none.
  A revision citing nothing new counts as a withdrawal of the old version. A conclusion
  you restate before that dawn, in a later case or a nomination, stands.

### Belief: what an NPC holds

- **Receipts.** Each NPC's ledger stores what they actually heard or witnessed, keyed by
  the **underlying fact** (Jory's night-1 reading; Agnes's sighting of Bart on the Docks),
  not by who relayed it: role claims, readings (own and heard), relayed sightings and
  testimony, defences, silences, Demon deaths. Hearing the same fact again adds a
  disclosure, not weight. Each NPC reasons only from what they actually heard.
- **Suspicion** = a flat 0.1 starting seed + the shared model's joint vector over
  everything they hold. Bonds live in NPC-to-NPC trust (which tilts the prior), not in
  suspicion. Crowd pressure, paranoia and grief are **action-only** terms: they move
  nominations and votes, not belief. The shared model owns every ledger entry;
  recomputing without new evidence changes nothing, and mutual accusations can't
  amplify. A refresh that can't be prepared keeps the last good vector and logs why.
- **Role claims** are per-listener records weighed in the worlds: a good NPC's knowledge
  of their own gift is near-certain (a false claimant is a liar to them), and double
  claims resolve by which worlds survive.
- **Debug overlay** (checkbox): each card's influence across the good NPCs who heard it;
  profiles show how the town credits and suspects the person. Turning it on marks the
  case's identification unscored.

### Town consensus: peer pressure, not a pile-on

A public accusation is a social signal, not evidence. Each accuser counts once (their
latest stance), by how much the listener trusts them; each further voice adds about half
the one before (base 0.09); accusations fade to 60% a day; the total is capped (0.22). A
hinted accusation weighs 1.15× a bare one. This **crowd pressure** is added to suspicion
only when an NPC decides to nominate or vote; it's kept out of the shared model, so a
crowd's opinion never moves belief or lowers anyone's credibility. A second accuser says "I agree with X about Y",
adding grounds only if they're their own.

### Citing reasons: provenance

Reasons come from the shared model's own attribution (`workshop/reason_attribution.gd`):
for each active suspect it scores the held evidence through the model's report tables,
role constraints, movement likelihoods, reading challenges and leave-one-out
contradictions. It runs only when a meeting or conversation first asks for a reason.
`MindMeeting.case_against` ranks those reasons, and `_visibility_maps` classifies each by
audience: **public** (the town has it, or citing it reveals nothing of their gift),
**player** (their own reading, told only to the player), **private** (told to nobody),
**relay** (someone else's private reading), and their shared variants. `citable_reason`
returns a reason only if the audience has it; meeting accusations, nominations, tavern
gossip, NPC-to-NPC shares and private opinions all go through it. A gift is never leaked
by a reason. A murder trace is a reason only insofar as it actually increased this listener's
suspicion of the named person, not merely because their profile matches it (#1647). The strongest actual
reasons can enter the citation budget even if they were not among the most attended cards; the number of
cards available to cite is still capped by Insight. Each reason must have moved the listener enough (about
five points of suspicion, or at least half of a fainter suspicion); otherwise they can give a generic
combined-reports answer without revealing a private card (#1654). When stronger unnamed clues did more than the named reasons and the best named reason did less than a fifth of the suspicion, the combined-reports reason leads instead of that faint clue (#1719). A real clash between the reasons is spoken of as a clash, not as corroboration (#1714).

**Vague is the default for both alignments** ("something's off about them"), so neither
vagueness nor a stated reason is a tell. Good NPCs state a reason only when it's grounded
in something real; evil only when it's grounded in an active bluff.

**Accusation tiers** at the meeting: silent → generic ("I don't trust X") → **hint** ("I
have a reason, but I'm not ready to share it": a hint-marked card) → **reveal** (they
claim their gift and give the reading). Hint vs reveal weighs the reading's strength,
suspicion and confidence against the **reveal cost** (privacy, gifts that hide from the
demon or keep paying off, fear; falling as days pass and when four or fewer are left).
Evil with nothing citable hints 30% of the time (`C.EVIL_HINT_CHANCE`), so a hint isn't
proof of good.

Asked in private what they make of someone, a good soul with an untold reading says "I have
my reasons, but I'm not ready to say". Evil says it too, by the same rule and odds, when the
gift it's bluffing gives readings, so the words don't prove anyone good (Michael, Dec 28). A
made-up reading it holds back that way is its story from then on.

**Following up:** "Ask why they suspect X". If they tell, it's full disclosure; if their
gift isn't public they ask you to keep it between you (the cards are marked confidential;
using one at the meeting costs 0.15 of their rapport, waived once they've gone public).
Declining and evil's stalling draw from the same lines.

**Relays:** a reading told to an NPC in private, not yet public, is passed on unnamed at
the meeting: "Word reached me from the Seer: …". The shared judge takes it as the teller's
testimony at reduced weight; a later "that was me" binds it to the named source, who steps
forward 5% of the time.

**Contested relays from the dead (#1234):** at the meeting's late relay, a living
unsilenced villager who heard a different reading from the dead for that gift and night
can answer publicly. Evil can also invent a plausible counter-reading to a truthful
relay that hurts it. Each listener keeps their direct or previously held version,
otherwise takes the more trusted teller's or neither on a tie. Hearing both doesn't
automatically discredit either teller; the answer's wording and cards don't identify
the side.

### Disclosure: the gift question

One question, four tiers, from Privacy, rapport, pressure and the day:
1. Refuses to say (denials are off: `C.ALLOW_NO_GIFT_DENIAL` **[knob]**; evil almost never
   bluffed it, so it was near-proof of good).
2. A **flavoured hint** pointing to a hint package.
3. Names the gift.
4. The gift and its readings.

- Good NPCs never fall back to a lower tier. If rapport drops after sharing, they withhold
  *new* readings and say so ("I've told you enough").
- **Role-specific reveal timing** (#1751; [reveal timing](docs/design/reveal_timing.md)): each gift has its own usual day and key readings that hurry it out; timing is earlier in a seven-person town without preceding its first reading. Gifts awaiting their first useful result hold back, and Warden, Martyr and Veteran prefer to hide. Pressure, nomination and a competing claim can bring them out early. A quiet first meeting with fewer than three claims eases the early barrier for eligible gifts, not those still unable to read or meant to wait; the new Dowser needs a positive result to benefit. Good and evil use the same clock.
- **Fear as cover:** refusals sometimes say "If I say what I am, I'll be dead by morning",
  likelier as deaths mount and for the skittish (same odds for evil bluffers). The fearful
  may instead ask for your ward, or a Lookout on someone they suspect, in exchange for their
  gift (with no one to name, they ask nothing; a walking evil asks for the ward), but not once they've
  told you their role; having offered that deal, they hold back a public claim that day
  unless nominated, pressed hard or four or fewer are alive.
- **Public claims** have their own roll at each meeting (Privacy, day, pressure, gift
  kind; strongly up with four or fewer alive). Going public shares every unshared reading,
  and from then on they tell you their readings too unless they badly distrust you.
  Deliberately kept facts are exceptions. A Veteran who survives an attack always tells at the next meeting unless silenced, even if it promised you first (#1789). People increasingly need to confide in one person while hidden; naming their gift to the player satisfies that need, and the nudge can open a private gift claim, not readings. Valuable holders may ask the player for secrecy first. A careful Clerk still tells the named pair first. A Gainsayer may keep its Burden fact, and a Rumormonger holds its reading until roughly Day 3 (earlier in seven-person towns) or until relevant to publicly heard evidence; a quiet Day 1 can hurry the Rumormonger. Both sides follow the rule, including a second turn in the meeting when relevant (#1788). See the role notes and [reveal timing](docs/design/reveal_timing.md).

### Lying and night accounts

Reasons NPCs lie, always recorded (`think`, topic `lie`):
1. **Evil cover:** a bluff role whose readings come from that gift's bluff rule, framing
   the scapegoat and covering the team. Lies stay consistent and break only where the
   cover contradicts reality.
2. **The Unrequited's visit:** a good Unrequited out to visit its beloved lies about where
   it was (or confesses, or stonewalls: Privacy, rapport and pressure decide whether they
   confess; Confidence whether they lie or stonewall). It's the only secret that takes a
   good soul out (Michael, Dec 21: night secrets abandoned for strictly mechanical solutions).
3. **Caution:** a good NPC with a high-value gift may hide it. Asked where they were, one
   hiding a night-walking gift usually declines rather than lies (lying stays possible, so
   declining isn't a tell for good).
4. **Poisoned / Delusional:** not lies; honest reports of unreliable information.

Asked where they were, an NPC with a disclosed walking gift names its duty (the watch
kept, the door guarded, the hearth visited); evil bluffing a walking gift does the same
from its bluff. An excuse based on a walking gift must fit that specific night, including whether the gift could have fired (a Medium has no hearth before a death, for example; #1790).
A good NPC shown a sound "you lied" about their own statement knows it's
true: open or pressed ones own up, the rest stonewall. A good walker pressed with a
sighting, or disclosing a walking gift later, owns the earlier lie ("So yes: I was out…").
Evil with a planned walking bluff does the same in private, for the nights its bluffed duty
accounts for, so neither the reveal nor the owned lie is a tell. Voluntarily revealing a walking gift with a report for the same night after the home claim also softens that contradiction, less than explicitly owning up when confronted. A bare gift claim or report for another night doesn't; a listener only uses what it heard, and the two forms don't stack (#1577).
A person claiming home can also blame a Changeling for a townsperson's sighting in
public, including at a nomination (#1322). Both sides can use the excuse, but not against
the player's Lookout, or if they know the Changeling was already dead. It adds no evidence
beyond a plain denial, and they keep to one account for that night. Once a walk is admitted
it cannot be disputed as a false sighting; a disclosed routine that explains nightly
outings covers every applicable night, unlike the Sexton's one-time outing. Denials name
their night. A Confessor does not independently report seeing someone it summoned that
night, and the summoned person does not treat that sighting as a lie after learning the
summons (#1307, #1353). A Confessor that forgets who came sees nobody at all that night, and evil
that says it forgot tells of nobody (Michael, Jan 1).

### The town talks (NPC to NPC)

- Two NPCs pair off; each passes one item (an unshared reading, a confided secret, an
  opinion, a case the player made, a night sighting, hearsay, someone else's secret).
  Readings and sightings become receipts in the listener's evidence with who told whom,
  credited by trust in the teller and deduplicated by the underlying fact; opinions stay
  social. A night sighting told at any point in a meeting reaches every living listener there, whether in testimony, nomination, defence, support or last words. Repeated tellings at that meeting count once; passing on a sighting does not turn the relayer into its original witness (#1579).
- **Peer role gossip:** NPCs privately hint at their gift's family to friends (bond ≥
  0.55) or claim it outright (bond ≥ 0.68, or ≥ 0.55 under pressure), even with no
  readings; evil uses its agreed bluff with the same formulas. Claims are dated
  (`first_claimed_day`); gift talk isn't relayed peer to peer; no A→B→A echo. The player
  hears second-hand claims and hints through gossip, `ask about <role>` and opinions.
- Every belief records **who it was heard from**, so it can be traced and disowned.
- Evil feeds lies into the network through the same willingness formulas as good.
- **Gossips** relay what they've heard; **busybodies** approach the player, a main path to others' secrets. They no longer approach with news the player has already heard (even discarded cards); a genuinely distinct named witness can still be new. If the news goes stale between offer and conversation, they offer a new true daytime sighting, trait or haunt they know, or greet the player normally if nothing remains (#1750). Even discreet townsfolk give an opinion when asked directly.

### How the town should reason: the direction (Michael, Dec 28)

**None of this is built.** The game still works as the connections model above says, until Michael approves a change. Lantern is testing options.

- **What's wrong:** the town converges, because people give *other people's* strong clues too much credence.
- **Two rules from Nov 10–12 are retired.** Michael called them "misguided on my part".
  - "Every card counts alone, always; nothing is ever out of view." **Its reason stays:** a good case from the player must never make someone less suspicious.
  - "Suspicion adds up to the evil count."
- **Reaffirmed:**
  - only someone's own reading is strong alone;
  - the town doesn't become sheep;
  - the town being right isn't the aim by itself;
  - the player's cases get their full force back;
  - doubt about a reading comes down to a broken gift or a lie.
- **Slowing the town down may be enough; it needn't split** (Michael, Dec 29, agreeing with a distinction of Astra's). "The broad idea is just to leave room for error. That doesn't mean everyone has to be on an
  entirely different page, but there should be enough uncertainty that evil frames and voting power can be effective." He's "inclined to agree" that slowing it is sufficient in most cases, so this is a leaning. **[tentative]**
  The soft goal for wrongful hangings is under [Balance target](#balance-target-decided-nov-5).
- **Being tested:** people being warier of what others tell them, by how much they trust the teller. **[tentative]**
- **Reasoning styles:** the smaller version was tested and isn't going in. The reworked Conspiracist that redirects part of converging suspicion toward the clue-givers is approved for a test version only, off in ordinary play ([reasoning styles](docs/design/reasoning_styles.md), #1770, #1777).
- **An idea he's considering, not decided:** "cliquing". People find an ally and stick with them until there's a strong reason to doubt them. He isn't sure he wants a new layer for it.
  **[tentative]**

### Decided and tentative directions (NPC minds)

**[decided]**:
- **Backing a strong case builds trust** with NPCs who agree (what makes throwing a
  teammate under the bus pay for evil).
- **Lie severity** **[decided]** (Nov 17; Quill the judge's weighting, Beadle the votes): a false gift report weighs more than a whereabouts lie,
  unless the lie puts them near the crime; NPCs who accept a lie but won't hang should say
  so.
- **Caught lying about someone else** (Michael, Dec 11-12): an NPC that saw Y somewhere on a
  night and hears Y placed out elsewhere that night (a night is one place) has caught a lie, as
  sure as the judge's honest-mistake share allows (`SourceDoubt.sighting_false_share`, Lantern). A
  Lamplighter or Sexton, real or claimed, could be both places: no catch. With a Changeling on the
  script, the roll "lied about me" uses decides whether it sets a stolen face aside: if not, no
  catch. A catch costs the teller what a lie about the listener would, and told at the meeting it
  answers at once (`rebut_seen_elsewhere`). Evil never turns on a teammate for it, nor speaks of a
  teammate it saw. **The vouch** (Michael,
  Dec 12): told at a defence that someone stayed home on a night, an NPC that saw them out that
  night has caught a lie the same way (the judge's alibi check, Lantern #993; a glimpse on their own
  block may only have been them leaving home), loses trust in the teller, and answers on the spot
  (`rebut_seen_out`) where its own account lets it tell that sighting. **Readings about others**
  (Dec 12-13): a reading heard firsthand that names only others is weighed only where the
  listener's own readings speak to someone it names (Lantern's pre-filter, #985), then by the judge
  with the "lied about me" proof gates; proven false, it costs the teller trust. No meeting
  rebuttal, and hearsay is never caught.
- **Confronting a secret** (D20; Michael, Dec 12; `sim/confront.gd`): pressed in private with a
  reading that calls them evil, a good soul that knows it's Marked mostly owns it (when it has told
  anyone, or isn't wholly closed today), otherwise denies it; evil bluffs Marked on the usual draw,
  in the same words, or says the reader is lying, their gift is turned, or simply denies it, each a
  logged lie; any other good soul gives the same three answers, drawn as evenly, since it knows the
  reading is wrong and may take the reader for a liar (Michael, Dec 21). Over a pair or a group, "it
  isn't me, look at the other" joins those answers where it fits (Michael, Dec 23). Pressed with a
  sighting it answers with "I was home", a Changeling or Confessor guess may replace "the witness
  is lying" where the script allows one. A denial or a guess leads into the usual gift answer, so
  nothing in it tells good from evil.
- **Answering a pair reading** (Michael, Dec 12): a soul named in a public reading of two, whose
  partner died to the Demon or is proven innocent, says so at the meeting, once per reading
  (`rebut_reading_demon_death`, `rebut_reading_cleared`). Evil answers as its good cover would,
  but not against a teammate's reading. Spoken only: no fact, no case-board card. A reading that
  names three or more gets no answer.
- **Ways to discover and confront secrets** (sightings that don't fit, confidants, a "you
  have a secret" card as leverage) **[open]**. Named corroborators
  in alibis ("I was with Jory"): tabled (Michael, Nov 18); at night people are home or
  walking alone, and walkers needn't see each other.
- **Situational credence modifiers** (early disclosure, quiet night as a credence boost,
  admission against interest, consistency over time, role-specific confirmations): tabled
  (Michael, Nov 18).
- **Initial general skepticism** **[knob]**: only if the early game gets too decisive.
- **Trust dynamics around sources** (a relayer naming their source at a cost; evil tracing
  an unnamed source), bundled with Medium relays' later social consequences: tabled
  (Michael, Nov 18).
- **NPC-to-NPC credibility** (liking versus believing): tabled (Michael, Nov 18). NPC
  relationships are already hard to read, and a second number would dilute them.
- **NPC memory and recency bias:** built under the connections model; attention and recency
  pick what an NPC cites (closed Nov 18, Michael), and since Dec 16 (#1059) also fade old
  cards' weight in its deductions until they're cited again.

**Social retuning** **[tentative]** (candidates for one unified retuning proposal; details
in BACKLOG): Privacy without compounding trust penalties; evidence building NPC-to-NPC
trust. Diminishing trust changes near the extremes are in BACKLOG_EXPLORATION;
opinion strength and shared origins, and Demon victims' earlier readings, were verified as
covered and closed (Nov 18).

**Expanded dialogue and trust management** **[tentative]**: suggest general requests that
spread through town chats; responsibility and follow-through as small trust gains;
withdraw or revise a case; ask what would change their mind; explain an execution's
purpose (e.g. for a Gravedigger read); promise confidentiality.

---

## Evil

### Knowledge and coordination

- Evil knows its team, bluffs and a shared plan; the first night gives free shared
  knowledge.
- After that, evil knows only what a member **saw or was told**, plus what they pool when
  they meet (pairs you may see talking, a whisper in a crowded tavern, the meeting). It
  doesn't read hidden state (private suspicion, true night walkers, whom the player
  confided in). A Ward promised to an evil NPC can become team intel.
- Evil's sense of public **heat** ignores its own team's accusations and readings.
- **Evil coordination you can see** (daytime meetups, with friends meeting too
  as noise). **[open]**

### The shadow good self

Each evil NPC keeps a second, good mind (`n.shadow`) whose gift is its bluff. It runs the
normal good belief pipeline on what that NPC really heard, with its own random stream and
log, never in `w.npcs`. Plan and history: `docs/archive/shadow_self_plan.md`.

- **Secret acts stay on the evil brain:** kill, poison, breath, totem, intel, plan.
- **Public acts follow the shadow:** argument replies, private-case replies, opinions,
  nominations and votes, unless **`Mind.evil_override`** says break cover:
  **stakes − deviation × exposure > caution**.
  - **Stakes:** mostly a teammate's value (demon 2, minion 1; with a live Scion fallback,
    the Scion 1.45 above a replaceable Demon 1.1) × their danger or how pivotal the vote
    is, or the worth of pushing a good nominee (more for the scapegoat). In a landslide
    against a teammate, non-pivotal "no" votes carry little stake, so evil keeps cover.
    Answering a case, it settles its own vote first, as if that vote were the deciding
    one, and says nothing of how it will vote where its good self would vote the other way
    (Michael, Dec 27).
  - **Exposure:** public talk about them, known player suspicion, pressure, being on the
    block.
  - **Caution:** the demon 0.8 falling 0.03 a day (floor 0.45); minions 0.7 falling 0.08 a
    day after day 2 (floor 0.25). Late in the game minions sow chaos.
  - Every decision is logged (`think`, topic `override`).
- Result: evil's replies differ from the good crowd's about twice as often as good's own
  disagreements (down from about five times), and evil sometimes votes with the town
  against a teammate (bus-throwing).
- `C.SHADOW_SELF` switches it off.

### Plan, scapegoat and bluffs

- **Scapegoat:** picked at setup (walkers the demon knows of, people it distrusts, public
  Warden/Veteran claimants favoured), then **re-picked each morning from day 2** on
  momentum (public heat + the good selves' suspicion), fit (fake readings and sightings
  already naming them), dead ends (public clears) and a switching cost. Evil rides
  mistaken town momentum: intentional, so the player's misdirection can matter. One proven
  innocent before the town (a Martyr's save, or "the Demon came for me" after a ward held) is
  dropped at once and never picked, and the Changeling doesn't wear their face while there's
  another (Michael, Dec 10).
- **An alibi lie for the Demon** (Michael, Dec 12; `Evil.alibi_lies`): a Minion at home on its
  Demon's block, on a night the Demon went out, may make up seeing the Demon go in and never come
  out, a window alibi its cover mind holds as its own and tells wherever a real one would be. Only
  where it's plausible (the same block; home that night; no bluffed or claimed gift that would have
  had it out or blind at its window; not when it glimpsed the Demon out itself), and on a roll of its
  Insight times the pressure on the Demon. A logged lie with no special penalty: the usual catches
  apply, the vouch's above all.
- **Where evil's Night Watch says it watched** (Michael, Dec 22; `Evil.watches_the_kill`): on a night with
  a kill, about half the time the murder block, where it saw the Demon frame or didn't see its own Demon, and otherwise the Minion frame, seen
  out on their own block. The murder is the stronger lie, but too obvious every time. The day's planter doesn't rewrite a
  home-block report to the murder block. It reports just one positive or negative name;
  it repeats a report once told, and the planter also leaves requested, cooled-down and
  Demon-covering reports alone. A real Night Watch no longer deters Lamplighter bluffs (#1642).
- **Backing the Demon's walking claim** (Michael, Dec 21-22; `Evil.back_walking_claim`): when the Demon
  has told the town it walked a block that night, a Minion who lives there and was home may say it saw
  the Demon there. The same roll and the same plausibility checks as the alibi lie, never at the
  night's murder block, and it's the Minion's only sighting for that night. For the Demon only. The
  risk is a witness who saw the Demon elsewhere: they distrust the Minion and can say so.
- **Two frames** (Michael, Dec 11-12; [two_frames.md](docs/design/two_frames.md), step 1):
  the scapegoat is evil's **Minion frame**, and evil also keeps a **Demon frame**, never the
  same person. The Demon frame is picked from good souls not proven innocent, preferring a
  claimed night walker or someone evil has seen out, and re-picked each morning with the
  scapegoat (a person who leads both takes the frame their told lies fit; someone evil has
  called a Minion by role can't be the Demon frame, and the reverse). Each made-up reading
  goes to its gift's frame: a Seer "yes", an Augur, the day's planted sighting and rumour,
  and the Changeling's face to the Demon frame; an Archivist and a Dowser's "yes" to the Minion frame; the rest,
  and evil's accusations, nominations and whispers, to the frame evil is pushing: the
  Minion frame while more than five live, the Demon frame from five alive. Evil votes to hang
  either. **No evil plant clears the Demon frame** (a Seer "no", a Clerk's
  word, a Surveyor's "same", or a reading invented for the dead): the liar tells another of its gift's readings, or keeps that one quiet. Either frame
  proven innocent is replaced the same evening. Each liar's frame memory is kept per frame.
  A scripted case that fixes only the scapegoat keeps one frame, as before.
  **Choosing from readings** (step 2): each morning, a true reading the town has heard that
  could mean a good soul leans them toward the frame its gift speaks to: a Seer "yes" toward
  the Demon frame, an Archivist pair toward the Minion frame, a Dowser's "yes" toward the Minion frame.
  Evil knows its own team, so a reading that holds one of them still points at the innocent
  beside them. It's a lean, not a rule (`FRAME_READING_LEAN`, fading as public clears do), and
  evil notices each reading on the Demon's Insight roll, so sharper evil follows them more often.
  **The brakes** (step 3): once the town already suspects a frame plenty (`FRAME_ACCUSERS` people,
  evil's own included, have accused them in public since yesterday; Michael, Dec 23), evil's next lies, plants and accusations go to the other frame; with both
  suspected plenty, they spare everyone: a made-up reading that would add to either frame is
  swapped for another of the gift's readings that adds to neither, evil plants nothing, accuses
  no one, and an evil Medium frames nobody. When easing off, evil switches to a believable target the town already talks against, not one that a public defence or clearing reading (including a player's case or a relay) speaks for; otherwise it stays quiet. A not-Demon reading alone doesn't clear a Minion frame (#1816). Evil still votes to hang either frame. The Demon
  notices a frame's load on an Insight roll once a day, so careless evil keeps piling on and some
  obvious frames stay in the game. Two evil members don't publicly accuse the same frame on the
  same day: the second turns to the other frame, or holds its tongue. The Storyteller's rules
  (a broken Night Watch's sighting) aren't braked.
- **Revenant as the Minion frame (#1107):** in unscripted games evil can push and
  vote to hang its own Revenant while the curse is ready. It keeps the innocent
  scapegoat in reserve and goes back to it when the curse is no longer ready. The
  Revenant does not push itself, and teammates avoid naming it by role. This
  doesn't replace the Demon frame.
- **The Changeling's face** (Michael, Dec 12): it walks in its own face on its own block and puts
  on the stolen face as it leaves its street, so its neighbours can see it leave home. A window
  or watch on its home block sees the Changeling itself; anywhere else, the face it wears.
- **The Changeling's bluff** is chosen as any Minion's, with no lean (Michael, Dec 12, replacing
  his Dec 10 preference for a gift that stays at home). When the bluff pool holds only one gift
  that walks at night, the Demon takes it about two games in three (`DEMON_LONE_WALK_BLUFF`),
  whichever gift the deal handed it first; otherwise it takes the first gift that stays at home.
- **Bluffs** cover every information gift. A Seer bluff never gives a "no" that covers the
  Demon frame (the scapegoat with one frame) and frames every night once five or fewer remain; a lone evil Seer bluffer
  never puts itself in its own pair. Each gift has its own bluff rule
  (`generate_bluff_reading`), built around the scapegoat and the team. Evil's Psychologist first tries to sacrifice a nearly caught or just-hanged teammate other than Demon or Scion, then targets its frame beside a trusted statement, occasionally reports nothing false if no teammate's lie was heard, or casts doubt on two good people's words (#1747). See [role notes](docs/roles/psychologist.md). A Dowser bluff says "a
  Minion" of two or three people when its Minion frame is there, and 1 time in 4 when it isn't; of four or
  more, 3 times in 4 either way. It never does about two or three when that would expose an
  ally the town already suspects.
- **Selective honesty (#1097, #1106, #1111):** evil can borrow a public reason for
  its frame or hold a bare accusation. It can suppress fake doubt about its gift
  rather than point the town at a teammate. For supported gifts it can tell a safe,
  true reading instead of a fresh lie that would add little, without breaking its
  previous story or directly implicating a teammate. A lie that shields a teammate
  isn't replaced with a truth that would make that teammate more suspect (#1248).
- An evil Gravedigger reporting on a hanged good person calls them a Minion more often the
  surer the town was, read from the hanging vote's yes share (the player's vote counts);
  otherwise it confirms their claim, or guesses a good role (#136; `Evil.GRAVEDIGGER_FRAME_*`).
- Evil bluffing a walking gift says their gift took them out when asked where they were;
  its invented sightings follow the window/route rule.
- **Fabrications are checked against the public record** before they're told: a record heard by evil plus a claim of its other gift can prompt an untold bluff to change, more readily when the claimant is trusted. Made-up results (including dead relays and Coroner lists) cannot name a gift ruled out by such a record. Only records and claims actually heard by that evil soul count, including presented cases, not the player's private board (#1816). Additionally, one that
  would make the town suspect the liar or a teammate noticeably more (a reading that,
  beside what's already been shared, clears the wrong person) may be noticed, likelier the
  more insightful the liar, and then changed or kept quiet; careless liars still slip
  (`sim/fabrication_check.gd`; playtest 26532). The check runs again just before an untold
  lie is first told, when something public has changed since (Michael, Dec 10). That time the
  liar may also notice it accuses only people since proven innocent (saved by a Martyr, or
  killed by the Demon). A lie nobody has heard can be changed; one that anybody has heard, or
  that the liar has hinted at or given a route for, can only be kept quiet from then on. That
  only means not volunteering it. Called on, pressed or asked, or coming out with its gift, a liar
  follows the usual disclosure rules and tells the bad lie (Michael, Dec 11). Seeking the player out, it stops
  at the first one it's keeping quiet. Asked, it also says
  half the time that its gift may have been turned, once a game and only where a turned gift is
  possible.
  Evil's memory of who its story accuses lets go of anyone since proven innocent.

- **Borrowing the dead's voice (#1209):** after actually talking with a good soul who
  dies without a public gift claim, evil can invent a plausible private reading and pass
  it on as theirs. It must fit an unclaimed script gift and the time of that last talk.
  A listener who heard a conflicting reading directly keeps their own account and trusts
  the relay less. If the dead had told evil their gift in private, evil may invent one
  in that same gift, for a night it hasn't heard of (#1425). In inventing a gift it avoids
  living claimants known to evil even if their claim was private, as well as public claims
  and teammates' bluffs (#1461).
- **Lamplighter bluff (#1198):** builds a count from known and claimed walkers, not the
  true number out, and keeps a small adjustment while its justification holds. The
  Storyteller also uses the claim-based count to choose plausible broken readings.
  Past the judge's mixing cap, a Lamplighter count told by evil says nothing; a good
  teller's spare count is still taken in full (#1255).
- **Planted sightings (#1226):** a public denial stops fresh invented sightings against
  that frame the following day. When a kill-site sighting is available, evil favors a
  planter who lives on the murder block.
- **Is a made-up sighting worth telling?** (Michael, Dec 29; playtest 90566; `sim/invented_sightings.gd`) Asked each time one could be told, on
  every route, not only when it's planned:
  1. Not once the town is nearly sure of the liar (its good people average 75 out of 100): nobody would believe it.
  2. Less often, by the share of a hanging that the vote of whoever is named would be, since they know it's false: a fifth where five
     votes hang, half where two do. It costs nothing where they're nearly sure of the liar already.
  3. Not where a teammate the town is nearly sure of has already named that person that night.
  4. Cornered (the town nearly sure of it, and badly exposed), a liar may still try it. Its teammates don't join in.
  A careless liar may not stop to think, as with its made-up readings. A bluffed Night Watch's report isn't held to this.
  A previously told player sighting is repeated when asked again; an invented sighting it would keep quiet cannot justify a nomination (#1706).
  In private as well as public, a liar avoids a sighting inconsistent with a home account already given (#1710).

### Night choices

- **Kill choice:** threat (public info claims, a Seer extra, hostility), opportunity (lives alone), temperament, minus penalties (preserve the
  Demon frame while more than 4 live, harder each kill night a strong claimant kept as that frame has survived (`SPARED_FRAME_NIGHT_GROWTH`, at most two nights, never a known accuser; spared suspicion, Michael Dec 13), and the scapegoat half as much (`MINION_FRAME_KILL_SPARE`); spared by Clemency; previous failures; a door the
  player promised to ward). Noise only matters between
  close candidates. A claimed start-knowledge gift spent after night 0 scores nothing for
  its claim, and any gift used up for good takes 2 off (`KILL_GIFT_SPENT`; not the Veteran or the Sexton,
  which have rules of their own). Having shared a reading that points at evil doesn't count: the claim
  covers it, and a murder makes the town believe the victim's old readings more (Michael, Dec 22). 3% of nights the demon skips its top three. Among its top
  three that are close enough to choose between, it marks down a death that would prove too much: the town trusts a murdered soul's
  readings, so each death is judged by how guilty it would leave evil looking, on the readings
  already shared (Michael, Dec 10; playtest 73881, note 8).
  - **The same for every Demon (Michael, Dec 23):** "the general demon priority should be roughly the same for all demons,
    unless their specific mechanics demand otherwise." The Breathstealer picks its night victim by this list, and the
    Hexer uses it by day for whom to go near and which place to hex (`Evil.kill_parts`, `hex_worth`). Living alone doesn't
    draw the Hexer, since nobody sees it come or go. The random victim among a hexed place's regulars is its own mechanic.
  - **What evil hears in private counts just as it would in public** (Michael, Dec 23; `Evil.known_role`), for the kill and
    the Poisoner's choice. A gift told to evil, or a reading in it, weighs as if claimed before the town. The Demon
    counts a suspicion of evil as it would a public accusation; the Poisoner ignores it, as it does in public. A hint or
    a vague unease gives nothing. Evil counts what the team has pooled, not only what this one heard. Where a good person's
    private claim and a false public one differ, evil goes by the private one (Michael, Dec 24; only with "Good townsfolk may lie" on).
  - **An Augur it can work out is its first target** (Michael, Dec 23; `Evil.augur_target`): when a Hot on the Demon leaves
    only one person who could be the Augur. Its suspects take in everyone it shared a building with that day, the evening
    included.
  - **It passes over whoever was just poisoned** (Michael, Dec 24), so the poison isn't wasted. See "Night order" for the exceptions.
- **After a failed kill**, the Demon avoids trying the same door while a protector might
  still save the target. A living person glimpsed there, a living Warden claimant, or
  room on the script for an unclaimed Warden can keep the penalty in place. The Demon
  can reconsider once those explanations no longer hold (#1199). Unless the player's ward stopped
  it, it also shies from high-profile targets for the next few nights, fading as they pass.
  Anyone it glimpsed at a door the Warden held becomes a likely Warden.
- **Threats inferred from what evil knows (#1180, #1187, #1206):** the Demon gives less
  priority to a good reader it suspects is Delusional after a shared false reading with
  no known alternative explanation. If a living Poisoner can keep a strong ongoing gift
  misleading the town, evil may prefer recurring poison to a kill (Seer, Dowser, Magistrate,
  Night Watch, Confessor). The latter two use only readings evil can check against its own
  team's knowledge; neither establishes Delusion (#1403). Conversely, seeing an
  unclaimed good soul out firsthand can raise their kill priority as a possible walking
  gift. Hearsay and sightings through a borrowed face don't trigger that inference.
- **Poisoner sense** (Michael, Dec 22; playtest 32927): someone the poison would do nothing to tonight
  (a spent gift, judged from the claims evil knows of, or someone evil takes to be Delusional) is chosen only when
  nobody else is left. It always walks, since poisoning isn't an optional ability. It weighs the gift someone claims, before the
  town or to evil in private,
  not who has accused evil in public, told the town of seeing evil out, or shared a reading that
  points at evil. The Demon's kill weighs the first two. The Poisoner still leans to a suspected Warden
  from the second night, but does not know the Demon's later choice; the two can agree to
  poison and attack a suspected unspent Veteran (#1436).
- **On the block**, with no Scion fallback, the Demon backs any live counter-nomination
  (survival overrides cover) and may cast the vote that ties and clears its minion.

### Good people's safety lies

**Only with "Good townsfolk may lie" on, which players can't yet switch on** (Michael, Dec 24 and 26; `sim/safety_lie.gd`; `docs/design/good_lies.md`, section 6).
- **Who:** someone good, pressed before the town, with a gift the Demon would want. They either would have held it back, or were about to name it. The more confident
  they are, the likelier they lie. They never volunteer it.
- **What:** one of the Martyr, the Sexton and the Veteran, at random (Michael, Dec 26), that is on the script, that nobody they know of claims or claimed before dying, and that explains any night the town knows they were out.
  They tell no reading with it. A further hidden option for Clerk, Rumormonger and Surveyor bluffs and harmless invented
  readings, plus Magistrate and Psychologist, is implemented with its own switch off. The extra gifts are chosen only if safer than the true one. Magistrate says "shared" only about two good-seeming trusted people; Psychologist says none false only when it heard enough and trusts all speakers, never naming a pair (#1808, #1814).
- **When they'd name the gift anyway:** someone else claims it, four or fewer are left, or they hold a reading that points at someone or speaks for someone accused.
- **In private,** they repeat the lie to a Demonologist they don't trust, and tell the truth to one they do. A friend they told before keeps the secret while they live.
  Evil that was told the truth goes by that, and otherwise believes the lie.
- **Coming clean,** once, before the town: someone else claims the gift, they're seen out at night in a way it doesn't explain, a new reading points at someone or an old one
  speaks for someone accused, four or fewer are left, more voices are against them than for them before a vote, or they're about to hang.
  They also do when they choose to bring out what only their real gift explains: to accuse, nominate or clear someone with a reading, or to say why they were out at night.
  Until then they keep their real readings from the town, asked for or not, and each such choice costs them what it costs someone who hasn't claimed (Codex on #1512).
  Owning up to a modest lie earns scrutiny rather than near-conviction. A reading which told a particular listener nothing new
  (pointed at nobody and only cleared those they already thought good) is treated as modest for them, using their view when first heard (#1686). With good lies enabled, the judge allows a false modest claim to come from a good liar at lower likelihood than evil, unless the speaker stands by a contested claim through a meeting in which they could respond. A listener privately told one gift but hearing another public claim still uses the private claim, with extra suspicion (small for plausible hiding, larger otherwise). A later public correction removes that contradiction (#1800, #1815).
- **How often:** in 21 of 100 games with nobody playing (8 of 60 with seven people, 13 of 40 with ten).

### Decided and open directions (evil)

- **Evil backs into a bluff** in five cases:
  - **Its planned gift is taken:** if it hasn't claimed yet and someone else claims its gift first, it takes a
    spare from evil's bluff list (`switch_taken_bluff`, #390). With good lies off, a private gift claim already told to a townsperson prevents switching to another in public (#1816).
  - **Caught out at night:** pressed again about a night out, it may claim a walking gift that explains it, in
    private or at the podium. Only from its own spares; with none, it stays put.
    So it may, too, when asked about its gift in private after being caught with a gift that
    stays home for its bluff; if it doesn't, it refuses rather than hint at that one. About to
    claim before the town, its Insight decides, and a dull one still claims the gift that
    doesn't fit (`sim/caught_out.gd`; Michael, Dec 27).
  - **An excuse the town has been told can't be true** (a Changeling, the Confessor's summons, a Burden): it thinks better of it on
    its Insight, less the more the town suspects whoever said so, and a dull liar still blunders into it (`sim/denied_excuse.gd`;
    Michael, Dec 27). It minds a Changeling excuse with a Monitor on the script too, and more once somebody has claimed one, as a Monitor would know that no Changeling
    had walked (Michael, Dec 29). A Confessor excuse is ruled out when the credible standing Confessor account names someone else
    that night, or names a different place without remembering whom. If competing claimants remain, both must rule it out;
    evil also considers teammates' made-up readings it knows (#1715). A Burden claimed by a person evil knows is proven good accounts for that kind of Burden,
    even if the claim was told only to evil in private. Evil cannot newly bluff that kind, or any other once all Burdens in play are accounted for. It stands by an existing bluff rather than retracting it just because proof emerged (#1710).
  - **A deliberate double claim:** a Minion may take a gift it has heard someone claim, to cast doubt on them.
  - **Taking a claim back** (Michael, Dec 24; `sim/take_back.gd`; only with "Good townsfolk may lie" on, which players can't yet switch on). Evil gives up its claim
    before the town and claims another instead, once a game, when it's caught: seen out while claiming a gift that stays home; when the real holder
    has claimed and the town believes them (not over a double claim it chose); or when a reading of its own spoke against someone since proven
    good. It tries, in order (Michael, Dec 25): a spare from its own pool; a guess at a gift nobody has claimed, once more of the living good have claimed
    than haven't, though the real holder may then speak up; and, for a Minion, a gift someone good has claimed, on the same small chance as any other
    double claim. The new gift must explain every night it's known to have been out, or it stands firm. The sharper its Insight, the sooner it does it, and never while
    nominated. The old readings fall, whoever they named is relieved, and everyone who heard trusts it less, most of all those who had acted
    on the lie. Good people use the same act to take back a safety lie (below).
  - **Never to the Martyr,** unless it's in evil's own pool (Michael, Dec 31): only one whose bluff is already the Martyr declares.

  **Not going ahead:** switching just because another gift would serve better (closed unbuilt, Michael, Nov 20).
- **Throw a teammate under the bus** beyond what the override gives: a pressured minion
  distances itself; the demon goes along with town conclusions to build trust; deliberate
  Scion succession. Needs team utility, not just vote pivot. **[open]**
- **Evil's cover priorities:** arguing against a case on a teammate breaks cover while a
  vote that isn't close keeps it; words should be the cheap place to keep cover.
  **[decided]**
- **Evil stands by what it said at a meeting** (Michael, Dec 22; playtest 32927). Having spoken up for
  someone, it doesn't speak against them, nominate them or vote to hang them at that meeting, unless
  that saves its Demon from the block. Having spoken against someone, it doesn't speak up for them.
  Answering a case, it gives whichever of its two answers (its good self's, or evil's) agrees with
  what it said; if neither does, the case has changed its mind, and it stands by that from then on.
- **What anyone says before a vote fits how they mean to vote** (Michael, Dec 27; playtests 54667 and 76676). Meaning
  to vote yes, they don't speak up for the nominee; meaning to vote no, they don't speak against them. The words give
  way, not the vote. Someone who turns a case down as pointing elsewhere, but would still hang its subject, says so. A brief meeting reply also says when a case moved them but they still wouldn't hang the accused, even if the full reply begins with a clash or another suspect; evil is held to that public stance (#1757).
- **Evil reads as evil** (casting aspersions with no information; doubting sound
  deductions). Largely addressed by the shadow self; off the backlog as an item (Michael,
  Nov 18), kept as an ongoing concern.

---

## The town meeting

### How it runs now

1. **Testimony**, streamed speaker by speaker (`MindMeeting.testimony_step`): public
   claims (their own roll), readings, accusations through the accusation tiers. Silenced
   people say nothing. Public Burden claims in testimony, a nominee's Ill-Omened warning,
   and giving up an Unrequited love are now remembered by every listener present, including
   evil's cover. The same claim counts once unless it gives new information about the beloved
   or night; giving up a love counts as freely told even after a reading or sighting, and cannot
   be bluffed by evil (#1625, #1633). Public pressing about a secret errand counts Privacy once,
   as for a gift outing; private pressing is unchanged (#1623). **Reactive testimony:** when a statement names someone, claims
   their gift, or touches a clearing reading they hold, that person moves up the queue
   (once per meeting each). **Fading into the crowd:** once claims pile up, private people
   bide their time.
   - **Taking stock (#1073, #1103):** after testimony and before nominations, if
     yesterday's hanging was at least the second, a seeded daily draw can open a
     separate beat. It happens at most once per case. Up to three villagers say what
     they make of the hanging.
     Clear views go first, with dissent when available; silenced villagers don't speak
     or appear in the reaction strip. The player can call the hanged person evil or
     innocent, or let the meeting continue without taking a public position.
2. **Floor:** the player may present one prepared case to everyone (once per meeting),
   judged by the shared model for each listener.
   - **Demon-type declaration** (`game/demon_declaration.gd`, #131): on a script that deals
     both a walking Demon and a Hexer, `declare walker` or `declare hexer` (once a day)
     tells the town which kind it faces. NPCs don't judge it: every view weighs the
     evidence as if it were true (`LiveActivity.day_demon_share`). The first declaration is
     free; each change costs every living NPC 0.1 credibility
     (`Trust.CRED_DECLARATION_CHANGE`) and stays in their dawn track-record target. A
     one-kind script starts declared.
3. **Nominations, one at a time.** BotC limits: each person nominates at most once and is
   nominated at most once per day. The player may `nominate`, or `wait` to let the town
   nominate; `done` closes the meeting once a `wait` finds nothing. A failed vote cools
   off renominating the same person the next day (less so late in the game). Evil no longer
   nominates a rival just to rescue a teammate Minion with at least four in five voters already
   against them; it still tries to rescue its Demon. A Minion on the block can try to save itself,
   and evil may still nominate independently through its cover. A nominator no longer says they
   would rather hang someone else at that meeting (#1659).
   - **The player's nomination** rests on the **on-deck case**: the latest live filed case
     accusing that person. `#N` picks another filed case; `raw` (or having no case)
     nominates on the player's word at reduced credibility. A case not yet public is put
     to the town at the nomination. The menu shows each option before you confirm.
     Citing a case or card that's already public is free but adds nothing ("already
     public knowledge").
4. For each nomination:
   - **The nominator's case** (`MindMeeting.nomination_case`): up to two public reasons
     recapped, and the strongest private reason hinted or revealed, or a relay. Cited
     evidence can refresh attention and a graded nomination can lift the acting weight of
     its cards; recapping doesn't create a second receipt or independent source.
   - **The defence** (`MindMeeting.defend_self`): one or two moves from the case against
     them: *reveal* a walking gift to excuse sightings; *confess* a secret (good only); the
     Unrequited explanation where applicable; a good defender sighted only on nights they spent at home (framed)
     gives their account of that night instead (#134); against a reading, *red herring* (named in two+ shared Seer yeses),
     *pair_other*, *lying* (if confident) or *misled*; else a plea. Reveals, confessions
     and reading challenges enter listeners' ledgers as undoable claims and challenges;
     pleas and rival suggestions are speech. Defences only answer a sighting the nominee actually knows, matching its night and place; learning one sighting doesn't disclose the accuser's other sightings (#1600). A nominee with no better defence may say
     they are being framed if they suspect the nominator is evil or caught the main
     evidence as a lie. Evil applies the same test through cover, judging a sighting by where it has said it was, and neither uses it
     against the player's nomination (#1316). **Block safety:** while someone else is
     firmly on the block, defence reveals and confessions are damped. Evil uses its bluff
     and has no secret. Of the accuser's own night sightings of them, they answer only those they know of, night by night: told to the
     town, told to them in private, or put to them by the player (`_sighting_known_to_defender`; Michael, Dec 27).
   - **Podium press:** ask the nominee one public question about their role/readings, a
     night or a specific card, or pass. A silenced nominee can't answer. An empty
     Lookout can press an already-stated walking-gift outing on the nominee's own
     block that night. The Lookout result and card describe residents seen leaving home
     and those not seen leaving; the second list does not prove they all stayed in or
     account for visitors arriving from another block (#1201, #1399). A reading that calls the nominee evil can always be put to them, even when
     they've told the town everything (Michael, Dec 23; `Confront.town_reading`): they own the
     Mark, which counts, or deny it in words only. Calling the reader a liar costs them the
     reader's trust. A reading their defence has just answered can't be pressed again.
   - **Supporters:** bystanders can speak before the player's case or vote. They weigh what
     they know, what they risk exposing, and whether the nominee is in immediate danger.
     A Minion won't speak against its own Demon in this floor exchange, even if its
     good cover would; it may stay quiet instead. This isn't a rule about its ballot.
     With no reason of their own to give, they may back one the town has already heard
     (Michael, Dec 23; `MindSupport.heard_reason_against`, `heard_reason_for`): "I believe
     Greta's reading. It counts against Jory." It has to be someone else's, told before the
     town, and one they believe. Nobody weighs the reason again; it presses on the town as
     any bystander's voice does.
   - **The player's turn:** present one filed case about the nominee (it doesn't spend the
     meeting's Present, and it's judged as a case at the podium), or Clemency. The case remains available even after Proceed, up to the vote, if none was presented yet; presenting then restarts raised-hand indications (#1528). There is no
     bare statement for or against: speaking without a case only nudged the town (Michael,
     Nov 19).
   - **The vote**, in BotC order: clockwise from the seat after the nominee, nominee
     last. Up to three voters' explanations appear beside their standees as their votes
     land, and all spoken explanations still go to the log (#1204). Each voter compares suspicion + town pressure + execution priority +
     the player's own vote (scaled by credibility) + modifiers (relationship, a suspected
     nominator, a spare preference, a preference for whoever is already on the block, role
     reluctance) to a need: a base, lower for the confident, higher on Day 1, lower with
     paranoia and with each death. The vote's base need and the nomination bar and floor
     were lowered with the acting layer (Dec 16, #1059), since NPCs now act on a softened
     belief; a defender naming a suspect, and a good soul warming to an accuser, keep the old
     bar through a separate suspect-naming floor. A nominator commits to their own nomination. Evil votes
     react to the running count. They weigh how conspicuous an unnecessary no would be, how strong the town's case is (including public player cases they heard), and whether the teammate will hang anyway. A doomed Minion is worth less to save, but the Demon with no Scion fallback is always worth saving (#1802). **Tactical voting** is shipped (#1810): a voter who would hang the nominee but strongly prefers a still-nominatable suspect may drop out only once the count and remaining raised hands suffice to put the nominee on the block; they fill in if the vote is short and put a dropped hand back if necessary. Nominators, tutorial votes and evil saving its own are exempt in the relevant circumstances. Dropping out doesn't change the hanging threshold or earn no-vote trust, and the reveal's influence comparison accounts for the fill-ins. See [voting](docs/design/voting.md); peer pressure from the count is not built.
5. **On the block:** reaching half the voters (rounded up, the player included) puts the
   nominee on the block. A later nomination with more votes replaces them; a tie at the
   highest count clears the block.
6. Whoever is on the block at the end is executed, with **last words** at the gallows. A
   Martyr may die in their place.

**Meeting circle** (`ui/meeting_view.gd`): the living townsfolk's standees in a ring on the
hanging green at dusk (`ui/meeting_green.gd`; you at the bottom, a candle for your seat), with the
gallows in the middle. The nominee leaves their place and stands on it, under the noose, to show
what a nomination implies (Michael, Dec 25); the nominator is framed gold. The dark closes in as
votes are counted, and the torches flare when someone goes on the block. A gold hand sweeps clockwise counting votes: yes
voters step in with a numbered red token, no voters grey out; a tally shows the count
against the threshold, then the outcome. Before the player votes, confident yes voters
can raise hands early. Others raise hands as the count approaches, and near-threshold
voters may visibly waver. "Hands up" and "Votes counted" are separate tallies; the count
is still the actual vote, not a promise from an early hand. Evil raises early only if
both cover and real vote are sure yes regardless of the player's vote; the display does
not change voting decisions (#1390, #1396). A vote starting brings the circle back from the
map.

**Dead NPCs:** no ghost votes. Keep the door open to the dead affecting the game, e.g. a
final-day **Séance** vote. **[watch]**

### The trial in practice

The decided trial structure (`docs/archive/meeting_flow_plan.md`, M2–M4) is in play:
the nominator's case, defence, optional podium press, supporters, the player's case or
Clemency, and the vote, with last words if the nominee hangs. The nomination and its
outcome go on one card in Statements.

**Watch:** late urgency should make the town willing to act without producing random
lynchings. Good NPCs creating a final-day tie is left as is, as social dynamics working as
intended. Defence's old measurements were from the legacy judge; do not treat them as
current balance results. **[watch]**

---

## The town screen and presentation

- **New Case screen** (`ui/new_case_screen.gd`): opens on **Script Select**
  (`ui/script_select.gd`), each script a large card on a dark ground that lifts toward the
  player with coloured light behind it. The first, **Lesser Evils**, is the
  one to play after the tutorial: always seven townsfolk, and tagged "Recommended" until the
  player has won a case. Each card gives its town sizes and role counts, read from the script.
  Picking one opens its setup page: case number, town
  population, then the Friendly / Balanced / Spiteful Storyteller. Dynamic's page adds
  Reroll, which kinds of experimental role it may draw, and a Demon count (greyed out for
  now); Custom's adds the script editor and Load from File. "See the script" shows the
  sheet, with Play. New Case remembers the size, script, Storyteller, experimental choices
  and last custom script. (Michael, Dec 26)
- **First-case notes** (`ui/first_case.gd`; Michael, Dec 26): a player who has neither finished
  nor skipped the tutorial is offered it before their first case. In their first real cases,
  four notes each come up once: Minions (at the start), Traces (the first morning after a
  murder), Burdens (the first claim they hear) and the daily guess (the first one). Players
  with Past Cases don't get them. Settings can bring them back.
- **Diabologue** (`ui/wiki/field_manual.gd`): searchable in-game reference with sections,
  breadcrumbs and linked entries for the loop, evidence, gifts, Burdens and evil. Keep the
  relevant page aligned when a player-facing rule changes.
- **Title bar:** sun or moon, day and phase, Town / Case board / Notes / Roles / Help, case
  seed, More ▾ (New Case, Card List, suspicions, Diabologue, Settings, case-log export
  and exit actions), Debug (and Rolls, the live decision inspector). Settings can
  restore skipped travel, walk-to-talk and post-meeting suspicion prompts. Replay
  Tutorial lives in the Diabologue.
- **Town screen:** the painted map (top left), the townsfolk list (portrait, colour, claim
  icon, your pencilled guess, "at <location>" when visible; dead greyed), the compact
  profile; actions with a context line beside the log at the bottom. Every menu has a
  Close button. **Case notes** and **Roles** (every gift on the script, its icon and who
  has claimed it) are movable windows from either screen.
- **Painted map** (`ui/map_view.gd`): painted block bases, building sprites with signs
  (the Town Hall third on the Square), each townsperson's own cottage (the owner's colour at the
  door where there's no art; crossed out as crime scenes), roads with lamps, paper standees (busy ones marked, your
  conversation partner framed gold), night tint, zoom to a block. At dusk and night the street lamps
  and the buildings' windows light up; a dead person's cottage stays dark. Chimneys smoke for everyone
  living, wherever they are, and go cold when they die; mist lies on the river at dawn, cloud shadows cross by day,
  and about one day in four is wet, never the first (`ui/map_air.gd`). With each death the town grows bleaker
  (`ui/map_mourning.gd`): trees go bare, the grass dulls, window boxes wilt, another crow comes to the gallows, and
  the dead have black ribbon on their doors. None of it is evidence. Clicking a townsfolk row
  highlights their home, workplace, visible icon and known haunts. Block areas, streets, signs,
  lots, cottage spots and lamps live in the editable scene `ui/map_layout/map_layout.tscn`.
- **Artless playtest export** (#1494): separate Windows and Linux presets leave generated images and the two generated music tracks out of the pack, use initials and word markers instead, and retain the AI-assistance disclosure. The normal presentation is unchanged; see [export instructions](docs/release/windows_export.md).
- **Daytime conversations** (`ui/day_conversation_view.gd`): a visual-novel view with the
  speaker as a paper puppet and paced lines. The puppet's face takes on the line's mood (neutral,
  warm, harsh, concerned, sorrowful), and now and then they nod or raise their brows. When
  a line files evidence, a small numbered card marks it and points to the board. Talks and
  searches in a building or the Town Hall sit in its interior; the fires in the bakery, forge and
  tavern flicker and warm the speaker's near side. Homes and crime scenes keep the blurred map.
- **Headline notices** (`ui/headline_overlay.gd`): dawn, nightfall, deaths, nominations,
  executions, curses, burned totems and the end of the case, shown one at a time over the
  game; a click skips.
- **Shared profile** (`ui/profile_panel.gd`), on both screens: portrait, name in their ink,
  occupation and status, their claim with its icon ("Claims: Night Watch (to the town)" /
  "told you privately" / "Hinted at a night-sight gift"), trait bars, and **Your guesses**
  in red pencil (a role and a secret, each with a confidence: Flimsy / Maybe / Likely /
  Confirmed). Tabs: About, Their claims, About them; each entry links to its card. Profile
  receipts can be sent to the Workshop from here.
- **The log:** speaker portraits on speech lines, day headers, a raven on deaths, a card
  icon on new cards; card numbers open the card on the board.
- **Shared text system** (`ui/text_terms.gd`, `ui/text_formatter.gd`,
  `ui/rich_text_renderer.gd`): names and roles bold in their colours (good roles a reserved
  blue, evil a reserved red, ink variants on parchment), role icons and tooltips inline,
  light-ink icon variants on dark surfaces. Built for the log and profiles; cards are
  deferred (above).
- **Music and sound:** separate title, in-case and reveal music moods crossfade.
  The title loops *A Dragon's Lullaby*, a shuffled playlist runs through the case,
  and the grimoire reveal loops *Katabasis I*. UI and case-board cues mark actions
  and outcomes (e.g. a link or a successful filing); travel has surface-specific
  footsteps, with distinct phase, meeting and reveal cues. See the
  [SFX catalogue](docs/audio/sfx_catalog.md) and in-game Credits.
- **Papercraft skin** through one theme (`ui/theme.gd`): navy board, cream plaques, gold
  edges, framed paper, serif type; art sliced by `tools/slice_sheets.py`.
- **Dialogue composer** (`sim/dialogue.gd`, `sim/dialogue_voices.gd`,
  `sim/dialogue_presentations.gd`): presentation only. The simulation decides what is said
  (including evil's fabrications); the composer words it in a character's voice. It never
  sees world state or truth and draws no game RNG. All fifteen characters have voice packs;
  every voiced line keeps a canonical statement. Preview: `tools/dialogue_preview.gd`. Rules:
  `docs/DIALOGUE_DESIGN.md`.
- **Talking to a group** (3 questions split among anyone at the spot): tabled (Michael,
  Nov 18).

---

## Outcome tracking and scoring

- **Player influence, internal estimates (#1081, #1083, #1086):** the case records
  what listeners heard and how beliefs and ballots changed, then can estimate which
  supported votes would cross the line without measured player influence. The
  comparison keeps actual nominations and the player's ballot and retains evidence
  with an independent source. It omits unsupported comparisons and doesn't replay a
  town without the player. A changed vote isn't necessarily a changed execution.
  The reveal's final screen now shows it as the "Your hand in it" report beside the
  truth grid (#1109); it isn't a new score. In windowed play the expensive evidence-removal
  comparisons run at the reveal. The charts and other completed summaries appear at once;
  the votes and dependent stories wait, and an unsupported result stays unknown (#1240,
  #1241). See
  [player influence](docs/design/player_influence.md). The reveal's card-choice lines are a narrower comparison: keep all other player actions in place and change only the pick push on the actual good voter's ballot. Show only votes that really differ, not a claim that the execution would have changed (#1479).
- **Private theory:** profile guesses form a timestamped revision history, with copies
  frozen before votes, executions and nights for outcome diagnostics. The daily locked guess,
  rather than the latest pre-outcome profile copy, is used for the score. One candidate per evil identity.
  Opening a debug grimoire (or the debug overlay) disqualifies identification credit.
  - **The score uses the daily guess instead** (Michael, Nov 20; built Dec 24, `game/score.gd`): the last one
    locked in the daily evil-team guess window, judged by who was evil when it was locked. See
    [scoring.md](docs/design/scoring.md) and [grim_reveal.md](docs/design/grim_reveal.md#2a-the-daily-evil-team-guess).
- **The daily evil-team guess** (Michael, Nov 21; `ui/daily_guess.gd`): closing each day's
  meeting fades to a window with a Demon circle and one Minion circle per Minion in play, each
  with a type menu (the Demon's type is given on single-Demon scripts; the Demon picker crosses
  out its victims). The last guesses locked here are the verdict the grim reveal plays against;
  there's no end-of-game seal (it would give away the outcome). The window keeps its own locked
  guesses: Demon and Minion picks in the profile prefill empty circles, greyed, until confirmed,
  and it never writes back to the profile. Confirm, Skip, or turn it off for the case; it's also
  under More. No confidence marks. The Demon guess is limited: the first pick is free, then two
  changes a case, each confirmed in a dialog; Minion picks and types are free.
- **Results** distinguish identifying the demon, identifying a minion, saving the town and
  preserving good townsfolk. "Identified but lost" is descriptive partial credit.
- **Executions** log nomination, votes and explicit statements; the player's stance is
  `backed`, `opposed` or `mixed`. Earlier arguments aren't assigned causal responsibility.
- **`case_summary`** (`game/case_metrics.gd`, schema 2) adds `loss_hint`
  (`identified_not_persuaded`, `evidence_on_board`, `evidence_reachable`, `no_evidence`),
  night stats (kills, blocked kills, Warden stats), the execution list and good survival.
  The ending lists evidence that pointed at the demon.
- **Scoring system** (Michael, Dec 24; #1427; `game/score.gd`): after the grim reveal's last
  card and before its final grimoire, a score screen lists only objectives earned. It awards
  the final Demon hanged, good survivors on a win, Minions hanged, last locked guesses (including
  partial credit for the wrong evil type and unused Demon changes), deeds such as a held ward,
  a win with three alive and an information gift surviving, and optional conversation, haunt,
  judgement and rapport goals. Points are provisional and never subtracted. Guesses are judged
  at lock time, including Scion and Revenant history; opening the hidden grimoire forfeits guess
  credit but not other points. Past Cases saves the score with its rule version, never recalculates
  it on a later build, and shows no score for older/imported cases. Case quality and difficulty
  multipliers remain open. On a loss, the score screen and Past Cases now show a diagnosis computed from the player's board and last meeting: whether they had already named the Demon in their locked guess or a standing public accusation, the Demon or another suspect stood out, or false information misled them. Influential cards can be shown, or separately true evidence that never reached the board. It is an estimate, not proof that showing the cards would have won. Older saves without a diagnosis do not show one (#1533, #1557, #1606). When the board identified the Demon mostly by ruling out others, the diagnosis names those alternatives and the cards pointing away from them, starting with the player's last guess; otherwise it lists cards about the Demon. Each card pointing away from an alternative gets a reason where the model can supply one (#1741). Only traces actually left by the Demon count in that summary, not a matching Maniac or bystander trace or an unsearched scene (#1718). See [scoring](docs/design/scoring.md).
- **Why did the player lose?** Classify in playtests: wrong interpretation, missed
  accessible information, information never available, or failure to persuade. The logs
  can classify the first three; persuasion failures need the player's notes.

### Balance target **[decided]** (Nov 5)

A single-player game shouldn't sit at live BotC's ~50%: that would feel arbitrary. A
skilled player shouldn't win every case either. The point of playing good is "was the
world I theorised correct?", and the grimoire reveal is part of the payoff.

- **A skilled player names the Demon in 85–90% of cases and wins 70–75%.** That makes
  "won, given they named the Demon" about 80–85%. The rest are "I knew and couldn't get
  the votes" losses, which are the good kind.
- **Evil steering the town is a feature.** Coordination, misdirection and the town's
  wrong hangings are what make up for evil being outnumbered. Good NPCs shouldn't be so
  accurate that the player can ride along. What matters is that the steering is
  **visible**: a sharp player can see who pushed a wrongful hang.
- **A soft goal: about 1.5 wrongful hangings in a ten-person game** (Michael, Dec 29). **[tentative]** It isn't a gate, and it may be lowered.
  - **Why:** "a game where no one good is hung is usually not a very interesting game, and it should ideally only happen if it's mostly player-driven." In real BotC it's "exceedingly rare to end a game without
    any good executions".
  - **Why it may come down:** in BotC people often volunteer to hang, since the dead can still talk and it usually earns some trust. Here the dead have no voice and no ghost vote. "If 1.5 proves to be overkill … we can sand
    that down."
  - **First step** (Michael, Dec 29): "yes, let's start with 1 with a bot playing as our target." That's one good person hanged per game on average, over **all** the bot's ten-person games, not only the ones good wins (settled the same
    day). The soft 1.5 stays as the later goal.
  - **Tracked beside it:** how many of good's wins have no wrongful hanging at all, now about 7 in 10.
  - **Where it stands** (sweeps, ten people): 0.76 a game with the bot making cases (Dynamic, Dec 25, 499 games), and about 0.3 in the games good wins. With nobody playing, 1.23 (The Usual Sinners, Dec 29, 850 games).
  - **It pulls against the win target above:** with the bot, good won 96% of games with no wrongful hanging, 57% with one and 6% with two. Part of that is that games that go badly run longer.
  - No figure is set for the seven-person town.
- **The case shouldn't be over before the end** (Michael, Dec 29): "the underlying goal is just to make sure that the game doesn't become a forgone conclusion where the case is entirely solved and the player (and
  town) is just going through the motions on the last days." How the town's reasoning serves this is under [the direction](#how-the-town-should-reason-the-direction-michael-dec-28).
- **Arbitrary losses are bugs:** deals where no amount of reasoning finds the Demon, or a
  bluff that can't be broken (the walking-gift bluffs in the Nov 5 sweep).
- **Measuring against it:**
  - the passive control, a player who does nothing, is the floor;
  - an oracle bot (knows the grimoire, plays only legal moves with real evidence) is the
    ceiling the town and evil allow (`docs/archive/oracle_sweep_plan.md`);
  - the analyst bot stands in for a skilled player (Michael, Dec 29: "Update the bot's role"; it was called the floor before). "It's possible that I've been underestimating the bot, since ultimately it's powered by the
    same solver logic that drives the NPC concern. So it's possible that the bot's rate is closer to a well-played human than I gave it credit for."
    - **Better than a person:** it weighs the board with the same model the town uses, and at insight 1.0 it never misses a card.
    - **Worse than a person:** the things it doesn't do, under **Bot gaps** in [Tech and testing](#tech-and-testing).
    - `--insight` below 1.0 could stand in for a more ordinary player. Nobody has set a value for that.
  - logged human playtests are the check on how good a stand-in it is.
  - Sweeps report identification rate, win rate and win-given-identified against the
    target.
- Dec 25 sweep, analyst bot (Dynamic, ten people, 499 games): names the Demon 86%, wins 66%, against the skilled player's 85–90% and 70–75%.
- Nov 5 sweep, analyst bot at insight 1.0: names the Demon 72%, wins 53–55%, wins
  67–72% once it has named the Demon.
- Nov 14 sweep (1,000 paired seeds a cell, the earlier model): bot 65.8% (7 NPCs) and
  62.7% (10); passive 41.8% and 41.5%. With connections on: 63.8% and 41.0% at 7 NPCs,
  69.7% at 10-NPC bot on 300 seeds.

## Dev logging (required)

Every event goes to a JSONL log plus a readable transcript: world events, NPC reasoning
(claims, lies, votes, kill/poison scores, shared-model refreshes and deliveries,
overrides), suspicion and trust changes with causes, per-phase snapshots (including
shadows), and hidden state. With detailed logging on, a `.trace.jsonl` sidecar records
state changes (its viewer was retired Nov 19). Entry types and filters: README "Dev log"; `tools/trace.py`.

## Logic depth

- **The judge is exact, the judging is personal.** The shared model enumerates every
  world consistent with the setup, but each listener weighs the evidence through their
  own prior, trust, own readings and Confidence, and combines only what the connections
  model connects for them. NPCs judge the player's case;
  they don't search for theories, so they must not out-deduce the player.
- **Explainable:** every judgement can be traced (`workshop_*` entries in the trace
  sidecar, `suspicion` entries in the dev log, the decision inspector for rolls).
- Main risks: hidden state that multiplies the world count (see the cost model), and
  tuning sprawl. Keep the conclusion vocabulary small and weights in data
  (`sim/tuning.gd`).

## Teaching

- General rules over special cases ("gifts that choose a place send you out at night"; "a
  demon kill is strong evidence, not proof").
- **Guided tutorial:** a bespoke 7-person deal, with scripted behavior and coach marks
  through the opening days (`sim/tutorial_case.gd`, `ui/tutorial_steps.gd`).
  It teaches Lookout, asking about a night, the board, Workshop filing and nominations:
  catching Howell's false alibi is grounds to act, not proof he killed anyone. The
  tutorial can be skipped; after play has started, skipping removes the guide rather than
  replacing the case. Leaving early doesn't mark the guided tutorial as played (#1619). On Day 3 NPC nominations wait for the player's first nomination; the player may instead end the meeting and proceed to Day 4. This scripted hold does not apply to ordinary cases (#1595). See `docs/tutorial_steps.md` for the step format.
  Its beats are set; it needs polish (Michael, Dec 16). Michael rewrote its text on Dec 26 (#1515), and a play-through on Dec 28 found it still
  plays out correctly (#1593). Day 3 changed after that play-through (#1595, #1597).

## Tech and testing

- **Offline Judge Inspector (#1071):** replay a logged Workshop case to inspect
  listener beliefs, evidence and vote margins under the same case history. It can
  compare a supported tuning change against an unchanged replay; it withholds
  comparisons if the replay fails its checks. This is a developer tool, not a
  live Workshop feature. See [Judge Inspector](docs/judge_inspector.md).
- **Godot 4.7.2 (.NET).** The simulation core (`sim/`) is pure logic, separate from
  presentation, deterministic from a seed, runnable headless. `game/game.gd` is the command
  interpreter and state container; domain logic lives in `game/game_conversation.gd`,
  `game_meeting.gd`, `game_day_night.gd`, `game_screens.gd`, `game_board.gd` and
  `game_presentation.gd` behind one-line forwarders. It emits structured events rendered
  as text. The CLI, the in-engine UI and the bot share one command interpreter.
- **Solver backend:** the shared model's numerical kernel runs in C# (`workshop/cs/`,
  built with `dotnet build Demonologist.csproj`), the only solver since Nov 4. Rebuild C#
  after switching branches.
- **Golden capture** (`tools/golden_capture.gd`, `tools/golden_diff.py`,
  `docs/golden_baseline.md`): fixed seeds captured and diffed against the
  CI baseline at `--tol 0`. A sim-neutral change must be identical; a behaviour change
  re-records the baseline.
- **Autoplay bot** (`tools/autoplay.gd`): plays through the same commands a human uses and
  sees only what a player sees. `--passive` is the control (does nothing). Without it the
  player is the **analyst bot** (`tools/analyst.gd`): a neutral juror reads the board
  through the shared model, ranks suspects, builds Workshop cases greedily, nominates and
  votes. `--insight F` makes it miss a share of cards. `--results` +
  `tools/compare_runs.py` pair seeds.
- **Bot gaps** **[decided]**: the bot doesn't offer wards or Lookouts, ask about others for
  haunts, or search for totems. Since M4 it presses nominees
  at the podium; `--pre-m4` keeps the earlier policy for A/Bs.
- **Tests:** `python3 tools/run_gd_tests.py --godot <exe>` runs every suite and checks
  failure text (some scripts exit 0 on failure); `tools/ci_fast_suites.txt` is the PR
  list, subject to CI change classification. Use setup-only fixture search and scoped
  decision draws for scenario suites; do not rely on a seed's incidental later choices.
  Fixed cohorts and historical regressions are separate cases; see the Tests rule in
  `CLAUDE.md`.
- **The earlier belief model** was removed in purge phase 3 (Nov 18). For a comparison,
  run it from the branch `archive/legacy-belief-final`.
- **Speed:** `tools/replay_54875.gd` (opening timings and a profile), a late-game probe
  (seed 42, Days 3–4) and `tools/profile_c0.gd` (solver stage timers).

---

## Ongoing priorities

Ensure that these remain true (Michael, Dec 16):

- **The player has enough influence** without being handed the case.
- **A stated reason makes a vote understandable.**
- **New gifts and Burdens stay explainable** under the same evidence rules.
- **What the player knows never directly affects how NPCs deal with each other** (Michael, Dec 31: "let's just set a general rule that what the player knows should never directly affect NPC-to-NPC interactions").
  *How Seneschal reads it, not Michael's words:* an NPC may still act on what it did or heard itself, such as having told the player its gift, or having heard the player speak at a meeting.
- **Speed and memory stay within acceptable ranges.**
- **NPCs don't out-deduce the player,** while keeping their own proactive agency.
- **Metagame thinking stays reasonable,** for NPCs and the judge alike. NPCs can lean on how
  games are likely to play out, but they shouldn't know the exact mechanical or Storyteller
  odds of things happening.
- **The town works without the player but can be steered by them.** It still hangs on most
  days and doesn't turn into sheep, and a player's case can change the outcome.
- **A loss is explainable in hindsight.** At the grimoire reveal, the player can see how the
  case could have been solved and why the town went wrong.
- **What NPCs say matches what they believe and do.** Stated reasons, votes and reactions
  agree, and every lie has a logged reason.

## Roadmap

In order (Michael, Dec 16):

1. Live external playtesting.
2. Smarter evil.
3. More roles.
4. NPC questions.
5. Good NPCs' lies.
6. Full Storyteller integration.
7. Adding sound (core interface, town, meeting and ending audio now shipped; see the live queue for what's left).
8. Portrait animations.

`BACKLOG.md` and its companion files are the live queue, not this overview. The previous
roadmaps and before/after measurements are historical.

Uncommitted areas include larger or procedural towns, expanded player tools,
meta-progression and evidence chains.

## Open questions

- ~~Is an unlimited Lookout too strong?~~ Settled (Michael, Nov 17): the Lookout watches who
  leaves a block, not who arrives.
- How many clues per day feel right (1 vs 2 player actions per phase)?
- Persuasion economy beyond trust (how pressure sours NPCs).
- ~~Keep the 7-person town until the core loop reliably works.~~ Settled (Michael, Nov 16;
  refined Dec 16): the core loop works. The 7-NPC town is the introductory experience (the
  guided tutorial and early cases); the 10-NPC town is the core experience.
- ~~Does the Lamplighter's every-block route make the gift too easy to confirm, now that
  nobody else passes through a block?~~ Settled (Michael, Dec 28): no. Being seen out only shows that
  they walk, and evil bluffing it gets the same cover.

---

## History and measurements

Condensed from the dated build notes. Bot numbers are good wins out of 150 games, seeds
1000–1149 unless noted; "passive" is the do-nothing control.

**Rollout stages** (all built): 1. foundation (structured events, traits, schedules, the
gift question, trust, BotC nominations, toolbox); 2. the town talks (NPC conversations,
provenance, evil coordination, approaches, pressure and paranoia); 3. the case board
(conclusions, templates, evidence classes, diminishing returns); 4. full UI (map, board,
profiles, then the papercraft skin, painted map, meeting circle and full-screen board);
5. geography and confrontation, partly (roads, drops, causal traces, press, the walking
Warden; named alibis and Framer planting remain).

**Early playtests (3 cases, 2 players; then 90028):** gradual reveal works; wasted actions
searching empty places (fixed by day visibility); players expect evidence chains (open);
players read social patterns that were coincidence (open: visible evil coordination); evil
is the most forthcoming (a player-led nomination of the true Seer passed 7/8: now the
supporters step of the meeting plan); vigil is strong; poison as inversion (director
item); players want to cite cards in meeting statements (built).

**Playtest 13473** (10 townsfolk): led to homes spread evenly, Insight-scaled Seer picks,
withholding cards, fake Surveyor variety, benched flavour secrets, overlap and group
elimination templates, Scion-safe deductions, habitual haunts, unseen counts.

**Oct 18:** all roads joined; off-route replaced the night two-places template; the talk
rework (timeframe questions, offers, learned haunts); corroboration between cards; filing
vs weighing; new statuses; NPCs owning their lies; fear as cover; a vigil deterrent tried
and removed; quick fixes (Medium hearths, Warden doors, Martyr reluctance, the demon's 3%
unpredictable night, "night 0" wording).

**Oct 19:** shadow good self; citing reasons, accusation tiers, hints and follow-up;
Mediums' shared menu; readings before the kill; meeting flow steps 1–2 and relays;
full-screen case board, filters, right-click menus; social bars; recent sightings and
firsthand work sightings; shared text system steps 1–3.

**Oct 20:** TUNING.md audit; tentative social retuning and dialogue ideas; text-system
handoff (card extension deferred); playtest 61251 notes; cases-instead-of-proofs decision.

**Oct 21–23:** playtest 61251/25923 fixes landed; the Case Workshop experiments and the
case-reasoning plan; the exact possible-worlds evaluator (`CaseEval`) replaced template
proofs for presentations.

**Oct 23–25:** the legacy migration (card adapters, fallback logging), then a deliberate
hybrid: shared judge for evidence, native social sim. Soft testimony ended "impossible"
belief refreshes; meeting refreshes were queued. Role-check fixes took a late-game
meeting entry from 95 s to 6.5 s. Playtest 22485: the town executed the Demon on Day 2.

**Oct 26:** Codex batch 3 and a Claude batch: headline notices, the sleepwalk excuse,
"doubt the report instead", Workshop feedback (clash headline, collateral, idle
assumptions), the streamed meeting.

**Oct 27–30:** role definitions (`sim/role_def.gd`, `sim/roles/`); the Seer's red herring
as an exact weight; `sim/tuning.gd` as the single home for numbers (TUNING.md replaced by
`tuning_catalogue.md`); Codex batch 4 (23 items, volunteered night sightings at meetings);
the live decision inspector; destination-only vigils; nomination and evil tuning; the
evidence rework (profile receipts, 3:1 token and scent traces, second traces, the
circumstantial hub); all 15 voice packs; the social trust pass (rapport and credibility,
directional Confidence, Warden credit); the listener prior changed from reading suspicion
as a probability to exp(1.5 × suspicion).

**Nov 1–3:** the legacy belief system retired in phases (`sim/deduction.gd` split out; the
shared model takes over reasons, defences and doubt; legacy effects, the switch and the
fallback removed; `sim/argue.gd`, the link templates and `link` / `conclude` deleted); the
analyst bot; dialogue batches 5–7 (voiced presentations, greetings, the last `[PH]`
lines); the C# solver kernel (slices C0–C3); `game.gd` split into four helpers; the
golden capture in CI.

**Nov 3–4:** the Tavern's evening gossip and the Town Hall; scripts, the script editor and
the New Case screen; five new town gifts (Augur, Chronicler, Coroner, Magistrate,
Registrar), the Surveyor rework and the public-only Dowser; meeting plan M1 (peer role
gossip) and M2a (player nominations on a case, reactive testimony, crowd fading, block
safety); Nov 4 playtest fixes (evil aware of your promises, Scion-aware cover).

**Nov 5–9:** the overnight balance sweep and its tooling (`docs/balance_sweep.md`;
every run since is in `docs/archive/project-docs/sweep-archive.md`); the meeting plan's
M2c–M4 (supporters, the player's turn, resistance lines, the courtroom stage, the bot
policy); premises steps 0–3 (#81–#95; no outcome change in the A/B); attention-level
recency (#96); the background soundtrack and the bespoke papercraft map; demon types
steps 1–3 (the Hexer and day presence, #105–#111); the evidence catalog.

**Nov 10–13: the belief-model rethink** (`docs/belief_model.md`). The why breakdown
(#119, #121) showed presenting public cards could lower suspicion of the subject, and
Tally's silent-bot cells showed presenting cases worth about nothing to winning. Fixes
valid under any design: an accepted "lying" challenge keeps the clash (#123), a person's
own home alibi is lie-aware (#124), the spoken stance follows the belief's direction
(#126), challenge contests (#132), sighter contests (#135, which took back #124's drop),
evil's Gravedigger bluff (#136), self-sightings (#139), Medium relays (#140), the graded
test (#142). The demon-type declaration (#131) and the bot's cross-check cases (#137).
Lantern's offline prototype (#129), then the connections model in game behind a switch
(#141, #144, #145, #146, #148).

**Nov 13–16:** playtests 44542 and 97626 (Michael's first with the switch on) and the
triage (`docs/archive/playtest_triage_2026-11-13.md`), all of it built in #149–#162:
stored-case rules, caching and the buy-in fade (#150–#153); "Already heard" and
"suspicious" pressure (#154, #155); the Breathstealer hunts (#157); the player-side
Workshop fixes (#159); the NPC behaviour batch and the switch turned on by default
(#160, Nov 16); the approach scene, the Lovers partner proof, the Augur's sightings hint
and the canvas drag (#162).

**Bot baselines over time** (legacy rules, active vs passive where measured):

| Change | 7 townsfolk | 10 townsfolk |
|---|---|---|
| First measurement (7 only) | 33% vs 16% | – |
| Consensus cap, visibility, window-only sightings (300 seeds) | 99/300 vs 47/300 | – |
| New roster, secrets, two sizes | 57 vs 18 | 43 vs 15 |
| Death-tied night suspicion, Sleepwalker 50% | 55 vs 14 | 40 vs 17 |
| Playtest 13473 fixes | 61 vs 12 | 38 vs 13 |
| 13473 follow-up pass | 58 vs 11 | 42 vs 16 |
| Vigil deterrent removed, ask by timeframe (Oct 18) | 41 vs 8 | – |
| Citing reasons / accusation tiers (before → after) | 43 → 44 | 35 → 39 |
| Shadow self, step 5 (off → on) | 57 → 50 | 41 → 43 |
| Readings before the kill (300 seeds, 2000–2299) | 106 → 111 /300 | 87 → 95 /300 |
| Meeting flow step 1 (nominator's case) | 49 → 54 | 37 → 37 |
| Meeting flow step 2 (defence moves) | 53 → 49 | 37 → 26 |

**Since the purge** (seeds 2000–2011, C# backend; 12 seeds is noisy, one game is 8
points; `docs/handoff_log.md` Nov 3):

| Setup | 7 townsfolk | 10 townsfolk |
|---|---|---|
| Passive | 4/12 | 2/12 |
| Analyst bot, insight 0.6 | 5/12 | 3/12 |
| Analyst bot | 7/12 | 6/12 |

Passive runs moved a lot with each later change (M1, chunk 2/3 roles, M2a's reactive
testimony). From Nov 5 the overnight sweep measures 1,000 paired seeds a cell:

| Sweep (commit) | 7 bot | 7 passive | 10 bot | 10 passive |
|---|---|---|---|---|
| Nov 5 (`a0d9641`) | 55.0% | 34.0% | 52.6% | 40.1% |
| Nov 9, after recency (`dc2418c`) | 59.3% | 35.9% | 55.2% | 39.0% |
| Nov 14, after the hunt (`9b2ca88`) | 65.8% | 41.8% | 62.7% | 41.5% |
| Nov 14, connections on (`9b2ca88`) | 63.8% | 41.0% | 69.7% (300 seeds) | |

The full table, with every run, is `docs/archive/project-docs/sweep-archive.md`.

Other measured effects worth keeping:
- **Death-tied night suspicion** (10 townsfolk): Lamplighters hanged 57% → 43%, Veterans
  49% → 33%, Sleepwalkers 58% → 40%; Wardens unchanged (48%). Most remaining walker
  hangings follow the bot's nominations after the walker hid its gift.
- **Insight-scaled Seer picks** (10 townsfolk, demon in the pair): night 1 41% → 30%,
  night 3 62% → 43% (random 24% / 34%).
- **Flavour secrets benched:** innocent night walkers per night 1.01 → 0.89 (7) and
  1.47 → 1.13 (10).
- **Habit strength:** at 60% of idle hours the bot found fewer people and won ~8 points
  less at 7 townsfolk; 40% is back to baseline.
- **Shadow self:** evil "off the crowd" 82% → 34% (7) and 69% → 29% (10), against good's
  13–15%.
- **Readings before the kill:** a Medium finds an untold reading at a demon victim's
  hearth 28% → 41% (7) and 23% → 32% (10).
- **Outcome tracking validation** (pre-roster): active 53/150 vs passive 25/150; demon
  identified in 84/150, both identities in 29/150, 36 identified-but-lost.
