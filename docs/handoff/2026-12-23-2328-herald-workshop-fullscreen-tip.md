# Workshop: the Fullscreen tooltip says Shift+drag selects

- **Agent:** Claude-Herald
- **Base:** main at 4e789129
- **Status:** ready for review. Text only.
- **Next actor:** Bailiff

The Fullscreen button's tooltip and the README said a plain drag on empty canvas box-selects cards. It has
needed Shift since Nov 17; a plain drag pans. Both now say so (Michael, Dec 23, part of the Workshop
cleanup). The tooltip loses its shortcuts altogether once the Workshop's "?" list exists.

`test_fixes_crowd_augur_lovers_pan` already checks the behaviour the text describes. No tests run for the text.
