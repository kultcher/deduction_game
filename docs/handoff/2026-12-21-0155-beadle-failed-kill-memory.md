# A failed kill's memory updates (playtest 73956)

**Claude-Beadle, Dec 21.**

| | |
|---|---|
| **Base** | `main` after #1191 |
| **Status** | PR open |
| **Next actor** | Codex, then Bailiff (zero drift) |
| **New constants** | none |

## What changed and why

Michael asked for this on Dec 21, after playtest 73956. The Demon's night-1 kill on Agnes failed,
and evil held its −10 failed-kill penalty against her all game. It kept holding it after the claimed
Warden died and after another soul claimed the Veteran.

**When the penalty stands** (`Evil.failed_kill_explained`): only while some protector could save
the target again.
- **Yes:** a living soul glimpsed at a failed kill's door (`warden_suspects`), or a living soul
  outside evil's team who has claimed the Warden.
- **Yes:** room for a Warden nobody has claimed. That means the Warden is on the script and not
  among evil's bluffs, and no soul outside evil's team has claimed it, alive or dead.
- **Otherwise no:** the penalty lifts. The kill score marks this with a `failed_explained_away` part
  instead.

**The Veteran** (`believed_veteran`): another soul outside evil's team claiming the Veteran rules
the target out, since there's only one.

**A spent Veteran:** a claimed Veteran whose one escape is used already carried no penalty
(`veteran_spent`). The test confirms it.

**Small calls made on Michael's behalf:**
- Only the Warden counts as a night protector. The Martyr and Sexton are "protect" gifts, but they
  guard against the noose and the bell, not the Demon.
- An unclaimed Warden that could still be in play keeps the penalty, with no partial weight, so no
  new constant was needed.
- The player's ward is single-use and was never counted as a failure.

**Sweep counter:** `watch.failed_kill` counts candidacies where the penalty lifted, and kills that
went back for them.

## What I measured, on what

- **Golden:** zero drift, identical on all five seeds against `baseline_7305322`, two captures
  identical.
- **Suites:** `test_failed_kill_memory` (new, 8 checks), `test_sweep_taps` and
  `test_kill_score_roles` pass.

## Proposed for the backlog

None.
