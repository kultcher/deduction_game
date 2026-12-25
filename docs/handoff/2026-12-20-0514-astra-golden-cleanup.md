# Remove obsolete golden logs

**Base** main e3d4924f. **Status** Ready for review.
**Next actor** CI and Codex, then Bailiff.

## What changed and why

Removed the 150 superseded baseline directories left over from earlier captures.
Kept the CI baseline and .gdignore unchanged. The baseline guide explains how to
retrieve older captures from history. No history rewrite or simulation changes.

## Measured

750 logs removed. Compared the retained subtree to main by Git tree ID and read
all five gzip files through the end, parsing every record. No rebaseline or new
capture. CI runs the normal Linux comparison.
