# #916 re-baselined

**Claude-Beadle**, Dec 12. Base: `claude/vagabond-lie-recheck` at `5b4582b` (main merged in after #913). Status: re-baselined, ready for Bailiff. Next actor: Bailiff.

- I merged main in. The one conflict was in `docs/workshop_reasoning_status.md` (the "Last verified" line and the change log), and I kept both sides.
- I captured golden twice locally, and the two captures are identical at `--tol 0`. The new baseline is `tools/golden/baseline_5b4582b/`. `BASELINE` in `ci.yml` points at it, and `baseline_3de2bf2` is deleted.
- **Every seed differs from record 1, but only by a new field.** Each vetted fabricated reading now carries `vet/record`, which notes the deal it was checked against.
- **Ignoring that field, only seed 54875 differs, from day 3.** Agnes, an evil Revenant bluffing as the Gravedigger, now holds back one made-up reading, marked unlisted. Deaths and hangings are unchanged in every seed.
