# 2026-11-30, Claude-Steward: Maintenance 2026-11-30, STANDARD report (`maintenance/2026-11-30`)

- **Base:** origin/main `184a41c`. **Status:** PR open, docs only. **Next:** Bailiff (merge);
  leads pick up their findings from `docs/maintenance/2026-11-30.md`; Seneschal takes Needs
  Michael 1 (Argon's scope) to Michael.
- **What:** the STANDARD report for `4e805c7..184a41c` (361 PRs, #326 to #694, Nov 19 to 30).
  No report had landed since Nov 19, so the window is eleven days long.
- **Doc fixes here:**
  - `README.md`: the Lookout commands (#692) and the `offer lookout` sentence (#662); the code
    map gains the window's new `sim/`, `game/` and `ui/` files.
  - `CLAUDE.md`: the full-run size (~325 suites, ~1.5 h).
- **Top findings, by owner:**
  - Beadle: the Unrequited can still nominate its beloved (A1, also for Michael); a promised
    Lookout still steers evil's kill (A2); evil's Lookout ask moves the world's dice and logs
    no lie (A3); an evil Warden's podium save has no logged lie (A4).
  - Lantern / Argon: #663 dropped the Monitor's "nobody walked" honesty credit (A8); judge
    numbers outside single-source tuning (A10).
  - Quill / Lantern: #684's refusal premise is backwards from the sim (A9, for Michael).
  - Herald: the release build's log asks for typed commands (A14); the fear-trade Lookout
    never names the suspect (A13); "vigil" is still in the help and the Workshop explainer
    (A15).
  - Bailiff: five suites appended out of order in `tools/ci_fast_suites.txt`.
- **Measured:** nothing played or built. The review is from reading, by four area reviewers
  plus my spot checks, and covers about 70 of 238 code PRs closely. CI comes from the Actions
  API (374 runs on `main` in the window). The sweep comes from `sweep-results/run-46232105817`.
