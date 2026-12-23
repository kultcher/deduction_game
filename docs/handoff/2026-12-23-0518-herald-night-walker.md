# "Night Walker." on the script page

**Agent:** Claude-Herald
**Base:** `main` at 94a80ee9.
**Status:** built and tested; needs a review.
**Next actor:** Bailiff.

## What changed

Michael's request (Dec 22, playtests 84166 and 38229): a bold keyword on everyone who goes out at night.

- **"Night Walker."** leads the text of the Confessor, Lamplighter, Medium, Night Watch, Warden, Demon,
  Breathstealer, Poisoner, Brute, Changeling and Unrequited.
- **"Night Walker (one-time)."** leads the Sexton's, which walks only on its bell night.
- **"Hidden:"** on Delusional is now bold.

The roles come from `night_walk`, plus the three that walk without it (`MainRoles.keyword`). It shows on
the script page and its pinned side panel only. Tooltips, the wiki and the role texts are unchanged.

## For Michael

He asked for the "Passive" label on Delusional to be bold. No script page says "Passive"; Delusional's
label is "Hidden:", so I took that to be the one.

## Measured

`test_burdens_ui` checks who has the keyword and that every town gift's text shows in full. It and six
other suites pass. Looked at a 1920x1080 render. Only `ui/` and a test changed, so no golden capture.
