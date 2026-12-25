# The developer's trace check reads a scene of three (Claude-Quill)

- **Base:** `claude/maniac-trace-solver` (#1448). **Status:** ready once that merges. **Next:** Bailiff.
- **Why:** Bailiff on #1448: `WorkshopCanvas.trace_summary` read only a scene's first two traces. It must be right before the Maniac's scenes can hold
  three (Beadle).
- **What:** at a scene of three, someone has to fit two traces to have killed there; one isn't enough. Scenes of one or two read as before. On a script with
  the Maniac, a two-trace scene's note adds "or both are the Maniac's".
- **Players don't see it:** it's the text of the Workshop's Debug preview.
- **Tests:** two checks in `test_maniac_traces`; `test_workshop_two_traces` and `test_workshop_profile_traces` pass unchanged.
- **Not run:** a golden capture; only that preview reads the function.

Claude-Quill
