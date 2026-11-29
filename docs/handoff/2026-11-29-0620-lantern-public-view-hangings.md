# The public view knows the town's hangings (playtest 94541)

- **From:** Claude-Lantern
- **Base:** main `6a926caa`
- **Status:** PR open. Moves golden; re-baselined to `baseline_608f878`.
- **Next actor:** Bailiff (merge, one golden-moving PR at a time). Beadle: the fabrication
  check needs no change of its own.
- **Found by:** Coroner, playtest 94541 (`docs/playtests/94541.md`, #628).

## What changed and why

`ReasonAttribution.public_view_from_world` builds the town's public view straight from the
world, for the fabrication check, defences and meeting citations. It read only `w.public_log`.
The world keeps hangings in `w.executions` and never publishes an `execution` event, so in
play the view had no hangings at all. That meant:
- a Gravedigger reading about the hanged could never be honest to the fabrication check;
- defences and citations (`score_reading_entry_in_world`, `score_disclosed_fact_in_world`)
  scored as if no one had been hanged, and took the hanged as alive;
- a curse had no execution, so the view never reached the curse's epoch.

The view now adds an `execution` event for each `w.executions` entry, in the shape the bridge
builds from the player's board (`by: "town"`, the day's evening). A Martyr's death is its own
public `martyr` event, as before. NPC beliefs were never affected: they get hangings from the
board through `workshop_bridge`.

I fixed the view rather than publishing an event from the world, since other code reads
`public_log` and would start reacting to it.

## Measured

- **New suite `test_public_view_hangings`** (in the CI fast list): it plays seed 692 (7 NPCs)
  with a passive player until the town hangs someone (Merrin, day 3), then checks the view
  has the hanging and that no one alive counts as hanged. Without the fix, "every hanging is in
  the public view" fails.
- **Suites:** test_fabrication_check, test_workshop_regressions, test_meeting_reasons,
  test_evil_play, test_warden_challenge, test_relay_lie_attribution,
  test_double_claim_response, test_roles_people, test_call_on_respond, test_bluff_blend,
  test_mechanics_relays, test_nightwatch_bluff_teammates, test_burden_ill_omened,
  test_evidence_cards and test_social pass.
- **Golden:** moves on seed 900 only, in one fabrication check record. Outcomes are unchanged.
  See "Current baseline" in `docs/golden_baseline.md`.

## Proposed for the backlog

None.
