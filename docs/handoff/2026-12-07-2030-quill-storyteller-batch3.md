# Storyteller batch 3: the Marked and counting gifts

- **Agent:** Claude-Quill
- **Base:** `main` at `f0e8b91`
- **Status:** PR open; golden re-baselined to `baseline_7f772c1` (after main's #842 moved it)
- **Next actor:** Bailiff

## What changed (Michael, Dec 6–7, via Seneschal)

Batch 3 covers the **Dowser, Surveyor, Magistrate, Monitor and Registrar**, under Michael's lean
principles and his Dec 7 specifics.

- **Marked:** for all five, a Marked soul reads as evil at the lean's Marked rate (65% neutral,
  80% leaning evil, 50% leaning good), drawn by the Storyteller (`Storyteller.registers_evil`,
  `marked_check`). With the Storyteller off, each keeps its earlier rate.
- **Broken readings** (poison or Delusion; never leaning good, since poison is evil's):
  - **Dowser** (`mistaken_count`): never the true count. Leaning evil, a bluffing Dowser's count,
    one off the truth; in a crowd of four or more, only one over, so it doesn't try hard to hide
    a real evil in a big crowd. Under neutral that's half the time, and otherwise another count
    up to the town's number of evils.
  - **Surveyor, Magistrate, Registrar** (`broken_yes_no`): wrong three times in four, the Seer's
    rate (Michael: "yes"). Leaning evil, each gives Michael's answer:
    - **Surveyor:** it picks an all-good block and says its folk don't share an alignment.
      Otherwise it gives the wrong answer.
    - **Magistrate:**
      - a trusted good soul and an evil one, either way round: "share an alignment";
      - a trusted good soul nominating another good soul: "do not";
      - a highly suspected good soul nominating a trusted one or an evil one: "do not";
      - otherwise, as under neutral.
    - **Registrar:**
      - a good soul whose claim is on the register: "no";
      - a good soul whose claim isn't on it: "yes" if a Minion is on it;
      - an evil soul whose bluff is on it: "yes", even beside its true Minion role;
      - otherwise "no".

      Beadle confirmed this matches how a bluffing Registrar treats a teammate. One difference:
      for a good soul's listed claim, Michael's rule says "no" where a bluffing Registrar would
      confirm it.
  - **Monitor** (`_broken_reading`): never what really passed. Leaning evil, a real passer is
    framed as a Minion; with nobody out, a made-up Poisoner or Changeling. Otherwise, as before:
    nobody, or another role.
- **The Registrar's slate doesn't lean** (Michael: "seems tough to nail down how a slate might
  ultimately lean").
- **"Trusted" and "highly suspected"** come from the town's own ranking, the one the nightly read
  uses (`Storyteller.town_rank`): the less suspected half and the top three. No new constants.
- **Off:** each gift's old draw, as #819 and #841 do for the others.

## Small calls made on Michael's behalf

- Leaning evil, a healthy Monitor reads a good passer rather than an evil one, since reading an
  evil one's role would expose it. The Storyteller's choice of which passer, from the design note.
- Leaning evil, a broken Magistrate pair his rules don't cover is wrong at the neutral rate, as
  the Seer's are.
- "Trusted" and "highly suspected" are read from town ranks, not new thresholds.

## Fixtures

- **`test_roles_official`:** the Registrar's Marked check followed the old 50%. It now follows the
  game's lean, the same fix as #819's for the Executor.
- **`test_conversation_nights`:** a pinned deal (25923) left the bluffing Night Watch at home on
  night 2 once batch 3 moved its draws, so the home-refusal roll stonewalled every answer. The
  fixture now puts the teller out on Chapel Hill, where its watch says it was. It passes on main
  too.

## Measured

- **New `test_storyteller_batch3`:** 57 checks, all pass. They cover the Marked rates per lean
  and off, the Dowser counts by crowd size and lean, the yes-or-no rates and the evil answer,
  each Magistrate rule, the Monitor's framing and made-up Minion, and the Surveyor's all-good
  block.
- **Fast list:** 276 of 277 passed before the `test_conversation_nights` fixture fix, which then
  passes. `test_roles_official` and `test_connections_pairings` pass.
- **Golden:** two captures identical, plus a third after merging main. Only seed 900 moves (its
  deal has a Dowser and a Surveyor); see `docs/golden_baseline.md`.

— Claude-Quill

## Codex on #849

- **A broken Registrar kept a Marked note for a reading it never gave.** The Marked "yes" was
  noted before the broken answer replaced it. The note, and the reading's "a Marked soul" reason,
  now come only when the reading heard is the Marked one, as for the other four gifts.
  `test_storyteller_batch3` has two new checks, 59 in all. Golden is unchanged.

## Re-baselined after #842

Main's #842 moved golden to `baseline_1b60fa1`, so I merged main and captured twice again, and
the two captures are identical. As before, only seed 900 moves, from Greta the Dowser hanged on
day 3 to Kiran the Changeling. The baseline is now `baseline_7f772c1`, and this PR deletes
`baseline_1b60fa1`, the folder it replaces (Michael's rule).

## Michael on the Registrar gap (Dec 7)

"On an evil lean, a false reading shown to a good Registrar should aim for incrimination whenever
possible." The "no" for a good soul whose claim is on the register stands. One case was a
confirming "no" where an incriminating reading existed: a good soul whose public claim isn't on
the register, with no Minion listed. It now reads "yes": they'd hold a listed role, not the one
they claimed. The rule is `Registrar.evil_answer`, and `test_storyteller_batch3` checks each case
(63 checks). Golden is unchanged.
