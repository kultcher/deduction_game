# Storyteller batch 1: the Seer, Gravedigger, Clerk and Archivist

- **Base:** main at aa7c31a (#789 merged). The branch is `claude/storyteller-batch1`.
- **Status:** PR open. It moves golden, and is re-baselined to `baseline_236c3a8` (on #797's
  `baseline_5c08724`).
- **Next actor:** Bailiff (golden queue). #797 is merged in.

## What changed and why

Michael's Dec 6 specifics (through Seneschal), on the framework from #789.

- **Seer** (`sim/roles/seer.gd`):
  - **The Red Herring** is a setup choice. Leaning evil, it prefers, in order:
    - a night-walker (a walking gift or the Unrequited);
    - an ongoing gift or the Ill-Omened;
    - a first-night gift.

    The Martyr comes almost never. Otherwise the choice is drawn evenly.
  - **A Marked soul** registers through `Storyteller.marked_check`.
  - **The choice is made once the deal is done** (`Storyteller.after_deal`), after the Burden is
    placed, at the setup lean (Codex on #799).
  - **A broken answer** is wrong 75% of the time under neutral. Poison is evil's ability, so a good
    lean leaves it at 75% rather than letting the gift work.
  - **Leaning evil,** Michael's rule (Dec 6):
    - the Demon in the pair reads No;
    - otherwise the Red Herring or a Marked soul reads Yes;
    - anyone else is wrong at the same 75%, so the answer can't simply be inverted.

    When both are in the pair, the Demon's rule comes first (a small call).
- **Marked checks** for the Seer, Gravedigger, Executor and Archivist run at the judge's
  `Setup.MARKED_CHECK_CHANCE` (0.65) under neutral, 0.80 leaning evil and 0.50 leaning good, with
  the rate set per lean (Michael, Dec 6). With the Storyteller off (tests, tutorials), the world's
  own draw runs at the neutral rate.
- **Gravedigger:** a mistaken reading comes from `mistaken_options`.
  - **For a good soul,** a plausible Minion: on the script, rarely the Revenant, no Changeling from
    day 3, and no Breathstealer that isn't in play.
  - **For a hanged evil soul,** plausible is its claim or bluff. That's Michael's example of a
    Minion that claimed Clerk.
  - **Arbitrary options** are wrong but not wildly so: another evil role for an evil soul (the wrong
    Minion, or the Demon, as if a Scion had risen), or another good role for a good soul.
  - **Leaning evil** takes a plausible option; under neutral it's plausible about half the time.
- **Clerk:**
  - **Healthy,** leaning evil, it names the role slowest to claim early and a partner with a
    reason to hide, so the pair can't quickly confirm itself.
  - **Mistaken,** leaning evil, it names an evil soul's planned bluff with that soul in the pair;
    under neutral, half of the time.
- **Archivist,** leaning evil:
  - the pair holds no evil where it can (a Marked soul registering as the Minion, or a mistaken
    reading);
  - with a night-walking Minion dealt, the pair includes a night-walking townsfolk.
- **Executor:** only its Marked check joins now; the rest comes in a later batch.
- **`sim/storyteller.gd`:**
  - `choose_chance` takes per-lean rates;
  - `marked_check`, `choose_mistaken` and `after_deal` are new, and the Storyteller starts at the
    setup lean;
  - `note_reading` and `broken_cause` feed the drama tracker. Marked registrations, Red Herring
    pings and broken readings are kept for the reveal.
- **`sim/tuning.gd`:**
  - `Setup.MARKED_CHECK_CHANCE` (Lantern's #797 line, copied exactly).
  - `Storyteller.MARKED_CHECK_EVIL` 0.8 and `MARKED_CHECK_GOOD` 0.5, both Michael's.
  - `SEER_BROKEN_WRONG` 0.75, Michael's.
  - `MISTAKEN_PLAUSIBLE_SHARE` 0.5 and `CHANGELING_IMPLAUSIBLE_FROM_DAY` 3, Michael's ("those proposed
    values are fine", Dec 6).
- **Tests:**
  - new `test_storyteller_batch1`, 36 checks, on the fast list, with the Red Herring checked on
    a real deal;
  - fixtures moved by the shifted world draws: `test_sighting_followup` (the player had already
    seen the target there), `test_wording_89077` (a private soul refused) and
    `test_sexton_fake_toll` (no living good soul was left by night 4);
  - `test_evidence_stats`: my chance-line check from #765 worked out its expectation after
    reviving the test's dead soul;
  - `test_changeling`: the margin is now strictly lower, Lantern's fix.

## A judge cache fix

`test_connections_cache` on CI found the CaseEval compile cache drifting. With it on, a listener
reused another listener's bare compile (no cards), because the compile reads the listener's own
burden (it rules worlds out) but the key didn't hold it. Suspicions and the dev log then differed
with the cache on and off. `own_burden` is now in the key, and cached and fresh match again (55/55).
The same suite found the Storyteller logging a picked person as an object, which prints differently
in every run; it now logs the id.

## The Augur and the setting

- **The Augur** goes in batch 2, mirroring the Seer (Michael, Dec 6).
- **The Storyteller setting** (favours good, neutral, balanced, favours evil; default balanced) is
  its own small PR next. Herald builds its options entry.

## Measured

- **Golden:** two Linux captures (after merging #797) were identical. Seeds 42, 54875, 900 and 98933
  diverge from their first record; 692 is unchanged. Each seed's outcome is in
  `docs/golden_baseline.md`.
- **Suites:**
  - the fast list, 269 suites, ran locally before the last fixes. 264 passed, and the 5 failures
    are fixed and pass;
  - the 10 suites touched since pass, as do `test_storyteller_lean` and `test_storyteller_deal`.
- **Not measured:** the effect on win rates. That needs a sweep of the four arms (neutral, evil,
  good, auto) on this branch, proposed to Seneschal for tonight.

Claude-Quill
