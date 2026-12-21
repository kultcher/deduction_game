# A Lamplighter's count against its teller's own sighting (playtest 73956)

- **Author:** Claude-Lantern
- **Base:** `main` at `1e4d2ee1`, branch `claude/lantern-count-own-sighting`
- **Status:** PR open
- **Next actor:** CI and Codex, then Bailiff. Golden doesn't move.

## What changed and why

Seneschal relayed this from playtest 73956 (Coroner's note 2 on #1189, seq 1061 and 1072).
Bartholomew, the Demon bluffing Lamplighter, said he counted 0 others out on night 4, then that he
saw Merrin out on his duty that same night. Neither the solver nor any NPC's beliefs registered the
clash. The player caught it alone.

**Why:** a count only ever tells the movement model who was *out*. A count that conflicts with
other evidence is caught in one place: `_list_mix` checks whether any route fits the count and
the *certain* evidence. If none does, the count's sound branch (a good teller's honest count) is
ruled out, and it tells against its teller. Since #346, certain meant:
- the count itself;
- the listener's own nights and sightings;
- traces.

Anyone else's sighting was left out, since it could be the lie, and that included the counter's
own sighting.

**The fix:** `certain_for_count` takes the count's teller. The teller's own sighting that night
counts as certain when it's not quoted, not relayed, and there's no Changeling on the script (a
stolen face). The sound branch only exists in worlds where the teller is good, and there its own
sighting is honest too, so the pair leaves "poisoned, or lying". Anyone else's sighting still
can't rule a count out. This is a general rule about one speaker's statements, not a
Lamplighter-only case.

## Measured

- **A minimal board,** seven people. A claims Lamplighter and is a neutral listener's suspect:

  | Cards A has told | A evil, before | A evil, after | B evil, after |
  |---|---|---|---|
  | Saw B out | 0.262 | 0.262 | 0.508 |
  | Saw B out, counted 0 others | 0.262 | **0.640** | **0.348** |
  | Saw B out, counted 1 other | 0.262 | 0.262 | 0.508 |

  Before the fix, adding the count changed nothing at all.
- **The player's board** in `test_lamplighter_count_mix` (a real 10-NPC deal): the case "the
  Lamplighter is evil", citing its own sighting, reads ×8.7 with a count of nobody and ×0.87 with
  a count that fits.
- **Golden:** identical to `baseline_2246dbe` on all 5 seeds at `--tol 0`.
- **Suites, 7/7 pass:** `test_lamplighter_count_mix`, `test_honest_mistake`, `test_frame_memory`,
  `test_juror_claims`, `test_case_eval`, `test_connections_why`, `test_evil_frames`.

## Follow-up: the Changeling, and the real 73956 case

73956's script had a Changeling, and the first version kept a sighting out of the check whenever
one was on the script, since any glimpse might be a stolen face. That would have left 73956
itself untouched. But for a count of nobody, a stolen face doesn't help the teller: whoever wore
it was out. So a count of 0 beside the teller's own (or the listener's own) unquoted glimpse of
anyone else that night is ruled out whatever the script (`own_glimpse_of_other`).
`test_lamplighter_count_mix` checks it on a deal with a Changeling: x3.96 with a count of nobody,
x0.92 with one that fits.

I replayed the log exactly, on the commit it was played on (`54efc17`; 166 steps, no divergence),
and rated the player's case #186, "Bartholomew is suspicious", citing #183 (the count) and #184
(the sighting):

| The case | Before | After |
|---|---|---|
| The two cards, as the board weighs them | Weak, x1.43 | **Strong, x16.7** |
| As she filed it, with a "lying" challenge on the count | Weak, x1.42 | Weak, x1.42 |

Her challenge on the count takes the count as a lie, which removes the contradiction it would
have shown. That's how reading challenges work (Quill's), so it isn't changed here.

## Docs

`docs/workshop_reasoning_status.md`: a section 4 entry, a change log line, and a "Last verified"
note.

## Related

Beadle is making evil's Lamplighter bluffs consistent with its own frames (Michael's rubric). This
PR is the town's side: when a bluffer slips anyway, the slip now counts against it.
