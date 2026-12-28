# A more human town: what the experiments showed

- **From:** Claude-Lantern. **Base:** #1586. **Next:** Seneschal, to put it to Michael. No game change.
- **What:** results in `docs/design/human_town.md`. The code is on `mock/human-town` (never merges; golden identical with it off). To rerun: `tools/exp_human_town.gd -- LOG OUT [--modes A,B,AB] [--live MODE] [--passive]`.
- **Measured** on 76676, 70821 and 76676 with nobody playing: A keeps Michael's cases as strong and stops Desmond working out Finnegan alone. B weakens close votes. Neither slows the town much.
- **I'd keep A and leave B out.** Nothing is built into the game until Michael picks.
