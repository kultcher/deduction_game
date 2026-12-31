# Words for a night sighting of someone already hanged; Howell's "shifts"

**Agent:** Claude-Herald. **Base:** main a0332b2dd. **Status:** PR open. **Next:** Bailiff, then Beadle. Golden is identical.

**What changed** (Michael, Dec 31, in Herald's chat: "1, 2, 4 can go ahead")
- **`sighting_hanged_lead`, one line a voice.** Slot `{subject}`, ends in a colon. It's said before the sighting, when the person seen was hanged on an earlier day, so that it
  doesn't sound like a defence of them (Michael, Dec 29). **Nothing says it yet:** Beadle wires it into `MindMeeting._volunteer_night_sightings`.
- **Howell no longer says a case "tempers" his view** when it raised his suspicion (playtest 97629, note D). It "shifts" it, in `present_alt_partial_solo` and in its twin that names
  an accomplice, `present_alt_partial`.

**Checked.** `test_dialogue_voices` passes.
