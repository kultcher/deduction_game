# Adding a role: what to touch (checklist)

**Status:** a working checklist, asked for by Michael (Dec 6, 2026). Written by Claude-Vicar.
Michael's starting questions are in section 1. Sections 2 and 3 add what past role additions
have needed, drawn from the Changeling (#769 mock, #780 build) and the Breathstealer's moves.
Each line names the lead who owns it. Add to it when a role addition finds something new.

**How to use it:** the design note for a new role (under `docs/design/`) answers section 1 before
anything is built. The build PRs tick off section 2. Section 3 is what turns an experimental role
into a ready one.

## 1. Design questions (answer in the role's design note)

Vicar drafts the answers with Michael. Michael decides.

1. **Reveal cadence.** When would a good holder want to claim: day 1, after their first
   reading, or only when it's safe? What does that do to the meeting?
   - **Built by:** Beadle. Claim and disclosure terms: `RoleDef.score_public_claim`,
     `score_disclosure_tier`, `score_reveal_cost`, and the day-tapered reluctance helpers.
2. **Value as a Demon target.** How badly does the Demon want them dead, and when does that end
   (a one-shot gift that's spent)?
   - **Built by:** Beadle. `public_threat_bonus`, `kill_claim_spent`, `gift_live_tonight`,
     `score_protect_value`.
3. **How evil bluffs it.** Which evil would claim it, and how does the bluff hold up? What
   fabricated readings or outings does the bluff need, and what catches it?
   - **Built by:** Beadle. `generate_bluff_reading`, `bluff_alternatives`, `bluff_bystanders`, and
     any night-duty alibi.
   - A role evil can't bluff safely needs saying so. Evil only bluffs roles on the script.
4. **How the Storyteller adjudicates it.** What the Storyteller chooses for it, when, and how it
   leans evil, good or neutral. That covers a true reading, a mistaken (poisoned or Delusional)
   reading, and Marked or Red Herring registration.
   - **Built by:** Quill.
   - **Rule:** the role gets an entry in [storyteller.md](storyteller.md) in the usual form, or a
     line saying it has no Storyteller choice.
   - **Guiding principle (Dec 6):** a good gift helps good or is neutral at worst. An evil
     ability helps evil or is neutral at worst.
5. **Solver space.** Which worlds does its information cut, and how? Is it a pair, a count, a
   site, a role name or a movement fact? Does it need a new shape, or does an existing one fit?
   Does it widen what NPCs must allow for, as the Changeling's stolen faces did for night
   sightings?
   - **Built by:** Lantern. The judge (`workshop/`, the C# kernel), source doubt, the Workshop's
     shape fields on `RoleDef` (`shape`, `role_group_key`, `site_mode`, `count_mode` and so on).
6. **Hint families.** Which of `HINT_PACKAGES` (official business, the town's affairs, night
   sight, the dead, shelter, reading people, the gallows, true callings, searching, light against the dark,
   cheating death) it belongs to. A family needs two or more roles on a script, or the hint names the gift.
   - **Built by:** Beadle, with Herald for any new family's wording.
7. **Overlaps and exclusivity.** Which roles cover the same ground? Does it need a jinx
   (`JINXES`, never on one script together) or a script cap (`SCRIPT_RULES`, e.g. one direct
   Demon-ID gift, at most two kill shields)?
   - **Decided by:** Michael. **Built by:** whoever builds the role.
8. **Script tags.** `first_night_info`, `ongoing_info`, `evil_id`, `demon_id`, `role_id`,
   `targeted_role_id`, `protection`, `kill_protection`, `night_walker`, `execution`. Tags drive the
   script editor's coverage, the caps, and the night-walker counts.
   - **Also check:** whether it joins `IDENTIFIER_ROLES` (the deal's guarantees; `first_night` puts it in `START_ROLES`),
     and which yes-or-no properties of `RoleDef` it has (`C.gift_has`).
9. **Strong and weak against.** Which roles, Burdens and Demon types it beats or is beaten by.
   This feeds the Storyteller's deal curation and the sweep (section 3).

**Further design questions past additions have needed:**

10. **Burdens.** Can it carry each Burden?
    - Placement rules exist for the Rumormonger (no solo burden) and night-walkers (no
      Unrequited).
    - What does Marked do to a reading of or by it?
    - What does Delusional do to its gift?
    - Does it explain a night outing the way Unrequited does?
11. **Night movement and sightings.** Does it walk, and does it leave traces or sightings? Does
    it change what a night sighting means? This is the Changeling's big one: its "lie about
    me" share. Count it against the script's night-walker band (five to seven, counting the
    Demon).
12. **Minion or Demon interactions.** Is it affected by:
    - the Sexton's bell;
    - the Poisoner;
    - the Scion's succession (for a Demon or Minion);
    - the demon-type declaration (for a Demon, or a role that changes how movement reads)?
13. **What the player can do with it.** Gift requests (`score_gift_request`,
    `counter_gift_request`), vigils, wards, and how it shows on the case board.
14. **Every lie has a reason.** Whatever it makes NPCs say falsely, or makes look false, needs a
    logged reason.

## 2. Build checklist (tick in the PRs)

| Area | What | Owner |
|---|---|---|
| Role definition | `sim/roles/<role>.gd` (a `RoleDef` subclass): tags, `status`, kind, flags, hooks; registered in `sim/role_registry.gd` | the building lead |
| Script lists | `DEFAULT_TOWN`, the default Minions or Demons (`sim/script_def.gd`), draw and deal rules, jinxes | Beadle (Michael decides membership) |
| NPC behaviour | claiming, disclosure, protection value, Demon targeting, bluffs, evil coordination, night movement | Beadle |
| The judge | Workshop shape, C# kernel (`workshop/cs/`), source doubt, live-activity factors; `Connections.cache_verify` clean | Lantern |
| Readings and evidence | reading generation, Workshop grading of cases that use it, challenges, the Test juror | Quill |
| Storyteller | its entry in storyteller.md, and its Phase 2 batch if it has a choice | Quill |
| Tuning | any new constant in `sim/tuning.gd` (Michael approves new constants), then `tools/tuning_index.py` | the building lead |
| Dialogue | claim lines, reading lines, bluff lines, voice keys, dialogue contract (`docs/DIALOGUE_DESIGN.md`); Michael approves player-facing wording | Herald |
| Field Manual | its entry in `ui/wiki/pages/guide/roles_overview.txt` or `evil_roles_overview.txt`, any mechanic page, `ui/text_terms.gd` | Herald |
| Case board and Workshop UI | how its readings and claims show, card layout, reminder text | Herald |
| Grim reveal | what the reveal shows for it (`ui/reveal/`), including Storyteller-curated registrations (Dec 6) | Herald |
| Art | role icon (`assets/ui/roles/<role>.png`), any portrait treatment | Limner (Herald wires it in) |
| Tests | a `tools/test_<role>.gd` suite, a deal found with `tools/fixture_seeds.gd` (never a hard-coded seed), added to `tools/ci_fast_suites.txt` in alphabetical order if it runs in about 15 s or less | the building lead |
| Golden | re-baseline in the same PR if golden moves (a role offered on the Default script moves it) | the building lead; Bailiff checks |
| Bot and tools | `tools/autoplay.gd` and the replay tools understand it | the building lead |
| Docs | DESIGN.md role table and reasoning, the backlog item, a handoff entry | the building lead; Vicar for DESIGN's shape |
| Speed | only if it adds work inside the judge's hot loop | Argon (zero drift) |

## 3. From experimental to ready

A role starts `status = "experimental"`: offered on scripts, marked as such. It becomes `"ready"`
(offered unmarked, and eligible for the Default script) when:

1. **A sweep** shows it doesn't skew outcomes beyond what's wanted. The Changeling's Dec 6 sweep
   showed it "plays like an ordinary Minion". Run by Tally, or by the lead on request.
2. **A playtest or two** with it in play, reviewed by an Assessor, with nothing arbitrary found
   (a loss explainable in hindsight).
3. **Michael promotes it.** Vicar records the promotion, dated, in the role's design note and the
   backlog. If it joins the Default script, the change to the script lists goes through the
   usual golden queue.

`"benched"` hides a role from scripts while keeping its code (the Hearthwitch).

## 4. Worked examples

**The Changeling (Minion), Nov 30 to Dec 6.**
- **Design:** [changeling.md](changeling.md), with Michael's mock decisions.
- **Mock:** #769, on `mock/changeling`, never merged.
- **Build:** #780 touched:
  - the role file and registry;
  - night movement (`sim/world_night.gd`);
  - evil's face choice (`sim/evil.gd`);
  - sightings in social talk (`sim/social.gd`);
  - the Night Watch's reports;
  - the lie-about-me reasoning (`sim/lie_guilt.gd`);
  - the judge's allowance for a stolen face (`workshop/source_doubt.gd`, `workshop/cs/LiveActivity.cs`, the live-activity factors);
  - fixtures, a new fast suite (`test_changeling`) and autoplay.
- **What section 1 caught late:**
  - The judge's allowance (question 5) softened every night sighting on any script listing the
    role. That led to the declaration ([changeling_declaration.md](changeling_declaration.md),
    now on hold).
  - The Storyteller's face choice (question 4) still has no entry.
- **Promoted** to the fourth Default Minion slot on Dec 6, after a sweep.

**The Breathstealer, Minion to experimental Demon, Dec 6.**
- A role can change kind. When it does, revisit every answer in section 1, not only the code:
  - **Script lists:** it leaves the default Minions.
  - **Demon-type declaration:** which Demon types are on the script, and how movement reads.
  - **Scion:** succession.
  - **Demon value as a target:** it becomes the target.
  - **Bluffs:** what it bluffs as a Demon rather than a Minion.
  - **The reveal.**
- Build: Beadle's Breathstealer Demon PR. Design notes:
  [docs/breathstealer_promotion.md](../breathstealer_promotion.md).
