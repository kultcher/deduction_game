# Claude-Herald: role text pass

- **Base:** `claude/quill-dowser-swap` (#1771) with main at e1640979b. Goes in after #1771.
- **Status:** approved (Michael, Jan 1: "Script changes look good"). Waits for #1771, which it's built on.
- **Next actor:** Herald opens the PR once #1771 merges, then Bailiff.

## What changed

- **Role and burden text:** Michael's wording from the Jan 1 list, in `sim/roles/*.gd` and its copy in `sim/content.gd`.
- **Keywords:** "Night Walker.", "Night Walker (one-time)." and "Hidden." open a role's text. `ScriptDef.keyword` adds them from the role's own data, so the text itself doesn't repeat them.
- **Script page:** the heading is the script's name, seed and town size, with the setup counts in colour below it. The separate summary and the Night 0 line at the bottom are gone.
- **Tooltips and links** on the rules words in role text (`SCRIPT_TERMS` in `ui/term_defs.gd`).
- **Diabologue:** new Entranced and Undetectable pages; Poisoned no longer says it only affects good characters; Quiet nights names the Demon and the Vindictus as the two that can fake one. That is no longer in any role's text (Michael, Jan 1).
- The Monitor and Registrar now write "Night 0" and "Night 1" like the rest. Michael didn't list those two; shown to Michael with the rest.
- The Warden's text now says "(not Night 0)" (Michael, Jan 1). It does guard that night when the Breathstealer is on the script; the text leaves that out.
- The Veteran's text now opens "The first time the Veteran would be killed by an attacker" (Michael, Jan 1). In the game it survives the Maniac, the Breathstealer and the Hexer too.
- **Role pages in the Diabologue** carry the finer points the short text leaves out (Michael, Jan 1): Warden, Augur, Psychologist, Confessor, Veteran, Scion, Vindictus, Hexer, Marked and Unrequited. Each was checked against the code.
- The "In game" lines in `docs/roles/*.md` match the new text.

## Measured

- Golden: all five seeds identical at `--tol 0` to #1771 merged with main, captured without this commit. Both differ from main's baseline, because of #1771.
- 29 suites that cover the script page, role text, tooltips, the Diabologue and the Sexton pass on the merged code.

## Left

- Tell Vicar the text is settled.
