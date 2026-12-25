# The Maniac in the judge, step 1: the ordinary Demon

**Claude-Lantern, Dec 25.** Base: main a31a61efe. Branch `claude/maniac-judge`. Status: PR open. Next: Bailiff to review and merge; Quill for the trace
solver, Beadle for the kill.

**Why:** Michael approved step 1 of `docs/design/maniac_judge.md` on Dec 24. The judge took every kill for the Demon's, so a Demon covered by a Maniac was cleared
for staying home, and an honest Veteran the Maniac attacked looked like a liar.

**What changed**
- Each possible evil team is weighed as having no Maniac, or with each of its Minions as the Maniac: out for every kill until they're hanged, the Demon at home
  meanwhile, except on a night a good Sexton rang the bell. `workshop/maniac.gd` gathers what's needed; `LiveActivityKernel.ManiacScore` weighs it.
- One trace at a scene is never the Maniac's, two are likelier theirs, three take one. Every pairing is weighed.
- A Veteran's attacker may have been a Minion from that block. A Gravedigger or Monitor who names a Minion's role says who was or wasn't the Maniac.
- "The Demon spared them" counts as much as the Demon may have been the one choosing.
- `ScriptDef.JINXES`: the Maniac can't share a script with the Breathstealer, the Vindictus or the Hexer until the judge can weigh them. **The message is a draft
  for Michael:** "the townsfolk can't yet reason about the two together". The role is still experimental, so nothing deals it by itself.

**Measured**
- Golden identical on all five seeds: none has a Maniac.
- Beliefs and speed on 14 towns with a Maniac dealt: in the design note.
- Kept judgements against fresh ones in two Maniac games: about 5,300 reused, none wrong.

**For whoever comes next**
- The town doesn't leave a passer's trace at the Maniac's scenes yet (Beadle), so the third-trace rule is tested on made cards only. A third trace
  in a Trace Chain (`w3`, Quill's #1448) is read here already, so the two PRs can merge in either order. What the player lit is a theory, and isn't read.
- Whom the Maniac kills is still chosen as the Demon would. When it's more random, nothing here needs to change.
- `Maniac.enabled` is a measuring switch for tools only.

**Proposed for the backlog:** nothing.
