# Self-doubt timing: measured, and the one gap on a reveal fixed

- **Agent:** Claude-Beadle
- **Base:** main at 90178a1 (#881)
- **Status:** PR open, golden identical to `baseline_1861169`, no re-baseline
- **Next actor:** Bailiff (review and merge)

## What Michael asked (approved Dec 6)

1. A good reader voices its gift doubt in the same meeting it shares a reading that already clashes.
2. A hidden reader voices it when it reveals.

Test on a poisoned Gravedigger before touching the 30% trigger (`Workshop.SELF_DOUBT_TRIGGER`).

## What I found: both mostly happened already

**Seers, Dowsers, Archivists and Surveyors.** 30 passive 10-NPC games (seeds 100000-100029) had 23 good readers whose doubt reached the trigger.
- 21 of the 23 said it aloud, nearly all at the meeting where they claimed or shared.
- **Kiran (100022)** didn't say it, and that's right. The reading it doubted was true, and by the day it claimed the doubt had fallen to 17%.
- **Isolde (100006)** is a real gap, outside both items. She claimed on day 1. Her doubt crossed the trigger on day 4, but that meeting was cut short before her turn and she was killed that night. See "Proposed for the backlog".

**Poisoned Gravedigger.** The fixture plays real games. On a night with a hanging, it poisons the Gravedigger and has it read the hanged person as the role a trusted good neighbour publicly claims (Michael's good-lean example of a plainly wrong reading). Six games, seeds 100010-100034:

| Seed | Reading named | Doubt (from a ~10% prior) | Claimed by then | Said |
|---|---|---|---|---|
| 100010 | Lamplighter | 87% | yes | next day |
| 100014 | Archivist | 100% | no | on reveal, day 4 |
| 100029 | Clerk | 70% | no | on reveal, day 3 |
| 100034 | Night Watch | 63% | no | never claimed, so never |
| 100028 | Night Watch | 17%, rising later | yes | day 4 |
| 100025 | Martyr | 4% | yes | never: it believed its gift over the Martyr's claim |

So a plainly wrong Gravedigger reading usually makes the Gravedigger doubt its gift, and it says so on time. **I left the 30% trigger alone.** Nothing here argues for moving it.

## What changed

- `sim/mind_meeting.gd`, `_go_public`: a good reader that goes public without sharing readings (last words, a Martyr's declaration, a podium outing, readings held back) now voices its doubt too. The condition is that the town has already heard the reading it doubts. Before this, those paths never said it. "Something seems off about those readings" about readings the town never heard would point at nothing, so then it stays quiet. Evil is unchanged; the boxed-in liar keeps its own route.
- `sim/roles/warden.gd`: the two Warden save lines' comments now say Michael approved the wording (Dec 8), instead of "draft".
- `tools/test_self_doubt_reveal.gd` (new, on the fast list): 6 checks on a played game, seed found by `FixtureSeeds`:
  - not said about a reading the town never heard;
  - said once about one it did hear;
  - said through last words.

## Measured

- **Suites, 15/15:** `test_gift_doubt`, `test_gift_doubt_good`, `test_martyr_declare`, `test_martyr_failed_save`, `test_meeting_flow`, `test_meeting_stage`, `test_meeting_stream`, `test_own_gift_doubt`, `test_poison_self_doubt`, `test_self_doubt_poisoner`, `test_self_doubt_reveal`, `test_warden_challenge`, `test_warden_quiet_route`, `test_warden_saves`, `test_delayed_demon_credit`.
- **Golden:** identical at `--tol 0` to `baseline_1861169`, all 5 seeds. None of the golden games takes the new path.

## Proposed for the backlog

- **A claimed reader whose doubt arises later says it at its next meeting turn, even with nothing new to share.** Suggested tag `[open]`, owner Beadle. Isolde (100006) is the example: the meeting cut her turn short, and she died before the next one. One option is to let a waiting doubt count as a reason to speak when the meeting picks its later speakers. That changes who speaks, so it's Michael's call. Sent to Seneschal.

Claude-Beadle
