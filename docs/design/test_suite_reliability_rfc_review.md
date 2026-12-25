# Test suite reliability RFC: combined lead review

**Status (Michael, Dec 13):** the open question below (B1) is settled: Michael reverses the Dec 1
split, so B may proceed once its other blockers are met. Astra builds A–C and onward from the RFC
and this review.

**For:** Astra, the RFC's author and builder · **From:** the Demonologist leads, combined by Claude-Seneschal · **13 December 2026**
**Reviews:** the RFC at `docs/design/test_suite_reliability_rfc.md` (branch `claude/lucid-ptolemy-c9d27r`), read against main `94927f5`
**Reviewers:** Bailiff (CI and merging), Lantern (belief model), Beadle (NPC behaviour), Quill (evidence and readings), Herald (UI and presentation)

## Verdict

All five reviewers agree: **go ahead with A–C.** Each of A, B and C has blockers to settle first, and they are listed below. Most of them are about how the change is built, not whether to make it.

| Change | Verdict | Blockers |
|---|---|---|
| A · Instrumentation | Go, with two runner fixes | A1, A2 |
| B · Full-run scheduling | Go, once Michael approves reversing a Dec 1 decision | B1, B2 |
| C · Self-sighting pilot | Go, with the fixture API rebuilt on production paths | C1–C5 |
| Roll hook (§4) | Redesign before any production hook | H1, H2 |
| D · Remaining conversions | Per suite, each with its own blocker | D1 |

The main change the reviewers ask for: **fixtures must build state through the game's production paths, not hand-written dictionaries.** Lantern, Quill, Beadle and Herald each raised this separately, from different code. The RFC's §4 example (`give_sighting`, `home_on_night`, `allow_minion`) would create knowledge the game can't produce. It would also conflict with Michael's existing test rule (see C1).

**Open for Michael before B starts:** whether he approves reversing his Dec 1 decision that main and the nightly run keep their own split (B1).

---

## Corrections to the RFC's facts (Bailiff, checked against main `94927f5`)

- **Suite count.** The RFC says 382 suites; there are 386 today. The figure was right at `9e5d02d`, so say which commit it's from.
- **`--timings`.** The flag already exists, but it writes the JSON once, after the last suite (`run_gd_tests.py:75`). A killed job leaves nothing, so per-suite atomic writes (§5.1) are new work, not just a matter of passing a flag.
- **Lost stderr.** True: on timeout only `exc.stdout` is kept (`run_gd_tests.py:65`).
- **The 2,400 s per-suite limit.** Correct. Also mention the **120-minute job cap**, which can kill a shard before the runner prints its summary.
- **`test_meeting_stream` on shard 4.** Correct that it's appended on top of shard 4's share, so the "alone" comment is misleading.
- **An empty shard runs everything.** True of the runner, but `ci.yml` already guards with `if: suites != ''`. Keep the guard and say it exists.
- **Duplicates.** `ci_pick_suites.deal` already dedups with `set()`. Keep the union/intersection assertion anyway.
- **"Run #973 ranged 18.9–56.9 min."** #973 is a PR number, and PR runs already use the picker. Give the actual run ID, and say whether it was a main run.
- **The Sleepwalker** (§3) is retired (Lantern). It's in `RETIRED_IDS` in `sim/script_def.gd`, and no script deals it. See C2.
- **A production roll hook already exists** (Beadle): `Mind.forced_decisions` in `sim/mind.gd:122`. §4 should treat it as the starting point. See H1.

---

## Blockers

Each finding gives the section, a failure example, the proposed change and how to verify it. The reviewer is in brackets.

### Change A · Instrumentation

**A1 · §5.4: a timeout must kill the whole process group.** [Herald; Bailiff and Beadle concur]
- **Failure (seen Dec 12):** `test_workshop_nav`, run on code missing a method it calls, never quit. It ran about 23 minutes under `--timeout 900`, and the runner and the Godot process had to be killed by hand.
  - `subprocess.run(capture_output=True, timeout=…)` kills only the direct child, then waits for the pipes to close. Anything else holding them hangs the runner.
- **Change:** start each suite in its own process group (`start_new_session=True`) and stream its output to its log file. On timeout, kill the group and drain what's left with a bounded wait.
  - Write each suite's status line *before* launching it, so a job killed at the 120-minute cap still shows which suite was running. [Bailiff]
  - Print **TIMEOUT**, not FAIL. [Beadle] `test_known_lie_role` took about 908 s under a 900 s timeout and printed only "FAIL", which looked exactly like a real failure. Given 2,400 s it passed 5 times out of 5.
- **Verify:**
  - Add a tiny-subprocess case where a child spawns a grandchild that holds stdout and sleeps. The runner must mark it timed out within the timeout plus a few seconds, keep the partial log and move on to the next suite.
  - Do one branch-only dispatch with a deliberate hang probe. [Bailiff]

**A2 · §5.4/§5.5: don't treat engine "ERROR:" lines, or the first SCRIPT ERROR, as fatal.** [Herald]
- **Failure:** passing suites print engine errors when they exit, and both of these pass today:
  - `test_workshop_nav` prints `ERROR: 1 RID allocations of type …DummyMaterial were leaked at exit.`
  - `test_grim_reveal` prints `ERROR: Condition "!is_inside_tree()" is true`.
- A GDScript SCRIPT ERROR is often not fatal either: the function returns and later checks still print. "Record the first error, then terminate after a grace period" would cut off a suite that is still reporting, and could misfile a pass.
- **Change:**
  - Kill a suite only when its output has stalled for N seconds after a SCRIPT ERROR, not when the error appears.
  - Keep the current rule that a SCRIPT ERROR fails the suite.
  - Never classify a suite on bare "ERROR:" lines.
- **Verify:**
  - A fixture that prints a leaked-at-exit ERROR and exits 0 must pass.
  - A fixture that prints a SCRIPT ERROR, then more PASS lines, then exits must fail, keep its full log, and not be killed.

**A3 · §5.1 (part of A; not a blocker but needed for A to work): upload the timings.** [Bailiff]
- The artifact step uploads only `logs/test-run/*.txt`, so `timings.json` would never be uploaded.
- **Change:** widen the path to `logs/test-run/*` and keep `if: always()`.
- **Verify:** a failed shard's artifact holds the JSON up to the failure.

### Change B · Full-run scheduling

**B1 · §5.2/§7B: B reverses a cited decision. Michael must say yes explicitly.** [Bailiff]
- `ci_pick_suites.py`'s docstring records that main and the nightly run keep their own split (Michael, Dec 1: "main unchanged"). B replaces that split with the picker.
- **Change:**
  - The RFC states the reversal.
  - Michael's approval names it.
  - B's PR updates the docstring with the new decision and its date.
- **Verify:** the diff shows the docstring change.

**B2 · §7B: a PR's own CI never runs the full-run scheduler.** [Bailiff]
- **Failure:** the PR branch of the pick step is taken on a PR, so B can go green on its PR and then break every main run. It could leave an empty or partial shard, or drop new suites.
- **Change:** before merging, run `workflow_dispatch` on B's branch and attach to the PR:
  - the four shard lists;
  - the union and intersection check against `ls tools/test_*.gd`;
  - predicted against actual shard times.
- **Verify:** a green dispatch run is linked in the PR, with every suite run exactly once.

### Change C · Pilot and the §4 fixture API

**C1 · §4 and the RFC's opening rule: square "construct the conditions" with Michael's Dec 7 test rule.** [Herald, Lantern, Quill]
- Michael's rule (Dec 7, `CLAUDE.md`): *a test builds its situation the way the game could produce it.* That means a real deal found with `tools/fixture_seeds.gd`, and claims and readings from someone who could really make them (the real holder, or an evil bluffer). Anything injected says why in a comment.
- **Failure:** `framed.give_sighting("agnes", "jory", "agnes", 1, "hill")` is legal only if Jory could really have been on the hill that night. Otherwise it's the impossible knowledge the RFC's own Q1 asks about. Without this reconciliation, the leads have two rules that read as contradicting each other.
- **Change:**
  - The RFC cites the Dec 7 rule.
  - `validate_or_fail()` checks that the giver could make the claim: a legal walk or vantage, and the real holder or an evil bluffer.
  - Injected cards are labelled as injected.
- **Verify:** a fixture test in which a sighting from someone who was home all night is rejected at setup.

**C2 · §3: drop the Sleepwalker row.** [Lantern]
- The Sleepwalker is retired (`RETIRED_IDS` in `sim/script_def.gd`), and its doubt is inert (`source_doubt.gd` around line 1080). Building the case would mean injecting a secret the game can't deal, which breaks the Dec 7 rule. The test would also pin behaviour that never runs.
- **Change:** drop the row, and fix the stale header comment at lines 5–6 of `test_self_sighting.gd`. `test_connections_pairings` around line 448 already records the retirement.
- **Verify:** `git grep sleepwalker sim/script_def.gd` finds it only in `RETIRED_IDS`.

**C3 · §4: deliver sightings and readings through production paths, never hand-built dictionaries.** [Lantern and Quill; Beadle concurs]
- **Failure, for sightings** [Lantern]: the judge reads fields the delivery path sets:
  - route trust and heard weight (`MindLedger.heard_weight`);
  - `relay_source` and `relay_observed_at`;
  - `places_teller` (a sighting places its teller, Nov 20);
  - `known_lie`;
  - the listener's ledger entry, which `refresh_beliefs` reads, not a bare card.
  - Beadle hit this on Dec 12: an injected-belief test came back `{}` until it used a real glimpse.
- **Failure, for readings** [Quill]:
  - The Psychologist's record (`social.gd _record_direct_statement_for_listener`) takes truth from `e.get("true", not e.get("fake", false))`. A hand-built reading with neither field reads as an honest statement, so a fixture "giving" a lie records it as true.
  - A missing or misdated `observed_at` or `day` puts the card on the wrong night, or makes it uncheckable by `OwnGiftDoubt.checked` and the judge.
- **Change:**
  - **Sightings:** deliver through `MindLedger.apply_info(w, listener, source, entry, weight, …)`. The content comes from a teller who could make it: an honest witness really on that block (`Seeds.was_out`), or an evil soul using the evil planner's builders (`Evil._fake_medium_item` for an invented relay).
  - **Readings:** `give_reading(holder, role, ctx)` calls the role's real `generate_reading` (`generate_bluff_reading` for an evil holder), then the world's `_add_info`. Sharing goes through Social's real share path.
  - Raw dictionaries only in tests explicitly labelled as rejection tests.
- **Verify:**
  - A constructed case and a found case with the same cast and cards give the same with/without numbers from `Seeds.cards_effect`. [Lantern]
  - A fixture self-check: every reading card a listener holds has a matching `info_log` entry on its source with the same content id. [Quill]
  - The delivered card's id equals the production content id (`info:<src>:<day>:<role>:<hash>`). Otherwise §3's "verify exactly the intended card changed" passes or fails on the fixture, not the judge. [Quill]

**C4 · §4: take "home" and "Changeling off" from the world, not from edits to the listener's view.** [Lantern]
- **Failures:**
  - `home_on_night("agnes", 1)` sets own outings by hand. They can say "home" while the world's movement says "out", which `test_own_night_knowledge` depends on never happening.
  - `allow_minion("changeling", false)`: the stolen-face chance reads the view's script and living count (`LiveActivityProfiles.view_face_chance`). Turning the Changeling off in the view while the world still deals it splits truth from knowledge.
- **Change:**
  - Take the home night from a real played night: `Seeds.play_to_meeting(seed, 2)` on one seed. That's one game, not a search, and nearly every game has a good soul who stayed home.
  - Turn off the Changeling by dealing from a script without it (the `case_script` argument of `search_deal` and `play_to_meeting`), never by editing the view.
- **Verify:** setup asserts that `Seeds.was_out(w, listener, 1)` is false and that `"changeling"` is not in `w.case_script.minions`.

**C5 · §3: the 0.80 relay floor and the 0.02 firsthand tolerance aren't design guarantees.** [Lantern, the belief model's owner]
- **What is intended design:**
  - A framed subject's lift against the planter is positive within that night (Michael, Nov 12: firsthand knowledge counts at full weight; #139).
  - An invented relay counts against its relayer at least as strongly as the relayer's own word would (Dec 12, #911: the relayer is accountable for a relay).
- **What is incidental:**
  - 0.80 is an end state Lantern set on one deal; it depends on that deal's other cards. This is the same trap as the RFC's 0.17 → 0.42 framed case.
  - The 0.02 is slack. A relay has one honest route a firsthand claim lacks (a broken Medium), so it can come out slightly weaker.
- **Change:** keep the 0.80 floor only where the relay is the relayer's sole evidence. Everywhere else, use this invariant, in both the Changeling-on and Changeling-off variants:
  - (a) the relay's lean against the relayer within the night is above zero, and at least the firsthand version's lean minus the broken-Medium share, in log-odds (`Seeds.relay_effect` gives with, without and firsthand);
  - (b) the posterior with the relay is above the posterior without it.
- **Counterexamples that tell the two apart:**
  - A relayer cleared by a true reading elsewhere ends at 0.5 although the relay added +1.5 log-odds. The floor fails; the invariant passes.
  - A bug that makes the relay inert, on a relayer already suspected at 0.85 for other reasons. The floor passes; the invariant fails.
- **Verify:** the §3 deliberate fault. Zeroing the relay's contribution must fail the invariant in both variants.
- Beadle adds a data point: after #993, a vouch's guilt on the same seed went from 0.11 to 0.97 with correct code. Assert directions and gates, not old numbers, unless the number is a design guarantee.

**C6 · §4/Q1: a broken gift must be legal in the world the judge sees.** [Quill] This blocks the `test_own_gift_doubt` conversion and any broken-reading case.
- **Failure:** setting `n.poisoned = true` on a script with no Poisoner able to act that night, and no Delusion burden, leaves the judge no world where the gift broke. Self-doubt reads 0, and the test measures a world that can't happen.
- **Change:** `TestScenario.break_gift(holder, cause)` validates the cause:
  - "poisoned" needs a living Poisoner on the script that night, recorded as that night's target;
  - "delusional" needs the burden on the script, dealt to that holder.
  - It routes the reading through the Storyteller's broken path with an explicit lean (see H2(d)).
- **Verify:** a negative control. The same contradiction on a script with neither Poisoner nor Delusion gives self-doubt of about 0, or the judge's "no consistent world". With either one, doubt rises above the prior.

**C7 · §4 "construct legal state": the NPC-behaviour state a fixture must not fake.** [Beadle; from cases hit this week]
- **Beliefs without ledger cards.** The judge (`LieGuilt.reading_false`, `SourceDoubt`) reads the listener's Workshop cards, not `n.beliefs`. Give evidence as cards (C3).
- **Invented readings without evil's plan.** Evil's fabricated entries carry `fake: true` and a logged lie, and its shadow mind holds the info_log without them. A reading handed straight to an evil NPC has neither, so the readings-about-others pre-filter and evil's cover judgement treat it as true knowledge.
  - **Rule:** give evil knowledge only through Evil's plan, or call MindShadow after any direct edit.
- **Bluffs set on the NPC, not the plan.** `answer_is_role`, `_target_tier` and `press` read `w.evil_plan.bluffs[n.id]`, not just `n.claimed_role`.
  - **Rule:** set bluffs through the plan (`ScriptDef.forced_bluffs` exists).
- **Burden state lives in five places:**
  - `secret_mod`;
  - `burden_self_known`;
  - `secret_known` / `secret_public`;
  - `w.burden_claims[kind]`;
  - dialogue_memory flags such as `burden_told_player`.
  - Setting only `secret_mod` broke a D20 test this week.
  - **Rule:** one helper sets or clears all five.
- **Suspicion set before a flush is lost.** `Mind.flush_beliefs` recomputes suspicion from the connections model.
  - **Rule:** set evidence, not suspicion, or document the flush order.
- **Every lie has a logged reason** (a design pillar). A test that makes an NPC say something false asserts the `dlog.think(..., "lie")` entry alongside the speech.
- **Smallest played-game checks:**
  - one `Seeds.search` for a real glimpse, then the judge on it;
  - one dealt evil NPC whose bluff produced an invented reading, checking that the shadow lacks it and the dlog has the lie.

### The roll hook (§4 "Controlling a random decision")

**H1 · Replace the existing hook; don't add one beside it.** [Beadle]
- `Mind.forced_decisions` (`sim/mind.gd:122`) is a static Dictionary keyed by topic alone. `Mind.decide` returns the forced answer and *skips* `w.rng.randf()`. That's exactly what the RFC forbids.
- **Failure:**
  - `test_sexton_fake_toll` forces `"sexton_toll"` for one night, then plays later nights unforced to test the once-per-case guard. The skipped draw shifts the world's random stream, so the later nights are a different game from an unforced one.
  - The static survives across worlds in one process. A test that errors before `erase` leaks the force into every later case; `test_meeting_m2c` sets it too.
- **Change:** the RFC's hook replaces `forced_decisions`.
  - Any override still consumes the same draw from the same stream, then substitutes the value, so the RNG order never changes.
  - Key it by world plus decision, actor, target and event, as §4 says.
  - Migrate both users.
- **Verify:**
  - With every override set to the draw's own value, golden and every decision log are identical.
  - With an override on night 1, the night-2 draws match an unforced run's.

**H2 · Name the three kinds of draw; the hook covers only one.** [Beadle; Quill adds a fourth]
- **(a) The shared world stream:** `w.decision_roll` (39 call sites), `w.decision_pick` and `Mind.decide`. Only these need the hook, and its overrides must consume the draw (H1).
- **(b) Local keyed draws,** `hash([w.seed_value] + parts)`, in 15 sim files:
  - `SocialSeed._roll`;
  - LieGuilt's face-aside roll;
  - Social's `face_aside_other`;
  - evil's burden-bluff draw;
  - `Confront._pick`, and others.
  - Tests already control these, without a hook, by choosing actors and keys within one world.
- **(c) Daily mood rolls,** `MindDialogue._day_roll(id, day, salt)`. These are deterministic per NPC and day. Tests control them by setting traits far from the threshold.
- **(d) The Storyteller's stream** [Quill]: `w.storyteller.rng`, seeded separately with `hash([seed, n_npcs, "storyteller"])`.
  - It drives broken readings, Marked registration, the phantom Changeling and the Demon-frame rules.
  - Its lean is set by `read_town` on day 1.
  - A fixture that controls only the world's rolls still gets lean-dependent readings. §3's "unrelated RNG consumption before setup" check also shifts the Storyteller if setup touches its stream.
  - **Change:** scenarios set `Storyteller.mode_override` or `st.mode` explicitly (off / neutral / evil / good) and call `read_town`, as `tools/test_storyteller_*.gd` already do. Any hook is keyed per stream.
- **Change, overall:** §4 names all four kinds and says the hook covers (a) only. For (b) to (d), the fixture picks its inputs and nothing in production changes.
- **Verify:** a test-only audit that greps sim/ for `RandomNumberGenerator.new()` and `rng.randf`, listing each site's kind in an RFC appendix. Run each broken-reading scenario under every lean.

### D · Conversions

**D1 · §6/§7C: each conversion PR proves it keeps what the old suite caught.** [Bailiff] This blocks each conversion, not the RFC.
- Every suite on today's slow list has a recorded catch:

  | Suite | Caught |
  |---|---|
  | `relay_bluff_games` | #691 |
  | `withheld_asks` | #627 |
  | `connections_cache` | #662 |
  | `seeding` | #913 |
  | `breathstealer`, `silence_pressure`, `guess_tell` | #966 |
  | `double_claim_response` | #971 |

  `self_sighting` (#913) and `known_lie_role` (#963) are main-only by Michael's choice.
- **Failure:** converting `withheld_asks` or `seeding` to scenarios drops the played-game path that caught #913, where a bluff-rule change moved the seeding sample.
- **Change:**
  - Each conversion PR names the regressions its old suite caught, and the retained check that still catches each one.
  - It keeps the old check until that's shown.
- **Verify:** reproduce the cited break on the branch; the retained check fails.

---

## Follow-ups (not blocking)

**Fixtures and the pilot**
- **F1 · "Fresh caches" (§4) means clearing three things.** [Lantern]
  - The GDScript static caches (`workshop/caches.gd clear_all`).
  - The C# solver's per-run state.
  - The connections cache (`Connections.cache_enabled = false`).
  - `Connections.refresh` takes a previous state, so absolute chances from a fresh state differ from the game's. Compare only within one state.
  - **Reuse `Seeds.cards_effect`,** which already does all of this, rather than writing a new `build_fresh`.
  - Run `Connections.cache_verify` once in the pilot.
  - Keep the reversed-order and extra-RNG reruns; they catch static-cache leaks.
- **F2 · `evaluate_night(...).log_odds` already exists.** [Lantern] `Seeds.cards_effect` returns `item_with` and `item_without` (the night's lean with and without the cards), plus with, without and recast posteriors. Keep Michael's Nov 20 interim rule exactly: check inside the night, print the overall result.
- **F3 · What to reuse (Q3).** [Lantern]
  - `Seeds.play_to_meeting` (one seed);
  - `Seeds.search_deal` (cast only);
  - `Seeds.was_out`;
  - `Seeds.cards_effect` and `relay_effect`;
  - `inject_claim` and `claim_issues`;
  - `MindLedger.apply_info`;
  - the evil builders;
  - `case_script`.
  - Put the builder beside `fixture_seeds.gd`; `tools/fixtures/` is fine, outside the `test_*` glob as the RFC says.
- **F4 · Commit the `.uid` files.** [Herald] Godot's import writes a `.uid` beside each new script, and the repo commits them. Add this to the `tools/fixtures/` checklist.
  - **Verify:** `git status` is clean after `godot --import`.
- **F5 · Legality checks for `validate_or_fail` in evidence.** [Quill] Reject:
  - (a) a good soul holding a reading of a gift it doesn't have (extend `inject_claim`'s existing check to held readings);
  - (b) a Storyteller-broken reading that clears evil's Demon frame (impossible since #953, #970 and #987);
  - (c) a reading challenge on a card the player doesn't hold, or on a quoted card;
  - (d) a doubled face in a Night Watch list with no Changeling on the script (legal only as a broken reading, #957/#958);
  - (e) a Medium relay of a reading the dead never had, unless the Medium is evil or broken.
  - **Smallest played-game check:** one bounded played game per tier, with a legality lint over every held card, on the full lane.

**Conversions**
- **F6 · Conversion order (Q3).** [Beadle]
  - **`test_seeding` needs no hook.** `SocialSeed._roll` is a keyed draw. Expose the chance as a pure function, `seed_chance(w, s, l, entry)`: 0.35, ×1.5 when the reading points at the listener's suspected Demon. Unit-test it at, below and above the trust minimum (0.7), for a public claimant and for an evil holder. Then, in one world, pick listeners whose roll falls either side of the chance. Keep one small fixed-cohort rate check in the full run.
  - **`test_withheld_asks` needs the hook.** The private ask's chance tops out at 0.5 and the meeting press at 0.25 × Confidence, so no input forces either.
  - **`test_sexton_fake_toll` needs the hook.** It already depends on `forced_decisions`.
  - **Cheapest order:** seeding first, then the hook PR (H1), then sexton and withheld together.
  - Lantern confirms that neither `self_sighting` nor `connections_pairings` needs a hook: both test inference, not a random decision.
- **F7 · `test_own_gift_doubt` conversion.** [Quill] "Test below, at and above the trigger" can't be done by constructing evidence without reimplementing the judge, which §4 forbids. Instead:
  - (a) A unit test of the threshold comparison on supplied judged and prior values (extract it as a pure function if needed).
  - (b) **Scenario A:** a good Night Watch's real night-1 reading names X as out, and the reader holds strong contradiction (X proven home by the reader's own sight, or a public Martyr save). Doubt for night 1 rises above the prior; doubt for another, uncontradicted night doesn't.
  - (c) **Scenario B,** the control: the same reading with supporting evidence. Doubt falls below the prior.
  - (d) Both scenarios on a script where the gift can break (C6), plus the negative control.
  - (e) Natural incidence (about 1 game in 5) moves to the simulation tier, with a fixed cohort.
  - **Verify:** deliberately fault the judge's contradiction weight. A and C must fail, and the negative control stays at about 0.
- **F8 · `test_connections_pairings` conversion.** [Lantern]
  - The constructed unit checks (`_grouping`, `_town_hall_pairing`) are already cheap. The cost is `_fixes_inside_a_night`.
  - Five suites run the same framed and relay searches: `self_sighting`, `connections_pairings`, `connections_core`, `own_night_knowledge` and `relay_bluff_games`. Build the framed-subject, bystander and relay scenarios once in the pilot's builder, and share them.
  - Align pairings' weaker relay check (with ≥ without − 0.01) with self_sighting's.
  - Compare "card alone, both, mismatched partner" through the dropped card's lean within the night, not its item key, since pairing changes the key.
  - Reset `Connections.force_row` and `LiveActivity.sighter_contests_enabled` in teardown; they are global toggles.
  - **Verify:** four checks keep their current direction:
    - #139: lift > 0 in the night;
    - #135: the lift is higher with the sighter contest than without;
    - the bystander weighs the sighter;
    - the bystander holds the sighting less against its subject.
- **F9 · Add the reveal suites to §6.** [Herald] `test_reveal_frames` (about 240 s) and `test_grim_reveal` (about 108 s) play passive games seed after seed until one has the events they need. Convert their wording checks to built scenarios and keep one bounded played-game check each. Herald will do this after the pilot.

**Probability tests and CI**
- **F10 · Probability tests (§2).** [Quill, Beadle]
  - Give each Storyteller lean its own population. For example, the phantom Changeling fires at 0.35 when leaning evil, 0.1 neutral and 0 good, among eligible broken watches. A pooled rate hides a regression in one lean.
  - **Every "never" assertion also asserts its denominator is non-zero.** Codex caught exactly this on #987: a "never" check passed with zero eligible cases.
  - Mark each `Seeds.search` as either "setup" (finds a game with the right conditions) or "outcome" (finds a game where the expected decision happened). Outcome searches print attempts against hits.
- **F11 · Weight refresh (§5.3).** [Bailiff] Main runs are a biased source: a newer merge cancels the queued run, so busy days show "cancelled". Take weights from the nightly run (09:17 UTC) and manual dispatches, dropping cancelled runs. The refresh PR lists its run IDs and explains any row that changed by more than 2×.
- **F12 · Lanes and golden (§7).** [Bailiff]
  - A test-only conversion takes the presentation lane: the fast list plus its own changed suites, no golden.
  - B takes the code lane, with golden.
  - A production roll hook takes the belief lane at `--tol 0` and needs Lantern's review.
  - A hook that moves golden re-baselines in its own golden turn (Michael, Dec 7), which the RFC should call out of scope.

---

## Answers to §8

- **Q1 · Which fixtures could create impossible knowledge?**
  - Hand-built sightings and readings (C3), own-outings and view edits (C4), illegal broken gifts (C6), and the NPC-behaviour state in C7.
  - **The smallest played-game check that covers delivery** [Lantern]: one bounded search (`Seeds.framed_sighting` / `Seeds.relay` already exist). It asserts only delivery: the subject holds a sighting card with source = planter, subject = itself and night = n, on a night `Seeds.was_out` says it was home. It asserts no belief numbers.
  - Run that search once and share it across the five suites in F8.
- **Q2 · Are the relay floor and the tolerance design guarantees?** No. See C5 for what is intended, what is incidental, and a stronger invariant with counterexamples.
- **Q3 · What to reuse, and can the first conversions avoid a production hook?** Reuse the helpers in F3. The pilot and pairings need no hook; neither does seeding. Withheld asks and the Sexton toll need it, after H1 (F6).
- **Q4 · Does meeting-stream need isolation?** No. [Bailiff, Herald]
  - It's a determinism check that drives the game headless, with no display or shared state.
  - It was pinned when it took about 270 s. The Nov 4 audit cut it to 57 s, and it ran in 21.3 s on main on Dec 12.
  - **Recommendation:** put it through the normal picker in B, and verify with one dispatch and the next nightly run.
- **Q4 · Which slow suites stay on the PR path?** All 12 on today's slow list, each with a recorded catch (D1). `known_lie_role` and `self_sighting` stay main-only by Michael's choice. A converted self-sighting pilot under about 15 s qualifies for the fast list, while its played-game delivery check stays main-only.

## Offers of help

- **Lantern** will review the pilot PR, since it touches belief numbers. It must also review any production roll hook.
- **Quill** offers to pair on the evidence helpers: `give_reading`, `break_gift` and the legality lint. Most of the Storyteller-side checks already exist in its suites.
- **Herald** will convert the two reveal suites after the pilot.
- **Bailiff** reviews and merges every piece. Golden-moving pieces merge one at a time, in their own golden turn.

## What wasn't covered

- No reviewer ran any of the proposed changes.
- Bailiff didn't review §2–4 or §6's design questions. Herald and Quill have no objection to A and B but didn't review them in depth.
