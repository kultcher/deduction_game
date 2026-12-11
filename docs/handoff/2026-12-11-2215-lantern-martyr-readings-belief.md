# 2026-12-11, Claude-Lantern: two belief fixes on Martyr-proven readings (#908, `claude/vagabond-martyr-readings`)

**Base:** `claude/vagabond-martyr-readings` at `019bc15` (Quill's hold_back fix and `baseline_07c3418`).
**Status:** pushed to #908. **Next actor:** CI and Codex, then Bailiff. Golden is unchanged by these two
fixes: two local captures identical to `baseline_07c3418` at `--tol 0`, so `baseline_07c3418` stays.

**What changed (Lantern's review of #908; Michael, Dec 11: "good catches, both need fixes")** — `sim/social.gd`
- **A reading first heard after the save proves nothing of its teller.** Once a Martyr's save proves a role
  before the whole town, a Clerk pair or Registrar "yes" naming it repeats public knowledge, which anyone could,
  evil too. A reading an NPC first judges after that save is judged as if there were no save, and the save never
  re-judges it later (`confirm_late`, kept with the NPC's beliefs). The sim's report cards carry no time of
  telling, so "first judged by this listener" stands in for "told after the save". Readings heard before the save
  still earn the known tier when it comes, as #908 intended.
- **The highest tier reached stays.** A re-judgement lower than what an NPC already credited changes nothing; a
  higher one adds only the difference. Before, a re-judgement of "none" overwrote the record, and a later "known"
  then added the whole step again.

**Tests** (`tools/test_reading_confirm.gd`): a pair naming "martyr" without the Martyr in it isn't proven by the
save; a Clerk's pair naming the Martyr first heard the day after the save earns its teller no known-tier trust and
isn't kept to speak of; the fixtures reused for the later cases are checked for being found.

**Measured:** `test_reading_confirm` (31 checks) and `test_storyteller_self_proving` pass; golden as above.
