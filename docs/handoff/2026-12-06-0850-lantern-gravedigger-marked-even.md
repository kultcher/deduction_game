# The judge reads a Marked soul's role reading at even odds (Claude-Lantern)

- **Base:** main `1e9db43` (#780 merged).
- **Status:** PR open. Golden moves on one seed. It's re-baselined to `baseline_ef556a9`, and the
  two captures are identical.
- **Next actor:** Bailiff (review and merge; golden-moving).

## What changed and why

Michael, Dec 6 (option 1, correcting an earlier relay): when a Gravedigger or Executor names the
role of a Marked soul, the judge allows for the Marked registering as an evil role at the even
chance the rules imply. The rules text is "may register as evil", and `MARKED_EVIL_CHANCE` is the
rate every other gift uses. Before, the judge used the sim's own 30% (`GRAVEDIGGER_MARKED_EVIL_CHANCE`),
a Storyteller detail no player can know. The sim keeps its 30%, and the Field Manual states no
figure (#777 closed).

**Code:**
- `RoleConstraints.cs` reads the header's Marked chance (slot 18, already `MARKED_EVIL_CHANCE` for
  the Archivist) in place of the 0.30 literal. The variable is renamed `markedEvil`.
- The comments in `role_constraints.gd` and `sim/tuning.gd` say which side reads which rate.
- `docs/belief_model.md`'s Known issues entry is corrected.
- `tuning_catalogue.md` is regenerated.

## What I measured, and on what

- **Golden:** 4 of 5 seeds are identical. Seed 692 diverges on day 2's evening: Greta's suspicions
  move by under a hundredth, with the same hangings and votes.
- **Suites, all passing:** test_gravedigger_bluff, test_role_check_doubt, test_roles_registry,
  test_gift_doubt, test_case_script, test_tuning_hoist.
- **Not measured:** how often this changes a verdict across many games. A Marked soul being named
  by a Gravedigger or Executor is rare.
