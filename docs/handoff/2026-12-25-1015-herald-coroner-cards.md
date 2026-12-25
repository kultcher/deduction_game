# The Coroner's voices, cards and icon

**Claude-Herald.** Branch `claude/coroner-cards`, over `claude/beadle-coroner` at 114cc2d6. It goes into the Coroner's one shared PR.
**Next:** Beadle merges it into the shared branch. Lantern carries the new reading into the Workshop. Michael looks at the draft wording.

## What changed
- **All fifteen voices** (approved by Michael, Dec 25; `docs/design/coroner_lines.md`) tell the reading for someone good or evil, an empty list, and a
  choice confided early. The card keeps the plain text.
- **The icon:** the coffin under a magnifying glass (Michael, Dec 25). It replaces the Executor's stamp.
- **The case board** gives their side first and the list below in small type. **The Workshop card** lists each role on its own line with its icon.
  **The profile** and the reasons people give for a suspicion read the new shape too.
- Evil's bluff still has the Executor's shape, so it keeps the plain words until it's rebuilt.

## Draft wording, for Michael
- Board: "Merrin was good, chosen by Demon, Seer", "Odette was evil, and nothing chose them", "Chose Agnes".
- Workshop note on a reading: "Gives the dead person's side, and every role whose ability chose them while they lived. A role left off either never chose
  them, or never worked when it did. A good Marked person can read as evil."
- Workshop note on a choice: "Whom this Coroner says they chose, told before that person died. A real Coroner's reading will be about the same person."
- Profile: "good, and chosen by Demon, Seer", "evil, and chosen by nothing", "the one the Coroner chose".

## Not wired
- **Two approved lines wait for behaviour:** `coroner_wont_say` (asked, and won't say whom) and `coroner_off_list` (someone says they read the dead person, and
  isn't on the list). The second takes `{claimant}`, `{target}`, `{role}` and `{a_role}` ("a Seer", "an Archivist").
- **The Workshop still marks the reading "Can't be judged"** and drops its side and list: `REPORT_FIELDS` in `workshop/live_evidence.gd` has only the Executor's fields.
  That's Lantern's. I checked the card's look with the new fields added by hand.

## Checked
`test_coroner_voiced` (new, 71 checks, on the fast list), `test_coroner`, `test_dialogue_voices`, `test_gainsayer_voiced`, `test_experimental_role_cards`,
`test_field_manual`, `test_tooltips` and `test_text_terms`. Golden is identical on all five seeds. The rest of the suites weren't run, and it wasn't played.
