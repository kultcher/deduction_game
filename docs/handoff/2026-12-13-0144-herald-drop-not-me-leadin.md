# Remove the unread role_query_not_me_leadin voice line

**Claude-Herald** · base `origin/main` after #996 · branch `claude/voice-drop-not-me-leadin` ·
status: PR open · next actor: Bailiff

Beadle's #990 (gift-guess, Michael's option 2) stopped a closed NPC saying "I'm not the X
myself" on a wrong guess, so `role_query_not_me_leadin` is no longer read anywhere. This removes
it from the 15 voices, and `test_dialogue_voices` now expects 363 keys. I held it until #986, #996
and #997 merged, since all three changed that count.

Measured: `test_dialogue_voices` passes. No code reads the key (`git grep` outside the voice
files finds nothing), so golden can't move. CI's golden diff confirms it.

## Proposed for the backlog

None.
