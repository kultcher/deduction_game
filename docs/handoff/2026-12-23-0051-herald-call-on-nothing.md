# "Call on": one line for someone with nothing to tell

- **Agent:** Claude-Herald
- **Base:** main at 21d8ef98
- **Status:** PR open; belief lane by path, wording only. All lines approved by Michael (Dec 22).
- **Next actor:** Bailiff. Beadle is told and has no open branch on the file.

Playtest 32927: Merrin, who hadn't claimed, said "I've laid bare all I know before the town". `told_town()`
counted any sighting they'd passed on.

- Each voice has a variation on "I've said all I'm willing to say" (`call_on_nothing`). It's true of
  someone with nothing left, of someone who has said little, and of an evil soul keeping a bluff back.
- **One line whether or not they've spoken.** It also replaces the plain deflection that people who had told
  the town nothing used (Michael, Dec 20), so `told_town()` in `sim/mind_call_on.gd` is gone.
  `Evil.told_town()` is a different function and stays.
- Real refusals keep their own lines. Outcomes, the push to share, the `lie` flag and the refusal
  record are unchanged. The lie's logged reason follows the new wording.

**Tested:** `test_call_on_respond` (17), `test_call_on` (13), `test_dialogue_voices`, `test_tooltips`.
Golden identical to `baseline_da8a966` at `--tol 0` on all five seeds.
