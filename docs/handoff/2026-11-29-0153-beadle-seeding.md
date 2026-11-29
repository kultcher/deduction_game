# Deliberate seeding: a holder passes a reading through someone it trusts

- **Agent:** Claude-Beadle
- **Base:** main at `76668720` (after #613, hidden sources, and #611)
- **Branch:** `claude/beadle-seeding`
- **Status:** PR open. Moves golden, re-baselined here (`baseline_8910713`).
- **Next actor:** Bailiff (review and merge). Then Beadle builds the evil access check.
- **Item:** BACKLOG "Passing information on: hidden sources and deliberate seeding" [decided].
  Michael's Nov 28 design (reading_interpretation.md section 1.7). Its constants were approved
  that day (via Seneschal).

## What changed

- **New `sim/social_seed.gd`, called from `Social.converse`:**
  - **`maybe_seed(w, s, l)`:** a good holder that hasn't claimed before the town, talking with
    someone it trusts at least `SEED_TRUST_MIN` (0.7), seeds an unshared reading of its own:
    - `SEED_CHANCE` (0.35) of the time, × `SEED_DEMON_BOOST` (1.5) when the reading points at
      the one it most suspects of being the Demon;
    - one roll per reading and listener, at most one seed per conversation;
    - the reading reaches the listener as an ordinary private telling, which the listener
      remembers as seeded.
  - **`maybe_pass_seed(w, l, m)`:** the one seeded passes the reading on to each other person it
    talks with, `SEED_RELAY_CHANCE` (0.4) of the time, once per reading and person. It goes as
    an ordinary relay, so the holder stays unnamed while alive (#613).
  - Every roll is seeded from the deal, the day and who's talking, and logged as a decision. A
    successful seed is logged as a thought ("Seeds a reading with X, to pass on without naming
    them").
  - The same readings a holder may share in private are eligible: not shared yet, not made up,
    the role's `may_share_reading`, and not held back for an Unrequited's beloved.
- **`sim/tuning.gd`:** the four constants in `Tuning.Social`. `tuning_catalogue.md` is
  regenerated.
- **BACKLOG:** the item says seeding is built and the evil access check is next.

## Measured

- **New:** `tools/test_seeding.gd`, 10 checks, on the slow CI list.
  - **The seeding rate** (trust 0.8, seeds 9500–9619): 33 of 107 ordinary readings were seeded
    (0.31, against 0.35). 6 of 13 that pointed at the holder's suspected Demon were seeded
    (0.46, against 0.525; few cases).
  - **The gates:** never below `SEED_TRUST_MIN`, never once the holder has claimed before the
    town, never an evil holder. One roll per reading and listener.
  - **Passing on:** 25 of 59 seeded listeners passed it on to the next person (0.42, against
    0.40). In every case where the next listener didn't already hold the reading by name, it
    arrived unnamed (no claim recorded, no reader's id). Two who already held it by name merged
    it there.
- **Codex on #622:** a seeded mark no longer travels with the reading. `_deliver` clears it on
  every hearing and only the holder's own telling sets it, so whoever hears the reading passed
  on, by either route, isn't seeded in turn. New check, which fails without the fix. Golden is
  unchanged by it.
- **`test_call_on` (CI on #622):** its "the stub moves no RNG" check called on whoever came first.
  On main that was Constance, already claimed before the town, who gives the stub. With seeding
  she hasn't claimed yet by the second evening and makes a real claim instead. The test now
  calls on someone already claimed before the town. 13 checks pass.
- **`test_npc_interactions`:** its protection-promise check pinned 20 deals. With seeding, none
  of them reached a kept promise (0/0), so it now searches up to 80 deals. Kept: 3 of 3 tell their
  gift next day. 80 checks pass.
- **Also pass:** test_hidden_sources, test_mechanics_relays, test_social,
  test_social_credibility, test_peer_role_gossip, test_mechanics_sharing, test_withheld_asks,
  test_conversation_gifts, test_social_trust and test_private_share_boost.
- **In bot games:** 6 autoplay games (seed 1, 10 NPCs). Seven different good NPCs seeded a
  reading, 14 seeds in all, and 22 readings were passed on. Before seeding, 4 games had none
  (#613's probe). Seeding is what gets readings moving between NPCs.
- **Golden:** moves on seeds 54875, 692 and 98933, re-baselined as `baseline_8910713`. Two
  captures were identical at `--tol 0`.
  - 54875: good now wins on day 3 (Greta, then Constance hanged).
  - 692: Constance is hanged a day earlier.
  - 98933: only Dorian hangs.
  - Details are in `docs/golden_baseline.md`.
- **Not measured:** how much seeding changes who the town suspects over many games. That's for a
  balance sweep if wanted.

## Small calls made on Michael's behalf

- **"×1.5 at a suspected Demon"** is a named constant, `SEED_DEMON_BOOST`.
- **"The one it most suspects of being the Demon"** is its top Demon chance, as the Seer ranks
  them (#549), or its top suspect when nothing is staged.
- **At most one seed per conversation, and one roll per reading and listener,** so a holder
  doesn't keep rolling with the same friend every day.
- **Passing on:** one roll per seeded reading and person, so it spreads person by person rather
  than to everyone at once.
- **Only unclaimed holders seed.** Once it has claimed before the town, its readings go the
  ordinary way.

## Proposed for the backlog

None.
