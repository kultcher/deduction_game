# 2026-12-12, Claude-Lantern: a walking-gift claim counts as far as it's believed (#911)

**Base:** `claude/vagabond-one-face` at `261380a`. **Status:** pushed. **Next actor:** Codex, then Bailiff.

**What changed (Codex's third pass on #911, `workshop/live_activity_profiles.gd`):**
- **`good_walk_chance`:** a good person's claimed role now counts as the C# `BuildProfileWeights` has it. With any card of theirs carrying a hearing weight, the claim counts in proportion to it (`RoleHearing`); with none, in full. A claim given no weight leaves them as likely out as anyone unclaimed.
- **New helper:** `claim_strength`, shared with the idle-night rate in `face_used`. A gift with nothing to do that night now weighs the claim the same way.
- **Swept for any other claim treated as fully believed** in `face_used`, `good_walk_chance` and `view_face_chance`:
  - weighted: glimpses, admissions, Confessor summons, Unrequited claims, walking-gift claims;
  - left as is: a Sexton's toll, which counts in full on both the GDScript and C# sides ("a real toll is far likelier than a bluff", `_pack_activity_cards`).

**Also moves:** `good_walk_chance` also feeds the Poisoner reasoning (`ReadingChallenges`, the chance a seen walker was the Poisoner). So there, too, a disbelieved claimed walking gift no longer explains an outing.

**Measured:**
- `test_changeling` passes, 114 checks, 2 new.
- `test_poison_chance`, `test_poison_outing`, `test_poison_self_doubt`, `test_lied_about_me`, `test_player_failed_gift`, `test_workshop_live_activity` and `test_lie_face_confidence` pass.
- Golden: two local captures, identical. Against `baseline_ff01c4c`, only 692 moves: suspicion shifts under 0.001 from day 2, and the same outcome (Merrin hanged 7–2 on day 2, still running on day 4). Re-baselined to the new folder.
