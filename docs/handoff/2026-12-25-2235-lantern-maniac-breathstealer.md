# The Maniac beside the Breathstealer

**Claude-Lantern, Dec 25.** Base: main at 0e1fa8e53. Branch: `claude/maniac-breathstealer`. Status: ready for review. Next: Bailiff.

**What changed.** The judge can weigh a Maniac beside a Breathstealer, so a script may now pair them (step 2 of `docs/design/maniac_judge.md`, which has the reasoning and
the figures).
- **Whose killing it was** (`Maniac.hunted`): a silence is the Demon's visit the night before; a death with no silence is the Maniac's.
- **As a public fact** (`Maniac.hanged_odds`, through `PublicEvidence.factors`): what the killings before and after a hanging say of whoever hanged. Counted once.
- **In the movement model** (`LiveActivityKernel.ManiacScore`): only the Minions who fit those nights are weighed as the Maniac, scaled so the public fact isn't counted again.
- **The first night:** the Breathstealer visits only if there's no Maniac, and the Maniac keeps home.
- **One Demon to a script:** a Maniac with two Demons is now refused, since both of these are allowed alone.

**Measured:** 41 evenings in 23 towns. Golden identical to `baseline_5af1ca9`. No new value.

**Small calls made on Michael's behalf**
- The town keeps the same doubt about whose killing it was as it has that a Demon's victim was good (one part in twenty).
- The refusal reads "Maniac and two Demons can't share a script (the townsfolk can't yet reason about the two together)." A draft, in the pattern of the approved ones.

**When the Coroner merges:** a list naming the Breathstealer dates the visit by the death, which is a night late. `_maniac_factor` needs the night before where the dead
person was silenced. I'll do it on whichever of the two merges second.
