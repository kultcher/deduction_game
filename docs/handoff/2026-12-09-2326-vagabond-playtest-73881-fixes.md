# Playtest 73881 quick fixes

**Signed:** Claude-Vagabond
**Base:** `main` at `41e0535b`
**Status:** PR open. Golden moves; the re-baseline comes from CI's Linux capture.
**Next actor:** Bailiff, once CI and Codex are done. Golden-moving, so it merges alone.
**Overlap:** none with PR 895 (the Diabologue revamp).

## What changed and why

Eleven fixes from `docs/playtests/73881.md`, chosen by Michael from the sorted list on Dec 9:

- **Greta's "Agreed."** A chime-in from someone the answer names as a suspect now says a short disagreement.
- **"for on the first night."** Odette's stonewall line reads properly.
- **Agnes's double claim.** A Martyr who just declared doesn't claim again in last words.
- **Vote log wording.** "Keeps cover on vote, passing up YES on bart" instead of reading as the ballot cast.
- **End screen.** A Martyr's save no longer counts as a wrongful execution. `summarize` gains `martyr_saves`.
- **Take back a case.** Greyed out until someone has heard a case, and a typed `withdraw` is refused the same way.
- **Social pressure.** The crowd no longer weighs on someone a Martyr's save proved good.
- **Changeling.** Evil doesn't count a glimpse of its own Changeling's face as a threat.
- **"Kept my secret."** No secret-keeping trust once the NPC has told the town.
- **Scapegoat.** Evil drops a proven-good scapegoat, and won't pick one anew.
- **Gravedigger.** A Martyr's hanging counts as the day's execution.

Also adds the rule from Michael (Dec 9) to `CLAUDE.md`, `GEMINI.md` and `AGENTS.md`: comment the decision behind a fix, and read those comments before changing behaviour.

## Review round (Michael and Codex)

- **Omen push:** evil could still nominate a proven-good Ill-Omened through `Burdens.omen_push_target`. It now skips them, whether known holder or public claimant.
- **Changeling:** the first fix also hid genuine sightings of the person whose face was stolen. A glimpse of the disguise now carries `really` on the belief (Michael's suggestion), and only those skip the threat. The same check now applies to the failed-attack "likely the Warden" note, which had the same flaw.
- **Tests:** the new Martyr check finds its deal with `FixtureSeeds` (Codex). `test_meeting_flow` expected a Martyr to claim again in last words; it recorded the old behaviour with no decision behind that repeat, and now expects only the suspicion line.

## Small calls made on Michael's behalf

- **Gravedigger and Sexton:** `executed_today` also drives the Sexton's toll, so a Martyr's hanging now raises its chance of tolling too, in line with "count it as an execution".
- **Walker note kept:** evil still records the Changeling's face as a sighting it can frame with. Only the threat goes.
- **Execution totals:** `executions_total` leaves out Martyr saves, so the fraction stays wrongful hangings out of real ones. The rows in `executions` are unchanged.

## Draft wording for Michael

- Stonewall: "Where I spend my nights is my own affair, and I'll not say where I was on the first night."
- Chime-in when named: "That's not so."
- Take back tooltip: "You haven't presented a case yet."
- Typed refusal: "You haven't presented case #N to anyone."
- Term text: "Withdraw a case you've presented, in public."

## Measured

Suites run locally on Windows: `test_martyr_declare`, `test_martyr_failed_save`, `test_response_bundles`, `test_withdraw_ui`, `test_public_revisions`, `test_changeling`, `test_social_credibility`, `test_outcomes`, `test_case_metrics_dead`, `test_gravedigger_bluff`, `test_execution_aftermath`, `test_pressed_again_podium`, `test_ui_controls`. All pass. Not checked: the game windowed, or a real Martyr game played through.

`test_ui_controls` pinned a Martyr's death as "a good death at the gallows". That check dates from a Nov 5 test reshuffle, before the Martyr rework, and cites no decision, so it was updated.

## Left for later

Everything else in `docs/playtests/73881.md`. Michael's note 12 (background card dampening) sits only on `argon/playtest-73881` and never reached main.

## Proposed for the backlog

None added. The remaining playtest items are in Argon's handoff entry, `docs/handoff/2026-12-08-2019-argon-playtest-73881.md`.
