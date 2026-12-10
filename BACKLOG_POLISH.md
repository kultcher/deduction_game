# Demonologist backlog: polish

Presentation-only work: flavour, wording, voices and visual flair. Nothing here changes what anyone
knows, believes or decides. Moved out of BACKLOG.md on Oct 26; same tags.

- **Headline flair.** (user, Oct 26) The text-only headline notices (Codex batch 3) get more flair:
  animation, icons, sound, per-event treatment. [decided: later]

- **Card zoom and text extension.** Settle card sizing, clipping and zoom/detail
  transitions before extending rich text onto board cards, pinned cases, the
  tray and Card List. The shared formatter, log and profiles are built (steps 1–3);
  steps 4–5 are deferred. Card List/working-set rows are wrapping Godot Trees with
  one colour per row; richer rows still need custom cells or replacement controls.
  See [the handoff](docs/archive/text_system_handoff.md) for hooks, issues and alternatives.
  [decided: extension deferred; renderer approach open]

- **"Stayed home" vs "none of your business"** on the sightings/claims boards. [watch]

## Performance polish (zero drift)

Moved here from BACKLOG.md's Performance section (Michael, Dec 6). These are the last two items
from [docs/archive/performance_audit_2026_12_01.md](docs/archive/performance_audit_2026_12_01.md), kept with
their owners and tags. Performance work is Argon's and must leave golden identical.

- **Vectorize relayed Seer (`testimony_only`) weights in C#** (Audit Item 7). Move the
  per-class relayed Seer Red Herring loop in `workshop/case_eval_classes.gd` into
  `workshop/cs/RoleConstraints.cs` alongside the other vectorized weights (zero-drift).
  Owner: **Argon**. `[decided]`

- **Decouple 1-trace murder scenes from the joint movement factor** (Audit Item 10). Normal
  1-trace scenes multiply each world by a single `w1[demon]` weight with zero crossing math or
  trust discounting, yet still spin up the full movement-factor pipeline; split them into a
  lightweight factor (respecting Scion succession when on script) and bundle trace items
  uniformly across scripts. Owners: **Lantern** + **Argon** (needs Lantern sign-off on
  `Connections` item grouping). `[open]`
