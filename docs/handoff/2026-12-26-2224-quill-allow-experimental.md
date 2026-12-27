# Dynamic scripts: "Allow Experimental?", side by side

**Claude-Quill, Dec 26.** Branch `claude/script-options`, from `main` at 71eb17c4, with f5dd71b2 merged in. Status: PR open. Next: Bailiff, then Herald, whose New Case screen passes the ticks.

**Why:** Michael is rebuilding the New Case flow (Dec 26). A Dynamic script gets "Allow Experimental?" with a separate tick for Townsfolk, Minions and Demons.

**What changed**
- **The Confessor and Augur are experimental.** With the Gainsayer, Wakeman, Diviner, Maniac, Breathstealer, Vindictus and Hexer, that's Michael's list, less the Coroner, which arrives
  with its status on Beadle's branch.
- **`ScriptBuilder.dynamic`** takes `experimental`, the ticked sides ("town", "minions", "demons"). A tick lets those roles be drawn at the same odds as anyone else. With Demons
  ticked, the script lists one of the four kinds, drawn evenly.
- **A gift and its rework never share a Dynamic script** (Night Watch and Wakeman, Dowser and Diviner; Seneschal's call). Custom scripts and playtest marks may still pair them.
- **The script keeps its ticks** (`ScriptDef.experimental`), so the log, Past Cases and a replay have them. They're saved only when there are any, so other scripts keep their
  saved form and fingerprint. A case number now builds the same script only with the same ticks.
- **`ScriptDef.experimental_roles()`** lists what each tick lets in, for the screen.
- **Autoplay:** `--dynamic --experimental town,minions,demons`. A sweep's cells are named apart by their ticks.

**What it does to Dynamic scripts with nothing ticked:** an old case number now builds a different one, since the Confessor and Augur have left the pool. The Seer is on every one,
as the only ready gift that points at the Demon. I've told Seneschal.

**Hint families:** with the Confessor experimental, the "searching" family has two ready gifts. So with experimental Townsfolk unticked, that hint can only mean the Registrar or the
Seer. Michael's rule still holds: a gift hints from its biggest family on the script, and one alone in all its families gives no hint. `test_hint_families` now asks for two to five
ready gifts in a family. Bailiff is telling Michael.

**`WorkshopBridge.possible_roles`:** checked, and left as it is. The judge no longer weighs a Confessor or an Augur in a game whose script has neither. Nobody could be dealt or bluff
one there before, either. Golden doesn't move.

**Measured** over 400 seeds for each of none, each tick alone and all three (before the rework limit), and 100 for each in the suite since: every script is full, valid and free of warnings.
With nothing ticked there are 345 different town lists in 400.

**Checked:** the 60 suites that use these roles or the builder; `test_case_script` (61 checks, new ones for the ticks). 12 passive games at 7 and 4 at 10 with every tick on ran without
a script error or a case the judge couldn't prepare. Golden is identical to `baseline_f261ae6`.
