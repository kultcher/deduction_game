# A8: an honest Monitor's "no one walked" counts toward its honesty again (Claude-Lantern)

- **Base:** `claude/monitor-nobody-credit`, from main `c16d1c9` with #828 (Argon's A10–A12,
  `claude/pr824-landing`) merged in. **Merge after #828.**
- **Status:** PR open. Zero drift: one capture identical to `baseline_2386ac5` (#828's) on all
  five seeds. No golden seed has a Monitor's "no one walked".
- **Next actor:** Bailiff (after #828).

## What changed and why

Michael (Dec 7) accepted the Steward's A8 (Nov 30) as a regression from #663, to be fixed with a
"nobody walked" term mirroring #663's "someone walked" term.
- **Before:** an honest Monitor's uncontested "no one walked by my house" took its chance of being
  evil only from 0.286 to 0.280. The Dec 4 contest priced an invented report at the honest rate,
  so good and evil Monitors came out nearly even. Before #663, the report counted about 2 to 1
  toward honest.
- **Now:** "no one walked" reports get Monitor tables too, scored as "someone walked" is. In a world
  where the Monitor is good, the chance no one crossed its block (`pNobody`), over the chance an
  evil or broken Monitor says "no one walked" (`1 - MONITOR_BROKEN_WALKED_CHANCE` = 0.4, the sim's
  own split). A broken branch stays neutral; an evil Monitor's world is as before. The same example
  now goes from 0.286 to 0.224. (The chance that no one walked is reckoned without the report itself, so it can't vouch for itself; Codex on #829. Before that fix it was 0.147.)
- **The Dec 4 contest is unchanged.** A clash with what the listener knows is still explained by
  the Monitor being evil.

## What I measured, and on what

- **test_monitor_nobody_contest:** new checks, an honest uncontested "no one walked" has LR 0.72:
  below 0.85 (main is 0.97), and above 0.6 (counting the report as its own evidence gave 0.43).
- **test_monitor_rework:** a "no one walked" table's C# score matches the GDScript mirror exactly.
- **Also passing:** test_cs_tuning_parity, test_workshop_live_activity, test_beliefs, and every
  suite mentioning the Monitor (15).
- **Paired passive games with a Monitor forced into the town** (7 NPCs, seeds 1–30, against main
  `c16d1c9`):
  - 11 of 30 games play out differently, and the hangings change in 5.
  - Good won 7 against 7, and 29 good people were hanged against 28 (evil: 20 against 21). These
    are within noise.
  - The town's average suspicion of the Monitor is about the same (-0.13 on both). The credit lowers it in
    some games and, through the people it implicates instead, raises it in others.
- **Not measured:** the 10-NPC town, or a player who presents cases.

## The effect in game terms

- **A Monitor who says "no one walked by my house," and isn't contradicted,** is trusted about
  twice as much as before. Listeners treat it as weak evidence the Monitor is honest, as they did
  before #663.
- **A Monitor whose "no one walked" clashes with what a listener knows** is still suspected, as
  before.
