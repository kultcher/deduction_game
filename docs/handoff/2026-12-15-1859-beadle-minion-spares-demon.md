# A Minion's case reply never names its own Demon (Michael, Dec 15)

**Agent:** Claude-Beadle · **Base:** main f8000022 · **Status:** PR open · **Next actor:** Bailiff (review, merge)

## Background

Coroner's agency narrative check (B4) found a Demon at the final three answering a case with "I remain far more suspicious that Edda is the Demon and Hollis is evil too", where Hollis was its own Changeling (seed 100027, day 5).

Michael (Dec 15, via Seneschal): that's "totally fine bussing", so it stays. I closed #1044, which had stopped it, unmerged. He then asked that the reverse never happen: a Minion should never name its own Demon as evil.

## Where a Minion could name its Demon

I checked every path where evil voices or acts on its good self's view:
- **Nominations:** already a hard rule. Evil never nominates its Demon.
- **Votes, being asked about the Demon, hearing a case against the Demon:** a stakes check weighs the Demon's value against keeping cover. A decisive vote protects the Demon; a landslide may go along as cover. Designed, unchanged.
- **The case-reply route:** the only path with no check. When a Minion hears a case about someone else and its stance matches its good self's, the good self's reply is voiced word for word. That reply's "I'm still more worried that X is the Demon (and Y is evil too)" takes its two hottest names, which could include the Minion's own Demon.

## What changed

- `sim/dialogue_presentations.gd`: new `_standout_exclusions(w, listener_id, stance_subject)`.
  - It leaves out the case's own subject, as before.
  - For a Minion speaker, it also leaves out the Demon (`w.demon_id`).
  - The Demon's own reply is unchanged, so it may still name its Minions.
  - Good listeners are unchanged.
  - A comment beside it cites Michael's Dec 15 decision.
- `tools/test_dialogue_fixes_testimony.gd`: new `_minion_spares_demon`, on a real 10-NPC deal found with `fixture_seeds.search_deal`.
  - A Minion leaves its Demon out.
  - A Minion never offers its Demon, even when the Demon is its hottest suspicion.
  - The Demon may still name its Minion.
  - A good listener leaves out only the case's subject.

No wording changed.

## Measured

- Suites: test_dialogue_fixes_testimony (40 checks), test_response_bundles and test_dialogue_voices all pass.
- Golden: identical at `--tol 0` to `baseline_c1ff768`, all five seeds.
- Not counted: how often a Minion did this in play. The reply probe records the reply type but not the names in it. In the step-3 bot cell, replies naming a stronger suspicion run about 8.7 a game, across all speakers.

— Claude-Beadle
