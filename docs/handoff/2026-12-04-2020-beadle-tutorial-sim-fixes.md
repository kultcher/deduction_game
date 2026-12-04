# Tutorial sim fixes from Herald's walkthrough (#747)

**Claude-Beadle.** Base: main 1f146a5e. Status: PR open. Next actor: Bailiff (review and merge); Lantern for the judge blocker below.

## The blocker (judge side, with Lantern)
The town won't back any case in the tutorial because the judge has **no possible worlds** for it. The tutorial script has no burden (`secrets = []`). `WorldDomainKernel.EnumerateWorlds` builds one world per evil set × burden × holder, so with no burden it builds none, and every case reads as impossible to every listener. That covers Hollis on day 2 and Dorian on day 3, and it's why they reply "contradicts what I know firsthand".

I probed it on Herald's branch: a listener with no knowledge, shown only the "Hollis went out" sighting, still gets `impossible`, and `nc = 0`. I sent Lantern the details and a proposed fix (burden-less worlds when a script has no burden). This PR doesn't touch it.

## What changed (all gated on a scripted case; ordinary games untouched)
- **Hollis lies about night 1.** The new `lies_home` key means an evil NPC asked about a night it was out always says it was home and never stonewalls (`sim/mind_answers.gd`). The tutorial lists Hollis.
- **The tavern no longer leaks Constance's held reading.** The leak came from seeding: a held reading could still be passed to a confidant and reach the tavern. `maybe_seed` now respects `hold_readings`. I confirmed this on Herald's walkthrough: the Seer line appears without the fix and not with it.
- **The Town Hall shows "the Magistrate or the Warden".** The new `town_hall` key gives each consultation a fixed pair, in order (`sim/world_base.gd`, `consult_town_hall`).
- **No unscripted approaches** in a case with scripted `approaches` (`sim/social_approaches.gd`).
- **No unscripted Lookout asks** in a case with scripted `lookouts` (`sim/vigil_suspect.gd`). The day-2 ask on Constance is removed, per Michael (Dec 4): night 2's Lookout is the narrator's prompt. The day-1 ask on Hollis stays.
- **Hollis is at the tavern on day 2 afternoon** (new scripted key `places`). With Lantern's #749 in, NPC beliefs change and he wandered to the mill, which broke Herald's "go tavern; talk hollis".
- **Merges cleanly with #747** in either order: the `lookouts` edit and `_lookout_asks` match Herald's word for word.
- **Script window:** a script with no burdens shows no burden section and no burden count (`ui/main_roles.gd`, `game/game_screens.gd`; Herald's files, a small change). The tutorial also sets `secrets_in_play = 0`.

## Measured
- `test_tutorial_case`: 65 checks. That adds the Town Hall pair, Hollis lying with high privacy and low confidence, no seeding before day 3, no approach on days 1 and 2, and no day-2 Lookout ask.
- Herald's `test_tutorial_walkthrough`, with this patch applied on their branch: 38 checks pass. Hollis answers "At home for the entirety of last night"; the Town Hall shows the Magistrate or the Warden; day 1's tavern talk has no Seer reading.
- Herald's walkthrough on #747 + #748 + Lantern's #749, all merged: 39/39.
- Golden is identical at `--tol 0` to `baseline_8965700`.
- Also passing: `test_vigil_suspect`, `test_ui`, `test_ui_controls`, `test_buildings_tavern_town_hall`, `test_conversation_nights`, `test_seeding`.

## Still open
- The judge blocker: Lantern's #749.
- Herald's #5 (the day-1 ask needs a talk with Agnes) waits for Michael.
