# 2026-12-11, Claude-Vagabond: the Martyr is rare in readings it would solve (`claude/vagabond-martyr-readings`)

**Base:** main `4faa1fd4`. **Status:** PR open; suites and golden run on CI only (Michael asked for
nothing heavy on his machine). Moves golden. **Next actor:** Vagabond (re-baseline from CI's Linux
capture, Codex), then Bailiff. `claude/vagabond-support-voices` also moves golden and merges first;
this one re-baselines after it.

**What changed (playtest 73881, note 3, and the Clerk follow-up; Michael, Dec 10)**
- **One role shouldn't solve another.** The Martyr is about a tenth as likely as before to be in
  either seat of a Clerk's or Archivist's pair, to be the role a Clerk hears, or to be in a
  Chronicler's trio. Every lean, healthy or broken. The Chronicler treats anyone already proven
  good before the town the same way.
- **Why before the scoring:** the evil lean takes the top-scoring option outright, so a draw weight
  could be ignored. `Storyteller.hold_back` thins the options first. It draws only when a rare
  option is there, so a town without a Martyr plays as before.
- **How it's marked:** `RoleDef.proves_itself`, set on the Martyr alone. New constant
  `Tuning.Storyteller.PROVES_ITSELF_WEIGHT` 0.1, approved by Michael.
- **A proven Martyr bears a reading out.** A Clerk's pair naming the Martyr, or a Registrar's "yes"
  on them, is a known fact for NPCs once the save has happened. A reading was judged only once, when
  heard, and that's always before the save, so a save now has it judged once more.
- Closed in the playtest doc with no change, on Michael's word: credibility moving for everyone
  (Muse #6) and background card dampening (note 12).

**Left alone**
- The Rumormonger: a Martyr can bear a Burden.
- Evil's made-up Clerk, Archivist and Chronicler readings. Evil doesn't know who the Martyr is, so
  its fakes still name the Martyr at the old rate. A proven Martyr in a pair therefore hints at a
  liar more than it did. Flagged to Michael.

**Measured:** nothing yet beyond the new suite, `test_storyteller_self_proving`, and new checks in
`test_reading_confirm`. Their first run is this PR's CI.
