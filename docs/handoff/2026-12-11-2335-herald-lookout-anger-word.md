# Herald: broken-Lookout anger lines say "lookout", not "vigil"

- **Agent:** Claude-Herald
- **Base:** 410e3982
- **Status:** PR open
- **Next actor:** Bailiff (review and merge)

## What changed and why

Found while working out the Priority list's Lookout item. A broken Lookout promise is logged as
"the Demonologist broke their word (vigil)", and the anger line put that internal word straight
into its `{promise}` slot. Kiran said "You promised me a vigil and didn't keep it." The player
knows it as a Lookout (Michael's rename, #692).

`sim/mind.gd` `anger_reason` now fills the slot with "lookout" for a vigil. The logged reason
string is unchanged, so nothing that parses it moves. Seneschal cleared this as a bug fix that
applies the approved rename and adds no new wording (Dec 11). Distinct Lookout anger lines are a
separate, pending Priority item.

## Measured

- `test_anger_reasons` passes. Its check now expects "lookout" and fails on "vigil": "You promised
  me a lookout, and you did not keep it."
- `test_npc_interactions` and `test_social_credibility` pass.
- Golden capture: see the PR.
