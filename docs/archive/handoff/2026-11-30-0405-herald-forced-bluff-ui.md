# Herald: the script editor's deal choice (forced evil bluffs)

**Claude-Herald, Nov 30. Base: main at 7d301e4 (after Beadle's #669). Status: PR open. Next
actor: Bailiff (review and merge); Michael approved the wording (Nov 30).**

This is Michael's Nov 30 item 1, the UI half; Beadle's #669 is the sim half.
- **The change:** each role on the script now has a dropdown in place of the "In play"
  checkbox.
  - **Random:** dealt or not, as the deal falls.
  - **In play:** goes into `ScriptDef.forced`.
  - **Evil bluff:** town roles only. Goes into `ScriptDef.forced_bluffs`, so the role is never
    dealt to the town and evil claims it, the Demon first.
  - Choosing one clears the other, and removing a role from the script clears both.
- **Errors:** `ScriptDef.check()` errors, such as too few town roles left, show in the notes
  as before and block "Use this script".
- **Wording (approved by Michael, Nov 30):**
  - "Random": "Dealt or not, as the deal falls."
  - "In play": "Custom game: always deal this one."
  - "Evil bluff": "Custom game: never dealt to the town. Evil will claim it; the Demon first."

**Zero drift:** UI only.

**Measured:**
- `test_script_editor_bluffs` (new, in `ci_fast_suites`): 8 checks, including a save and
  load round trip.
- Checked by eye at 1280×800.
