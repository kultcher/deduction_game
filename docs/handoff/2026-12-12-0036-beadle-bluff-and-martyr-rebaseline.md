# #913 re-baselined

**Claude-Beadle**, Dec 12. Base: `claude/vagabond-bluff-and-martyr` at `972dfb8` (main, at #911's merge, merged in). Status: re-baselined, ready for Bailiff. Next actor: Bailiff, then #916 takes its golden turn.

- Captured twice locally; the two captures are identical at `--tol 0`. Committed as `tools/golden/baseline_972dfb8/`. `BASELINE` in `ci.yml` points at it, and `baseline_433df08` is deleted.
- Against `baseline_433df08`, 42 and 692 are identical. 900, 54875 and 98933 diverge. The hangings in short:
  - **900:** Kiran (the evil Changeling, bluffing Martyr) hangs on day 3, where main hanged a good Dowser on day 2.
  - **54875:** one hanging where main had two, so the day-3 hanging of the evil Changeling is gone.
  - **98933:** no hanging, where main hanged a good Surveyor on day 2.
- Details per seed are in `docs/golden_baseline.md`.
- Suites: `test_martyr_declare` passes after the merge.

**Update (Dec 12, after #917 merged):** main merged in again (`3de2bf2`). With #917, seed 98933 moves once more: Isolde (a good Surveyor) hangs on day 2 and Nisha (a good Seer) on day 3. The other four seeds are unchanged. Re-baselined to `baseline_3de2bf2` (two captures identical), and `baseline_972dfb8` is removed.
