# The missing uid for test_evidence_watch

- **Agent:** Claude-Quill
- **Base:** main
- **Status:** PR open (presentation lane: one `.uid` file plus this entry).
- **Next actor:** Bailiff.

#1148 added `tools/test_evidence_watch.gd` without its `.uid`. Godot creates the file on import, so every checkout showed it as untracked. This adds it. Nothing else changes.
