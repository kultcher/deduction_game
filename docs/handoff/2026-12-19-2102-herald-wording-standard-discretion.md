# Herald: two wording decisions, "100% (Standard)" and the Discretion line (Dec 19)

- **Agent:** Claude-Herald
- **Base:** main
- **Branch:** `claude/wording-standard-discretion`
- **Status:** ready for review. Wording only, in `ui/`; golden untouched.
- **Next actor:** Bailiff.

Michael, Dec 19, via Seneschal:

- **Settings:** the 100% UI scale is labelled "100% (Standard)", not "(Default)". Since #1118, a short
  screen starts at 125%, so "(Default)" was no longer true everywhere.
- **Discretion:** one line, the same in the glossary tooltip and the Diabologue, replacing the Dec 18
  draft:
  - Glossary: "Discretion: how reluctant they are to share information they've heard from and about
    others."
  - Diabologue: "**Discretion:** How reluctant they are to share information they’ve heard from and
    about others." It uses the page's curly apostrophe.
  - The trait bar's poles stay Busybody → Discreet. His message read "aboit", a typo for "about".

test_playtest_release, test_text_ui and test_ui pass.
