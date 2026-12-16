# Storyteller Phase 2: the framework (the nightly read, the lean, the drama tracker)

- **Base:** main at 60cdde3. The branch is `claude/storyteller-framework`.
- **Status:** PR open. No role asks the Storyteller yet, so play is unchanged: golden is identical
  to `baseline_5b73813` at `--tol 0` on all five seeds.
- **Next actor:** Bailiff (review and merge), then Quill (the first batch: Seer, Gravedigger, Clerk,
  Archivist, to Michael's Dec 6 specifics).

## What changed and why

Michael, Dec 6 (through Seneschal): go on Storyteller Phase 2, framework first, then roles in
batches of 3–5, each measured before the next.

- **`sim/storyteller.gd` (new).** Made at setup, one per case (`World.storyteller`).
  - **The nightly read** (`read_town`), once at the very start of each night, before any choice.
    The town's view is the living good NPCs' suspicion of each living soul, averaged. The
    player's cases count only through it (Michael, Dec 6).
    - Lean evil when at least two of the town's top three are evil or the Demon leads. A hanged
      evil always counts as one of the three (Nov 29).
    - Lean good when no evil is in the top half.
    - Otherwise neutral.
    - Night 0 leans evil, nights 1 and 2 read the town, and from night 3 on it's neutral.
  - **Choices:** `choose(w, kind, options, score)` and `choose_chance(w, kind, p, evil_if_true)`.
    A score above 0 helps evil. Leaning evil picks the highest-scoring option, leaning good the
    lowest, and ties are drawn. While leaning, only a share of choices lean: `LEAN_SHARE`, or
    `SETUP_LEAN_SHARE` for setup choices.
  - **Its own random stream,** seeded from the case, so the Storyteller's draws never shift the
    rest of the case. With the Storyteller off, `choose` is exactly `w.pick` and `choose_chance` is
    `w.chance`, which is what the sim did before Phase 2.
  - **Modes:** `auto` (play), `off`, `neutral`, `evil` and `good`. The last two lean on every night
    and every choice, for Michael's three-way test (Nov 29) plus the neutral arm. Scripted cases
    (tutorials, `no_burdens` fixtures) are always `off`.
  - **The drama tracker:** each leaned choice, and each `note` a role makes about a reading gone
    wrong, is kept in `storyteller.drama` and the dev log (`storyteller_read`,
    `storyteller_choice`, `storyteller_drama`). A note carries the reader, the subjects, what they
    learned, what was true and why (`poisoned`, `delusional`, `marked`, `red_herring`). That's
    enough for reveal lines such as "On day 2, the Seer saw Bart as the Demon... but he was
    Marked". Herald builds the lines later; the wording is Michael's.
  - **Evil abilities help evil or stay neutral** (Michael, Dec 6). A mistaken reading is passed
    only wrong answers and marked `evil_ability`. Leaning evil picks the answer that feeds evil's
    world. Otherwise it's generically wrong, drawn evenly, and never the gift working (that would
    make the Poisoner's ability do nothing). This holds under a good lean too, until the good
    lean's content is built.
  - **`SETUP_CHOICES`:** the setup choices by role, from the design doc. `setup_choices(w)` lists
    them for a deal.
- **`sim/tuning.gd`:** new constants in `Storyteller` (Michael's decisions, Dec 6):
  `LEAN_LAST_NIGHT = 2`, `LEAN_EVIL_TOP3 = 2`, `LEAN_SHARE = 0.65` and `SETUP_LEAN_SHARE = 0.36`.
  `tuning_catalogue.md` is regenerated.
- **`sim/world*.gd`:** make the Storyteller at setup and read the town at the start of
  `resolve_night`.
- **Sweeps:**
  - `autoplay --storyteller MODE` sets the mode. A mode other than auto ends the record's mode
    with `_st_<mode>`.
  - `sweep_shard.py --storyteller` passes the flag on.
  - The balance-sweep workflow accepts a cell key `"storyteller"`.
  - `sweep_report.py` labels these cells and pairs each with its passive twin.
  - Sweep records carry a `storyteller` summary: the mode, each night's lean, and choices by kind.
- **`tools/measure_storyteller_choices.gd` (new):** counts setup choices per dealt case.
- **`tools/test_storyteller_lean.gd` (new, 42 checks, on the fast list):** finds its deals with
  `fixture_seeds.search_deal` (two Minions, six good townsfolk). It covers the thresholds
  (Demon first, two evil in the top three, none in the top half, mixed), a hanged evil, the
  last leaning night, the forced modes, `choose` / `choose_chance` in each mode, the world's
  stream untouched while active, ties, auto's two shares, determinism by seed, scripted cases off,
  the mode override, and `setup_choices`.
- **Docs:** `DESIGN.md` (the Storyteller during play) and `docs/balance_sweep.md` (the cell key
  and the record field).

## The values (new constants; Michael decided them Dec 6)

| Constant | Proposed | Why |
|---|---|---|
| `LEAN_SHARE` | 0.65 | I proposed 0.5 ("default leans are modest", Dec 4). Michael chose 0.65 to "see how that feels": while leaning, about two choices in three go the lean's way. |
| `SETUP_LEAN_SHARE` | 0.36 | A 10-NPC case has 2.8 setup choices on average (2.4 at 7). At 0.36 about one per case leans evil, so setup doesn't all lean (Dec 6). |
| `LEAN_LAST_NIGHT` | 2 | Nov 29: lean on nights 0–2, neutral from night 3. |
| `LEAN_EVIL_TOP3` | 2 | Nov 29: two of the top three evil. |

**Setup choices per case** (`measure_storyteller_choices`, 300 dynamic deals each from seed 100000):

| Town | Mean | Spread |
|---|---|---|
| 10 NPCs | 2.79 | 1: 7%, 2: 30%, 3: 44%, 4: 15%, 5: 4% |
| 7 NPCs | 2.44 | 1: 11%, 2: 42%, 3: 39%, 4: 7%, 5: 0.3% |

Roles in play at 10 NPCs: Clerk 62%, Rumormonger 60%, Archivist 51%, Registrar 44%, Seer 23%,
Chronicler 13%, Executor 12%. The Surveyor is counted only when a Marked soul is dealt (13%).

**Michael's answer (Dec 6):** leave the good-lean rule as it is. Good's win rates are high enough that it doesn't need help. "Revisit the good-lean trigger" goes on the backlog as [tentative] with Quill as owner, which Vicar adds in #788. The measurements below stand.

## A question for Michael: the good lean almost never fires

In auto mode, on passive bot games, each night's lean came out as follows:

| Night | 7 NPCs (60 games) | 10 NPCs (14 games) |
|---|---|---|
| 0 | evil 100% (by rule) | evil 100% |
| 1 | evil 39%, neutral 61%, **good 0%** | evil 29%, neutral 71%, good 0% |
| 2 | evil 63%, neutral 37%, **good 0%** | evil 62%, neutral 38%, good 0% |
| 3+ | neutral (by rule) | neutral |

"No evil in the top half" almost never holds: with three evil among ten, one of them is nearly
always in the town's top half. A hanged evil also counts as top three, so once an evil has been
hanged the lean is never good. As set, the Storyteller would lean evil or stay neutral and almost
never good. That's not the self-balancing Michael expects (Dec 6).

Options, if he wants the good lean to fire:
- (a) lean good when no evil is in the top three;
- (b) lean good when at most one evil is in the top half and the Demon isn't in the top three;
- (c) leave it as is.

My recommendation is (a). It mirrors the evil rule and fires when the town's three leading
suspects are all innocent. This doesn't block the framework, since no role asks yet.

## First batch (proposed): Seer, Gravedigger, Clerk, Archivist

- **Seer:** the Red Herring (setup), whether a Marked soul registers as the Demon, and what a
  broken gift answers.
- **Gravedigger:** Michael's example. A broken reading of a hanged Minion shows its bluffed role
  under an evil lean. Also whether a hanged Marked soul registers.
- **Clerk:** the setup pair and role. Under an evil lean, a mistaken reading names evil's bluff
  role with the evil bluffer in the pair (Clerk is in 62% of cases).
- **Archivist:** the setup pair and Minion. Under an evil lean, it pairs the Minion with a
  townsfolk who's a valuable Demon target if they disclose (51%).

The good-lean content for mistaken readings is Michael's Dec 6 approach: a mistake the reader can
see clashes with what it trusts, so it says "my gift may have been turned". It's paired with
Beadle's change to when that doubt is voiced, and both come later. Until then a mistaken reading
under a good lean is generically wrong, drawn evenly. #778 doesn't fire for readings that name
the dead (the Gravedigger), so the evil-lean batches can go ahead.

## Measured

- **Golden:** two Linux captures are identical to each other and to `baseline_5b73813` at
  `--tol 0` on all five seeds (no role asks yet).
- **Suites:** these pass locally: `test_storyteller_lean` (42/42), `test_storyteller_deal`,
  `test_bare_compile`, `test_evidence_stats`, `test_tutorial_controller`, `test_tuning_hoist`,
  `test_trace_solver` and `test_changeling`.
- **Autoplay smoke:** `--storyteller evil` writes mode `passive_st_evil` and leans evil on every
  night; a bad mode stops with a message.
- **Not measured:** any change to play, since there's none until roles join.

Claude-Quill
