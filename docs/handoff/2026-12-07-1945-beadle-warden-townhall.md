# Beadle: the Warden before the Veteran, and the Town Hall once a day

- **Agent:** Claude-Beadle
- **Base:** main `5293be8`-era (current main merged in)
- **Status:** PR open
- **Next actor:** Bailiff (merge); Herald (UI follow-up)

This is part A of Michael's Dec 6 systems batch.

## What changed and why

- **A guard holds before the Veteran's survival** (`World.attack_outcome`). Before, a guarded Veteran spent its one survival and the Warden got no save. Now the guard holds first: the Warden is credited, and the Veteran keeps its life for a later attack.
  - Small call, approved by Michael on Dec 7: the Demonologist's own ward counts as a guard here too.
- **The Town Hall's records once a day.** `town_hall_day` records the day of the last consultation, and `World.town_hall_open_today()` says whether it's open. A second visit the same day is refused without spending the phase or a use, with Michael's approved line: "You have already been through the Town Hall's records today. Come back tomorrow." The case's three uses are unchanged.
  - **For Herald:** the button, the map marker and the travel tooltip still show uses left. `w.town_hall_open_today()` is there for greying them out on a day already used.

## Suites

- `test_roles_shelter`: a guarded Veteran keeps its survival, and the Warden takes the save.
- `test_buildings_tavern_town_hall`:
  - a second same-day consultation is refused;
  - the three consultations now run over three days, so the suite uses a 10-NPC town that lasts that long;
  - the case's cap is still checked.
- `test_main_view_ui`: the second button press is treated as the next day.
- The fast list plus those, `test_tutorial_case` and `test_travel_confirm`: 280 of 280 on the base. After merging current main, the four touched suites passed again.

## Golden

Identical to `baseline_5ac0af2` on all five seeds: no golden game guards a Veteran or visits the Town Hall.

Claude-Beadle
