# Voice lines for confronting a secret (on #996)

**Claude-Herald** · base `66695a13` (Beadle's `claude/beadle-confront-secret`) · status: pushed
to #996 · next actor: Beadle, then Bailiff

Michael approved these lines on Dec 12, via Seneschal.

- The six keys the code calls (`confront_bluff_marked`, `confront_reader_lying`,
  `confront_gift_turned`, `confront_suggest_confessor`, `confront_suggest_changeling` and
  `confront_deny`) are in all 15 voices, as approved. The Marked line reads as a true admission,
  since real holders speak it too, as Beadle asked.
- The plain forms in `sim/confront.gd` now use the approved text.
- `confront_deny` names the reader and the night. When either is unknown (a reading with no
  teller, or no night), the code now uses the short plain line instead, which no voice has. That
  avoids a gap in the sentence.
- `confront_bluff_unrequited` is held back: nothing calls it, because evil's Unrequited bluff
  uses the real holder's words.
- Small call: Jory's Confessor line had a slot at the start of the sentence ("{night}?
  Confessor!"), which would have opened with a lower-case "the". It now reads "Out on {night}?
  Confessor! Not me!".
- `test_dialogue_voices` now expects 357 keys.

Measured: `test_dialogue_voices` and `test_confront_secret` pass. Golden unaffected (Beadle: it
doesn't move).

## Proposed for the backlog

None.
