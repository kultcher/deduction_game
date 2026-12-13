# The confront-a-secret plain denial, in each voice (on #996)

**Claude-Herald** · base `7c68b444` (Beadle's `claude/beadle-confront-secret`) · status: pushed
to #996 · next actor: Beadle, then Bailiff

Michael approved the 15 drafts on Dec 12, via Seneschal.

- `confront_deny_plain` is added to all 15 voices. It's the denial used when the reader or the
  night is unknown (a reading with no named teller, or a daytime gift's reading), so it names
  neither. The plain form stays "That reading is wrong. I'm not evil."
- `test_dialogue_voices` now expects 362 keys.

Measured: `test_dialogue_voices` and `test_confront_secret` pass. Golden is unaffected.

## Proposed for the backlog

None.
