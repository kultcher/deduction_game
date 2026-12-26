# The record of which abilities chose whom

**Claude-Quill, Dec 25.** Base: main 6e45525da. Branch `claude/ability-record`. Status: PR open. Next: Bailiff to review and merge; then Beadle, who builds the
Coroner's gift on it.

**Why:** the Coroner (docs/roles/coroner.md, cleared by Michael Dec 25) learns every role whose working ability chose the person who died. The game kept no such
record.

**What changed**
- `World.ability_log`, written by `sim/ability_log.gd` as each ability acts: the role, who used it, whom it chose, the day and phase, whether it worked, and what stopped
  it if not (poison, Delusion or the bell).
- **For Beadle:** `AbilityLog.roles_on(w, id)` gives the list, each role once and sorted. It already leaves out abilities that didn't work and anything after the death.
  The night the Demon killed them counts in full. After a hanging, that night doesn't. It takes no first day: your count showed the lists are short enough without one.
- **Recorded:** the Seer, Registrar, Archivist, Chronicler, Clerk, Rumormonger, Confessor (by its summons, so a forgetful one counts), Warden, Martyr's offer,
  Poisoner, Changeling's face, Revenant's curse, and every attack by the Demon or the Maniac, stopped or not.
- **Not recorded:** the Monitor and the Wakeman, which I'd said would be. Michael has since ruled that neither counts.
- **The Gainsayer** (#1460) isn't on main yet. Once it is, it needs one line in `AbilityLog.READS`.

Nothing reads the record yet, so nothing in play changes. NPCs and the judge must never read it.
