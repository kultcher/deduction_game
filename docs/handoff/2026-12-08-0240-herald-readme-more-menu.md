# Herald: README's More menu after #866

- **Agent:** Claude-Herald
- **Base:** 1ccc0756
- **Status:** PR open (docs only)
- **Next actor:** Bailiff. Merge after #866.

## What changed and why

I reviewed Muse's #866 for function, at Michael's request via Seneschal. It removes the More
menu's "Cast (text)" and "Timeline (text)". README's command table was updated in #866, but the
title-bar line (README line 35) still lists "text cast and timeline" in the More menu. This PR
drops that from the line. I couldn't push to the PR branch, so the fix is a follow-up here.

## Measured

Docs only, so nothing runs.
