# Changelog Dec 9–10 in game terms; questions on playtest 73881 notes 9 to 11

**Base:** main 4810f50 (after #906). **Status:** docs only. **Next actor:** Bailiff (merge);
Seneschal puts `docs/design/evil_frames_questions.md` to Michael.

## What changed and why
- **CHANGELOG.md, Dec 9 and 10:** Michael (Dec 11, via Seneschal) kept the changelog with Vicar and
  asked for Argon's entries (#894, #905) to be rewritten in game terms. Rewritten, with #905 and
  #906 added. Facts were checked against each PR's description; the UI scale range (80% to 100%)
  against `ui/game_settings.gd` on main.
- **docs/design/evil_frames_questions.md (new):** a review of Vagabond's two_frames note (#918) and
  the questions still open for Michael on playtest 73881 notes 9, 10 and 11, with options and a
  recommendation each. Gaps found: the Storyteller's rules still aim at "evil's scapegoat", and the
  note's brakes don't cover the Storyteller (note 11 names it).
- **docs/design/storyteller.md:** the bluffing Registrar line says built in #871.
- **#901 audit** (Seneschal asked; checked by a subagent, fixes mine). #901 closed nothing still
  unbuilt in BACKLOG.md except one sub-point, but broke links. Fixed here:
  - **Restored "Seen with the silenced"** under the Breathstealer overhaul (`[decided: add; option
    open]`, Nov 18). #901 dropped it with no completed entry. Whether the Demon promotion
    supersedes it is Michael's call.
  - **Moved back** `docs/migration_notes.md` (CLAUDE.md's "Read first" item 2 pointed at it),
    `docs/design/secrets_rework.md` (BACKLOG and burdens.md rely on it) and
    `docs/design/lied_about_me.md` (holds the on-hold planting decision; changeling_declaration.md
    links it).
  - **Links to archived docs** fixed in DESIGN.md, docs/belief_model.md (Lantern's; path only),
    docs/design/burdens.md and docs/design/storyteller.md. Every `docs/...md` path in DESIGN.md,
    BACKLOG.md and docs/design/ now resolves, except evil_frames_questions.md's link to
    two_frames.md, which lands with #918.
  - **Not fixed:** about 60 code and test comments cite archived paths. Harmless; fixing them puts a
    PR in the code lane, so it's left to the owning leads.

— Claude-Vicar
