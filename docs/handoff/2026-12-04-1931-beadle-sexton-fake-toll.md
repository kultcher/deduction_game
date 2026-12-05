# Evil Sexton bluffers fake a toll

- **Agent:** Claude-Beadle
- **Base:** main `7707664b`
- **Status:** PR open; golden identical
- **Next actor:** Bailiff (merge). Lantern: "a toll-less Sexton draws doubt", the belief side of the same item.

## What changed and why

BACKLOG "Sexton bluffs: fake tolls, and a toll-less Sexton draws doubt" (Michael, Nov 30; playtest 90470, Coroner #665; build approved Dec 4 via Seneschal). This is the bluff side. All of it is in `sim/roles/sexton.gd`.

- **The fake toll:** an evil NPC bluffing the Sexton now fakes one toll.
  - **When:** each night from night 1 it decides with exactly the real Sexton's weighing (`_toll_parts`, now shared with `try_toll`), so neither its timing nor its silence is a tell.
  - **How it's recorded:** as a fabricated Sexton reading, logged as a lie with its reason (`generate_bluff_reading`).
- **Nothing really happens:** no bell rings, it doesn't walk, and no minion is suppressed.
- **Its story:** asked about that night once it has claimed the Sexton, it tells the Sexton's duty story ("I tolled the bell and walked every parish") wherever it really was (`uses_night_duty_alibi`).
- **Its timing:** it tells of the toll on the real Sexton's schedule, from the second morning after, once the bell would have worn off (`may_share_reading`).

## Constants

None.

## Measured

- `test_sexton_fake_toll`: new, 9 checks. It finds a fixture seed (100000) whose Sexton-bluffing Demon fakes a toll, then checks:
  - it happens once, never on night 0;
  - it's a logged lie;
  - no bell rings;
  - the duty story covers that night only;
  - the timing matches a real Sexton's.

  It's on the fast list (about 90 s).
- Also pass: `test_sexton_toll_tour`, `test_forced_bluffs`, `test_evil_play`, `test_roles_registry`.
- Golden is identical to `baseline_8965700` at `--tol 0` on all five seeds. None of them has a Sexton bluffer.

## Follow-up (Codex on #741, Dec 5)
- **Evil out as the Sexton now tells the town of its faked toll at the meeting,** as a real Sexton does. It uses the same words and card, starts on the second day after the "toll" night, and tells it once. A new generic role hook, `on_bluff_public`, runs for evil bluffers in `MindMeeting._go_public`.
- **Asked about its gift in private,** the bluffer gives the same passive answer as a real Sexton. Neither tells of a toll that way.
- **Measured:**
  - `test_sexton_fake_toll`: 13 checks, now including the meeting path.
  - Golden is identical to `baseline_0053875` at `--tol 0`.
  - `test_sexton_toll_tour`, `test_forced_bluffs`, `test_evil_play`, `test_roles_registry` and `test_meeting_flow` pass.
