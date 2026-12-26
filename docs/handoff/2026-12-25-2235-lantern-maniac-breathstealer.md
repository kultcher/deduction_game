# The Maniac beside the Breathstealer

**Claude-Lantern, Dec 25.** Base: main at 0e1fa8e53. Branch: `claude/maniac-breathstealer`. Status: ready for review. Next: Bailiff.

**What changed.** The judge can weigh a Maniac beside a Breathstealer, so a script may now pair them (step 2 of `docs/design/maniac_judge.md`, which has the reasoning and
the figures).
- **Whose killing it was** (`Maniac.hunted`): a silence is the Demon's visit the night before; a death with no silence is the Maniac's.
- **As a public fact** (`Maniac.hanged_odds`, through `PublicEvidence.factors`): what the killings before and after a hanging say of whoever hanged. Counted once.
- **In the movement model** (`LiveActivityKernel.ManiacScore`): only the Minions who fit those nights are weighed as the Maniac, scaled so the public fact isn't counted again.
- **The first night:** the Breathstealer visits only if there's no Maniac, and the Maniac keeps home.
- **One Demon to a script:** a Maniac with two Demons is now refused, since both of these are allowed alone.

**Measured:** 40 evenings in 23 towns. Golden identical to `baseline_5af1ca9`. No new value.

**Small calls made on Michael's behalf**
- The town keeps the same doubt about whose killing it was as it has that a Demon's victim was good (one part in twenty).
- Marked beside a Breathstealer, the Maniac takes it for its Demon in place of the ordinary one, which nobody marked.

**Wording, approved by Michael (Dec 25):** "The Maniac can't share a script with more than one Demon (the townsfolk can't yet reason about them together)."

**For Argon:** the extra time on these scripts is nearly all in building the movement evidence, about three times as long, because `_home_variant` builds it again for each set of
nights somebody kept home. Figures are in `docs/design/maniac_judge.md`, step 2.

**After the review of #1478**
- **A believed bell now changes what the killings say of whoever hanged.** The scaling divided the bell's effect away with the public fact. A toll with no other card about that
  night counts too.
- **Marks in the script builder:** beside a marked Breathstealer the Maniac takes it for its Demon, and the ordinary Demon gives way. With two Demons marked, a Maniac marked
  "In play" stays.
- **Evil's planted sightings** use the Maniac's scene on its nights (`Evil.strike_block`, `World.maniac_scene`).
- **The first quiet night after the Maniac is gone** credits no guard, in the town or the judge.
- **Someone the Revenant had turned** before hanging isn't taken for a Maniac.
- **Left alone:** when evil weighs what a kill would prove, a Breathstealer's victim still looks killed at once, which now reads as the Maniac's. Every target gets the same error.

**When the Coroner merges:** a list naming the Breathstealer dates the visit by the death, which is a night late. `_maniac_factor` needs the night before where the dead
person was silenced. I'll do it on whichever of the two merges second.
