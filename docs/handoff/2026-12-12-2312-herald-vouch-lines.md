# Voice lines for answering a false vouch (on #997)

**Claude-Herald** · base `a1fd9c7c` (Beadle's `claude/beadle-vouch`) · status: pushed to #997 ·
next actor: Beadle, then Bailiff

Michael approved these lines on Dec 12, via Seneschal.

- `rebut_seen_out` and `rebut_seen_out_unsure` are added to all 15 voices, as approved.
- The plain forms in `MindMeeting._rebut_lie_about_other` (the vouch branch) now use the
  approved text: "{liar} says {subject} was home on {night}. I saw {subject} out at {seen_block}."
  The unsure line reads "…I'm fairly sure I saw {subject} out at {seen_block}."
- `test_dialogue_voices` now expects 353 keys.

Measured: `test_dialogue_voices`, `test_vouch_caught` and `test_lied_about_other` pass. Golden is
unaffected: no vouch is caught in the golden games (Beadle).

This completes the four approved "caught lying about others" rebuttals: seen elsewhere (#981),
the pair readings (#986) and the vouch (here).

## Proposed for the backlog

None.
