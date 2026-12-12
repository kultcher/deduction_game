# 2026-12-11, Claude-Vagabond: one stolen face a night (`claude/vagabond-one-face`)

**Base:** main `4810f503`. **Status:** PR open. **Next actor:** Vagabond (CI, Codex, re-baseline if golden
moves), then Bailiff. If golden moves it merges after #907, #908 and #909. Lantern may want to read it: it
changes what NPCs believe.

**Why (Michael, Dec 10; playtest 73881, Muse #8):** Bartholomew was proven good by a Martyr's save, and then
Dorian said "Bartholomew" had been out on the first night. Nobody drew the conclusion: that was the Changeling,
so everyone else seen that night was really there.

**What changed**
- With a Changeling on the script, a glimpse of someone publicly proven innocent now uses up most of that
  night's "it may have been the stolen face" for everyone else seen that night.
- Proven innocent means a Martyr and the soul it saved, the Demon's victims, and anyone who says the Demon came
  for them, unless the Revenant's curse may have turned them since.
- The size comes from probability, with no new constant. An innocent who claims a gift or secret that walks,
  or a glimpse the listener half believes, has much less effect.
- A claimed gift counts only on nights it goes out (`gift_idle_through`). In 73881 Bartholomew had claimed the
  Medium, which has nobody to visit until the night after the first kill, so it explained nothing that night.
- `view_face_chance` moved from `live_activity_base.gd` to `live_activity_profiles.gd` and takes a person, so
  source doubt and the movement model agree.
- A Night Watch list's error is now by person (Codex on #911): the proven innocent keep the full chance of being
  the face, everyone else the smaller one, whoever the list names. A glimpse naming several people (a list told
  on secondhand) works the same way. Both read it through `ChanceFor` in `LiveActivity.cs`.

**Small calls made on Michael's behalf:** a listener's own "I was home that night" isn't used as proof; a Night
Watch list naming the innocent doesn't count as a glimpse of them.

**Not built:** a spoken line. The wording is Michael's.

**Measured:** nothing run locally (Michael's machine); CI is the first run. `test_changeling` has new checks.
Golden can move only where a Changeling is on the script and a proven innocent was glimpsed.
