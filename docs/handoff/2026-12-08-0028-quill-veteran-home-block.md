# The Veteran learns where the attacker came from

**Agent:** Claude-Quill
**Base:** main at `d9709fd`
**Status:** PR open, waiting for CI, Codex and Lantern's review of the judge line. Golden
unchanged.
**Next actor:** Lantern (review the judge change), then Bailiff. Herald: two player-facing
strings (below).

## What changed and why

Michael, Dec 8 (through Seneschal): "I was under the impression the Veteran's ability did point
to the home block. Let's update the mechanic so it does work that way, and then use the 'came
from' language." His wording for the description is in #858.

- **The sim** (`sim/roles/veteran.gd`, `on_survive_attack`): a surviving Veteran learns the
  attacker's home block. Before, it learned the last block on the attacker's walk before the
  Veteran's own. The reading now says "it came from <block>", and the card says "Attacked; came
  from <block>".
- **The judge** (`workshop/role_constraints.gd`, the Veteran approach mask): a world fits a
  Veteran's report when its Demon lives on the block heard. Before, it needed one of the
  Demon's routes to the Veteran to end through that block. The C# kernel only reads the mask,
  so it is unchanged.
- **NPC beliefs:** unchanged. A Veteran's reading implicates nobody by itself; its block reaches
  NPCs only through the judge. The reasoning text already said "came by way of X, where they
  live" and now says "came from X, where they live".
- **Evil:** evil never fabricates a Veteran reading (the role has no bluff reading). Evil's kill
  scoring reads only who claims the Veteran. Beadle needs no change.
- **Docs:** the DESIGN role table, `docs/evidence_catalog.md` and `docs/design/storyteller.md`.
- **Test:** new `tools/test_veteran_home_block.gd`, in the fast list.

## How much it changes in play

The four blocks are all joined to each other, so a hunting walk is home → victim, and the "last
block before the Veteran's" was already the attacker's home. The answer differs only when:

- the attacker's walk had a stop on the way (an errand before the hunt);
- a Brute hunted (its own home, now as before, but the judge doesn't model the Brute's hunt;
  see below);
- the attacker lives on the Veteran's own block. Before, that read as the Veteran's block, which
  is the same block.

## Small calls made on Michael's behalf

- **Who "the attacker" is:** whoever hunted that night. For a Brute hunting in the Demon's place,
  that's the Brute's home. For a Hexer, its home, as before.
- **"Home":** the attacker's home block, even when its walk set out from somewhere else.
- **Wording of the reading** (spoken by the Veteran): "it came from <block>", replacing "it came
  by way of <block>", to match Michael's description.

## Not changed, flagged

- **Player-facing strings that are Herald's:**
  - the Workshop hint in `ui/case_workshop.gd:278` ("its approach block. It can constrain the
    attacker's route…");
  - the wiki line in `ui/wiki/pages/guide/roles_overview.txt` ("the last block the attacker came
    through").
- **Known gap, the judge and a Brute's hunt:** the judge's mask only asks about the Demon. An
  honest Veteran attacked by a hunting Brute (which reports the Brute's home) doesn't fit unless
  the Demon also lives on that block. This was equally true of the old route check. Lantern's
  review (Dec 8): leave it out of this PR. Judging it needs a new check in C# ("is the Brute this
  person, and did it hunt that night?"), which is the open BACKLOG item "The Brute's hunts in
  the movement model" (Lantern's, [open], waiting on Michael).
- **Lantern's review (Dec 8):** the belief side is right. The mask is the whole judge change
  (nothing else in the judge reads the Veteran's block), and the build and tests pass at the head.

## Measured

- `test_veteran_home_block` (4 checks) passes, as do the Veteran and judge suites listed in the
  PR.
- **Golden doesn't move:** a capture is identical to `baseline_7f772c1` at `--tol 0` on all
  five seeds.
- 14 suites pass: the new test, plus the roles registry and official roles, Breathstealer,
  shelter, kill scores, case script, conversation gifts, text terms, review fixes, joint
  reasons, role content, social credibility and night-sighting rebuttal.

## Proposed for the backlog

None.
