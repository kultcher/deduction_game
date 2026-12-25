# A lie call on a speaker's own clashing statements

- **Agent:** Claude-Quill
- **Base:** `main` at `9fc7b243`, branch `claude/quill-self-clash`
- **Status:** PR open.
- **Next actor:** Lantern reviews the judge side (`count_ruled_out` in `live_activity_factors.gd`), Codex, then Bailiff. Golden doesn't move.

## What changed and why

Michael approved both parts on Dec 21 (playtest 73956, via Seneschal). Bartholomew counted nobody out, then said he saw Merrin out on his duty that night. The player filed "Bartholomew is suspicious" from the two and called the count a lie, citing no grounds.

The lie call got no verdict. There were three reasons:
- **No grounds cited:** the call was "bare", so nothing was assessed.
- **His own sighting cited:** the "which side is wrong" contest set Bartholomew's trust against itself, which cancels to nothing, so the call came out "not established".
- **The count's clash was invisible to the challenge.** A Lamplighter count is mixed (sound or broken), so no grounds ever empty the worlds. Lantern's #1200 made the movement model see the clash, but the challenge used only the hard check.

What changed:
- `workshop/reading_challenges.gd`:
  - A lie call with no grounds takes the teller's other statements in the case as its grounds. An NPC's defence keeps its own grounds.
  - When a lie call's grounds are all the teller's own (or the teller's own ones clash with the reading by themselves), the clash stands: the trust contest and the player-judgement boost are skipped. Lie against honest failure is weighed as before.
  - A Lamplighter count clashes with the grounds when they rule out its sound branch by the movement model's own test.
  - The result gains `self_clash` / `self_grounds`, stored only when true, so every other record is unchanged.
- `workshop/live_activity_factors.gd`: the sound-branch test is moved into `count_ruled_out(view, count, cards, me)`, which `factors` now calls. Same code, no drift.
- `game/workshop_canvas.gd`: a new lie-call outcome `self`, for a self-clash short of the bar. Its line is **draft wording for Michael**: "{name}'s own words don't agree, but the town isn't sure it was a lie."
- `tools/test_self_clash_challenge.gd` (new, fast list, 7 s): a real 10-NPC deal. Covers a grounds-free call and a cited call against the teller's own sighting (both "pressed"), a count that fits (no verdict), and another witness's sighting (not a self-clash).
- `docs/workshop_reasoning_status.md`: status text, change log, and last verified.

Someone else's statement as grounds is weighed exactly as before.

## Measured

- **73956, case #186 as filed**, replayed on this branch with the Test juror: the lie call goes from no verdict to "The town would press Bartholomew as the liar." The accepted call's floor takes the badge from ×4.89 to ×5.66 (Strong either way).
- **Golden:** identical to `baseline_ff8386a` on all 5 seeds at `--tol 0`.
- **Suites:** these pass:
  - test_self_clash_challenge
  - test_warden_challenge
  - test_juror_listener
  - test_lamplighter_count_mix
  - test_delusional_reading
  - test_medium_relay_challenge
  - test_relay_challenge_menu
  - test_honest_mistake
  - test_caught_lie_softening
  - test_workshop_regressions
  - test_roles_people

## Not done

- **Other challenge modes:** the count clash test applies to lie calls only, as approved. A "misled" call citing the listener's own sighting against a count still sees no clash. That could be a follow-up if Michael wants it.
- **Proposed for the backlog:** `shape_reading`'s CaseEval treats a lie call as "the teller is evil", which for a case about that teller assumes its conclusion (73956: ×1.42 there against ×4.89 on the juror). It's test-only and the player never sees it. Suggested `[open]`, owner Quill or Lantern.
