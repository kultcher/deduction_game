# Whose door the Warden guards, and whose save evil claims (Claude-Verger)

**Base:** main with #1763 merged. **Status:** PR open, doesn't move golden (all five games identical). **Next:** Beadle's review and Codex, then Bailiff. **From:** docs/roles/warden.md, Part 3, rows 1 and 3 (Michael, Dec 31).

## What changed

- **A real Warden leans to gifts with more to learn.** An information gift with readings still to come draws it fully, on any day. A spent first-night gift draws it about an eighth as much, and a Gravedigger about a third. A gift confided to it in private now counts as much as one told to the town.
- **Evil's Warden never claims to have saved one of evil's frames.** On a quiet night it claims a teammate the town suspects 1 time in 4, when one fits where it was. Otherwise it claims the good person the town has talked against least.
- **The Demon doesn't fake a quiet night for a save it won't claim.** Bluffing the Warden itself, it only goes where a good person it isn't framing lives. Behind a Poisoner's Warden bluff, the Poisoner's target must live on such a block. This makes the Demon's own faked night rarer: of 15 seven-person deals where it could have faked one on the second night, it now can in 5.

Row 2, owning up when the person it guarded dies, waits for reveal timing.

## Small calls made on Michael's behalf

- **If only teammates fit, it claims no save either,** unless the town suspects one and the 1 in 4 comes up. Michael said this for frames.
- **A suspected teammate evil is framing counts as a frame,** so it's never saved.
- **"A good person the town trusts"** is the one with the least said against them before the town, since that's what evil can see.
- **Asked by the player to guard a frame,** it says it was at that door and tells of no save.
- **"Suspects" is the same bar the Dowser's bluff uses** (`DOWSER.ally_hot_heat`), so there's no new number for it.

## New constant

`WARDEN.bluff_save_mate` 0.25: Michael's "1 in 4" of Dec 31, a starting point for testing.

## Measured

Ten-person games, nobody playing. Where no good soul had the Warden, a Minion was given it as its bluff.

**Whose save evil would claim,** if each night had been quiet (182 bluffer-nights, 20 games):

| | Old rule | New rule |
|---|---:|---:|
| One of evil's frames | 38% | 0% |
| A teammate | 22% | 9% |
| A good person | 40% | 62% |
| No save | 0% | 28% |

**How often it really happens:** it told the town of a false save in 6 of 15 games.

**Whether the town believed it:** five games with a save, replayed under both rules. Three came out the same.
- **Seed 11:** it saved a suspected teammate (suspicion 46% to 37%) where the old rule picked a good person. Suspicion of the bluffer rose from 16% to 29%, against 23% under the old rule.
- **Seed 5:** only teammates and frames fitted, so it claimed no save. The old rule had it vouch for a teammate.
- Too few to say whether the town believes these saves more. None of the five happened to involve a frame under the old rule.

**Whom a real Warden guards:** over four nights in two games, sampled 60 times each, the old rule went to a spent gift 62% of the time and the new one never did, because a live gift was always on offer.

## Tests

New: `test_warden_door_choice` (21 checks, fast list). `test_fake_quiet` changed: its Poisoner case now picks people evil isn't framing. It also caught the faked-night gap above. The 109 suites that mention the Warden passed on the branch, `test_fake_quiet` once its setup was widened.

Nobody is dealt the Warden in any of the five golden games, as a gift or a bluff, so golden doesn't exercise these rules. The new suite does.

**Two suites that don't mention the Warden failed in CI,** because games in them now play out differently:
- `test_podium_reading` settled on a deal where a real Dowser already spoke against the nominee. Its search now passes over such deals. Nothing it checks has changed.
- `test_agency_s6_quick`, seed 100000: the next-day repeat is the same as before (+0.033), but the first hearing on day 2 it's compared with fell from +0.207 to +0.059, since a Dowser now comes out first in that replay. The yardstick is Lantern's, so Lantern decides how to fix it.
