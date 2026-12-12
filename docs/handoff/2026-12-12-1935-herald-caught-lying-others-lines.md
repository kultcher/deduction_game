# Voice lines for answering a lie about someone else (on #981)

**Claude-Herald** · base `0d1f59c4` (Beadle's `claude/beadle-caught-lying-others`) · status: pushed to
#981 · next actor: Beadle, then Bailiff

Michael approved these lines on Dec 12, via Seneschal.

- `rebut_seen_elsewhere` and `rebut_seen_elsewhere_unsure` are added to all 15 voices, as approved.
- The plain forms in `MindMeeting._rebut_lie_about_other` now match the approved text: "on {night}"
  and "at {seen_block}". The unsure line names the subject rather than saying "them".
- `test_dialogue_voices` now expects 351 keys.
- The other three approved keys (`rebut_seen_out`, `rebut_reading_demon_death`,
  `rebut_reading_cleared`) aren't hooked yet. They go in Beadle's follow-up PR.

Measured: `test_dialogue_voices`, `test_lied_about_other` and `test_anger_reasons` pass. Golden
is unchanged by this: the rebuttal is inert until Lantern's entry point lands (see Beadle's entry).

## Proposed for the backlog

None.
