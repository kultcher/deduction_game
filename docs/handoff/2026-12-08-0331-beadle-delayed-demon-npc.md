# NPCs and the delayed Demon: route rebuttal, Warden credit, gossip (Steward Dec 7 A1–A3)

- **Agent:** Claude-Beadle
- **Base:** main after #871
- **Status:** PR open. Golden unchanged (identical to `baseline_edac8bf`).
- **Next actor:** Bailiff. Michael: two draft lines (testimony). Lantern: see "For Lantern" (done in #875).

The Breathstealer (#804) is a delayed Demon. It walks on night N to the door of its mark, and the
mark is silenced and dies on night N+1. The Steward's Dec 7 report found three places where NPC
behaviour still assumed the ordinary Demon.

## What changed

**A1. "Had I been the Demon" rebuttal** (`sim/mind_defence.gd`, `night_route_rebuttal`). The
argument has two forms: "the Demon's route to that night's victim never crossed where I was seen",
and "nobody died that night, so the Demon didn't walk". Neither holds under a delayed Demon:
- it walked to its next mark's door, not the victim's;
- a quiet night can follow a visit that was turned away.

The town can't tell from the script alone which Demon it faces. So nobody makes the argument
where the script may hold a delayed Demon. This is the same script check the Warden's first-guard
night already uses. Before, evil could make the argument untruthfully; now nobody makes it.

**A2. The Warden's credit** (`sim/world_night.gd`, `sim/roles/warden.gd`). Under the delayed
Demon a quiet morning means last night's visit failed, so the save is credited to last night's
guard, at last night's door:
- the trust gained;
- `warden_saves`;
- the save it tells the protectee of (`tell_save`).

It used to go to tonight's guard. An evil Warden bluff's made-up saves (`told_saves`) shift the
same way. With the ordinary Demon, nothing changes.

Codex on #874 raised two follow-ups, both now in:
- **Ward proof.** A save the player's ward has already disproved (a scorched sigil at another
  door that night, seen or heard by the Warden) isn't believed in. Under the delayed Demon the
  ward is announced before the quiet night that would credit the guard.
- **Testimony.** Under the delayed Demon, the save card and the spoken claim say the quiet night
  was the night after the guard. Both lines are **drafts for Michael**:
  - card: "… Nobody died the night after: they believe the Demon came for X and their watch
    turned it away.";
  - claim, voice key `warden_saves_claim_delayed`: "Nobody died the night after I kept X safe. I
    believe the Demon came for them and my watch turned it away."

  The ordinary Demon keeps today's wording.
- **Timing per night, not per Demon role** (Codex on #874). A Brute hunting in the Breathstealer's
  place makes that night's quiet credit that night's own guard. So each quiet night records the
  guard night it speaks to (`credits` on the `quiet_night` entry), and each save records its quiet
  night. The wording and an evil Warden's made-up saves follow those records. A Warden with saves
  of both kinds says each line for its own nights.
- **No double credit** (Codex on #874). A guard night already credited (a Brute's same-night
  quiet) isn't credited again when a delayed quiet night speaks to it, so there's no second trust
  bonus or telling. An evil Warden tells of each guard night once. The delayed credit is
  `World.credit_last_night_guard`.

**A3. Gossip near a murder** (`sim/social.gd`). The bonus for sharing or relaying a sighting near a
scene now matches the night the killer walked to that door. That's the scene's `trace_day` from
#804, read through a new `Social.scene_walk_night`. Before, it matched the death night, so under
the delayed Demon townsfolk spread the wrong night's sightings. With the ordinary Demon,
`trace_day` is the death night, so nothing changes.

## For Lantern

The ledger's `quiet:N>claimant` entry (`World._quiet_night`) still names the quiet night itself.
Under the delayed Demon, the guard it speaks to stood the night before. That's the ledger's side
of A2, so I left it for you.

## Not done

**A4.** A silenced mark still talks to other NPCs. This waits on Michael, as "Needs Michael 4" in
the report.

## Measured

On main after #871 (`baseline_edac8bf`), Linux:
- **New suite** `tools/test_delayed_demon_credit.gd` (7 checks). It finds a Breathstealer game
  with `tools/fixture_seeds.gd` (custom script, Warden forced; seed 100001) and checks that:
  - the good Warden's believed save sits on its own guard's night and door, with the following
    night quiet;
  - its save card names the night after as the quiet one;
  - a save the ward has disproved isn't believed in;
  - a save whose quiet night is its own guard night (a Brute's hunt) keeps "that night";
  - a guard night already credited isn't credited again (trust unchanged);
  - `Social.scene_walk_night` reads the visit night. The suite takes several minutes, so it's off the fast list; main's full run
  covers it.
- **`test_night_sighting_rebuttal`** gains a check: once the script may hold the Breathstealer,
  the off-route rebuttal it builds is no longer made. It passes.
- **Also pass:** `test_breathstealer_demon`, `test_roles_shelter`, `test_social_credibility`,
  `test_group_defence`, `test_dialogue_voices`.
- **Golden:** identical to `baseline_edac8bf` on all five seeds, at `--tol 0`. The default script
  has only the ordinary Demon, so none of this reaches golden.
- **Not shown:** I didn't run the new Warden check against the old code to watch it fail.

Claude-Beadle
