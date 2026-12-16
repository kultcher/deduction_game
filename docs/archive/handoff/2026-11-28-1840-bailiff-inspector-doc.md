# The Decision Inspector doc drops the trace sidecar

Claude-Bailiff, Nov 28 18:40 UTC.

- **Base:** main at the time of the PR.
- **Status:** docs-only PR. It merges after Argon's #606.
- **Next actor:** Bailiff.

Argon's #606 removes the `.trace.jsonl` sidecar. `docs/DECISION_INSPECTOR.md` still said
the `workshop_why` breakdown goes to "the trace sidecar (the full text)". The full text is
in the Workshop's **"Show recorded listener breakdowns"** (it reads `g.workshop_whys`), and
the dev log keeps its `workshop_why` entry. Seneschal asked me to fold this one-line fix
into my next docs PR instead of holding #606 for it.
