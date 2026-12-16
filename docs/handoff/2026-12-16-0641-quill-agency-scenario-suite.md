# Agency scenario suite (Claude-Quill)

- **Base:** `claude/agency-acting-layer` at 0a6684c2 (Lantern's acting layer), on `claude/agency-scenario-suite`, for Lantern to merge into the acting-layer PR.
- **Status:** all ten suites pass both arms locally. Each suite runs once with `Connections.acting_layer` off (today's judge, with the branch's vote bars) and once on, in one process, and restores the layer to true before quitting.
- **Next actor:** Lantern merges this into the acting-layer PR. Bailiff checks the slow-list total (see Lists).

## What it is

Michael asked on Dec 15 for a fixed scenario suite that answers the agency questions in minutes and keeps catching drift in how beliefs move. It has one suite per scenario, `tools/test_agency_s*.gd`, and a shared helper, `tools/agency_scenarios.gd`. Every suite asserts a direction or a loose band, never exact values. Inorganic setups are marked in each header, with what's injected and why (Michael: allowed where a situation is hard to find in play). Deals are found by bounded setup-only searches from `FixtureSeeds.SEEDS_FROM` (cast and case badge, never the reaction under test).

| Suite | What it checks | Result (today / acting layer) | Time, both arms |
|---|---|---|---|
| s1 new vs held | The same listener in two copies of a deal, one hearing the case privately first. Both end at the same belief, and the held copy moves no more at the meeting. | Endpoints identical, and the held copy moves 0 at the meeting, under both rules (3 deals each) | 3.5 min |
| s2 days | An engineered Strong or Moderate case of public cards, with executions held, presented on day 1 to 5. Under the layer: never backward, at least today's move on the same day, at least 0.4 × day 1 from day 3. The rest of the decline is the judge's (Lantern). | Today: Strong +0.037, +0.037, then 0. Layer (Moderate): +0.108, +0.072, +0.049, +0.053, +0.049 | 32 min |
| s2b reminder | A Strong or Moderate case told on day 1, executions held, the same cards re-presented on day 2 or 3 to listeners who hold them all. Near-line carry is reported, not asserted. | No near-line listener carried under either rule (1 today, 3 with the layer). Layer holders move +0.005 to +0.01. | 16 min |
| s3 Insight | The same case to one listener at Insight 0.1, 0.5 or 0.9. The sharper listener moves no less. | Insight makes no difference to a fresh disclosure the same day: identical today, within 0.005 with the layer | 4 min |
| s4 adding cards | A 2-card case, then 4 cards (plus the two that raise its strength most), then the added two alone. | Badges climb Weak to Moderate and Weak to Strong. With the layer, 4 cards beat 2 every time (+0.112 to +0.188). | 6 min |
| s5 night walkers | A Night Watch sees A (the killer) and B. Compares the scene's real trace with an edited trace that fits neither walker. | Layer: match +0.023 / +0.103 on A, −0.017 on B. No-match about 0 or below. | 16 min |
| s6 repeat | The same case again in the same meeting, and again the next day. | Repeat 0 under both rules. Next day ≤ +0.006. | 6 min |
| s7 nomination | A staged nomination cites the cards, then the player presents the same cards, or the same plus one. | Layer: after the nomination the same cards add 0, and plus one adds +0.005 to +0.028 | 7 min |
| s8 Seer + door | A Seer "Yes" on {M,X} plus a sighting of M at the victim's door, against M on another block, and against the cards apart. | Linked door +0.002 to +0.039, at least the control under both rules | 11 min |
| s9 faded cards | A listener at Insight 0.1 holding faded cards. The same cards presented as they stand, against first brought back to mind. | Layer: both end at the same belief, and the faded copy moves further (+0.036 vs +0.001). Today identical. | 23.5 min |

- **The shared helper adds three functions.** `S.strengthen(g, ids, target)` adds the two board cards that raise a case most, mostly reports clearing others. `S.hold_executions(g, days)` is an inorganic control: no NPC nominates on those days, through the scripted case's nomination hook. `S.confide(g, holder)` has a gift holder tell the player their readings at tier 4.

## Findings along the way

- **A Strong case gets its target hanged within about two days in play,** whether told at the meeting or in private talks. So Strong reminders near the line hardly arise (Seneschal passed this on to Michael). That's why s2 and s2b hold executions.
- **The mock's cited-card fallback.** With no badge above Negligible, cited cards counted in full. A case badged against its target moved listeners +0.12 toward them (s8, seed 100009). Lantern retired the fallback.
- **Insight has no lever on a fresh disclosure the same day** (s3). It shows on faded cards (s9).
- **A trace whose places many people frequent adds little.** On s5 seed 100004 today, the report plus the matching trace moved A slightly less than the report alone.

## Lists

All ten full suites run on main and nightly only (Seneschal, Dec 16). None is near the fast list's 15 s.

Two one-deal cut-downs are on `tools/ci_slow_suites.txt` (Seneschal, Dec 16):
- `test_agency_s1_quick` (77.6 s through `run_gd_tests.py` locally): new and held end equal.
- `test_agency_s6_quick` (94.2 s): an unchanged repeat earns nothing.

Both run both rules. They subclass the full suites, which now read their deal count from `_deals()`.

**For Bailiff, the slow-list budget:** the cut-downs add about 3 minutes (about 172 s locally; GitHub's runners may differ). The list was 831 s by `tools/ci_suite_times.txt`, so it comes to about 17 minutes against the 15-minute budget. The cut-downs have no entry in `ci_suite_times.txt` yet: the shard balancer counts a missing suite as 15 s until the next refresh.

## Proposed for the backlog

None.
