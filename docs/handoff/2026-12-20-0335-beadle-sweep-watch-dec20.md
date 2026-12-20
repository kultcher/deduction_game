# Sweep watch list: six more counters (Michael, Dec 20)

**Agent:** Claude-Beadle · **Base:** main `818336b` · **Status:** PR open, read-only (golden identical) · **Next actor:** Bailiff (merge)

## What changed and why

Michael (Dec 20, via Seneschal) asked for four more items on the sweep's watch list, recorded the way the Dec 13 ones are. Each is a raw tally in each game's `watch` record (`tools/sweep_record.gd` `_watch_dec20`). The report prints them in a new block of its "Watch list" section ("Evil's second thoughts, lost threads and the block"), and `docs/balance_sweep.md` lists them, with their schema.

1. **The Demon changing its kill choice** (`kill_switch`), per kill choice, with each reason counted apart.
   - The Demon's `kill_choice` think already logs every candidate's score parts.
   - A choice counts as changed when taking out `what_it_proves` (the kill would lend credence to a reading against it, `Evil._weigh_kill_proof`) or `keep_demon_frame` (sparing the Demon frame) would have picked someone else.
   - Unpredictable choices (`zag`) are counted but not tested.
2. **Evil reworking a made-up reading** (`lie_rework`), per made-up reading.
   - Every fake reading in a soul's log at game end is counted by its last fabrication-check outcome: kept, slipped through, reworked, held back, told true instead, or never checked.
3. **"I lost the thread"** (`cant_follow`), per fresh hearing of a presented case (an `argument_stance` row that isn't a repeat).
   - The reply key is `present_lost_thread`. Quill showed me where it's decided (`Presentations.render_workshop_reply`).
   - "That doesn't square with what I know" (`present_clashes_own`) is counted apart.
   - Nothing logged the reply before, so both `argument_stance` writers now add `reply_key`. This is a log field only. An evil listener's row carries its good self's key when it voiced that reply.
4. **The block preference costing a yes** (`block_pref`), per good vote and per game.
   - Each good voter's `vote` think carries its parts, total and need.
   - A no counts as withheld when the "rather hang the one on the block" part (`prefers_block`) turned it from a yes.

**Also approved by Michael (Dec 20), my pitches, folded in:**

5. **Bare accusations against the 1.5× target** (`bare_accuse`): evil's and good's "something's off" accusations with no reason, per living NPC-evening, plus evil's borrowed reasons and held tongues (#1106).
   - Nothing logged the accusation's kind, so the meeting accusation writes an `accusation_line` entry with its `kind` and the speaker's `evil`.
   - A floor speaker's `supporter` entry gains `bare` and `evil`.
   - Both are log only.
6. **The Revenant as the frame** (`revenant_frame`): dealt, switched to, hanged, hanged with its curse ready, and evil's win (#1107).
7. Truth when the lie gains little (#1111) is already `lie_rework.truth`: told true on purpose. Quill's coming truth flag counts readings that are true by chance or on purpose, and we're agreeing one definition so the two line up.

**Review fixes:**
- **Codex:** the good-vote denominator now includes early ballots, from the nominee or someone holding for a Martyr. The withheld test uses the vote's unrounded margin: a new `exact_margin` log field on the `vote` think. A voter's alignment is followed in log order, so a curse at that hanging doesn't reclassify the vote before it. The kill choice logs its actual picks before and after the proof weighing (`pick_before_proof`, `pick`), so ties can't fake a switch.
- **Quill:** an evil-mask hearing counts only when it carries the good shadow's reply key.

## Measured

- **Golden:** a capture on this branch is identical to `baseline_4774d0d` at `--tol 0` on all five seeds. No decisions, draws or RNG changed. The only sim changes are log fields and one log entry: `reply_key`, `accusation_line`, `supporter`'s `bare` and `evil`, the `vote` think's `exact_margin`, and the `kill_choice` think's `pick_before_proof` and `pick`.
- **Report:** a small local autoplay (seeds 100000–100003, 10 NPCs; 4 bot games and 4 passive games) prints the new block in both cells. Bot cell:
  - kill choice changed by the proof weighing in 1 of 11 choices, and to spare the Demon frame in 3 of 11;
  - made-up readings reworked 0 of 23;
  - "I lost the thread" 3 of 128 fresh hearings;
  - the block preference cost a yes in 6 of 123 good votes.

  These are far too few games to read anything from: they show that the counters fire.
- **Speed** (Michael's condition): the same 4 passive games (seeds 100004–100007, 10 NPCs), run side by side on main `818336b` and on this branch, took 1,241 s and 1,216 s of game time. That's no measurable change: the counters run once per game, over the log. The same batch on the branch prints all six items. Its bare-accusation ratio, 1.03× over 4 games, is noise at that size, not a reading against the 1.5× target.
- **Suites:** test_evidence_stats, test_vote_attribution, test_meeting_m2b, test_workshop_live_activity and test_evil_bare_accuse pass locally.

Sweeps stay on hold until Michael says.
