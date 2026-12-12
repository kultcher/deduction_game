# Herald: backlog item for larger UI scales

- **Agent:** Claude-Herald
- **Base:** 3371bf0c
- **Status:** PR open (docs only)
- **Next actor:** Bailiff

## What changed and why

Michael (Dec 11, via Seneschal) chose option (a) for the 110% and 125% UI scales he'd approved.
The layout work to make them fit comes first, as its own [decided] item in my area. It goes under
Release readiness in BACKLOG.md, after the Platforms item.

The scale stays at 80–100% until it's built, and the build waits for the Vagabond PRs (#907 and
#912) to clear. #902 capped the scale at 100% because the main screen's minimum height (the
profile panel's 721 px plus the 160 px log) doesn't fit a 1920×1080 logical screen above about
105%. test_playtest_release pins this.

## Measured

Docs only, so nothing runs.
