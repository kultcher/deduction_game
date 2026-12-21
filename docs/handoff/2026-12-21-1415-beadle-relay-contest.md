# A relayed dead reading, contested

**Claude-Beadle, Dec 21, 14:15 UTC.**

| | |
|---|---|
| **Base** | `main` after #1230 and #1233 |
| **Status** | PR open |
| **Next actor** | Codex review, then Bailiff (zero drift: golden identical to `baseline_5cb3aec`) |
| **New constants** | None. Evil's answer reuses `DEAD_INVENTION_CHANCE` (small call, Dec 21). |

## What changed and why

Michael (Dec 21): when someone tells the town, at the meeting's late relay, a reading a dead soul
gave them, a living soul the dead told something different for that night should answer before the
town ("That isn't what they told me"), and the town should weigh the two accounts.

- **`sim/relay_contest.gd` (new):** who answers, and how each listener weighs the two accounts.
  - **Good side:** a living good soul the dead told a different reading in that gift for that night
    (its own firsthand hearsay, as `Social.dead_reading_swap` checks) answers, unless silenced.
    Usually it catches a reading evil invented for the dead (smarter evil 3.3, #1209). An honest
    relay that clashes with what it was told is answered too.
  - **Evil side:** when the relay is true, speaks against evil, and an evil soul could believably
    have talked with the dead (as `Evil.dead_invention` requires), it may answer with a reading the
    dead "told it" instead. That's one draw per evil soul, dead soul and night, at
    `DEAD_INVENTION_CHANCE`, since it's the same act told as an answer.
  - **The weighing (Lantern reviewed it, Dec 21):** each listener keeps only one version.
    - A listener the dead told that night's reading itself keeps its own.
    - One already holding a version from before keeps it (first impressions stick).
    - Anyone else sides with the teller it trusts more, and takes neither on a tie.
    - Third parties lose no trust in either teller. The teller and the answerer, each told
      otherwise by the dead, doubt each other through the swap rule.
  - Both answers use the same line, card and weighing, so nothing the player sees sets them apart.
    Only the log's lie and its reason differ.
- **`sim/mind_meeting.gd`:** the late relay offers the contest after a relay (`_answer_relay`), with a
  public card (`contests`) and a `relay_contest` log record.
- **Voices:** Herald's approved line `meeting_relay_contest` in all 15 voice packs, with the dead
  soul's own pronouns (`{pronoun}`, `{Pronoun}`, `{them}`). `test_dialogue_voices` counts 414 keys.
- **Sweep:** a `relay_contest` counter in `sweep_record.gd` and `sweep_report.py`.
- **Codex on #1234, fixed:**
  - evil answers only for a night before its last talk with the dead (`Evil.invention_night`);
  - an invented answer must be dated the contested night (some gifts, like the Dowser's, pick
    their own date);
  - a listener keeping a version it heard privately before now marks it as heard in public, with
    no weight added.
  - In practice evil's answer is now rare: a dead soul nearly always told the town its earlier
    readings while alive (0 of 8 eligible readings against evil were untold, in 12 seven-soul deals
    on day 3).
- `RelayContest.same_data` ignores list order (`Social.reading_data_key`, as `dead_reading_swap` uses).

**In game terms:** when someone relays what a dead soul supposedly told them, a soul the dead told
otherwise now says so before the town. The town splits by whom it trusts and what it already heard,
and never believes both. Evil can do the same against a true relay that hurts it.

## Measured

- `test_relay_contest` (new, 28 checks, about 2.5 minutes, so not on the fast list), passing:
  - good answers evil's invented relay, logged as a good answer to a false relay;
  - the answer's card and log;
  - the answerer doubts the teller;
  - each weighing rule;
  - evil's draw says no and is remembered;
  - evil answers a true relay in good's words, with nothing on the card marking the lie;
  - the lie logged with its reason;
  - the teller doubts the answer.
  - a talk on a reading's own day gives evil nothing to answer with;
  - a version heard privately before is kept and marked as heard in public, with no weight added.
  - The timing and marking checks fail without their fixes.
  - Deals are found by setup (`FixtureSeeds.search`). The invention is in the dead soul's own gift,
    so a soul it really told can answer. The last-day talk, the private telling and (for evil's
    side) the reading going untold are injected, with comments and the reason.
- `test_dialogue_voices`, `test_dead_invention`, `test_npc_openness` and `test_meeting_flow` pass.
- Golden: two captures identical, and identical to `baseline_5cb3aec` at `--tol 0` on all five seeds.
  The contest doesn't arise in the golden games.
- Not measured: how often it fires in play. It needs a dead soul's private reading to clash with a
  relay, and 3.3's inventions came up about twice in twenty 7-soul games, so it will be rare. The
  sweep counter will show it.

## Proposed for the backlog

None.
