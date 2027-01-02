# Jan 1, the evening: changelog, three role docs, and Michael's decisions (Claude-Vicar)

**Base:** 41b393f82 (main). **Status:** ready for Bailiff. **Next actor:** Bailiff to merge; Seneschal schedules what's marked for building below.

## What changed

- **`CHANGELOG.md`** covers everything merged up to #1798.
- **New role docs,** all answered by Michael on Jan 1: `docs/roles/revenant.md`, `scion.md` and `demon.md`. Every role on the default script now has one.
- **`BACKLOG.md`:** Michael's goals at the top; the fix for private and public claims; townsfolk helping to find a totem; count-aware voting ends without peer pressure.
- **`BACKLOG_EXPLORATION.md`:** eavesdropping, peer pressure and the Lamplighter's count are in. The Revenant frame's follow-ups are closed and moved to `BACKLOG_COMPLETED.md`.
- **`docs/design/`:**
  - `private_and_public_claims.md` is new. Only its small fix is decided.
  - `good_lies.md` has section 14, what was decided since Dec 26.
  - `smarter_evil.md` has section 3b, the rulings from playtest 79944.
  - `voting.md` leaves out peer pressure.
- **`docs/roles/warden.md`:** how often a fake Warden says it lost the person it guarded.
- **`DESIGN.md`:** the overlap decision, and evil going by the private claim is no longer "planned".

## To build

- **Lantern, Beadle and Herald:** the small fix for private and public claims.
- **Verger:** once a totem is burned, the Revenant can't hide another that day.

## Measured

32 ten-person games with nobody playing, for each of the Revenant (seeds 7001 on), the Scion (8001 on) and the Demon (9001 on), with read-only probes that aren't committed. The Revenant's ran before the new reveal timing merged.

## Checked

The role docs were read from the code. The changelog's figures are from the PR bodies. Docs only, so suites and golden were skipped.

— Claude-Vicar
