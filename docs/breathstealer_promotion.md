# Breathstealer Promotion and Silence Rework

Dec 1, 2026 - Michael

## The Problem
- The Breathstealer has long been a weak point for evil and a boon for good. Silence just doesn't do much by itself, even when it's not tied to the Breathstealer's day movement, which was leading town to ID and execute the Breathstealer quickly every time it appeared. The Breathstealer was also loud, which closed off other minion worlds.

## Decided (Michael, Dec 16)

- **The Breathstealer will not be the default Demon.** It stays an experimental Demon, for its
  own and mixed-Demon scripts. The promotion is built; what's left is the backlog item
  "Breathstealer integration and support".

## Decided (Michael, Dec 6)

- **The Breathstealer becomes an experimental Demon.** It leaves the Minion list, through
  Beadle's Breathstealer Demon PR. The Changeling takes the fourth Default Minion slot in its
  place.

## Decisions so far (Michael, Dec 4)

- **Hanging the Breathstealer doesn't save its marked victim:** the victim still dies the next night.
- **The victim's silence from dawn stays as it is for now,** to judge its balance by feel.
- **Evil's framing will be fixed for the delayed kill,** since the death comes a night after the visit.

## The Pitch
Rather than try to push the silence effect into relevence, we'll take a weak ability and put it somewhere that needs a buff - and more identity - the Demon itself. Currently, we only have our one basic Demon, which is strictly worse than it's BotC analogue the Imp, as it has no actual ability, just it's kill. Giving it the ability to silence gives it an identity and a little boost without overpowering it (hopefully).

## The Plan
1. We keep our existing Demon as a baseline and "early game" Demon.
2. We promote and rework the Breathstealer to a Demon that can live as the solo Demon on a script, or co-exist with other Demons.
3. If that works, we can potentially expand the silence mechanic in a few other directions.

## Reworking the Breathstealer
The Breathstealer will be remade in the mold of the Pukka from BotC - one of the only Demons that acts on the first night.

New rules text:
Breathstealer
Each night, walks to walks to a person's home. That person is silenced the next day and dies the next night.

Rules notes:
- Protection effects can only block the Breathstealer on the night when it targets someone. Protecting them on the night where they would die does nothing.
- Traces are still dropped when the Demon visits, so searching the victim's cottage provides a standard Demon trace.

## Initial Solver Impacts
On Breathstealer solo scripts:
- Being sighted on a Night 0 walk no longer has a clearing effect on someone being the Demon
- Being sighted on a murder block the night *of* a kill is less incriminating
- Being sighted on a murder block the night *prior* to a kill is more incriminating
- Silence remains a strong clear for good

## Silence Source Expansion
The Breathstealer is still "loud" as a Demon. If it's not the only Demon on the script, then it quickly becomes the only viable candidate on multi-Demon scripts as soon as silence is witnessed (which is almost always Day 1).

Additional sources of silence could muddy the waters and create uncertainty and interesting puzzles for the player. Two ideas in support of that:
1. Burden: Hush-Fever: Hidden(?). The holder of this Burden is silenced. Each night, it moves to someone new.
alt names: Bitten Tongue, Dumbstruck

2. Minion: Anathema: Each night, up to 3(?) people who spoke their name aloud is silenced until the next night. (Will need to test how many times a given person's name is said on a given day. May need to add some further restriction, like saying the name multiple times.)
alt names: Muzzler, Nameless, Unspoken

3. Town: Anchorite: Each night, chooses someone. That person learns (something), but is silenced the next day.
and/or
4. Mechanic change: Confessor: Rather than "forgetting" who they saw the night before, the Confessor is silenced the next day.
   - **Space to explore, not a commitment** (Michael, Dec 4). It's one way to add sources of silence, so the Breathstealer has enough uncertainty around it. The Confessor stays as built for now (forgetting, and the trance rule).

5. "Mentalist": Each night, chooses a person and has their ability until the next night. If evil is chosen, may learn arbitrary information. Can only choose each player once per game.
(This one serves dual roles: it can duplicate people's abilities so if they are silenced, it can still report. On non-silence scripts, it can act as a confirmer against poison/delusion/evil: if it's information disagrees, then there may be something amiss with the other person.)

## Too much silence?
If the additional silence feels too oppressive, a tweak: NPCs afflicted with silence lose their voice progressively through the day. It manifests as small coughs and wheezes in the morning, plus halting speech in the afternoon, then full silence by evening and during the meeting. This way NPCs have a chance to seed their info to the player or through gossip to other NPCs before the silence kicks in.

## Evil Silence
It may be useful to give evil NPCs the ability to mimic silence, or be affected by for example the Anchorite or Anathema's abilities. It will still lean largely good but not entirely, giving some room for doubt.

## The Full Picture
With some or all of these options in place, we can create some devious multi-Demon scripts with interesting puzzles to solve.

- Other Demon types can target silenced NPCs (I think they might already do this anyway), simulating a Breathstealer and throwing off night-walking tracking.
- Evil can bluff Anchorite and indicate they were responsible for the silence to hide the actual evil source.
- Silence can become a source of tension - sometimes it'll be an inconvenience that is over by the next day, and sometimes it'll be a literal death sentence.

## Full Picture Solver Concerns
Above, I marked the Hush-Fever Burden idea with a (?) after Hidden because I'm not sure how the solver would interpret it. If it was truly hidden, then there'd be scenarios that would all-but confirm it anyway. If it was claimable, then it could maybe too easily short-circuit a Breathstealer's cover? Then again, evil could also claim it to hide a Breathstealer, so I'm not sure.

In any case, between the lot of these potential additions, there'd be a lot of scenarios to game out.

---

## Technical Assessment & Design Notes (Argon, Dec 2)

### Tenable / Cleanest Fits
- **Breathstealer promoted to Pukka-style Demon (solo script first):** Clean fit. Removes Breathstealer's daytime `DayPresence` special case (`workshop/day_presence.gd`) and moves it onto the standard night-walking Demon path (`LiveActivity` `profile == "demon"`), shifting the target night to `night = event_day - 1` (`silenced` or `demon_death` at `e.at.day == night + 1`) and enabling Night 0 Demon walks on Breathstealer scripts. Protection check only runs on visit night; if warded/saved, no Day `N+1` silence or Night `N+1` death occurs.
- **Confessor rework (#4 — silenced next day instead of forgetting):** Highest leverage, lowest cost way to add benign Day 1/2 silence without introducing a new role or hidden state; also gives evil a clean bluff to cover a Breathstealer.
- **Anchorite (#3) & evil fake-silence:** Tenable as long as Anchorite's learned reading reuses existing report/card evaluation paths, and the hard exclusion of `silenced_ids` in `workshop/circumstantial.gd` (`_passive_survivor_floor`) is relaxed when good/fake sources of silence exist on the script.
- **Progressive daytime silence ("Too much silence?"):** Tenable as dialogue/phase gating in `sim/`, assuming the solver treats meeting/evening silence as the public signal.

### Moderate Work / Prerequisites
- **Multi-Demon scripts:** Today `LiveActivity` and `CaseEval` use a 2-way `day_demon_share` scalar (`hexer` vs baseline Demon). Supporting `baseline + hexer + breathstealer` cleanly requires replacing that scalar with a general per-Demon-type weight distribution.
- **Burden: Hush-Fever (#1):** Current Burdens (`Marked`, `Delusional`, `Ill-Omened`, `Unrequited`; the Sleepwalker is retired) are static per-game assignments in `RoleConstraints`. A Burden that moves every night would explode world enumeration (`N^days` states), so in the solver it is only tenable as an unlinked ambient noise rate for silence (like `confessor_share`), not a deducible puzzle.

### Constrained / High-Cost Ideas
- **Anathema (#2 — "speaking the unspeakable silences you"):** Tracking raw dialogue across private NPC-to-NPC shares (`npc_share`) creates invisible silences that aren't explainable in hindsight. **Tenable redesign:** scope strictly to **public meeting actions** (e.g. anyone who publicly accuses, nominates, presents a case against, or calls out the Anathema at a meeting, capped at 2–3 targets). That stays 100% visible in the meeting log and reduces the solver cost to reading a public per-day `"named at meeting"` list.
- **Mentalist (#5):** Cross-coupling a copied reading's likelihood and walk profile to another player's hidden role inside every candidate world is a major architectural headache if unconstrained (evil bluffers are easy—`CaseEval` already treats evil reports as arbitrary noise—but good Mentalist worlds require cross-role physics). **Tenable redesign if desired:** never night-walk + explicitly name the copied role on the card (copying an info gift into `{target_good_match, target_evil_noise, mismatch}`), expecting an ongoing maintenance cost for action roles and future Town roles.

### Name / Letter-Based Ability Ideas (For Posterity)
All static-name bitmask checks in `RoleConstraints`, zero movement coupling, very cheap for the solver:
1. **One letter from each evil person's name (limited / start):** Strongest design — unordered set of letters (2 in 7-NPC, 3 in 10-NPC) avoids Day 1 Demon sniping since letters aren't tied to which evil player holds them.
2. **Shared letter count between teller's name and Demon's name:** Clean single `demon_id` bitmask (feels like a name-based `Surveyor`; long names like `Bartholomew` -> `Bart` or bucketed counts would keep overlaps balanced).
3. **Ongoing one letter per night from the Demon's name:** Simple for the solver, but needs cast-name length/letter tuning (`Bartholomew` has 10 unique letters vs `Edda` 3, `Lian`/`Jory` 4; rare letters like `w, k, y, b, m, f` can snipe Day 1 unless sampled carefully).
