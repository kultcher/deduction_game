# The Psychologist's pair, and its silence (Claude-Quill)

**Base:** main at f7b82bc5e. **Status:** PR open. **Next:** Codex on the new head, the complete run, then Bailiff. **From:** docs/roles/psychologist.md, Part 3, rows 1 and 2 (Michael, Dec 30, through Vicar and
Seneschal).

## What changed

1. **The Storyteller chooses a working one's pair.** Beside the false statement goes something true the town can check. Leaning evil, it's something true that nobody can back up, from someone the
   town trusts about as much.
2. **Fewer than two statements heard, no reading,** for a working gift, a broken one and a bluffer alike (agreed with Beadle, who builds rows 3 to 5 on top of this).

## Small calls made on Michael's behalf

- **Which false statement** it names is still random. Only what goes beside it is chosen.
- **"The town can check"** needs someone good and alive, other than the speaker, who saw it too or watched that house; or the person seen has owned up to it, whether plainly, by confessing the errand or by their duty; or a told reading points the same way; or
  it names someone publicly shown to be good or evil. What the person seen privately knows doesn't count.
- **"Just as believable"** goes by where the two speakers stand in the town's suspicion.
- **Leaning evil, never both from the one who said the false thing,** since that would catch them outright, unless nothing else was heard.
- **No new tuned value.**

## Checked

- `test_psychologist_picks` (new, 9 s, on the fast list): 25 checks.
- `test_roles_people` and `test_roles_registry` (their "nothing was false" checks now hear two statements, and that one gives no reading), `test_psychologist_pair`, `test_storyteller_batch5`.
- **Golden** moves in one game of five, 98933; re-baselined as `baseline_d70ce26`. On night 2 Merritt names the same two statements the other way round, and from then the town's random draws differ. Day 3's nominations change, all still fail, and the same people die.
- **`test_agency_s2_days`** failed in the complete run on one town, 100029, on day 5: the town plays out differently by then, with a different person alive. The suite decided whether it was "still the same case" over every listener, but compared moves over only two. It now measures both over the same two, with the limits unchanged (agreed with Lantern). One checked day of five drops out.
- **The judge:** Lantern read it and neither row needs a change. It can't tell when a statement has been borne out, so townsfolk won't follow a checked pair as far as a player can.
- **Not measured:** how often there's something the town can check, or how often the town then blames the right speaker.
