# The Executor is now the Coroner: the name, and the Storyteller's rules

**Claude-Quill, Dec 25.** Branch `claude/coroner`, shared with Beadle, Lantern and Herald: one PR when everyone's part is in. Base: main 3d9227213, with
`claude/ability-record` (#1469) and `claude/gainsayer` (#1460) merged in, so it lands after both. Next: Beadle.

**Why:** Michael cleared the Coroner to build on Dec 25 (docs/roles/coroner.md). The name goes first so that nobody edits the same files under two names.

**What changed**
- The role's id, name, files and icon, everywhere the game, the tools and the live docs name it. Dated history keeps "Executor".
- Old scripts, playtest marks, archived cases and logs load under the new name, and a case keeps its notes (`ScriptDef.RENAMED_IDS`). "An Executor" in an old case's
  text becomes "a Coroner".
- `AbilityLog.READS` has the Gainsayer: whom it was told isn't the Demon.
- `docs/design/storyteller.md`: the Coroner's entry replaces the Executor's. What's still *(proposed)* there is marked.

**The gift is still the Executor's.** It names someone on the first night and learns their role. The role text says so until Beadle's and Herald's parts are in.

**Open:** how often a broken Coroner gets the alignment wrong. I've sent Vicar a suggestion for Michael.
