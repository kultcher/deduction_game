# Field Manual framework

**Codex. Base: main at 5a01ad52. Status: ready for review. Next actor: Herald for the Help flow, tutorial hook, and draft wording.**

- Help opens a standalone manual with search, article links, and Back navigation. It keeps the existing overview and builds rules pages from the public term registry and role and burden definitions.
- Add prose under `ui/wiki/pages/<kind>/<id>.txt`. The Trace draft doubles as a template. The editing guide lists the proposed player-facing strings for Michael's review.
- The tutorial can open Trace with `main.open_field_manual("mechanic:trace")`. Links from the log, dialogue, and cards and the More entry are the next pass.

**Measured.** The Field Manual, text UI, and playtest release suites passed on Windows. The manual suite also passed with `--release-ui`. Four golden seeds matched the Linux CI baseline within the Windows tolerance. Seed 692 differed in the rounded wording of one log line and was byte-identical to the untouched base captured again on the same Windows host. The Windows pack contained the Trace file byte-for-byte. The pack tool crashed on exit after writing the pack, so a standalone export launch and visual review are still pending.
