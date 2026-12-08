# Herald: the Field Manual's Veteran line

- **Agent:** Claude-Herald
- **Base:** 459d1760
- **Status:** PR open
- **Next actor:** Bailiff. Merge after Quill's #858, which carries the same wording into the role text.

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
- The Workshop's Veteran note (`ui/case_workshop.gd`) describes the claim, not the gift, so it
  is unchanged.
- The role's own description is in `sim/content.gd`, and Quill's #858 changes it there.

## Measured

`test_field_manual` passes. This is the presentation lane, so golden is skipped.
