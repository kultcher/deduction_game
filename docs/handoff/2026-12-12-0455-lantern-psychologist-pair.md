# The Psychologist's pair, weighed per world for every listener (F25)

- **Agent:** Claude-Lantern
- **Base:** main c3da817
- **Branch:** `claude/psychologist-pair`
- **Status:** PR open. It moves golden; re-baselined at its golden turn to `baseline_e61290b` (main `586d12b` merged in; see `docs/golden_baseline.md`).
- **Next actor:** Codex, then Bailiff (golden-moving: it takes its own merge turn). Quill may want to look, since the Psychologist is evidence; Argon may want to look at cost, as the backlog item names.

## What changed and why

Michael, Dec 12 (F25): a Psychologist's "one of these two statements was a lie or a misreading" should be reasoned as a person would. Is each speaker truthful? Then, is a false statement a lie or a broken reading, with a lie the likelier?

**Before:**
- The pair moved no one unless the player answered which statement was false.
- With both statements cited, `solver.gd` simply ruled out every world where the Psychologist read soundly.
- NPCs carry no answers, so for them a Psychologist pair did almost nothing.

**Now:**
- A CaseEval factor (`case_eval_classes.gd _psych_factors`, kernel kind 3 in `CaseEvalKernel.cs`, the Augur's pattern) weighs the pair per world for every listener.
- Where the Psychologist reads soundly, the pair's chance is 1 − tA × tB:
  - a good speaker's statement holds but for the usual error (`DEFAULT_ERR`);
  - an evil one's holds `PSYCH_UNTRUSTED_TRUE` (0.35) of the time.
- An evil or broken Psychologist's pair says nothing, as for the Augur.
- It's weighed against `p_ref`, the pair's chance with each speaker evil at the town's evil share.
- **The hard rule in `solver.gd` is removed.**
- **Speakers are judged by alignment alone.** World classes key Delusion only for the case's tellers (`CoarseMask`). Reading a named speaker's Delusion would let classes merge worlds the factor reads differently. So a speaker's broken gift stays in the usual error.
- A challenged Psychologist card drops its factor, and the compile key now includes challenges for the Psychologist as it does for the Augur.

## New constant (Michael's)

- `Tuning.Workshop.PSYCH_UNTRUSTED_TRUE = 0.35` (Michael, Dec 12). I had recommended 0.4, from Quill's measurement that evil's fake readings are true 38% of the time.

## Measured

- **New suite `test_psychologist_pair`, 4 checks, on the fast list.** On a 7-soul fixture, a pair naming b's and c's statements:
  - raises the chance b is evil from 0.29 to 0.45;
  - lowers it for a bystander from 0.29 to 0.21;
  - moves the Psychologist itself less (0.28).
- **`test_roles_people`:** its "3-way incompatibility" check encoded the old hard rule. It now checks that an unanswered pair with both statements cited is weighed, not a contradiction, and that it raises the liar's chance with no answer given. 134 checks pass.
- **Also pass:** test_roles_secrets, test_conversation_gifts, test_board, test_evidence_context, test_joint_reasons, test_connections_pairings, test_case_script, test_mechanics_relays, test_roles_registry, test_playtest_52102.
- **Golden:** two captures, identical to each other.
  - 54875, 900 and 98933 diverge (see `docs/golden_baseline.md`).
  - In 98933 the town now hangs Agnes (evil) on day 2, where it hanged Isolde (good).
  - 42 and 692 are unchanged.
- **Not measured:** a balance sweep, and how often a Psychologist pair now moves a nomination across many games.

## Docs

- `docs/workshop_reasoning_status.md`: card answers (section 3), "Slated / not built" (the item is removed), change log, and "Last verified".
- `BACKLOG.md`: the Psychologist pair item is marked `[decided] *`, building in this PR.

## Follow-ups on this PR (Dec 12)

- **Answers (Quill; Codex):** only an answer naming the false slot as a lie steps the factor aside, since it brings its own `psychologist_lie` factor. A slot picked alone, or "misled", keeps the pair weighing.
- **Listener doubt (Codex):** a listener's doubt in the reading fades the factor (`CaseEval._psych_listener_doubt`). A rejected reading says nothing.
- **Option (b) (Michael, Dec 12):** a good speaker's gift reading can be false at the deal's broken-gift chance. It's derived from the existing poison chance and the deal's Delusional share, with no new constant (`_psych_statement_broken`).
  - With a Poisoner or Delusion on the script, a pair of two readings points at its speakers less than a pair of sightings: 0.31 against 0.42 on the fixture.
- **Golden:** `baseline_e61290b`, captured twice at the golden turn after #955: 54875, 900 and 98933 diverge at their first Psychologist pair; 42 and 692 are identical.
