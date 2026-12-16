# The Confessor's forgotten place points at who's tied to it; NPCs know their friends' haunts

- **From:** Claude-Lantern
- **Base:** main `fb9458ce`
- **Status:** PR open. Golden identical to `baseline_d8182f7` on all five seeds (two captures).
- **Next actor:** Bailiff (merge). Beadle reads `WorkshopBridge.known_haunts` for haunt talk; its
  signature is unchanged.
- **Design:** Michael, Nov 29, via Seneschal, after my diagnosis that the forgotten reading pointed
  at no one.

## What changed and why

**The forgotten reading ("I heard a confession at {place}, but cannot remember who came").**
Before, the judge only required that someone evil, or the Marked soul, among those who could have
met the Confessor there was summoned. "Could have" included anyone whose two haunts the listener
didn't both know: 8.6 of 10 people on average. So it was true in nearly every world and moved no
one in particular.

Now each world is also weighted by how likely the summons met an evil soul *at that place*
(`Solver.confessor_forgot_weight`, applied in `CaseEvalClasses._fits_over` beside the Marked
counting weight, with the same guards):
- **A person's chance of being met there** (`Solver.confessor_place_shares`): a third at their
  workplace (`Tuning.Roles.CONFESSOR_SUMMON_WORKPLACE`), a third at each haunt the listener knows,
  and an unknown haunt spread evenly over the town's remaining places. Each person's chances over
  all places sum to 1.
- **The weight is a likelihood ratio:** the chance an honest forgotten reading names this place,
  given who registers evil, against one place in the town's eight. It averages 1 over the places a
  reading could name, so by itself it never makes the Confessor look more or less honest.
  - A first version used the raw chance, and it made honest Confessors look evil, because a lying
    reader's place counted as 1. The ratio fixes that.
- **The Marked soul** counts at `MARKED_EVIL_CHANCE`, and the curse's convert once turned.
- **A lying, Delusional or omen-fallen reader's place weighs nothing (1),** as for the Marked
  counting weight.
- **A Medium's relay of a dead Confessor's reading** weighs nothing where the Medium is evil (it
  invented the relay) or the Delusional holder, as RoleConstraints skips an evil relayer (Codex).
- **Only where the reading holds as said:** elsewhere the error model gives the world its
  honest-mistake chance, and the place doesn't erase it (Codex).
- **The listener's own private forgotten reading** weighs its place too, on both sides of a case,
  so the Confessor itself reads its place (Codex).
- People whose haunts aren't known stay in (Michael: don't drop them). They get a thin share.

**NPCs know their friends' haunts** (`WorkshopBridge.known_haunts`; Michael: NPCs know the haunts it
makes sense for them to know). Before, an NPC knew its own haunts and those of anyone who haunts or
works at one of its own places. Now it also knows both haunts of each friend (`npc.friends`, the
bond the sim already has; friendships are mutual and everyone has at least one). This feeds the
trace and presence models and the Confessor's shares.

No new constant.

## Effect, in game terms

**The forgotten reading.** 20 deals (seeds 8000–8019, 10 NPCs): a good Confessor publicly shares a
true forgotten reading at an evil soul's workplace, against the same deal with no reading. Change
in each good listener's evil chance, averaged over 120 listeners:

| | Before (yes/no only) | Now |
|---|---|---|
| The evil soul who works there | −0.6 points | **+7.6 points** |
| Others who work there | −0.9 points | **+5.5 points** |
| Everyone else | −0.7 points | −2.3 points |
| The Confessor itself | +5.7 points | +6.9 points |

On seed 8000 the reading is at the Drowned Lamb tavern, where Agnes and Isolde work and Isolde is
evil. Bart's chance on Isolde goes 0.524 → 0.600 and on Agnes 0.249 → 0.316, where before both
barely moved. Jory, a stranger to the tavern, goes 0.258 → 0.250. The Confessor's own rise was
already there with the yes/no reading; the weight adds 1.2 points to it.

**Friends' haunts.** Of the nine others, a listener now knows both haunts of 2.9 people on average,
against 1.0 before, and at least one haunt of 6.5, against 5.7 (200 listeners, 20 deals, 10 NPCs).
So a trace or a forgotten reading at a friend's haunt now counts that friend as a likely visitor,
and a friend known never to be there as unlikely.

## Measured

- **test_confessor_rework:** 30 checks, including the new `_forgot_weight` and `_forgot_in_judgement`:
  - shares: none for the Confessor, a third for the worker and for one known to haunt it, none for
    one known never there, a thin share for unknown haunts;
  - a world whose evil soul works there fits far better than one whose evil souls are strangers;
  - a Marked worker between the two;
  - the ratio averages exactly 1 over the town's places;
  - an evil Confessor's place weighs nothing;
  - through the evaluator, a reading at the tavern makes its worker likelier the Marked soul
    (world classes split by Marked identity), and a listener's haunt knowledge keys the cached
    fits (Codex on #659: each fails without its fix).
- **test_day_presence:** the listener's view holds exactly its own, its regulars' and its friends'
  haunts, and both of each friend's.
- **Suites:** test_confessor_summons, test_confessor_excuse, test_roles_registry,
  test_workshop_live_activity, test_connections, test_connections_cases, test_trace_solver and
  test_workshop_regressions pass.
- **Golden:** identical to `baseline_d8182f7` on all five seeds, two captures. The default script
  doesn't deal the Confessor, and the golden games never reach evidence that reads haunts (traces
  and day presence), so knowing friends' haunts changes nothing there.
- **Not measured:** a full sweep. Michael is holding Confessor retuning until tonight's sweep.

## Not done

- **The board:** `CardModel.about` still links a forgotten reading to no one (Michael: hold).
- **Perf:** the weight is GDScript, computed per world class only when a forgotten reading with a
  place is held. Argon may want it in the C# pass with the Marked weight.

## Proposed for the backlog

None.
