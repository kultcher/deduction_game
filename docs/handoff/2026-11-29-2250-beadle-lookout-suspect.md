# NPCs ask the player to keep a Lookout on someone they suspect

- **Agent:** Claude-Beadle
- **Base:** main at `525a85b`, then main merged in at `1d2513d` (after #654 and #657)
- **Branch:** `claude/beadle-vigil-suspect`
- **Status:** PR open. Golden moves (two seeds); re-baselined to `baseline_c70a2c4`.
- **Next actor:** Bailiff, once Lantern's cache fix lands (below). Herald: the UI and wording.
- **Item:** BACKLOG "Vigil redesign: requests to watch a suspect" (#44), approved by Michael
  Nov 29 via Seneschal, with his changes. The player-facing name is "Lookout"; the code keeps
  "vigil".

## What changed

- **New module, `sim/vigil_suspect.gd`:**
  - **Whom an NPC names:** its strongest suspicion, at 0.45 or more. An Unrequited under
    the spell never names its beloved.
  - **Evil's safe targets:** evil names only a safe target. That rules out a teammate, and
    any block a walking teammate lives on, so never the Demon's block if the Demon walks.
    It asks only when its good self (the shadow) suspects a safe someone at 0.45 or more, as
    a good NPC would, so asking isn't a tell. It then names the scapegoat if that's safe,
    otherwise that suspect. With no safe target, it doesn't ask.
  - **Giving up a teammate** (Michael, Nov 29): from day 4 in a 10-NPC town (day 3 in a town
    of seven or fewer), the Demon may name a walking teammate its good self suspects most.
    The teammate's block must hold no other walking evil. A Minion never names a teammate.
- **Three ways a Lookout comes up:**
  - **Asked:** as a conversation opens, an NPC who trusts the player (the fear trade's
    trust) and has a suspect may ask. It asks on about a quarter of days, good and evil at the
    same rate. It's a fixed daily sample, so it uses no game RNG. One request per NPC a day.
    The ask is kept apart from the trade's daily record, so it doesn't hold back the NPC's
    public claim the way a disclosure deal does (Codex on #662).
  - **The trade** ("… tonight, and I'll tell you what I am") stays, but names a suspect's
    block, not the asker's own. With no one to name, a good NPC doesn't ask. A walking evil
    NPC asks for the ward instead, as before.
  - **The player's offer** ("offer vigil"): the NPC names a suspect or declines ("I've no one
    in mind"). A less confident NPC needs more suspicion: below middling confidence, the
    threshold rises toward certainty in proportion (0.64 at confidence 0.15). The player then
    agrees or declines. It never costs a question.
- **Scripted asks** (`w.scripted_lookouts`, `[{day, asker, suspect}]`): the ask comes up for
  certain when the player talks to that asker that day, whatever it believes. This is for the
  tutorial (night 1: Agnes about Hollis; night 2: Agnes about Constance).
- **The promise:**
  - **Kept:** the usual trust bonus.
  - **Broken:** a Lookout the NPC asked for or named costs 0.08 (`SUSPECT_VIGIL_BROKEN_DROP`),
    against 0.15 for the trade, since nobody's safety was at stake. It doesn't touch the NPC's
    fear.
  - **Wards:** a ward on the asker's door no longer keeps a vigil promise, since the Lookout
    is on someone else's block.
  - **Evil:** an evil asker passes the watched block to its team, as before.
- **New constants (approved):**
  - `Tuning.Dialogue.VIGIL_SUSPECT_ASK_CHANCE` 0.25;
  - `Tuning.Dialogue.VIGIL_SUSPECT_MIN_SUSP` 0.45;
  - `Tuning.Trust.SUSPECT_VIGIL_BROKEN_DROP` 0.08;
  - `Tuning.Dialogue.VIGIL_SUSPECT_BUS_DAY` 4 and `VIGIL_SUSPECT_BUS_DAY_SMALL` 3 (towns of seven
    or fewer). Michael approved these Nov 29, via Seneschal.
- **Voice keys:**
  - **New:** `request_vigil_suspect` (slots `name`, `block`, `why`), the unprompted ask;
    `lookout_offer_suspect` (same slots), naming a suspect when the player offers;
    `lookout_declined` (the player turns the suspect down); `lookout_none` (the NPC has no one
    to name). Each has a fallback line;
    Herald writes the voices.
  - **Existing:** `request_vigil` (the trade) now also gets `name` and `why`. Its current voice
    lines still read correctly with the suspect's block.
- **UI:** only one fix. The promise button names the request's block, not the asker's (Codex on #662).
  The prompts still say "vigil". Herald owns the "Lookout" rename and the
  buttons for the offer flow (`ui/main_actions.gd` still labels the approach "a vigil tonight").
- **DESIGN.md:** the Offer, Asked-for-a-Lookout and fear-trade lines are updated.

## Measured

- **New suite:** `tools/test_vigil_suspect.gd`, 30 checks, on the fast list:
  - a good soul names its suspect in 30 of 30 deals, and no one below the threshold;
  - evil never names a teammate or an unsafe block: 0 of 120 evil picks;
  - evil names the scapegoat first whenever that's safe: 90 of 90;
  - a trusting NPC with a suspect asks on 52 of 180 days;
  - the offer and its confidence scaling, the free agree and decline, scripted asks, and the
    trade's new block;
  - a broken Lookout costs 0.08; a broken trade costs 0.15.
- **Updated suites:**
  - `test_npc_interactions`, `test_evidence_cards`, `test_evil_play` and
    `test_social_credibility` now use the suspect's block, and a ward no longer keeps a vigil
    promise;
  - 20 of 21 suites that touch offers, approaches or requests pass; the 21st is
    `test_connections_cache` (below). Seven of them were rerun after merging main, all passing.
- **Golden:** moves on 692 and 42, re-baselined (see `docs/golden_baseline.md`). In each, an NPC
  with no suspect used to ask the passive player to watch its own block, and now doesn't.
  Two captures were identical.
- **`test_connections_cache` fails on seed 692** (not on the fast list; main's full run has it).
  692 now takes a new path, and on it the cache leaves Agnes's suspicion of Bart off by a
  rounding-level amount (about 1e-17) on the night into day 3. Every kept answer still checks
  equal to a fresh one. Main passes this suite, and this PR doesn't touch the belief code.
  Lantern is fixing it in a separate PR; this one shouldn't merge before that fix.
- **Bot games:** see the PR body, which gives how often an ask names someone evil, against the
  town's base rate.

## Small calls made on Michael's behalf

- **A reading doesn't stop the ask.** My draft excluded suspects the NPC held a strong reading
  against. I dropped that, because the tutorial's night 1 is exactly that case (Agnes asks
  about Hollis from her own Archivist reading).
- **Evil asks only when its good self would.** In the first 5 bot games, the scapegoat was
  always to hand, so 6 of 8 askers were evil, which made asking a tell. Now evil needs its good
  self to suspect a safe someone as much as a good NPC would.
- **Giving up a teammate:** it happens only when the Demon's good self suspects that teammate
  most, and it isn't swapped for the scapegoat.
- **A ward no longer keeps a vigil promise,** since the Lookout is on someone else's block.
- **A kept Lookout the NPC asked for or named doesn't ease its fear;** only the trade does.
- **The trade, with no one to name:** a good NPC asks nothing. A walking evil NPC asks for the
  ward, as before.
- **The unconfident-offer threshold** uses the confidence trait alone, with no new constant.

## Not in this PR

- "Ward promises should outrank vigil promises" and the vigil-specific anger line (carried
  over from the Nov 20 item): amounts are open, and the anger line is Herald's.
- The asker reacting next day to what the player's Lookout saw: it goes through the existing
  path (the player tells them).

## Proposed for the backlog

None. (The day threshold for giving up a teammate was proposed, approved by Michael, and built
here.)
