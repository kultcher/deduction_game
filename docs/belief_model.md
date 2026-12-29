# The belief model: connections, not attention

Nov 10, 2026 · Claude-Lantern, Claude-Quill and Claude-Bailiff, with Michael · consolidated by Bailiff, Nov 13

**Status (Nov 18):** built, and the only belief model. Phases 0–6 are done: the connections
model is `workshop/connections.gd`, on in play since #160 (Michael, Nov 16: "commit to the
connections model"; golden `baseline_a713ca5`, then `baseline_bb6f01c` with #162). Purge
phase 3 (Nov 18) removed its switch and the earlier model with it
(`docs/archive/connections_purge_plan.md`), and phases 5 and 7 deleted the refresh-only code and the
pre-CaseEval engine; the earlier model is on the branch `archive/legacy-belief-final`, for
comparisons.

**Where this came from:** the claude.ai Project doc `belief-model-direction-2026-11-10`,
moved into the repo on Nov 16 (Bailiff). Every earlier table, the Phase 4 prototype spec and
the dated decision logs are in `docs/archive/project-docs/belief-model-archive.md`. The
open items now live in BACKLOG.md, section 6; the handoff log has each step's PR notes.

**Reading it:** the spec and results were written while the switch was off, so "today" and
"today's model" below mean the earlier model, since removed.

## The problem

Michael:
- It's hard to tell when a presentation actually mattered, and when the NPCs had already reached the right idea and the player was just on the same page.
- So the gap between bot and passive win rates may be mostly an extra good vote, vigils and traces, not the player making connections.
- Three things to solve:
  1. NPCs may be too smart.
  2. Insight and attention backfire in unintuitive ways.
  3. The player can do little with public facts, which are most of the game's information.

**What the evidence showed (Nov 10).** NPCs aren't too smart at winning; they're too smart at reading evidence. Each runs the full solver over its view, so cards connect themselves, and a case built from public cards has nothing left to supply. The view holding those combinations was unstable (the Day 4 Kiran case in playtest 12926 made two of four good listeners *less* suspicious), and a clash was often thrown away rather than counted against whoever's story failed. Single cards are weak; combinations carry the game. Bounded *belief* was never the original decision: in Oct 23–25 the migration decisions said attention should "limit what an NPC can explain in a reply, not what it believes".

**Positions that stand:**
- NPCs model a person's uncertainty, not a perfect reasoner.
- Only a listener's own readings reaching "strong" alone is fine: the game is combining and cross-checking.
- With both demon types on the script, night sightings being a misdirect is intended.
- **Guardrail:** NPCs must not become sheep. The player's theories should hit harder, but NPCs keep their own ideas and can disagree. Votes shouldn't collapse to "unanimous except the nominee" or "only the nominator voted".
- **The town being right is not the aim by itself** (Michael, Nov 12). Sometimes good needs to be wrong so the player can lead it. Results say what changes, not whether the change is good.
- **Soft aim:** legwork (vigils, wards, searches) and meeting play (presenting, nominating) should contribute about equally to a skilled player's edge. Today presenting measures as about zero.

## The design

The limit on an NPC moves from *which cards it reads* to *which cards it weighs together*. Settled by Michael between Nov 10 and Nov 12; the reasons are in the archive.

- **Every card counts alone,** at its single-card value, always. Nothing is ever out of view, so nothing can be evicted. *(Retired as a rule, Michael, Dec 28: it no longer limits new designs. What stays is its reason: a good case of the player's must never make someone less suspicious. The game still works this way.)* Claims, confessed secrets and profile cards are context: they explain other cards without joining sets together.
- **Built-in pairings:** cards that mean little alone are always read with their partner, for every NPC (a night's movement cards, a Confessor's reading of that night among them since Dec 23; an Augur reading with that day's sightings; a Psychologist reading with its statements; a trace with profile cards; two or more claims of one gift).
- **The core:** each NPC weighs its firsthand knowledge together with whatever is worth more next to it than apart. The bar follows Insight (Michael, Nov 17): 0.8 for the dullest NPC, 0.1 for the sharpest, in a straight line between, at every town size (it was 0.4 for everyone). See "Insight sets the core's bar" below.
  - The seed is its own readings, the night holding a Night Watch's or Lamplighter's own reports, and a night it was wrongly sighted ("he says he saw me out, and I wasn't").
    - *Built (Michael, Nov 21; landed with Burdens, #547):* the wrongly sighted night leaves the seed. See "Firsthand means only what the NPC itself read, saw or did" below.
  - Each candidate is tested against the seed only, so order can't matter and the core can't snowball.
  - Rebuilt at dawn. A newly heard card is tested when it arrives, so an NPC can catch a lie the day it hears it.
  - A presentation never edits the core. What the seed proves alone stays proved.
- **Presented cases** (the player's, and an NPC nominator's cited cards) are connections, weighed jointly and scaled by trust in the presenter.
  - They're re-weighed at every refresh, with no accepted or rejected state.
  - Old cases fade (× 0.5 a day) rather than being pushed out by a cap. Presenting a case again restores its weight, never above full.
  - A case overlapping the core merges with it, so one that clashes with the listener's own readings scores low by itself.
  - A challenge acts only inside its own case. The exception (Michael, Nov 18, option C): the
    player's "failed gift" call also counts as testimony, an honest doubt on that reading
    everywhere ("Poisoned, not lying" below).
- **No per-teller bundles:** evil's stories are generated to cohere, so a bundle doesn't catch a liar.
- **Combining:** each card counts once; a connection adds only its interaction (joint minus the parts). Then one common shift so P(evil) sums to the evil count ("A for sure, then B or C", never four people at 70% in a two-evil town). *(Retired as a rule, Michael, Dec 28: "misguided on my part". The game still works this way.)*
- **The demon-type declaration** is the player's call alone, at a meeting, at most once a day; single-demon scripts start declared.
  - **Walker:** the nights are strung together into one movement connection.
  - **Hexer:** the day evidence goes live, and night sightings count little against the Demon.
  - **Before a declaration:** each night is read by itself.
  - Changing the declaration costs 0.1 credibility with every NPC.
- **Insight is out for v1.** It may return later as one dial: the core threshold, or a second ring.
- **Smaller points:** a presented copy confirms a card was said but never replaces trust in its teller. The premise type changes what's asked, not how cards are weighed; the declaration is the one premise that changes weighting.

## Phase 6 spec: the connections model in game (Lantern)

Nov 12 · read against main `9e69144`. Michael answered its four questions as recommended (Nov 12); the answers are folded in below.

- **Switch off** (removed in purge phase 3): the earlier model. During the build golden stayed identical at every PR with the switch off; since #160 golden is captured with it on.
- **Switch on:** one number changes, the chance an NPC gives each person of being evil at a belief refresh. Everything after it is today's code: suspicion, votes, nominations, who to hang first, trust.
- **Attention stops limiting belief.** The Insight card limit still decides what an NPC cites and explains.

### The switch

Was `Tuning.Workshop.CONNECTIONS`, on since Nov 16 (#160), and removed with the earlier model in purge phase 3 (Nov 18). `--connections` is still accepted, and ignored, by autoplay and the replay tools so old commands run; `--legacy-model` stops with a note. A log without `connections` in its `case_start` was played on the earlier model, and the replay tools stop on it.

### Single cards and pairings

- "Held" is what it is today: source doubt, hearing weights, relays and cards the NPC rejects from its own knowledge all run first. A rejected card has no value.

| Pairing | Read together | Context |
|---|---|---|
| A night | that night's sightings, home alibis, Night Watch reports and Lamplighter counts | the named people's claims and confessed secrets |
| An Augur day | every Augur reading that day, and that day's sightings (the evening's too, if a reading is of the evening) | claims, known work schedules |
| A Psychologist reading | the reading and its two statements | none |
| A trace | the trace | profile cards |
| A Coroner's list (Dec 25) | the list, and that Coroner's earlier word on whom it chose | readings that name the dead person, a Gravedigger's of them, claims to the gifts on the list, a burden the dead person claimed |
| A double claim | every claim of one gift, when two or more people claim it | the other held cards that name a claimant, except night and trace cards |

- **A double claim** (Michael, Nov 16). Alone, a claim says little; two claims of a gift only one person holds say that at least one claimant lies, which neither card says by itself. The claims are read together, beside every other held card that names a claimant, so what else is known about one claimant moves the doubt onto the other. In `test_double_claim` (a good listener, two others claiming Seer): the rival claim takes them from 2% and 33% to 17% and 57%; a reading implicating the second then drops the first to 6%; a reading clearing the first instead takes the second to 79%. Night and trace cards stay out of the context (the movement items read them). Today it seldom fires: evil bluffs gifts that aren't in play, so none of 19 measured games (seeds 1-10 at 10 NPCs, passive and bot) had a double claim, and golden doesn't move. It is there for bluffs that back into a claimed gift (BACKLOG, "Evil backs into a bluff").

| Declaration | Nights | Traces | The Hexer's day evidence |
|---|---|---|---|
| None (a script with both kinds) | Each night by itself; the Demon's movement is the 50/50 mix | With profiles | Off until "Hexer" is declared |
| Walker (declared, or walker-only script) | All nights and traces as one always-on movement connection (today's reading) | In the movement connection | Off |
| Hexer (declared, or Hexer-only script) | Each night by itself; sightings count little against the Demon | With profiles | On, as one always-on day connection |
| Hexer-only script with a Maniac (experimental) | All nights and traces as one, as for a Walker: the Maniac walks, the same person every night until they hang | In the movement connection | On, as one always-on day connection |

- The always-on connections never merge with the core or a case.
- **#135's sighter contest and #139's self-sightings apply inside a night.** A sighter reporting on several nights is doubted night by night (one fact across nights again under Walker). The 10% "am I the Sleepwalker?" doubt applies per night; being wrongly sighted on two nights is rare (1 in 410 listener-dawns).

### The core

As in the design above. Membership is fixed within a day except for newly held cards and a change in the firsthand cards. What the firsthand cards prove alone (within 0.5% of 0 or 1) stays proved, and the others share what is left of the evil count.

#### Insight sets the core's bar (Michael, Nov 17; Option A)

A card or pairing joins when it is worth more next to the seed than apart by at least `Connections.join_bar(listener)`: 0.8 log-odds at Insight 0, 0.1 at Insight 1, in a straight line between (`Workshop.CONNECTIONS_CORE_JOIN_DULL`, `_SHARP`). Insight never connects public cards that don't touch the listener's own knowledge; only the core's bar moves. The judge doesn't read Insight, so it stays out of the judge's cache keys.

Measured before the build (mock branch, 10-NPC towns, seeds 1-10, 10 passive and 10 bot games a setting, each NPC's last belief of each day):

| Bar | Cards linked (passive) | Days with a link |
|---|---|---|
| 0.8 for everyone | 0.3 | 1 in 5 |
| 0.4 for everyone (before) | 0.6 | 3 in 10 |
| 0.1 for everyone | 1.8 | 1 in 2 |
| 0.8 → 0.1 by Insight: dull NPCs (under 0.4) | 0.25 | 1 in 4 |
| 0.8 → 0.1 by Insight: sharp NPCs (0.7 and over) | 1.0 | 2 in 5 |

- **Borderline links:** at the loose end, about 45% of new links are under 0.25.
- **Solving early:** no change at any setting. In passive games about 1 good NPC in 17 is fairly sure of the Demon (0.7) by the second day, and about 1 in 80 near-certain (0.9), at every bar.
- **How well good NPCs pick out evil** doesn't move with the bar on average. A single loose bar lets dull NPCs catch up with sharp ones; the bar by Insight keeps them apart.

### Stored cases

- **What is stored, per listener:** the case's cards, premise, challenges, presenter and day. That covers the player's presentations (public or private) and an NPC nominator's cited cards, for everyone who hears the nomination.
- **Weight:** trust in the presenter × 0.5 per day since it was presented (with #153, between 0.5 and 0.9 a day by buy-in: the more the case's cards, standing alone, move that listener, up to 0.7 log-odds). Under 0.05 it stops counting. A revision replaces its earlier version, and a "suspicious" premise halves the weight.
- **Reused cards don't stack (#150), per presenter.** It goes by the cited cards, not the premise.
  - A case citing every card of an earlier one, and counting at least as much, takes its place.
  - A weaker one leaves the earlier case in place and adds only what is new, so the cards keep the larger of the two weights.
  - A case sharing only some cards adds nothing for what the earlier one already put together.
  - Cards the movement connection holds add only what they say next to the case's other cards.
- **"Suspicious" pressure (#155; #150 used the held-back half):** how far the case's cards, alone and together, lift its subject for the average listener, × 4, up to 0.5 at a meeting and half that in private, once per filing. NPC nominators' cases fade by buy-in like the player's (Michael, Nov 14).
- **With the core:**
  - A case sharing a card with the core is judged with it as one set. The core's part counts in full; what the case adds is scaled by its weight. Older cases merge first.
  - Otherwise the case adds its interaction, scaled.
- **Cards a case brings become held,** and keep their single value after the case fades.
- **Challenges, inside the case:** "lying" changes no reliability, and adds the player's word that the teller is evil and the reading false (`SharedLedger._add_lie_word`; Michael, Dec 27) unless the case accuses that teller, its own item, read as context by whatever is weighed with that reading. "Misled" and "failed gift" discount the reading inside the case's set only.

### Combining, normalising and caching

- Standing suspicion + every item's value + what the core adds + what each case adds, then one common shift to the evil count. People fixed by the public record or the NPC's own knowledge stay fixed.
- **P(Demon):** computed the same way, for logs and tools only.
- **Caching:** each value is redone only when its cards, hearing weights, trust in a teller it involves, a death, execution or attack, or the declaration changes. Values are measured against dawn suspicion, so a kept value is exact all day. Everything is redone at dawn.
- **Cost bar:** at or below today's refresh on the same states, counting redone items.

### What changes with the switch on

| Today | Switch on |
|---|---|
| Attention (Insight limit, recency) | Picks what is cited and explained, not what is believed |
| Spillover damping | Off: people a case didn't touch don't move, by construction |
| Headline reading | Off (Insight is out for v1) |
| Reading challenges on everything the NPC believes | Inside their own case only |
| A "lying" challenge's floor under its teller | Kept, scaled by the case's weight |
| Source doubt, rejected cards, hearing weights, relays, belief to suspicion, votes, the hub, replies, the bot | Unchanged. **Known gap:** a reason may cite a pairing the model didn't weigh (polish, later) |

### Where it plugs in

- `workshop/connections.gd` is pure: view, case, listener and the core's memory in; chances, a breakdown and new memory out.
- One call site, `Jury._consequences_eval`, on the refresh path.
- Memory lives in `n.workshop_state.connections`. `Ownership._refresh` commits it, and the cached input carries it.
- The breakdown goes in the `workshop_ownership` trace for the why tool.
- The offline prototype harness is gone: the module is the game's own now. Exercise it with `tools/case_slate.gd` (the case benchmark slate) or `tools/autoplay.gd` (whole games).

### Build order

Small PRs; Bailiff merges. Every PR: golden identical with the switch off, its own suite with the switch on, a handoff-log entry.

| Step | Adds | Status |
|---|---|---|
| 1 | Switch, module, single-card values, normalising | **Merged, #141** |
| 2 | Built-in pairings, the three declaration rows | **Merged, #144** |
| 3 | The core | **Merged, #145** |
| 4 | Stored cases: player's and NPC nominations', fading, merging, challenges inside, "suspicious" halving | **Merged, #146** |
| 4b | Stored-case rules: reused cards don't stack, the movement connection isn't counted twice, "suspicious" pressure | **Merged, #150** |
| 6 | Caching: identical beliefs with the cache on and off; timing against today | **Merged, #151.** Halves a game; the cost bar is not met |
| 4c | Buy-in fade (triage 4.3) | **Merged, #153** |
| 5.2 | The Workshop's "Already heard" note | **Merged, #154** |
| | "Suspicious" pressure from what the cards point at | **Merged, #155** |
| Default | `CONNECTIONS = true`, seed fixtures found by search, legacy-mechanics tests pinned | **Merged, #160 (Nov 16)** |
| End to end | The seven prototype criteria through the module on fresh passive seeds, and a new human log | **Not done.** Tally's Nov 14 cells stand in for the paired part (below) |

## Phase 6 results

### Step 1 (#141, merged Nov 12)

- In game agrees with offline to within 0.00001 (22 listener-dawns, 3,771 values).
- **Finding:** today's "before" side leaves out the public record, and the judge on no cards includes it. So cards are measured against the judge on no cards, and today's "before" side is kept for the shift that becomes suspicion.
- **The prototype still holds on main `559a201`:**
  - No collapse, and vote shapes hold.
  - Separation at day 4+, today against the prototype: 0.50 / 0.52 (7 NPCs) and 0.39 / 0.44 (10 NPCs).
  - At 10 NPCs, the changed votes put seven more evil nominees on the block.
  - Seedless listener-dawns from day 3: 7 of 34 (7 NPCs) and 19 of 85 (10 NPCs).
- **Cost is setup, not weighing:** about 9 ms for a new card combination at 10 NPCs, against 0.24 ms for a kept one. `CaseEval`'s compile cache (32 entries) overflows in one refresh, so the model's own cache has to sit above it.

### Step 2 (#144, merged Nov 12)

- In game agrees with offline to within 0.00001 (210 listener-dawns). The comparison caught the tool keeping rejected cards; that is fixed.
- **The Hexer factor is read in one place:** every judgement runs with it off, and the day connection's value is its cards with the factor on minus off.
- **Both recent fixes work inside a night,** in today's direction. Under step 2 alone, Odette's view of the evil Constance was 0.42 against today's 0.66. That gap is the missing core (step 3).
- **"Connects little" in practice:** Fenwick and Jory reach 0.41 and 0.28 on the bluffing Hollis, against today's 0.70 and 0.50. Exposing him is left for a case to make.
- **Declaring changes little in passive Hexer games:** a Hexer call adds 2–3 points on the Hexer from day 4, and a wrong Walker call costs 3–8. That is about what today's model does, so the expectation that a declaration matters much more under connections isn't met here. The day connection leans slightly *away* from the true Hexer (−0.04 to −0.12). Not traced.
- **Codex's fixes at merge:**
  - All of a day's Augur readings are one item with that day's sightings, so a second reading no longer loses them by card order.
  - Known work schedules are the Augur item's context.

### Step 3, the core (#145, merged Nov 13; Lantern)

- **Golden** is identical with the switch off (Bailiff: full suite 146/146, two golden captures identical to `baseline_6a22cac`; Codex found nothing).
- **Against the prototype:**
  - With `--legacy-seed` the tool's output is identical to before (896 cores).
  - In game against the tool: 482 listener-moments, and seeds and members agree in all of them. Chances agree to within 1e-7.
- **Two differences from the prototype:**
  - **The seed is a little wider.** A pairing that holds the listener's own reading seeds the core (its Psychologist reading with its statements, its Augur day), so Psychologists now have a core. At 10 NPCs, seedless listener-dawns from day 3 go from 19 of 85 to 9; 7-NPC games don't change.
  - **The test leaves out what a pairing's context says alone.**
- **The wrongly sighted night** (measured before merge, as agreed): rare in passive play, at 3 of 469 listener-dawns, where it moved no chance more than 2 points. On the known games, read as the walker-only scripts they are:

  | Listener on the sighter | Today | With the seed | Without |
  |---|---|---|---|
  | Odette on Constance (evil; invented the sighting) | 0.66 | 0.66 | 0.52 |
  | Edda, a real Sleepwalker, on Constance (good; saw her truly) | 0.22 | 0.18 | 0.15 |
  | Constance on Hollis (evil; invented a Medium relay) | 0.93 | 0.92 | 0.92 |

  Under Walker the movement connection is never tested, so without the seed Odette's own reading never meets that night. With it, her chances match today's.
- **Cores in 22 passive games** (stored cases left out):
  - From day 3, 23 of 37 listener-dawns at 7 NPCs, and 49 of 94 at 10, have a joined card.
  - 11% and 6% of tested items join.
  - Separation at day 4+, today / step 3 / connects everything: 0.47 / 0.50 / 0.47 (7 NPCs) and 0.39 / 0.47 / 0.53 (10 NPCs). *(10 NPCs was 0.45 before step 4's baseline correction.)*
- **The large sets are movement seeds:** a seed holding the movement connection weighs a median of 55% of held cards together (up to 69%), the rest 34%. That answers step 1's open point about the 69%.
- **Distance from today, from day 3:** 59% of chances are within 5 points of today's, and 15% differ by more than 20 *(55% and 17% before step 4's baseline correction)*. The largest are whole reversals (Greta on Odette, seed 929: 0.88 today, 0.04 now). That one is traced below; the rest aren't, and the distance isn't split between steps 1–3.
- **Traced: Greta on Odette, seed 929, day 4 (Lantern, Nov 13).** The gap is today's attention limit, not the core. Odette is the good Lamplighter; Bart is the Demon, bluffing Night Watch.
  - **Today (0.88):** Greta reads 28 of her 44 cards. They include Bart's two "saw Odette pass Chapel Hill" reports on the kill nights and a Seer red herring on Odette. Both sightings of Odette on night 0 are among the 16 left out.
  - **Either of those two flips it:**

    | What Greta weighs | Odette | Bart |
    |---|---|---|
    | The 28 cards she reads today | 88% | 24% |
    | … plus Agnes's true sighting (Odette on the Square, night 0) | 69% | 31% |
    | … plus Kiran's relay ("the dead Lian saw Odette on Chapel Hill, night 0") | 4% | 95% |
    | All 44 cards, today's judge | 0% | 100% |
    | Connections (walker-only script, so every movement card is one connection) | 4% | 99% |
    | The two night-0 sightings and nothing else | 0% | 61% |

  - **Why night 0 is so strong:** the movement model's Demon never leaves home on night 0 (no kill), and a Minion goes out a quarter of the time by one route. Seen in two places that night, Odette fits only a real walking gift. Bart's own reports then place him at both kill scenes.
  - **In the game:** Greta voted to hang Odette and against hanging Bart on day 4; both votes tied 3–3, and Bart hanged on day 5. The other good listeners already had Odette low under today's model.
  - **Two things it turned up** (open items below): the relay was the evil Kiran's invention, meant as a frame, and it clears its target; and the sighter contest cut Kiran out, so his invention counted as the dead Lian's word.
- **Cost, switch on, golden seed 692:** today 92 ms a refresh, step 2 293 ms, step 3 411 ms. A day's first refresh makes about 50 judgements (10 NPCs, day 3); a seed holding the movement connection is the expensive case. Caching is the last step.

### Step 4, stored cases (#146, merged Nov 13; Lantern)

- **Checks:** golden is identical with the switch off (5 seeds); the fast list passes (54 of 54); a capture with the switch on runs clean. (Bailiff at merge: full suite 149/149; golden identical twice; a switch-on capture of all five golden seeds runs to the end with no script errors; Codex clean.)
- **Codex's two fixes at merge (Bailiff):**
  - A stored case's challenges also go on the judged case's `reading_challenges`, as today, so a challenged reading drops out of the Augur crossing and the Psychologist corroboration inside the case.
  - Storing an NPC nomination case queues each listener's refresh. Before, a silenced nominee (no defence to refresh anyone) could leave the vote on beliefs from before the case.
- **In game against the tool:** 15 logs, 586 listener-moments, 1,934 stored cases (516 the player's). The same cases count, in the same order and at the same weights, and chances agree to 0.000004. The bot never challenges, so challenges inside a case are tested by the suite only.
- **An error in steps 1–3, corrected (switch on only).** The model's baseline is a judgement on no cards. In play, a case with no cards reads every day card on the view for "who was near each silencing"; a judgement with a card reads only its own. So in a game with a silencing, every item's value carried the difference, once per item.
  - Found on bot seed 962: presenting "Kiran is evil" took Greta on Kiran from 0.91 to 0.55. It is now 0.93 to 0.93.
  - Six of the 22 passive games have a silencing. In those, chances within 5 points of today's go from 51% to 63%, and separation at day 4+ from 0.46 to 0.53 (today 0.46). The other 16 games are unchanged to the last digit. Step 3's figures above are corrected in place.
  - Not re-run: step 2's Hexer-game figures (1 of those 16 logs has a silencing).
- **A correction to the prototype's arithmetic:** a movement card cited by a case was taken off twice when the core holds the movement connection. It moved 4 of 93 dawn rows and 27 of 158 vote rows.
- **What a presentation does** (six bot games played with the switch off; 18 cases, 72 listener-presentations, all walker-only scripts):

  | | |
  |---|---|
  | Target's chance, mean | 0.54 before → 0.68 with the brought cards held → 0.70 with the case weighed |
  | Presentations that brought a card the listener didn't hold | 57 of 72 |
  | The case's own part on its target | up over a point in 29, down in 1, within a point in 42 |
  | A presentation lowering its target by over 2 points | 0 of 72 (before the baseline correction: 10 of 34, by up to 36) |
  | Presenting the same case twice | identical in 72 of 72 |

  Most of what a presentation does here is bring cards. The joint weighing adds about 2 points on average, and up to 2.2 log-odds.
- **Criterion 1 (people a case didn't touch move ≤ 3 points) on these games:** 18 of 72 are over, the largest 38 points.
  - In all 18 the brought cards do it by themselves, before the case is weighed. A new night card is read with its whole night or the movement connection, and a target who becomes near certain takes an evil place from everyone else.
  - The case's own part does it in 2 of 72, both one case (seed 963, "Agnes is evil").
  - The prototype passed this on 12926 (three cases, 13 listener-presentations, largest 2.8 points). Nothing tuned.
- **NPC nominations as cases, passive games:** separation at day 4+ with them is 0.50 (7 NPCs) and 0.48 (10), against 0.50 and 0.47 without.
- **Cost, switch on, golden seed 692:** 424 ms a refresh (411 at step 3, 93 today).

### The Why report and where the time goes (#148, merged Nov 13; Lantern)

From playtest 44542 (Michael's first with the switch on). Logging and profiling only; the stacking question is untouched.

- **The Why report now explains the connections result.** With the switch on it reads the breakdown the refresh stored, and the one before it; nothing is re-run, and today's stages (attention, change of view, already held, headline) are gone. Per person it shows every part of the chance before and after, the case's weight in its parts, the case's cards alone, the core, and suspicion as stored (it can go below zero; the game reads that as 0).
  - On 44542 it matches Bailiff's replay: Greta on "Fenwick is good", chance 32% → 18%, suspicion +0.07 → −0.18, the case weighed together −0.68 at weight 0.50.
  - On #40 ("Odette is suspicious", the same four cards) it says Odette stays at 34% and the cards, weighed together, fell on Fenwick (−0.34 at weight 0.25).
  - **Cost:** 19 reports took 14.7 s and now take 2.5 s (about 0.4 s for the first listener of a case, 0.09 s for each of the others).
  - **Codex's fix at merge (Bailiff):** a person proved by the listener's own knowledge (or settled by the public record) has their chance set outright, so the report shows a "settled outright" part and the parts still add up.
  - **Bailiff at merge:** full suite 150/150, golden identical twice, switch-on capture of all five seeds clean, Codex clean.
- **Logs say when the switch was on** (`case_start`), and the replay tools turn it on from that; `--connections` covers older logs. `replay_log.gd --time` and `--profile` show what each command cost.
- **Where the time goes in 44542** (this machine; Bailiff measured 4.3, 7.5 and 2.6 s for the last three):

  | Command | Switch off | Switch on | Refreshes | Judgements (time) | Repeats with the same answer |
  |---|---|---|---|---|---|
  | `gossip` | 0.8 s | 3.9 s | 17 | 268 (3.1 s) | 45 (0.4 s) |
  | `present 39` | 2.0 s | 3.3 s | 10 | 168 (1.6 s) | 118 (1.1 s) |
  | `nominate odette #40` | 2.2 s | 5.4 s | 19 | 307 (2.8 s) | 307 (2.8 s) |
  | `press role` | 0.2 s | 1.9 s | 9 | 163 (1.5 s) | 147 (1.4 s) |

  - A refresh makes about 17 judgements at 9–11 ms each, nearly all one card's own value. The time is setup per set of cards.
  - A repeat is a judgement the same listener already made that day with an identical answer. A per-listener cache would skip those: all of the nomination's, nine in ten of `press role`'s, two thirds of the presentation's.
  - A cache can't skip a set seen for the first time. `gossip` has 212 of those (2.6 s), 76 of them core tests (1.2 s). That part needs a cheaper judgement, not a cache.

### Stored-case rules (#150, merged; Lantern, Nov 13–14)

Triage 4.2 and 4.4, with two calls Michael made that evening. Switch on only; golden identical to `baseline_4a1a075` with it off.

- **The rules** are in the spec above ("Reused cards don't stack"). The Hexer's day connection needed no change: a case never included it.
- **44542:** #40 "Odette is suspicious" cites the same four cards as #39 "Fenwick is good". Before the rules it counted them again (Greta on Fenwick 18% → 14%); now Fenwick stays where #39 put him (Greta 18%, Hollis 13%, Jory 19%, Kiran 22%). #89 on day 2 holds those cards and one more at a higher weight, so it replaces both.
- **A case's own target moves little** under either rule (per-case table in the handoff log). In six bot games 4.2 changes no chance by over a point, and 4.4 changes the target's by over a point in 9 of 72 listener-presentations (largest 12).
- **"Suspicious" pressure was zero with the switch on** since step 4 (it read a number only today's model fills in). Restored. #40 gives Odette +0.005: those cards say almost nothing about her.
- **The fade (4.3), measured, not built.** Chance Fenwick is evil at dawn of day 2 under 0.5 / 0.7 / buy-in: Greta 24 / 22 / 20%, Hollis 19 / 17 / 15%, Jory 33 / 30 / 27%, Kiran 37 / 34 / 31%. 0.7 takes back 2–3 points of the overnight rise and buy-in 4–6; the rest is other cards arriving overnight. Buy-in: a case keeps 0.5–0.9 of its weight a day, the more the further it moved that listener. Michael picked buy-in (Nov 13 evening); built in #153.
- **97626 no longer replays faithfully after #149** (passive play moved), so its figures are from before that merge.

### Caching, step 6 (#151, merged; Lantern, Nov 14)

- **Each listener keeps the judgements it has made,** keyed on what a judgement reads (the judged cards, the listener's firsthand knowledge and trust in people, deaths, the day), not on the whole input.
- **Beliefs are identical:** 28,644 kept answers judged again across 12 games, none different; both playtest logs give the same suspicions and dev log with the cache on and off.
- **Timing, cache off → on, switch on:**

  | | Off | On |
  |---|---|---|
  | 44542 replayed whole | 193 s | 96 s |
  | 97626 replayed whole | 282 s | 144 s |
  | 44542 `nominate odette #40` (day 1) | 6.5 s | 3.2 s |
  | 44542 `present 89` (day 2) | 7.8 s | 3.7 s |
  | 97626 `present 145` (day 3) | 11.4 s | 7.1 s |
  | 97626 `nominate jory #145` (day 3) | 10.1 s | 5.0 s |
  | 44542 `gossip` (day 1) | 4.8 s | 4.4 s |
  | A night (97626 `vigil square`) | 18.2 s | 11.8 s |

- **The cost bar is not met.** What remains is sets judged for the first time: new cards, and everything at dawn. A first-time judgement is 9–25 ms with no single dominant part. Options, not built: single cards judged for all listeners from one world table a day; dawn's refreshes spread over the night screen; skipping core tests whose cards and seed didn't change.

### Buy-in fade (#153, merged; Lantern, Nov 14)

- **The rule** is in the spec above ("Weight"). Nothing is stored: the rate is read again at each refresh.
- **One difference from what #150 measured:** the move is the case's own cards standing alone, not what it added after the reuse rule, so a repeat of the same cards fades like the original.
- **44542, in the game.** Chance Fenwick is evil at dawn of day 2, 0.5 a day → buy-in: Greta 24 → 20%, Hollis 19 → 15%, Jory 33 → 27%, Kiran 37 → 31% (18, 13, 19 and 22% the evening before). The case keeps 0.86–0.9 a day for these four.
- **It applies to NPC nominators' cases too** (Michael, Nov 14: keep it so). A case can now count for up to 28 days, against 4.

### The Workshop's "Already heard" note ("No new info" until Dec 22; #154, merged; Lantern, Nov 14)

**Replaced Dec 28 (Michael):** the badge now shows how much of a case is old news as a percentage (`game/case_news.gd`; DESIGN "82% old news"). Of the notes below, only "still presses" is shown. The rest is history.

Triage 5.2 with Michael's five rulings of Nov 14. Switch on only; nothing is computed or shown with it off.

- **Where:** on the Test juror's strength chip ("Moderate · Already heard"), with the full sentence in its tooltip. The strength itself is unchanged.
- **How:** the game's stored-case rules run for a neutral listener who holds only this case's cards and the cards of the player's public cases, without the watch record. No NPC's knowledge is read.
- **The notes:**
  - never "Already heard" if any card is one the town hasn't heard;
  - "Mostly heard" (Michael, Dec 22; `mostly_heard_note`) when at least half the case's strength is already heard and what's left would earn a lower grade than the badge;
  - "Already heard" when every card is public and together they add under 0.2 log-odds for anyone, when a public case of yours today already holds these cards, or when the public record settles the subject;
  - "Adds no new belief, but still presses X" for a "suspicious" repeat;
  - "Refreshes your day-D argument" when the same cards were put to the town on an earlier day.
- **Limits:** a bigger case on a later day gets no note even if its extra cards add little; "still presses" shows only from 0.15 pressure (#155); the "settled" note is untested.
- **Not checked against the playtests' own case numbers:** neither log replays faithfully on main after #149 and #152. Wording is Michael's to settle.

### "Suspicious" pressure (#155, merged; Lantern, Nov 14)

Michael: "suspicious" is the early-game tool and should have a solid chance of making someone who is holding back reveal something; about 0.3 from one basic incriminating reading. Switch on only; the switch-off rule is unchanged.

- **Why:** under connections the held-back half was only what the cards add together, so a lone reading pressed by exactly 0 (44542's "Odette is suspicious": 0.005).
- **For scale:** a press in conversation is +0.35, a nomination +0.4, one disclosure tier about 0.65, a hidden gift-holder's lock at a meeting breaks at 0.7, and pressure loses 40% a night. A basic case plus a nomination now lands at about 0.7.
- **Measured** (six fresh 10-NPC games, a reading from someone with no claim):

  | Case | Pressure at a meeting |
  |---|---|
  | Dowser "1 evil of these 2" | 0.26–0.32 |
  | Seer "yes" on a pair | 0.12–0.14 |
  | Dowser "1 evil of these 3" | 0.01–0.07 |
  | Dowser "1 of 2" and a second Dowser clearing the other | 0.18–0.33 |

- **Not measured:** an Archivist reading, a claimed teller (it will press harder; the cap is 0.5), and the playtests' own cases.

Full tables are in the archive.

## What earlier phases established

Full tables are in the archive.

- **Phase 0 (Tally's silent-bot cells, 7 NPCs, 200 paired seeds).** Presenting cases is worth about nothing to winning: bot against no-present −3.0, z −0.9. The bot's edge is its nominations (+9.5, z 3.0), which crowd out evil's, and its vigils, wards and searches (+10.5, z 2.9). Passive towns win about 40%. The no-present cell is the reference to beat.
- **Phase 1 fixes:**
  - **#123:** an accepted "lying" challenge keeps the clash.
  - **#124:** a person's own home alibi is lie-aware.
  - **#126:** the spoken stance follows the direction of the belief change.
  - **#124 caused a ~5-point drop.** Evil's fake sightings framed good stay-at-homes. #135 fixed it by weighing the sighter in the clash (in a world where the sighter is evil, a sighting counts at 0.15), and took the whole drop back: bot 64.5%, no-present 62.5%.
- **Phase 2:** the declaration (#131). Phase 5 had the bot declare (#137), and fixed a cache bug that kept declarations from reaching movement scores.
- **Phase 3 (Quill's interaction table).** It confirmed the 0.4 threshold: the pairs fall into two clusters, and 0.4 is where the second starts. Interactions roughly halve at 10 NPCs.
- **Phase 4 (Lantern's offline prototype, #129).** All seven acceptance criteria pass at 0.4 with fade 0.5:
  - People a case didn't touch move ≤ 3 points.
  - Hollis catches Kiran's lie.
  - The Day 4 case doesn't backfire.
  - Vote shapes hold.
  - Cost, cached.
  - Nothing moves without a reason.
  - The largest set judged together stays under 50% of held cards.
  - The core test checks pairs only. A three-card test would have pulled Lian's reading into Hollis's core (0.23 → 3.8); no fix was proposed.
- **Phase 5 (Tally's cells).** Neither switch moves win rate measurably. Cross-check cases fire in 13% of games, and 195 of 200 games are unchanged. The declaration is worth about +3.5 on Hexer games (z 1.5). The bot calls a Hexer right only 54% of the time; every miss is "walker".
- **Challenges:**
  - **#132, contest:** a clash's strength is the grounds' trust against the reader's. True grounds now land more often than false ones in every mode.
  - **#142, the graded test, content-only:** role-checked gifts (Archivist, Gravedigger and others) were invisible to the graded test. Now they're checked, with Marked registrations excluded. A lying challenge on true grounds lands 40% at 7 NPCs and 27% at 10, up from 20%; false grounds land no more often.
  - **The accepted cost:** a lying challenge against an honest reader already under suspicion lands 35%, up from 19%. Michael: "the player should be able to make that mistake and have it have a real cost."
  - **Not solved by a rule:** misled and failed gift rarely land on honest mistakes (3–12%). To the listener an honest mistake and a lie are the same cards.
- **Fixes from playtests (Nov 11–12):**
  - **#134:** framed defenders no longer contradict their own night account.
  - **#136:** evil's Gravedigger bluff follows what the town believed.
  - **#139:** a good NPC's sighting of itself on a night at home counts against the sighter, with the 10% Sleepwalker doubt. Poison breaks gift readings only and never invents a plain sighting.
  - **#140:** an evil Medium bluffer's relay no longer proves them a good Medium.
  - **#143:** a gift-holder who owned a night out no longer refuses it in private.
- **The Kiran refresh gap** (61% → 29% in 12926) doesn't reproduce on main: the update and the judge agree within 2 points over 402 pairs. Challenges are untested there, since the bot never challenges.

## Standing decisions not covered above

- **Playtesting:** the switch is on in every build since #160. Logs record whether it was on (`case_start`, from #148), and the replay tools follow the log.

- **The declaration's default ("walker by default"?) and the bot's Hexer call** are on hold until the connections build and Michael's playtests (Nov 12). No change to the bot's thresholds until then.
- **The no-present sweep cell may declare the demon type** (Nov 12).
- **NPC nominators' cases:** no faster fade or cap yet. Revisit if up to nine live cases per listener shows up as a problem in play (Nov 11).
- **For playtesting two-kind games:** dynamic scripts deal one kind by default, so put both the Demon and the Hexer on the script (script editor, Demons).

## After the build (Nov 14–16)

- **Tally's paired cells, Nov 14** (`docs/archive/project-docs/balance-sweep-report-2026-11-14.md`):
  connections on against off was level at 7 NPCs (bot −2.0, z −1.3; passive −0.8, z −0.5)
  and +5.7 at 10-NPC bot on 300 seeds (z +1.9). No sign of herding in the vote shapes.
  Passive games took about 3× longer; 10-NPC bot games about 35% longer.
- **Committed as the default** (Michael, Nov 16), on those cells and the absence of any
  major issue. #160 flipped the switch and re-baselined golden.
- **Triage 4.6, the day connection leaning away from the true Hexer** (Bailiff, Nov 16):
  not reproduced on main `f568543`. Over 8 passive Hexer games (75 listener-kills) the
  Hexer factor's own arithmetic gives the true Hexer +0.02 log-odds on average: weak, not
  biased (+0.09 when the hexed place is one the listener knows as the victim's, −0.06 when
  it's an unlearned haunt). A per-person floor for unlearned haunts scored 0.00, so it
  wasn't kept. The limit is that nobody sees the Hexer at the hexed place in passive play
  (its presence share there 0.23 against 0.19 for others).

### A listener's own nights at home (Lantern, Nov 17)

Beadle found that an evil Medium's invented relay of a listener, out on a night the
listener knows it spent at home, counted almost nothing against the relayer. Two reasons:
the listener's home knowledge reached only the role check, not the movement model, and the
sighting contests set their balance from the listener's own view, where a sighting it knows
is false has no honest explanation. That cancelled the relay's weight against its teller.

- The workshop bridge passes the nights a good listener knows it spent at home as
  knowledge (`view.own_home`, like the known haunts: never in the ledger, ownership,
  citations or the world domain). Inside the movement model only, each becomes a soft
  alibi, "I know I was home on night 1" (`LiveActivity.own_home_cards`, `FlagKnownSelf`):
  the listener out that night is possible only by its self-doubt, which is the
  Sleepwalker's 10% when that secret is on the script, and the own-reading error
  otherwise. Each Rumormonger reading the listener holds, however learned, moves the 10%,
  weighted by the reading's route trust (`SourceDoubt.sleepwalk_doubt`, applied in
  `SharedLedger.prepare`): named for the Sleepwalker it rises, to
  at most a coin flip (`SLEEPWALK_CHANCE`); another pair or another secret, true, would
  rule the listener out, so it falls. The role fits' "am I the Sleepwalker?" mix reads
  the same value (`own_home.sleep_doubt`). The routes check skips it, so it never makes a night impossible, and it's
  added only when the listener holds some night evidence.
- The sighting contests take their balance from what an outsider could know: the same
  profiles with the known-home cards left out.
- On the searched cases in `tools/test_own_night_knowledge.gd`, the invented relay now
  raises the relayer by 16 points (it was 1), a planted street sighting by 21 (it was 20),
  and a Sleepwalker honestly seen out still stays about even on the sighter (+1).

### A relayed sighting's teller is its relayer (Lantern, Nov 18)

The sighter contests doubt a sighting by its teller's alignment: in a world where the teller
is evil, the sighting may be invented. A Medium's relay used to name two tellers, the dead
source and the relayer. But the dead never told it: a Medium learns what they knew and never
said, firsthand, so only the relayer can have invented it. With both counted, the two-sighter
cap (`SIGHTER_CONTEST_MAX`) could keep the dead and drop the relayer, and an invented relay
was weighed as the dead's honest word. Now a relayed card's only teller is the relayer, as a
relayed alibi's already was.

- **Seed 100029** (`test_relay_bluff`, which #216's change in play moved onto it): Hollis, the
  Demon bluffing Medium, relays the dead Jory seeing Merrin out on the night Jory died. Merrin's
  sighters were Fenwick, Jory and Hollis; the cap kept Fenwick and Jory, and Hollis's relays
  took him from 0.83 to 0.46 for Nisha. With the relayer contested they no longer clear him.
- Seed 929 (Nov 13), the case that found it, is the same shape.

### A reading heard only second-hand may be the passer's invention (Lantern, Dec 24; Michael, Dec 23)

Evil can tell the town that the dead confided a reading they never gave (`Evil.dead_invention`). The
judge took it as the dead soul's own words, whoever said it, so a lie told by the Demon was blamed on
the dead. On seed 3003 (Quill), Lian, the Demon, gave the late Nisha an Augur reading; Isolde, the real
Augur, took Nisha for the liar at 87%.

- Now, in a world where **everyone** who passed the reading on is evil, it says nothing: not what it
  reads, and not that its reader holds that gift. It's one rule for the living and the dead, though evil
  only invents for the dead today. A Medium's relay has the same rule (Michael, Dec 28): where the Medium is evil, the
  dead person's reading is the Medium's invention, whoever else passed it on (`RoleConstraints.relay_masks`).
- `SharedLedger.passers` decides who that is, from what each hearing records
  (`passed_on` on the receipt, there only while it's second-hand). Hearing it from its reader, before or after, makes it theirs. What the
  player presents counts as the player heard it.
- `heard_in_public` can't stand in for "heard from the reader": a late relay before the town sets it too.
- The doubt goes to the passer, so an honest one who repeats a false reading is suspected for it. That's
  meant: the listener can't tell who made it up.
- There, nothing in the judge may turn on it: the test makes up a reading of each kind, passed on by one other
  person, and every town where they're evil must weigh the same as if it had never been heard.
- **Night Watch lists** (Michael, Dec 23), and a Confessor's summons or a Monitor's quiet night, count
  through the movement model, so there whoever passed one on is contested for it beside its reader
  (`LiveActivity._sighting_contests`, `passers_of`). That covers what it says of the passer too: a
  watcher's own list never speaks of the watcher, but an invented one can clear whoever invented it.
- **Lamplighter counts and Monitor reports** (Michael, Dec 23) say nothing either where everyone who passed them on is evil
  (`LiveActivity.packed_passers`; the kernel's `ListMixPassers` and Monitor tables).
- **Not covered:** the reader is still taken to have been out on that gift's round the night the reading names.
- `tools/test_second_hand_readings.gd`; seed 3003's inputs are in `tests/fixtures/seed_3003/`.

### "Was my reading poisoned?" (Lantern with Quill, Nov 17-18)

Michael's direction: no half-doubt, no new number; more doubt when the clashing source is
trusted. Built (Nov 18) as the prior only:

- With a Poisoner possible on the script, each of the listener's own readings carries the
  chance a Poisoner picked it that night as an honest doubt (`SourceDoubt.derive`, with
  Quill's `ReadingChallenges.poison_chance`: zero with no Poisoner or one known dead,
  otherwise the minion places over the script's minions, over the good people it could
  have picked; the night is the reading's own, or the night before a day reading).
- The judge does the rest. It mixes the reading as genuine and as broken by how well each
  fits everything else, so a reading that fits shrugs the doubt off, and one a trusted
  teller contradicts gives way; a teller already suspected explains the clash, so less.
- **Why not the clash-gated form first built:** feeding the judge π / (π + bad), a doubt
  already conditioned on the clash, counted the clash twice (seed 51: a 25% doubt moved
  Constance from 22% to 75%; the prior alone, 10%, moves her to 54%). It also needed clash
  detection and an extra refresh (11-31% more capture time).
- **Measured** (`tools/test_poison_self_doubt.gd`, constructed on seed 692, Poisoner on the
  script, π = 5%): a trusted teller's clashing card, heard at half weight, lets the own
  reading clear Hollis less (1.9% → 3.8%) and blame the teller less (40.7% → 40.0%); against
  a suspected teller it gives way slightly less; a teller who agrees moves Hollis half as
  much; no Poisoner, no doubt.
- **For dialogue:** `SourceDoubt.self_doubt(n)` gives an NPC's current doubt about each night
  of its own readings, from its last applied refresh. Since Nov 19 it is the judge's posterior
  (below, "Was my gift turned?"); this prior stays readable as `SourceDoubt.self_doubt_prior(n)`.
- **Strong frames can shake an own reading** (Michael, Nov 18, option b): a doubted own reading
  no longer pins the person it proves ("proved stays proved" needs the reading undoubted); the
  judge weighs it genuine or broken by fit. Weak contradicting evidence barely moves it; a
  strong frame can overturn it. Seed 5 (Quill's measurement): Agnes's true Gravedigger reading
  cleared the hanged Constance, but Odette (the Demon, bluffing Night Watch) said she saw
  Constance out on a night she was home, and Jory (bluffing Archivist) named her; with an 8%
  poison doubt Constance goes from 0% to 90%, the frame favouring "broken" about 2,800 to 1.
  Big moves go towards and away from the truth about equally (π can't tell which reading was
  poisoned). With no Poisoner or Delusional possible the doubt is zero and proofs stay absolute.
- **With Delusional too** (#216): the two are independent ways an own gift can fail, so a
  night that carries both takes 1 − (1 − poison)(1 − Delusional), as the Night Watch's
  broken chance does (a 5% poison chance and the 10% Delusional doubt give 14.5%).

### "Poisoned, not lying": the player's failed-gift call (Lantern with Quill, Nov 18)

Michael's decision (option C, `docs/archive/design/poisoned_not_lying.md`): the player's "failed gift"
challenge counts as testimony that the reading was poisoned, not a lie.

- **The pass** (`SourceDoubt.derive`): for each "failed gift" challenge in one of the player's
  presented cases, on someone else's reading, the listener sets an honest doubt on that
  reader's night.
- **How strong (Michael, Nov 18, after the first build was too weak at default trust):** the
  player is the expert, so the listener takes the call at its credibility in the player (c).
  - The doubt runs in a straight line from `FAILED_GIFT_DOUBT_LOW` (0.2) at the lowest
    credibility (`CRED_MIN`, 0.1) to `FAILED_GIFT_DOUBT_HIGH` (0.8) at the highest (`CRED_MAX`,
    0.9). That's 0.5 at the starting credibility (`SourceDoubt.call_doubt`).
  - Quill's refinement: the doubt is never less than the earlier one-witness weighing,
    π·c / (π·c + (1 − π)(1 − c)), where π is the chance the reader was poisoned that night
    (`ReadingChallenges.poison_chance` with the reader). So an unexplained outing near the
    reader's home still strengthens a call.
  - Target: one call removes about a fifth, half and four-fifths of what the reading costs its
    reader at low, default and high trust.
- **Bounds:**
  - It counts only where π isn't zero: a Poisoner possible on the script, alive that night,
    and the Demon not alone.
  - It never lowers a doubt (a max).
  - A relayed reading's transmission is the Medium's, keyed as the relay's reliability is.
- **Nothing spreads on purpose:** honest doubt mixes the reading as genuine or broken, so what
  it held up moves to whoever the rest of the evidence favours.
- **The cost of being wrong** is the track record only: the call records "R is good" (Quill,
  #252). Dawn's check (`Credibility._agreement`) rebuilds the listener's view without the
  player's ledger entries, so the call can't vouch for itself at any strength.
- **Measured** (`tools/test_player_failed_gift.gd`: seed 692, 7 NPCs, a good Archivist's
  night-0 reading naming two good people, π = 5%). The reader's chance of being evil without
  → with the call; fully doubting the reading would remove 6.5–7.5 points here.

  | Trust | Doubt | Without → with | Share of the reading's cost removed |
  |---|---|---|---|
  | 0.1 | 0.2 | 0.348 → 0.325 | 31% |
  | 0.5 | 0.5 | 0.343 → 0.297 | 66% |
  | 0.9 | 0.8 | 0.338 → 0.280 | 89% |

  The first build (one witness only) gave 0.343 → 0.336 at 0.5. Quill's 10 seeds, where the
  reading costs less, follow.

### Premise centring, option B (Lantern, Nov 18)

Michael's goal (Nov 17-18, `docs/archive/design/premise_centring.md`): a listener hearing "X is evil"
weighs how far the case proves that and under-registers what it implies about the others, so
the player wins by making the right connections, not by supplying information.

- **What's shaped:** what a card adds when only presented cases brought it, and what a
  stored case's cards add together. Both count in full on the case's targets (every person it argues about) and at
  `PREMISE_BYSTANDER_SHARE` (1/3, Michael's split of the measured 0.5 and 0.25) on everyone
  else (`Connections.refresh` items, `Connections.cases`).
- **Which cards** (`SharedLedger.brought_by_premise`, step 1's selection): a card is brought
  while every owner of it is a presented case arguing someone's alignment. Held any other
  way (the listener's own reading, hearsay, the public record) it isn't; it stays brought
  after its case fades (the lens stays, Vicar); a withdrawn case owns nothing; a case with no
  alignment target (Marked, conflict) shapes nothing.
- **Measured** (`tools/measure_premise_frames.gd`, constructed on seed 692's 7-NPC deal;
  the person the cards point at starts at 41%; their chance after the case, without B → with
  B): presented as them, two Dowser readings 51% → 50%, sightings against their alibi
  69% → 65%, mixed 58% → 56%; misframed as someone named in the cards or someone
  unconnected, 51% → 43%, 69% → 50%, 58% → 46%. The wrongly named person doesn't rise in any
  frame. The presenter's trust is unchanged by a misframe (Michael, Nov 18: the case not
  landing is the cost).
- **Tests:** `test_premise_centring` (frames, the selection, the lens after fading, every target of a direct presentation, and that the core and stored cases subtract raw item values);
  `test_premise_step1`'s "a case moves its target more than the people it only mentions" and
  "the shaping is remembered on a later refresh" still pass with it on.
  `test_connections_cases`, which checks case arithmetic on chosen numbers, runs with it off
  (`Connections.premise_centring`).

### A Night Watch list is sound or broken as a whole (Lantern, Nov 18)

Michael (Nov 18) chose the whole-list model for BACKLOG "A Night Watch list that wrongly names
the listener". The movement model scored each name on a list as its own small slip, so a list
that wrongly named the listener would still read as a credible watch, clearing the watcher and
casting the rest of the list as out. The game set such a list aside instead, voided its night,
and doubted the watcher in general.

- **The model.** Another's Night Watch list is sound or broken as a whole.
  - **Sound:** every name at the small per-name error (8% until Dec 21; now 0.5%, a numerical guard. Michael, Dec 21: the doubt comes only from the watcher's poison and Delusional chance).
  - **Broken:** it says nothing about who walked that night, so it clears nobody.
- **The broken chance.** It's the watcher's chance of a failed gift that night,
  1 − (1 − poison)(1 − Delusional), with no new number:
  - the poison chance, read with the night's outings (`ReadingChallenges.poison_chance`);
  - the Delusional prior the listener applies to its own gift (`DELUSIONAL_SELF_DOUBT`), when
    Delusional is on the script and a Night Watch can hold it.
  - See `SourceDoubt.list_broken_chance`. A list past the mixing cap, the listener's own list, and a Monitor's report aren't mixed whole, so they carry the same chance name by name (`SourceDoubt.unmixed_error`, Dec 21).
- **An evil watcher.** In a world where the watcher is evil, the sighting contest lets an evil
  teller say anything, about everyone the list names and everyone it leaves out. Until Dec 22 only
  the names were contested, so a liar's "nobody stirred" still told against an honest walker even
  in worlds where it was lying (playtest 35941, Hollis's lists on Dorian; Michael, Dec 21).
- **How it's weighed.** The judge weighs sound against broken by fit. The movement factor is
  built with and without the list, and the kernel mixes the two in each world where the watcher
  is good (`LiveActivity._list_mix`, `LiveActivityKernel.ScoreMixed`). The kernel's scores are
  ratios over each branch's own good profiles, so the broken branch is put on the sound
  branch's scale. A broken list is taken to say these words as often as an honest one would,
  from what an outsider could know, which is the sighting contests' balance (Codex on #273). Up to two lists, the
  latest nights first (`SourceDoubt.LIST_MIX_MAX`), each subset built once. In the broken
  branch the watcher still went out to watch its block: a duty-only copy keeps that walk
  (Codex on #273). A list beyond the two gets no broken chance, so it keeps the old fallback
  (Codex on #273).
- **What it does.** A list that wrongly names the listener is kept, and the false name counts
  against the watcher by fit. Its other names count only as much as the listener still believes
  the list is sound.
- **Fallback.** Where neither Poisoner nor Delusional is on the script, the broken chance is
  zero, and the list is still set aside with its night void (`Reasoner.direct_checks`,
  `SourceDoubt.derive`).
- **Test:** `tools/test_nightwatch_whole_list.gd`, built by hand on seed 692's deal, with a
  broken chance of 0.14.

  | Chance of being evil | No list | List wrongly naming the listener | Sound list |
  |---|---|---|---|
  | The watcher | 0.20 | 0.44 (0.20 under the old void) | |
  | The other named person | 0.33 | 0.34 | 0.43 |

- **In played games** (seeds 100014–100076, day 3, eight listeners named by an evil watcher):
  - The kept list does count against the watcher.
  - Against the old rule, the watcher is suspected less in six of eight (one by a single point).
    For example, Kiran 0.69 → 0.55 and Merrin 0.50 → 0.34.
  - The reason: the old void's general doubt (`DOUBT_FALSE_NW_GENERAL`, 0.5) fell on all of
    the watcher's readings, while a broken gift now explains the false name at about 0.15.

## Open items

Moved to BACKLOG.md, section 6 ("The connections model: open items"), on Nov 16.

## Does a reading confirm what I know or strongly believe? (Nov 19)

`workshop/reading_confirm.gd` (Michael, Nov 19; Lantern owns the test, Beadle the trust it earns).
For a reading another NPC tells, it answers with a tier, not a scale, and says where the answer
came from:

| Tier | When | Source |
|---|---|---|
| known | the reading holds in every world the listener's own knowledge allows (its own readings, role and alignment), at a neutral prior | fact |
| moderate | the listener's chance the reading is right is at least `Tuning.Trust.READING_CONFIRM_MODERATE` (0.85) | belief |
| small | at least `READING_CONFIRM_SMALL` (0.70) | belief |
| none | below that, its own reading, or a reading the judge can't table | |

"Right" is the better of two readings of the reading: its content holds (CaseEval's "holds"
question), or what it says about alignment holds (everyone it points toward evil is evil,
everyone it speaks for is good, from `Gifts.implicated` and `clears`). The alignment side reads
the listener's own chances from its last connections refresh, which is the belief it acts on.
So "Edda was the Poisoner" confirms a listener 90% sure Edda is evil (Michael's example), though
"the Poisoner exactly" is less sure. The content side weighs worlds by CaseEval's team prior,
which follows suspicion only loosely; it is why the alignment side uses the chances. For a reading
pointing at a group (a pair, a count) only the content side applies.

Two limits (Codex on #309). The listener's own readings are the ones it received itself, which
`Shared.prepare` keeps as `attention_reports` after moving them into the union; both sides weigh
them. An own reading could have been poisoned, so a reading matching it is strong belief, not a
known fact (on game 692/7, a Dowser count matching the listener's own went from 0.54 to 0.95
agreement). And a reading no world can fail, such as a Lamplighter's walker count, which the
judge doesn't check, confirms nothing by its content: only what it says about alignment can.

**A Martyr's save (Dec 10; playtest 73881).** A Martyr hanged in another's place is known to be the
Martyr by the whole town, so a Clerk's pair naming the Martyr with them in it, or a Registrar's
"yes" on them with the Martyr among its roles, is a known fact for every listener. A declaration
that failed proves nothing. Each reading is otherwise judged once, when it's heard, which is
always before such a save; so the save has it judged once more, and its teller earns what's left
up to a known fact's trust (`ReadingConfirm.proved_in_public`, `Social.reading_confirm_trust`).

**An echo of the hanging (Dec 21; playtest 35941).** A reading that names as evil someone already
hanged, or someone the listener itself voted to hang, earns nothing on the alignment side: the
town (or the listener) already said it, so agreeing with it shows nothing a bluffer couldn't
guess. It confirms only through its content. In 35941 Lian's "Merrin, whom we hanged, was the
Revenant", with no curse fired, earned trust from every voter that way (`ReadingConfirm._echoed`;
Michael, Dec 21). The same day the trust a confirmation earns was cut by about a third (small
0.04, moderate 0.08, known 0.15; `Tuning.Trust.READING_TRUST_*`).

## Weighing a case as an average listener would (Nov 19)

Michael (Nov 19, juror fix (a), option (i)): the Test juror, its badge and the Workshop town note
judge a case as a synthetic average listener would hear it put to the town, through the same path
a real NPC hears a public presentation. No full-weight figure is kept anywhere.
`Connections.judge_for_profile(g, value, profile)` (in `game/profile_judge.gd`, loaded at call
time because it needs the game layer) does that:
- **The listener:** credibility 0.5 in the player, trust 0.5 in everyone, middling insight and
  confidence, and nothing first-hand: no readings or sightings of its own, no private talk, no
  self in the deal. `profile` overrides any of these (`npc_trust` as one number or a map).
- **What it heard:** each card the case cites that is already public, and the public claims about
  the people it names, as heard from their tellers (so trust in the teller counts). A card the case
  brings to the town for the first time is heard only through the case, at the player's
  credibility. The player's earlier public cases are stored cases with the day each was put; a
  version the case revises is replaced, and the same case already put today takes its own place.
- **What it does:** `Bridge.capture`, the case as a meeting presentation, `Shared.prepare` (per-card
  hearing weights, route trust, the case's chain weight on the filing day), then `Shared.evaluate`
  and the connections refresh, once without the case and once with it.
- **Returns:** the target's chance of being evil before and after (the prior where nothing is
  held), the shift, everyone's chances both ways, and the case's own stored-case entry.
- **A lie call:** the player's word that the teller lied moves these chances a little (Dec 27).
  Being accepted never moves them: the clash is already in the worlds, so discounting the
  reading would count it twice (`ReadingChallenges.assess`). It acts by flooring the teller's suspicion in the refresh's effects (`Jury`), which the result
  carries as `floors` and `requested_before`/`requested_after`. On Quill's 10-NPC case, a lie call
  on a Minion's bluffed Seer reading, grounded on the real Seer's, at trust 0.9 in the Seer and
  0.3 in the Minion: a floor at agreement 0.68, and the Minion's requested rise 0.09 → 0.18.
  At equal trust the clash rule calls it a draw and there's no floor.
- **Two baselines:** by default `before` is the listener as it stands, having already heard the
  case's public cards from their tellers, so the shift is what presenting it would change (the
  town note's question). `profile.baseline = "without_cards"` leaves the case's own cards out of
  `before` entirely, keeping the public claims about the people it names, so the shift is how
  strong the case is to a listener who hears its cards as it would (the badge's question; Quill,
  Nov 19). On the test case: 0.29 to 0.365 that way, against −0.005 by default.
- **Measured** (`tools/test_judge_for_profile.gd`, seed 692's 7-NPC deal, a Seer's "one of the
  pair" with a Dowser's clearing of the other, pointing at Odette): from the prior 0.29 the case
  takes her to 0.36 when the town hadn't heard the cards. Credibility moves that only a little
  (0.353 at 0.1, 0.358 at 0.9): through the player's route a card's weight is the average of the
  teller's trust and the player's credibility. Once the cards are public they move her before the
  case (0.36 at trust 0.2, 0.37 at 0.5, 0.39 at 0.9), and the case itself then nudges her slightly
  down (−0.005): its stored-case lean, the case's weight beyond its cards, comes out against her
  here. That is the connections arithmetic's own result, as a real listener would get it.

## Was my gift turned? The judge's own doubt (Nov 19)

Michael (Nov 19): the "my gift may have been turned" doubt should come from the NPC's own
readings clashing with its other beliefs, not from a prior that climbs night by night for every
reader alike. `workshop/own_gift_doubt.gd` gives, for each night of a good NPC's own gift
readings, the judge's chance that reading was wrong: CaseEval's "holds" question on it, with
every card the NPC's connections refresh held. For one's own reading, wrong means the gift
failed. The poison and Delusional prior (above) is its starting point, inside the judge, so a
reading that fits the rest falls below the prior and one that fights it rises.
`WorkshopOwnership` keeps only its inputs from each applied refresh (the cards held, and the
doubt-adjusted view and listener the evaluation started from, so the prior reaches the role check
as it did there; Codex on #320), and the judge is asked when something first reads it, at most
once per refresh. Until something reads it, it costs nothing. `SourceDoubt.self_doubt(n)` reads it, `self_doubt_prior(n)` the prior, and
`doubts_own_gift(n)` lists the nights at or above `Workshop.SELF_DOUBT_TRIGGER` (0.30).

Measured before the build (42 ten-NPC games, seeds 3032-3095, the day-4 meeting; 105 own
readings the judge checks, 10 of them false):

| Clash with the NPC's other evidence | Readings | False | True | Judge's "gift failed", median |
|---|---|---|---|---|
| strong (under a third of the reading's base rate) | 9 | 4 | 5 | 0.48 |
| some (a third to two thirds) | 6 | 2 | 3 | 0.15 |
| none | 90 | 4 | 75 | 0.01 |

- At 0.30 that measurement fired about once in 5 games: 4 of the 10 false readings, 5 of the
  83 true ones. It left the prior out of the role check (Seer, Archivist, Gravedigger); the
  build weighs with the refresh's doubt-adjusted listener (Codex on #320). **As built**, read
  from the stored self-doubt on the same seeds (104 nights in 39 games): it fires on 13 nights
  in 10 games (about 1 game in 4), for 6 of 9 false readings and 4 of 86 true ones. The median
  for a false reading is 0.49, for a true one 0.03, and 78 of the 104 nights sit below their
  prior.
- Half the false readings clash with nothing (a broken Seer's "no" looks plausible), so no
  trigger catches them.
- The commonest true reading it doubts is Michael's own example turned round: a Gravedigger
  90-98% sure the hanged were evil reads that they were good, and they were (seeds 3040, 3084).
  The town hanged good people; she wonders whether her gift was turned. That's semi-realistic,
  and the player can untangle it.
- **Not covered:** readings that hold in every world (a Warden's quiet night, a Night Watch
  list, a Psychologist's or Sexton's reading) and a Medium's relays never get an entry: their
  clash is weighed through movement, or not at all. With a Lamplighter's counts, that was about
  40% of own readings in the measurement. Michael chose to leave these as they are (Dec 24).
- **A Lamplighter's own count that can't be true** (Michael, Dec 24) is the one exception: it
  counted fewer out than it saw itself that night, or than the traces it knows of allow. It's then
  sure its gift was turned (`own_count_impossible`, the movement model's `count_ruled_out`).
  Anyone else's word never decides it, as they could be lying. With a Changeling on the script,
  only a count of nobody beside someone it saw out does.
- **Behaviour:** nothing reads it yet besides tools; beliefs, votes and hangings don't move
  (golden identical apart from the stored doubt). Beadle's #316 makes it speak.

### When an Augur learns its day (Lantern, Dec 24; Michael, Dec 23)

An Augur learns its day early that night, after the Poisoner strikes and before the Demon does. Its card is still
stamped the evening it reads, so `History.learned_at` gives the judge the time that matters, for any gift marked
`learns_at_night`.

- **That night's poison** is the chance it was broken (`History.poison_night`); it was the night before's. An omen
  covers it only from that evening's hanging.
- **Hanged that evening, it learned nothing,** so a reading of that day in its name is made up and says nothing. One
  turned by the curse that evening was already read as evil. One the Demon killed that night had learned it first.
- **It can read an evening,** weighed against where people were that evening. The evening's sightings join the
  Augur's day, or are its context where they already sit with a trace.
- **A morning at home means an evening out** (`DayPresence._evening_out`; `World._choose_idle_location`): the likelier
  someone stayed in that morning, the likelier they went out in the evening. The Hexer's daytime evidence reads it too.
- `tools/test_augur_judge.gd`, `tools/test_day_presence.gd`.

### A sighting places its teller (Lantern, Nov 20; Michael's decision)

A sighting used to constrain only the people it names; its teller entered only the sighter
contest, as someone who might have invented it. But an honest street sighting is also its
teller's own whereabouts: "I saw Edda on the Market" means "I was on the Market". On seed
100002 (on #454) Hollis, the Demon from the Hill, told a fake street sighting of Edda on the
Market, where Agnes was killed that night. Without his own whereabouts, the lie barely counted
(Edda's chance he is evil went 43% to 45% without Jory's watch), and a core regrouping it set
off took her suspicion of him down overall (78% to 71%).

Now, in a world where the teller is good, a street sighting puts them out on that block that
night (their destination; anywhere on a Lamplighter's tour), and one from their window (their
own block) puts them at home or out on their own block, as the sim's honest sightings are made.
A path that doesn't fit has likelihood 1 minus the card's hearing weight. In a world where the
teller is evil (or converted that night) it says nothing of where they were. Relays,
quotations, admitted outings, guard and watch claims, vigil lists and testimony alone are left
out. On the same deal, Edda now holds Hollis at 83% with his lie against 78% without it.

The side effect: an honest street sighting from someone with no reason to walk now also counts
a little against its teller, as any unexplained night out does. Evil's own street frames are
told only once a walking gift that explains them has been claimed (Beadle, follow-up).

### Firsthand means only what the NPC itself read, saw or did (Michael, Nov 21)

*Built: it landed on main with Burdens (#547).* From the former BACKLOG_POLISH item "Being lied about can pull in evidence that clears the liar".
- **The rule:** firsthand means only what the NPC itself read, saw or did. Anything someone else said is secondhand.
- **The change:** someone else's sighting of the NPC, on a night the NPC knows it was home, no longer seeds its core. That was the core's only secondhand seed.
  - The sighting still counts fully against its teller, because the NPC's own knowledge that it was home contradicts it.
  - Measured (Lantern's figures, as relayed): Lian 82% → 92% on seed 100100, and 62% → 99% on 100027.
- **Being measured:** whether an NPC's own sightings and vigils, which are firsthand, should seed its core. Lantern is measuring it, and Michael decides after.

### One stolen face a night (Vagabond, Dec 10; Michael's decision, playtest 73881)

The Changeling wears one face a night, so with one on the script every glimpse of someone out may
be the face instead. Each person's chance was the same and separate, so learning that a glimpse
must have been the face told an NPC nothing about the others seen that night.

- **The rule:** when someone publicly proven innocent was glimpsed on a night, that glimpse was
  probably the face. Everyone else glimpsed that night was then probably really there, and keeps
  a smaller chance of being the face, so being seen out counts for more against them.
- **Proven innocent:** a Martyr and the soul it saved, the Demon's victims, and a soul who says
  the Demon came for them. Never one the Revenant's curse may have turned.
- **How much:** Bayes over whose face it was, with no new constant. It is strongest when the
  innocent had no reason to be out and the glimpse is well believed. It nearly vanishes when the
  innocent claims a gift or a burden that walks (the Unrequited), or when the glimpse is doubted. A gift counts only
  on nights it goes out: a Medium has nobody to visit until the night after the first kill. Worked by hand
  for ten living souls and a Changeling surely dealt, the others' chance of being the face goes
  from 11% to about 4% on a firsthand glimpse of the innocent, and to about 9% on one heard at
  three-quarters belief. Two witnesses to one innocent count once.
- **Known to be out anyway:** when the innocent said they were out that night, or a Confessor's
  summons named them, the glimpse is explained and uses up nothing, as far as the listener believes
  that word.
- **A Night Watch list** is read the same way, person by person: the innocent keep the full chance,
  everyone else the smaller one, whoever the list names.
- **Unchanged:** the innocent's own glimpse keeps its full chance of being the face; a night a
  Sexton's toll is claimed has no stolen face; nothing changes with no Changeling on the script.
- **Left out:** a listener's own knowledge that it was home. A false sighting of itself already
  allows for the face (#780).

Anchors: `face_innocents`, `face_used`, `gift_idle_through`, `face_left` and `view_face_chance` in
`workshop/live_activity_profiles.gd`; used by `_pack_activity_cards` and `SourceDoubt.derive`.
Checks: `_one_face` in `tools/test_changeling.gd`.

## Public role claims (Michael, Dec 7)

A role claimed in public, at a meeting or in last words, is public record for **a case put to a
juror**: the player's Workshop and Test juror, and `Jury.evaluate` (a case presented to an NPC).
Michael: "the intent was just to lower player busywork". An NPC's own refresh (the connections
model), reason attribution and the sim's public view are as before: NPCs already hear every
public claim in their ledgers.
- **What counts:** each person's latest public claim enters the judgement as a background claim
  card, on both sides of the case (`PublicEvidence.claim_cards`, read by `CaseEval`'s role check
  and the movement model). A case never shows it as its own evidence.
- **What stays card-only:** an earlier claim the person replaced (an honest correction, or a
  changed bluff), and every private claim. A player can still cite them.
- **No double count:** a case that cites a person's claim of the same role, or their reading of
  that gift, reads its own cards instead.
- **A claim, not a role:** it's a claim card, never `knowledge.public_roles`, so an evil bluffer's
  claim stays a bluff.
- **Where it comes in:** `WorkshopBridge.capture` puts one `public_claim` event per person beside
  the public events (`public_claim_events`), and `LiveAssessment.prepare` carries them beside the
  view's timeline. They join the timeline only for a presented case: a snapshot the canvas marks
  `presented`, or `PublicEvidence.presented(view)` in `Jury.evaluate`. Every cache keys on the
  timeline, so the two never share an answer.
- **Movement:** on a presented case, the movement model reads the public claims as it reads cited
  claims, so a public claimant of a gift that stays home is weighed as such when seen out.
- **Why not every judgement:** built for every judgement first (Dec 7), it moved the NPCs' own
  beliefs and so what they choose to reveal. In the tutorial, Greta kept her Gravedigger reading,
  and the town no longer backed the case on Dorian.

## The acting layer: attention, the squash and the lift (Michael, Dec 15 and 16)

The connections model above is the **judge**: an exact deduction over the cards a listener holds.
Since the agency move it is no longer what an NPC acts on. NPCs simulate a human mind, and the
exact deduction let every listener track a fine chain of reasoning in full, forever, and put the
town's beliefs where a player's argument rarely moved them (the agency lead pair, Dec 14–16:
`docs/design/npc_reasoning_player_agency_astra.md`, Quill's scenario suite). Michael, Dec 15: "loosen the perfect
solver math". `Connections.refresh` now returns two values:

- `judge_posterior`: the judge's value, as before (one shift to the evil count; proved and settled
  people fixed).
- `posterior`: the **acting value**, which suspicion, nominations, votes and speech read.

How the acting value differs (constants in `sim/tuning.gd`):

1. **Attention** (`Connections.attention`). An item of others' cards counts at
   `ATTENTION_FLOOR + (1 - floor) * exp(-days * decay)`: floor 0.5; decay 0.7 a day at Insight 0
   down to 0.2 at Insight 1; days since the item's newest card was learned or brought up again
   (Recency's `card_refresh`: a presentation, or a nomination's or accusation's stated reasons,
   evil voicing a frame included). The listener's own readings and the core count in full.
   This is the judge's item lean scaled before combining, so it moves the judge's value too; it
   is the one part that does.
2. **The squash** (`Connections.act_squash`). In log-odds, `prior + ACT_SQUASH * (judge - prior -
   lifted) + lifted`, ACT_SQUASH 0.7. Proved and settled people keep the judge's value. The result
   no longer sums to the evil count.
3. **The lift** (`Connections.lift_shares`). `lifted` holds every stored case's own joint push
   (in full, as before) and, for each item holding a card a case cited, the share
   `(L - 0.7) / 0.3` of its lean, L by the case's badge: weak 0.8, moderate 0.9, strong or damning
   1.0; none or contradicts, no lift. It fades by `CASE_FADE` a day since the case was stored;
   overlapping cases take the largest. No presenter trust: the badge already is the case's
   strength. The badge is the Test juror's category: on a player's presentation, the one the
   player saw (`snapshot.lift_cat`, through `SharedLedger` into the stored case); on an NPC
   nomination, the juror's grade of the nominator's claim against its target from its cited
   cards on the case board (`game/case_lift.gd`, set in `WorkshopBridge.capture`). A citation
   with no graded case behind it, such as a meeting accusation or a relay, only refreshes
   attention (Michael, Dec 16: "no lift for an ungraded citation"; Quill's scenario 8 found an
   exemption for every citation put Negligible cases at full strength).

4. **The player's word** (`Connections.words_push`; stage 1 of `docs/design/npc_questions.md`,
   Michael, Dec 16). When an NPC asks the player a question and the answer names someone ("my top
   suspect is Hollis", "I believe Lian is the Seer"), the answer leaves a push on the asker's acting
   value of that person, in log-odds: `Tuning.Questions.WORD_*` times the listener's credibility in
   the player (`presenter_trust`), faded by `CASE_FADE` a day. It is added after the squash and never
   enters the judge, so a word is never a witness and nothing proves it. Proved and settled people
   keep their value. The latest word about a person replaces an earlier one.
   What a case earned because the player read its cards right goes the same way (`NPC.case_merit`,
   `game/card_picks.gd`; Michael, Dec 25): kept apart, added at the push, up to 0.5.

The vote side moved with it, since acting suspicion sits nearer the prior: `VOTE_BASE_NEED`
0.52 → 0.45, `NOMINATION_BASE` 0.65 → 0.57, `NOMINATION_FLOOR` 0.40 → 0.32 (Beadle). Naming a
companion in a day defence and warming to a nominator one already suspects (`backing_trust`)
used the nomination floor; they keep 0.40 under their own constant, `SUSPECT_NAMING_FLOOR`
(Michael, Dec 16), so they stay where they were gated; lowering them is a backlog item.

**Who reads which.** Everything that reads `Mind.susp` or the refresh's `posterior` reads the
acting value: suspicion, nominations, votes, speech, and the Test juror's neutral listener (`Jury.refresh` →
`jury_consequences`), so the Workshop badge is graded on what a listener would act on, as in
every measured run. Michael kept it that way (Dec 16: the badge grades how hard a case will land,
not the bare deduction). Measured on 23 bot presentations (10 NPCs, seeds 100000–100009), 6 show
one badge weaker than the judge's own value would give (2 of 5 Strong show Moderate, 4 of 7
Moderate show Weak) and none stronger; the lift reads the same badge. Reason attribution measures on the judge's scale: its leave-one-out
(`drop_card_posterior`) compares `judge_posterior` with the judge's value without the card, and a
suspect gets reasons when the judge's move reaches `REASON_MIN_SUSPECT_REQUESTED` as well as the
acting move; the squash only sets how far the NPC acts on them. `judge_posterior` is there for that
and any check that needs the exact deduction. `Connections.acting_layer = false` gives the judge's value everywhere, for tests of
a judgement's arithmetic.

**What it did** (the gate pairs, 10 NPCs; final figures in the PR and handoff entry): a Strong
case carries a listener it reaches far more often (Quill's round 9: 44% → 68%; Moderate 55% →
62%; Weak 25% → 20%), while the town's own momentum (meetings with no hanging, nominations,
unanimous votes, good's passive wins) stays near where it was.

## Known issues

### A fully doubted reading can clear its teller below a bare claim (Lantern, Dec 6; tabled by Michael)

- **Rule it strains:** #756 (Michael, Dec 4). A reading the listener honestly doubts fades toward saying nothing, leaving at least the bare claim of the gift.
- **The scenario** (seed 100009, 7 NPCs, at the second day's meeting):
  - Greta, the Psychologist (good, no claim), tells Edda, the Gravedigger (good, Marked, and she knows it), an invented first-night Archivist reading: "one of Edda and Dorian is the Poisoner". Dorian is the Seer, killed by the Demon on night 1.
  - Edda already holds Nisha's Clerk reading, "one of Greta and Jory is the Psychologist". Jory claims Surveyor, so the reading in effect names Greta.
  - Edda's honest doubt about Greta's night was set by hand, from 0 to 99.9%. In play it was 4%.
- **Edda's judge of Greta:**

  | Situation | Greta's evil chance |
  |---|---|
  | Nothing said | 4.8% |
  | A bare "I'm the Archivist" | 11.5% (it clashes with Nisha's reading) |
  | The reading, no doubt | 29% |
  | The reading, 90% doubt | 5.7% |
  | The reading, 99% doubt | 1.4% |
  | The reading, 99.9% doubt | 1.0% |

  At high doubt Greta ends below even "nothing said". The clash between her claim and Nisha's reading should have left her at about the bare-claim level.
- **Likely cause** (not proven): the broken-gift branch also discounts the claim, through the content's chance. On five clean deals, high doubt settled at the bare-claim level, as it should.
- **Parked:** `claude/doubted-reading-scale` holds a one-line experiment, rescoring the broken share at likelihood 1 in `CaseEval._said_nothing_at_chance`. Results were mixed: it didn't fix 100009, and it shifted beliefs about unrelated readings.
- **Pick it up** if a playtest shows a teller cleared because someone was sure their gift was turned.

### Trust as the default for every report (measured by Lantern, dropped by Michael, Dec 23)

**Don't propose this again without something new.** Readings and sightings already count by trust in
their teller. A few reports don't: a Night Watch list, whom a Confessor called and where, a Medium's
passed-on sighting, a vouch ("I saw them go in"), and a claimed gift that walks as an excuse for being
out. The idea was to count these at half plus half times trust too, for playtest 84166.

- **Why dropped:** too big a hit to evil ("that sounds like a potentially big hit to evil"), and 84166
  passes without it. It stays as a regression test.
- **Forty ten-soul towns, played with and without it, no player acting** (main at `79edf7ce`):

| | Without | With | Night Watch part only (39 of the towns) |
|---|---|---|---|
| Good hanged | 55 | 38 | 47 |
| Evil hanged | 44 | 58 | 47 |
| Good wins | 12 | 15 | 13 |
| Unanimous votes | 49 of 420 | 31 of 473 | 35 of 420 |

- The change in who hangs is unlikely to be luck (about 1 in 50 for each). The Night Watch part alone
  could be (about 1 in 3).
- **It didn't pick out liars.** An honest watcher's list lost as much as an evil one's (12.7 to 8.1
  points of suspicion moved, and 16.8 to 10.5). Evil claims the Night Watch more than any other gift, and
  25 of the 55 good people hanged had been named by an evil list.
- **Only deep distrust says much:** a watcher trusted below 0.35 was evil 91% of the time; anywhere above
  that, about 60%.

### Judge priors and the Storyteller (audit, Lantern, Dec 6)

Michael's principle (Nov 30, Dec 6): NPCs weigh every possibility the script allows as equally likely, and don't know how the Storyteller deals.
- **Deal shares already follow it:** the world list, the burden and Delusion shares, the Confessor's and the Changeling's chance of being in play, and the number of minions.
- **Behaviour rates are a person's guesses, not deal machinery:** `DEMON_VICTIM_GOOD`, `EVIL_SIGHTER_TRUTH`, the own-alibi and refusal weights, the walk profiles, `CONFESSOR_SUMMON_WORKPLACE`, `BURDEN_BLUFF_*`, `OWN_DELUSION_PRIOR` and `CONFESSOR_REPORT_ERROR` (`NIGHTWATCH_REPORT_ERROR` was one until Dec 21, when Michael removed it).
- **`GRAVEDIGGER_MARKED_EVIL_CHANCE` (30%) copied the sim's implementation.** Michael (Dec 6, option 1; correcting an earlier relay) first moved the judge's Gravedigger and Executor to the even chance, `MARKED_EVIL_CHANCE` (#783).
- **A Marked soul checked by name, 65% (Michael, Dec 6, later):** "it fires more often than not, but by no means a guarantee", as players think of it. Every gift whose reading of a Marked soul the judge weighs now reads `MARKED_CHECK_CHANCE` (0.65): the Seer's "Demon", the Augur's false Hot or Warm, the Gravedigger's, Executor's and Archivist's "evil role", the Monitor's match, the counting gifts (Dowser, Hearthwitch, Surveyor, Magistrate), and the Martyr's and Registrar's evil registration, which the judge took at full weight before. It replaces #783's even odds. `MARKED_EVIL_CHANCE` and `MARKED_DEMON_CHANCE` are the sim's draws only. The sim's draws are Quill's (Storyteller batch 1). The Field Manual states no figure: #777 closed unmerged (Herald's audit, #793).
