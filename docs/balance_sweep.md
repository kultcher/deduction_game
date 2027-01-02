# Balance sweep

Large autoplay sweeps on **dynamic scripts** (or, cell by cell, on **The Usual Sinners**), run
on GitHub Actions, then a report of win rates and what goes with them. The tooling reads finished games only: it draws nothing
from the world RNG and changes no decision, so the golden capture is unaffected.

**Schedule (Michael, Dec 11):** sweeps alternate days, the Dynamic script one day and The Usual
Sinners the next, each split 1 Friendly : 2 Balanced : 1 Spiteful across its cells. The cell's
`script` field makes that possible; the dispatch inputs are in "The alternating plan" below.
Not yet run.

## Watch in the next sweeps (Michael, Dec 13)

Sweeps stay on hold until Michael says. When they run, check these, against the reference figure
where there is one. Every item is now **[recorded]**: each game's record has a `watch` field
(see the schema below), and the report has a "Watch list" section per cell (Beadle, Dec 13,
after Bailiff's check of main `fd2f0f5`). Read the sections as follows:
- **Claim worth** is the public record's (`Evil.public_claim_value`: the role and the night only),
  since the finished game no longer holds the live state evil's own value reads. Strong is worth
  4 or more (the identifying gifts and the Night Watch), mid 3, low 2. A spent first-night gift,
  a Martyr or a Veteran is worth nothing. The Warden is counted apart.
- **Kill picks** count the Demon's actual kills, on nights it killed someone, against everyone good
  alive that night: the same measure as the reference. A kill the Warden stopped isn't a pick.

**Spared suspicion** (#1012, #1014)
- How often evil's Demon frame is a surviving strong good claimant, by kill nights survived since
  the claim (0, 1, 2 or more): reference 36% of days after one, 49% after two.
- The Demon's pick rate per kill night, by claim worth: reference strong 65%, mid 41%, never
  claimed 8%. The Warden on its own: 3.0 on the kill list, picked 22% (a small sample).
- Strong good claimants hanged: reference 3 of 67.

**Two frames** (#955, #972, #974)
- Wrongful hangings per game, and the frame evil held on each hanged soul that day (Demon, Minion,
  both or neither): reference 0.87 → 1.07 a game, and the Demon frame hanged 11 → 17 times in 30
  games, after #974.

**Town health**
- Good's win rate: reference 39% in Beadle's 120 passive games.
- The share of "unanimous but the nominee" votes: reference 9.6%.

**New behaviours: check that each fires and stays rare**
- Lookout asks: target about one every 2.5 days across the town; good askers name evil 81% of the
  time. Lookouts the player kept are listed beside them (bot cells).
- Vouches for a claim, window alibis for a nominee, and vouches caught (#993, #997), with the
  meeting's rebuttals of a lie about another. There's no separate "contested" event.
- Readings about others doubted (#985, #1000).
- Confronting a secret (#996). Its lies are shown apart from the lies total.
- Evil's alibi lies (#1004).

**Bluffs**
- The Demon bluffing the only walking gift in the pool (the grimoire's dealt pool and the Demon's
  opening bluff): target about 65% (#966). The bluff table also counts each bluff's Demon picks.

**Evil's second thoughts, lost threads and the block (Michael, Dec 20)** [recorded; no reference
figures yet]
- The Demon changing its kill choice, per kill choice, counted for each reason apart: the kill would
  lend credence to a reading against it (`what_it_proves`), or would cost it its Demon frame
  (`keep_demon_frame`).
- Evil reworking a made-up reading that would be bad for the team (the fabrication check), per
  made-up reading, with the readings kept, slipped through, held back and told true instead.
- "I lost the thread": a listener answering a presented case that way, per fresh hearing.
- The "rather hang the one on the block" preference costing a yes, per good vote and per game.
- Bare accusations ("something's off", no reason) per living NPC-evening, evil against good:
  target about 1.5× (#1106; 1.52 in Beadle's Dec 18 run), with evil's borrowed reasons and held
  tongues.
- The Revenant as evil's frame (#1107): games dealt, switched to, hanged, hanged with its curse
  ready, and evil's wins. Reference: switched in 10 of 10 Revenant games, hanged with the curse in
  3 of 10 (Beadle's Dec 19 run).

**The evidence side** (Michael, Dec 20; Quill, with Lantern's "cases the town reads backwards")
- **Case reach by badge** (bot cells; `watch.case_reach`): each listener's first hearing of a
  presented case, by the badge the player saw. Columns:
  - the voiced accept / partial / reject;
  - the mean belief move toward the claim, and how often the belief moved against it;
  - how often the case's own push on its target points against the claim. This is what the cards
    themselves say to that listener, apart from the refresh's other terms (Lantern). Two caveats:
    when a case merges with the listener's own core, its push is what its cards add on top of their
    own readings; and the badge lift isn't part of the push.
  - Near-the-line carry, as a stand-in with no dry votes: of the listeners who voted on the case's
    target that day, how many voted yes and how many sat within 0.05 of the line. It shows who was
    carried, not a before and after.
- **NPC nominations by grade** (`watch.nomination_grades`): the badge `case_lift` gave each NPC
  nomination's cited cards ("none" means bare or never graded), and the yes votes each grade drew.
- **Evil's made-up readings that come out true** (`watch.fake_truth`): per faked gift, the latest
  version of each reading, judged against the world when evil logged it ("true by chance or on
  purpose"; Beadle's `lie_rework.truth` counts the readings told true on purpose). Reference
  (40 passive games, Dec 18): Gravedigger 50%, Dowser 37%, Lamplighter 35%, Seer 12%, Night Watch
  6%, 22% overall. Gifts without a plain truth test (Medium, Psychologist, Rumormonger, Sexton)
  aren't judged.

## Running it

Actions ▸ **Balance sweep** ▸ Run workflow (or `gh api
repos/kultcher/deduction_game/actions/workflows/balance-sweep.yml/dispatches -f ref=main
-F inputs[...]`). Inputs:

| Input | Default | Meaning |
|---|---|---|
| `seed_start` | 100000 | First case seed. Every cell uses the same seeds, so a seed pairs across modes. |
| `games_per_cell` | 2000 | Games per cell. |
| `cells` | 7/10 NPCs × passive/bot | JSON list of `{"npcs", "mode", "insight"}`; `mode` is `passive`, `bot`, `bot_pre_m4` (`--pre-m4`), `no_present` (`--no-present`: files cases but never presents) or `present_vote` (`--present-and-vote`: no vigils, wards or searches); any mode but `passive` may end `_nocross` (`--no-crosscheck`) and/or `_nodeclare` (`--no-declare`). (The `_connections` and `_legacy` suffixes went with the belief-model switch in purge phase 3, Nov 18.) An optional `"force_demon"` (for example `"daykiller"`) passes `--force-demon` and keeps the cell's records apart. With it, `"only_demon": true` (`--only-demon`) leaves that type alone on the script, where the ordinary Demon would otherwise stay beside it; the mode gains `_only`. An optional `"force_minion"` (for example `"maniac"`) does the same with `--force-minion`; the mode gains `_minion_<id>`, and any Minion that can't share a script with it (the Scion, for the Maniac) is taken off the script. An optional `"storyteller"` (`off`, `neutral`, `evil` or `good`; play is `auto`) passes `--storyteller` for the Storyteller three-way test, and the mode then ends `_st_<mode>`, which keeps the cell apart and pairs it with the passive cell of the same setting. An optional `"script": "default"` deals The Usual Sinners instead of a dynamic script (`sweep_shard.py --script default`, autoplay without `--dynamic`); the mode then ends `_sinners` (after any `_st_`), which keeps those records apart and pairs them with the passive cell on the same script. An optional `"good_lies": true` (`--good-lies`) plays with "Good townsfolk may lie" on, the gifts with readings included; the mode then ends `_lies`, last of all, and the report pairs the cell with the same one without it. An optional `"probe"` (comma-separated scripts, for example `"res://tools/probes/agency_judge.gd,res://tools/probes/agency_presentation.gd,res://tools/probes/agency_reply.gd"`) runs the read-only agency probes (`tools/probes/probe_out.gd`) in every game: each shard keeps their rows under `probe/`, and the collect job merges them into `probe_<name>.jsonl.gz`, one file per probe, in the report artifact and on the results branch. Cells share seeds, so each merged row gains `"cell"` (for example `10_bot_1`). `res://tools/probes/whole_team.gd` is the lasting measure of whether the town has worked it all out too early (Michael, Dec 29), read with `python3 tools/whole_team.py DIR`. Probes never change a game or its record, so the records keep their cell; only the shard job name gains `_probe`. |
| `costs` | measured | Seconds per game per core, by `<npcs>_<mode>`. Only sizes the shards. |
| `target_hours` | 3 | Planned hours per shard job (the hard cap is 6). |
| `max_shards` | 200 | Safety bound on the number of jobs. |
| `ref` | dispatched ref | What to sweep. |
| `recollect_run` | blank | Re-collect only: the id of an earlier run whose collect job failed. Planning and shards are skipped; the collect job downloads that run's shard artifacts (they're kept 30 days) and runs the dispatched ref's collect step on them, then uploads the report and pushes `sweep-results/run-<this run>` as usual. A re-run of the failed job wouldn't help, since it keeps the workflow it was dispatched with. Dispatch from `main` with only this input set. |

The **plan** job splits each cell into seed ranges sized to `target_hours`. Each
**shard** job builds the game and runs `tools/sweep_shard.py`: four `autoplay.gd`
processes over disjoint seed ranges. At most 18 shards run at once, leaving two runner
lanes for ordinary CI. The **collect** job merges every shard's records and writes the
report. Its artifact, `sweep-report`, holds `sweep_report.md`, `sweep_summary.json`, the
merged records (`sweep_merged.jsonl.gz`) and `sweep_errors.jsonl`. Each shard's own
artifact (`sweep-<cell>_<first seed>`) has its records and the dev logs of flagged games.
The collect job also pushes the report, summary, merged records and errors to a branch
`sweep-results/run-<run id>` (an orphan branch with only those files), because artifact
downloads can be blocked from some workspaces; `git fetch origin sweep-results/run-<id>`
gets them. Michael deletes old results branches.

Locally, one cell:

```sh
python3 tools/sweep_shard.py --godot <Godot .NET binary> --npcs 7 --mode passive \
    --seeds 100000:100020 --procs 2 --out /tmp/sweep
python3 tools/sweep_report.py /tmp/sweep/results_*.jsonl --md report.md --json summary.json
```

(`sweep_report.py` takes one file: `cat` the parts together first.)

## The alternating plan (Michael, Dec 11)

Sweeps alternate days: dynamic scripts one day, The Usual Sinners the next. Each covers the
three Storyteller settings a player can pick, in the proportion 1 Friendly : 2 Balanced :
1 Spiteful, with Balanced (the recommended difficulty) given the most games. A cell with no
`storyteller` field runs Balanced: play's mode, `auto`, the nightly lean that reads the town.
`games_per_cell` is one input for a whole dispatch, so each day is two dispatches, both from
`seed_start` 100000, so the first 500 seeds pair across all three settings.

| Dispatch | `games_per_cell` | `cells` |
|---|---|---|
| Balanced | 1000 | `[{"npcs":7,"mode":"passive"},{"npcs":10,"mode":"passive"},{"npcs":7,"mode":"bot","insight":1.0},{"npcs":10,"mode":"bot","insight":1.0}]` |
| Friendly and Spiteful | 500 | `[{"npcs":7,"mode":"passive","storyteller":"good"},{"npcs":10,"mode":"passive","storyteller":"good"},{"npcs":7,"mode":"bot","insight":1.0,"storyteller":"good"},{"npcs":10,"mode":"bot","insight":1.0,"storyteller":"good"},{"npcs":7,"mode":"passive","storyteller":"evil"},{"npcs":10,"mode":"passive","storyteller":"evil"},{"npcs":7,"mode":"bot","insight":1.0,"storyteller":"evil"},{"npcs":10,"mode":"bot","insight":1.0,"storyteller":"evil"}]` |

For The Usual Sinners' day, add `"script":"default"` to every cell of both dispatches.

Each day is 8,000 games: Balanced cells come within about ±3 points (95%) and Friendly and
Spiteful cells within about ±4.5. By the Nov 28 costs that's about 200 runner-hours, 36 + 38
shard jobs, and roughly 11 to 15 hours from dispatch to the last report; the 10-NPC bot cells
take three quarters of it.

## The pieces

- `tools/autoplay.gd --dynamic` deals each case from `ScriptBuilder.dynamic({"seed": s})`,
  seeded by the case seed, so a game is reproducible from its seed and size alone. Without
  `--dynamic` (a `"script": "default"` cell) it deals The Usual Sinners, and the record's mode
  ends `_sinners`. `--good-lies` adds `_lies`.
  Experimental roles aren't drawn, unless `--experimental town,minions,demons` names their side; the record's mode then ends
  `_exp_` and those sides. `--results-jsonl FILE` appends one record
  per finished game and flushes after each; `--sha` tags them. The game prints
  `SWEEP_BEGIN n` / `SWEEP_END n` around each case.
- `tools/sweep_record.gd` builds the record.
- `tools/sweep_shard.py` runs the processes, counts engine error lines between the
  markers against that seed, restarts a process that crashed or ran past
  `--game-timeout` (default 30 minutes for one game) on the next seed, and writes a
  `failed` record for the lost one. It deletes each game's dev logs once it's recorded,
  keeping only flagged games' (engine errors, stuck, or wall time over 5× the running
  median).
- `tools/sweep_report.py` writes the report (standard library only).
  `tools/test_sweep_report.py` checks its counter tables on made-up records.

## Counters: evil's bluffs and Minions against the good roles dealt (Michael, Dec 24)

The report's "Counters" section looks for a good role that catches out one particular bluff, or changes how one particular Minion
does. It needs no field the records didn't already have.

- **Bluff against a good role:** for each role evil claimed before the town, how often the bluffer was hanged, and how often good
  won, with that good role in town and without it.
- **Minion against a good role:** good's win rate with both dealt, against what each does apart: (role alone) + (Minion alone) −
  (neither). A strong role or a weak Minion isn't a counter by itself.
- **What's pooled:** each size and player, over every Storyteller setting and build. A forced demon type, The Usual Sinners and each
  Insight stay apart. **A deal counts once** however many times it was played, as the average of its games; for a bluff, of
  the games where that bluff was made.
- **What's listed:** pairs with at least 30 deals on each side, and under a 1% chance of a gap this big if the pair did nothing. A
  bluff must differ as clearly from what the same role does to evil's other bluffs. Each table says how many pairs were
  compared and how many chance alone would list.
- **\* marks what stands out:** it also holds up against the number of pairs compared (Benjamini-Hochberg at 10%, so about 1 marked
  pair in 10 would be chance). Without the mark it's a lead to check. Every pair compared is in the summary JSON, under `counters`.
- **One sweep is thin.** To pool several, `zcat` their `sweep_merged.jsonl.gz` files into one and run the report on it.
  Read only the Counters section from that: the other sections keep one build's record per seed.
- **Reference (Dec 25):** evil bluffing Lamplighter with a real Night Watch in town. With the bot at 10 NPCs the bluffer was hanged 84% of the
  time against 59% without, over 994 deals from the nine sweeps of Dec 18 to 24.

## Record schema (`sweep_v1`)

One JSON object per game. Flat fields:

- **Identity:** `seed`, `npcs`, `mode` (one of the cell modes above), `insight`, `backend`, `sha`,
  `dynamic`, `script_fingerprint`, `script` (the full script).
- **Deal:** `town_roles`, `minion_roles` (as dealt: a risen Scion is still `scion`),
  `demon_roles`, `secret`, `secret_holders`, `night_walkers_dealt` (including the Demon),
  `start_knowledge_dealt`, `identifiers_dealt`, `deal_fallback` (the guarantees or the
  night-walker band weren't met: the 200-try fallback), `scion_rose`.
- **Outcome:** `winner`, `reason`, `days`, `outcome`, `loss_hint`, and the autoplay
  counters `exec_good`, `exec_evil`, `kills`, `lies`, `nominations`, `clemency`, `pairs`,
  `shares`, `evil_shares`, `approaches`, `deductions`, `arguments`, `workshop_cases`,
  `hub_cases`, `cross_cases`, `declarations`, `declarations_right` (the last three from the
  Phase 5 bot, #137), `vigils`, `vigils_seen`, `vigils_demon` (Lookouts the player kept, those
  that saw someone, those that saw the Demon).
- **From `case_summary`:** `demon_evidence_on_board`, `demon_evidence_reachable`
  (booleans), `nights`, `executions` (one row each), `demon_identified`,
  `both_identified`, `identified_but_lost`, `good_initial`, `good_surviving`,
  `good_survival_fraction`.
- **People:** `people`, one row per NPC: `role` (dealt), `role_now`, `alignment`,
  `evil_at_start`, `turned`, `alive`, `death_day`, `death_cause`, `claimed_role`,
  `claim_public`, `public_claim_day`, `bluff`, `claim_contested` (someone else publicly
  claimed the same role), `secret`, `executed_while_bluffing`.
- **Pace:** `exec_good_by_day`, `exec_evil_by_day`, `first_evil_exec_day` (−1 if none),
  `meetings_with_activity`, `meetings_without_execution`, `nominations_by_day`,
  `kills_by_night`.
- **Vote shape** (`tools/vote_shape.gd`, the belief-model guardrail): `votes`,
  `votes_unanimous` (every NPC voter but the nominee voted yes), `votes_only_nominator`
  (the nominator's was the only yes, the player's included), `evil_nominations` (by
  someone evil at case start), `evil_nominations_carried` (put on the block),
  `evil_nominations_executed`, and the same three for good targets
  (`evil_nominations_good_target`, `…_carried`, `…_executed`). The report adds a
  "Vote shape" table per cell.
- **Breathstealer** (`tools/breath_stats.gd`): `breath_dealt`, `breath_days_alive` (days it
  was alive at the start), `breath_days` (`breath` events: a breath stolen), `breath_failed`
  (poisoned tries), `breath_silenced` / `breath_suppressed` (meetings where the silence held,
  or the Sexton's bell lifted it), and `breath_rank_after` / `breath_rank_living`: after each
  silencing that held, the Breathstealer's rank (1 = most suspected) by the good townsfolk's
  mean suspicion at the next snapshot, and how many were living.
- **Good lies** (only in a `_lies` cell, so other records are unchanged): `good_lies` holds `claims` (for each gift a good
  person may hide behind, its claims before the town that were false, `good` or `evil` by the claimer, and those that were
  `true`), `liars` (good people who claimed one to stay safe), and how many of those told the town a made-up reading
  (`made_up_told`), took the lie back (`took_back`), were hanged (`hanged`) and were killed at night (`killed_at_night`).
  A hanging or a killing counts whether or not the lie still stood. The report's "Good lies on and off" section has these, and good's
  wins on the same seeds both ways.
- **Storyteller** (`sim/storyteller.gd`, Phase 2): `storyteller` holds `mode`, `leans` (each
  night's lean, night 0 first), `nights_by_lean`, `choices` (by kind: `made`, `favoured_evil`,
  `favoured_good`, `even`) and `drama` (moments kept for the reveal). Missing before Dec 6.
- **Night-walkers:** `good_gift_walkers_executed` (a good night-walking gift hanged),
  `good_secret_walkers_executed` (Lovers or Sleepwalker hanged).
- **Information:** `impaired_readings` (good readings that were false: poison,
  Delusional, Marked), `impaired_readings_shared`, `fake_info` (evil fabrications).
- **The Marked watch** (Michael, Nov 27; read-only, so records match those without it apart from
  these fields):
  - `burden_claims`: every burden claim, public or private (the `burden_claim` dev-log entries),
    as `{who, kind, day, phase, public, alignment_at_claim, role, reactive, why}`. `reactive` is
    read from the claim's logged reason: a reading, a nomination, the town turning on them, a
    sighting that caught them out, or a rival's claim.
  - `claimer_suspicion`: `{claimer: [{day, phase, mean_evil}]}`, the good living townsfolk's mean
    evil chance for each claimer (their last connections refresh, not suspicion), sampled at
    each dawn (`phase: "dawn"`) and after each meeting (`"after_meeting"`).
  - `after_holder`: `{holder, holder_hanged_day, evil_claimers}`, for the real Marked holder.
    `evil_claimers` is filled only when the holder was hanged, and only with evil Marked
    claimers still alive at that hanging: each one's `id`, `role`, `demon`,
    `first_nominated_after` (the first day it was nominated after the hanging, or -1),
    `hanged` (hanged after the holder) and `survived`. The dawn sample is the first look at a
    new day, before any conversation an NPC opens at dawn.
- **The watch list** (Michael, Dec 13; read-only): `watch` holds raw tallies the report sums.
  - `kill_pick`: `{bucket: [exposed, killed]}`, per kill night (a night the Demon killed someone),
    for each soul good that night and alive (a soul the Revenant turned is left out while evil, from
    the `turned` and `freed` log entries), bucketed by the worth of its latest public claim by then
    (`strong`, `mid`, `low`, `zero`, `warden`, `unclaimed`).
  - `strong_claimants`: `[strong public claimants good at case start, hanged while good]`, worth
    taken at the first claim.
  - `spared_frame`: `{"0"|"1"|"2": [claimant-days, Demon-framed]}`. For each day a good strong
    claimant was alive and good that morning after its first public claim (not the unplayed day a
    timeout ends on), the kill nights since the claim (capped at
    2), and whether `evil_plan.frame_history` held it as the Demon frame that day.
  - `wrongful_by_frame`: souls good when hanged (the Martyr who died in a substitution; not one
    the Revenant turned, as `exec_good` counts), by the frame
    held on them that day: `demon`, `minion`, `both`, `unframed`.
  - `bluff_pool`: the grimoire's dealt bluff `pool`, `pool_walkers`, the Demon's opening
    `demon_bluff`, and `demon_bluff_walks`.
  - `counts`: `lookout_asks`, `lookout_asks_good`, `lookout_asks_good_on_evil` (asker and suspect
    by alignment at case start), `vouches`, `exonerate_alibi`, `exonerate_other` (supporter moves),
    `vouch_catches` (listeners who caught a window alibi), `vouches_caught` (distinct liar, subject
    and night), `rebut_lie_other`, `readings_doubted`, `alibi_lies`, and `confronts`: every
    confrontation answer, the sum of `confront_honest` (a good soul's denial or guess),
    `confront_lies` (evil's denials, also in `lies`) and `confront_admissions` (the Mark owned to the
    player, real or bluffed). A sighting answered with the older "the witness is lying" isn't
    counted.
  - Michael's Dec 20 additions (read-only; golden identical):
    - `kill_switch`: `choices` (the Demon's `kill_choice` thinks), `zag` (unpredictable choices, not
      tested), `proof` (the think's logged `pick_before_proof` and `pick` differ, from Dec 20) and
      `frame` (with `keep_demon_frame` taken out of the logged totals, someone strictly beats the
      logged `pick`; a tie keeps it, and this ignores how the proof weighing would then treat the
      new leader).
    - `lie_rework`: `readings` (made-up readings in any soul's log at the end), `unvetted`, and the
      last fabrication-check outcome of the rest: `ok`, `slipped`, `reworked`, `held`, `truth`
      (`truth`: told true on purpose, when the lie gained little, #1111). "On purpose" is by evil's
      belief (FabricationCheck.believed_true). Quill's fake_info truth flag counts readings true by
      the game's rules, by chance or on purpose, so a swap can be untrue by that flag through a
      Marked soul or a Delusional quirk evil doesn't know about. Such a case is worth seeing
      (agreed with Quill, Dec 20).
    - `cant_follow`: `heard` (`argument_stance` rows that aren't repeats: one listener hearing one
      case; an evil listener's only when it voiced its good self's reply, Quill), `lost_thread`
      (reply key `present_lost_thread`) and `clashes_own` (`present_clashes_own`, apart). The rows
      carry `reply_key` from Dec 20.
    - `block_pref`: `votes` (every good voter's `vote` think, an early no included; alignment as
      the log goes, so a curse at that hanging doesn't reclassify the vote before it), `with_pref`
      (scored, carrying `prefers_block`) and `withheld` (a no that the preference turned from a
      yes, judged on the think's unrounded `exact_margin`, logged from Dec 20). The report also counts games with any.
    - `bare_accuse`: `evil_bare`, `good_bare`, `evil_accusations`, `good_accusations` (meeting
      accusations, from the `accusation_line` entry's `kind`, and floor speakers against a nominee,
      from `supporter`'s `bare`, a pile-on counted once; both carry the speaker's `evil`),
      `evil_evenings` and `good_evenings` (living NPC-days, by alignment at that day's meeting:
      the log's turns and frees up to its hanging), `borrowed` and `held` (evil's
      `borrowed_reason` and `bare_accuse_held` thinks). `accusation_line` and the two `supporter`
      fields are written from Dec 20 (log only).
    - `revenant_frame`: `dealt` (1 when a Revenant was dealt evil), `frame_on` (evil switched to it:
      a `revenant_frame_on` think), `hanged`, `hanged_cursed` (a `turned` entry the day it hanged)
      and `evil_won`.
- **How good votes were decided** (`tools/vote_attribution.gd`, read-only; the narrowing and agency
  plan, I3, Michael, Dec 14): `vote_attribution`, raw tallies over every good vote actually cast, read
  from each `vote_tally`'s own `voter_parts`. `votes`, `yes`, `close` (within 0.05 of the line),
  `pivotal` (one vote either way would have changed the tally's outcome), `close_pivotal`,
  `after_case` and `after_case_yes` (the voter heard a case about that nominee the same day), and
  `flips_alone` / `pivotal_flips_alone`: per score term, the votes it flips on its own when removed.
  The report's "How good votes were decided" section sums them per cell.
- **The belief model at the vote** (`tools/sweep_taps.gd`, read-only; Lantern, Michael, Dec 20):
  `vote_gap`, over each good voter's ballot. The influence recorder's `compare()` already runs
  right after each good voter's own pre-vote refresh, so a recorder subclass reads that refresh's
  stored result: the judge's chance that the nominee is evil, and the acting one (after the
  acting squash, the badge lift and the player's words), which the vote read. It adds no
  refresh and no solver call, and it's attached only under `--results-jsonl`.
  - `n`: ballots read.
  - `gap_sum`, `abs_gap_sum`: acting minus judge, signed and absolute.
  - `split`: ballots where the two values sit on opposite sides of even odds;
    `split_acting_higher`: those where the acting value is the higher.
  - `on_evil` and `on_good` (`n`, `judge_sum`, `acting_sum`): split by the nominee's alignment.
  - The report reads it per cell, so by Insight. The acting layer pulls each value toward the
    voter's prior, and nominees are usually suspected, so the acting value mostly sits below the
    judge's. In 4 passive games (seeds 100000–100003) it sat 0.04 lower on average, and on 7% of
    ballots on the other side of even odds, always the lower.
- **Killer traces the town can't match** (`tools/sweep_taps.gd`, read-only; at game end, with no
  solver call): `killer_traces`, over each searched kill scene's "locations" trace left by the
  Demon who killed there (the scene's own killer trace; a passing night-walker's is left out).
  - `searched`: traces counted.
  - `seen`: the killer's work is among the trace's places, or a haunt of theirs the player has
    learned (a board card, a profile receipt, `known_haunts`) names one.
  - `unseen`: the killer fits the trace only through haunts the player hasn't learned.
  - `no_fit`: the killer frequents none of the trace's places.
  - Why it matters: listeners weigh a place-trace only against the places they know, so an
    `unseen` trace reads as "unknown" for the killer. It lifts whoever's places do fit (seed
    100008, #1113).
  - It's read at the end, so a haunt learned after the search counts as seen.
- **Where rapport, credibility and NPC trust come from** (`sim/value_tally.gd`, log-only; Lantern,
  Michael, Dec 20): `value_sources`, kind → source → `[times, sum of changes, sum of absolute
  changes]` for this game. It's off unless autoplay runs under `--results-jsonl`, and it's reset
  after the deal, so the deal's own social seeding (starting confides and bonds, trust jitter)
  counts as the starting state.
  - `rapport`: each NPC's trust in the player, noted in `Mind.set_trust`. The source is its reason
    string with names, numbers and anything in parentheses dropped.
  - `credibility`: noted at dawn, when it moves toward the track record's target.
    - "track record: <kind>" is each kind of claim's exact share of that move. The kinds include
      presented case, nomination, bare nomination, voted to hang, spoke for or against a nominee,
      took stock at the meeting, answered a question, said in conversation, direct claim, doubted
      reading's teller is good, scorched sigil, and secret named in a case.
    - Beside those: "pull toward the middle", "demon-type declaration offset" and "clamp".
    - Plus "changed the Demon-type declaration", the one-off penalty.
  - `npc_trust`: one NPC's trust in another, at each write, by a named source. Examples: agreement,
    accused me, voted to hang me or spare me, nominated me, a reading confirmed, a private share,
    confided in, caught lying, grief, warden saves, and a hidden unrequited love.
  - A shadow mind's copies aren't counted. A freed Revenant victim's restored values are noted as
    "the curse lifted (restored)" under each value. `tools/test_value_tally.gd` checks that the
    sources add up to each value's actual movement.
  - The report's "Where rapport, credibility and NPC trust come from" section lists, per cell,
    each source's share of the value's movement, times per game, mean change per event and net
    per game. A share of 40% or more is flagged dominant, under 1% near zero. A passive player
    does almost nothing, so passive cells show the town's own drift.
  - **Passive cells' rapport is one rule, not drift.** The player must vote yes or no on every
    ballot; there's no abstaining. The passive player votes no every time, and a nominee warms by
    `VOTED_NO_ON_ME_RISE` (0.04) to a player who votes no on them, unless the player nominated them
    (Michael, Nov 19). So "the Demonologist voted to spare me" is the passive cells' only rapport
    source, once per ballot: about 10.8 a game and +0.43 a game at 10 NPCs in the Dec 20 Balanced
    sweep (run 50592318395). Read rapport's sources from the bot cells.
- **Evidence impact** (`tools/evidence_stats.gd`, read-only): `evidence_kinds`, `evidence_combos`,
  and `evidence_cases`, sampled after each meeting across good living NPCs for leans `|lean| >= 0.05`
  (`n`, `sum_abs`, `max_abs`, `n_pos_evil`, `sum_pos_evil`, `n_pos_good`, `sum_pos_good`,
  `n_neg_good`, `sum_neg_good`, `n_neg_evil`, `sum_neg_evil`, `n_dead`, `sum_chance_pos`,
  `n_self_pos`, `sum_self_pos`, `n_self_neg`, `sum_self_neg`).
  - **Two counts:** those sections are card-days (a card held for five days counts five times);
    the `_once` sections (`evidence_kinds_once`, `evidence_combos_once`, `evidence_cases_once`)
    count each listener, card set and target once, at its last lean.
  - **By teller:** `evidence_kinds_by_teller` and `evidence_kinds_by_teller_once` split single
    cards as `<kind>|<class>`, class `good`, `delusional`, `evil` or `public` (no teller). A good
    teller's gift may still have been poisoned on a night.
  - **Reading them:** leans about the dead are in `n_dead`, out of the precision tallies.
    `n_neg_evil` is evidence that cleared someone evil. The report prints a chance line beside
    each precision: the evil share among each listener's living others, leaving out the card's
    own tellers (Dec 6), when the push was held
    (about a third in a 10-NPC town), since precision near it means the kind doesn't point at
    evil better than random.
  - **A card's own teller** (Dec 6, Michael): a card's lean on whoever told it goes to the
    `n_self_*` counts, out of every tally above, which then describe only the people the card
    names. A plausible reading clears its teller a little, whoever the teller is, so counting
    that as a clear made gifts that name nobody living (the Executor, the Psychologist) look like
    evil clearing a teammate. The report shows it as "on itself". Records from before Dec 6 count
    the teller among the named: their precision and clears aren't comparable to newer ones, and
    "on itself" shows a dash.
- **Bot:** `player_commands`, `player_nominations`, `player_nominations_executed_evil`,
  `player_nominations_executed_good`.
- **Health:** `wall_s`, `guard` (commands issued), `stuck` (the 600-command guard ran
  out), `unprepared_refreshes` (refreshes the shared model couldn't prepare; `legacy_fallbacks` in
  records from before Nov 20), `complete`.

A lost game has only identity fields plus `failed` (`crash` / `timeout` / `startup`) and
`complete: false`.

## Reading the report

- **Win rate by cell** gives good wins with a 95% Wilson interval. At 2000 games a cell is
  good to about ±2 points.
- **Role effects** compare the good win rate in games with each role (minion, secret,
  night-walker count) dealt against games without it. A role dealt in a third of games
  resolves differences of about 6–8 points. These are associations: deal rules tie roles
  together (night-walker bands, start-knowledge guarantees), so a role's effect can be
  another role's.
- **Fate tables** show how each town gift ends: average death day, how often the Demon
  kills it in the first two nights (target priority), how often it's hanged while good,
  how often it claims publicly. **Bluff tables** show what evil claims and how it fares.
- **Pairs** only list role pairs with n ≥ 200 both ways and a 10-point difference.
- **Paired seeds** compare bot and passive on the same deal: how often the player turns
  a loss into a win, and the reverse.
- **Marked watch** (games with Marked dealt and the watch fields):
  - (a) the games with an evil Marked claim where the real holder was never hanged;
  - (b) once the holder was hanged, each evil claimer's change in the town's mean evil chance (the last sample before the hanging against the first after it) and how often it was hanged, survived, or evil won, by Demon and Minion.
  - The two signs Michael watches: a holder who is never hanged (Marked isn't helping evil), and the clash clearing the evil claimer too strongly once the holder hangs.
- **Health** lists stuck, failed and error games with seeds, seeds with no record, wall
  times and the slowest seeds. Stuck games are left out of every rate.

Caveats: the bot stands in for a skilled player (Michael, Dec 29), but its win rates are still today's bot's, not a person's (the M4 policy is the
default; `--pre-m4` keeps the earlier one). Since #137 the `bot` and `no_present` cells
also seed cases with cross-check pairs and declare the demon type; `autoplay.gd
--no-crosscheck` / `--no-declare` give the earlier bot, and the cell mode suffixes
`_nocross` / `_nodeclare` pass them (#138). Passive results mostly measure
NPC meeting behaviour. Dynamic scripts aren't the Default script, so these numbers don't
compare directly with older Default-script sweeps.
