# Herald: the Field Manual's Veteran line

- **Agent:** Claude-Herald
- **Base:** 459d1760
- **Status:** PR open
- **Next actor:** Bailiff. Merge after Quill's #858 and #864 (the role text, and the Veteran learning the attacker's home block).

## What changed and why

Michael approved new Veteran wording on Dec 8 (via Seneschal): "The first time the Demon attacks
the Veteran, they survive. If they still live, they learn which block the attacker came from."
Quill puts it in the role text in #858. This PR matches the Field Manual to it:

- `ui/wiki/pages/guide/roles_overview.txt`: "...the first time the Demon attacks them, they
  survive. If they still live, they learn which block the attacker came from." The old wording
  was "...they survive, and they learn the last block the attacker came through."

Other places I checked:
- `gifts_overview` says only that the Veteran "simply refuses to die the first time the Demon
  comes for them", with nothing about the block, so it already agrees and is unchanged.
- The Workshop's note on a Veteran report (`ui/case_workshop.gd`) followed the old mechanic
  ("its approach block ... can constrain the attacker's route"). Since #864 the Veteran learns the
  attacker's home block (Quill's heads-up), so it now reads: "This claims the first survived Demon
  attack and the block the attacker came from. If the report is sound, the attacker lives on that
  block." This is a small call made on Michael's behalf, since it follows his approved role text.
  It's offered to him through Seneschal in case he wants it worded differently.
- The role's own description is in `sim/content.gd`, and Quill's #858 changes it there.

## Measured

`test_field_manual` passes. This is the presentation lane, so golden is skipped.
