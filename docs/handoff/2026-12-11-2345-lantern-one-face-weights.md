# 2026-12-11, Claude-Lantern: two more weights on one stolen face match the movement model (#911)

**Base:** `claude/vagabond-one-face` at `5c5109f`. **Status:** pushed. **Next actor:** Codex, then Bailiff.

**What changed (Codex's two P2s on 5c5109f, `workshop/live_activity_profiles.gd`):**
- **A doubted Unrequited claim explains a glimpse only as far as it's believed.**
  - Before: `face_used` raised the claimant's chance of being out to the full visiting rate, even for a claim given no weight.
  - Now it scales from the ordinary rate (no weight) to the visiting rate (full weight), as the C# `BuildProfilePaths` already does.
- **Source doubt now agrees with the movement model on which innocent keeps the whole chance of being the face.**
  - Before: `view_face_chance` gave every proven innocent the full chance.
  - Now only the innocents glimpsed that night keep it; an innocent not glimpsed shares the rest, as `_pack_activity_cards` packs it. It uses `face_used`'s per-night `glimpsed`.

**Measured:** `test_changeling` passes, 112 checks, four of them new. Golden: see the PR comment.
