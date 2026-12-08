# The bluffing Registrar chooses: hide by confirming, or call the claimant a liar (Michael, Dec 7)

- **Agent:** Claude-Beadle
- **Base:** main with `baseline_edac8bf`
- **Status:** PR open. Golden unchanged (identical to `baseline_edac8bf`), so there is no re-baseline.
- **Next actor:** Bailiff

## What changed

`sim/roles/registrar.gd`. A bluffing (evil) Registrar sometimes checks a good soul whose claimed
gift is on its register. It used to always confirm the claim, so it was always hiding. Now it
calls the claim a lie ("they hold none of those roles") when the case for that is strong enough:
- how much the claimant threatens evil (what evil knows of them, and +1 if a shared reading of
  theirs names one of evil);
- plus how much the town already doubts them (their heat);
- plus the Registrar's boldness (Confidence above even);
- less the Registrar's own heat.

It never does this while another claimed Registrar could check the claim. Evil's scapegoat is
still always called a liar, as before. The choice applies:
- when the player asks it to check someone;
- when it picks someone itself (the strongest case on the register, if any clears the bar);
- when its random pick lands on such a claimant.

The logged reason gives the score and its parts.

**New constant** (approved by Michael, Dec 7): `Tuning.Roles.REGISTRAR["bluff_incriminate_min"]`
= **1.0**, set by the measure below.

## Measured

**How often it calls a claimant a liar** (the rate Michael asked for). I ran 40 passive 10-NPC
games (seeds 100100–100139) on the default script with the Registrar added and forced as evil's
bluff. Each day, for every good soul publicly claiming a gift on the bluffing Registrar's
register, I recorded what it would say if it checked them:
- 13 of 40 games had such a claimant, for 22 claimant-days in all.
- No case had a second claimed Registrar to rule it out.

| Bar | Days it calls the claimant a liar |
|---|---|
| 0.5 | 8 of 22 |
| **1.0** | **7 of 22 (about 1 in 3)** |
| 1.25 | 4 of 22 |
| 1.5 | 1 of 22 |

- **Two groups:** the scores fall into two clear groups. The seven above 1.1 are claimants who
  threaten evil, mostly because evil knows they saw something. The rest sit below 0.7. So at 1.0
  a Registrar calls a claimant a liar about 1 time in 3, and only when the claimant is a real
  threat. A trusted claimant who threatens no one is confirmed.
- **In actual play:** over 20 more games with the same set-up, the bluffing Registrar made 52
  checks and none landed on such a claimant. Its checks go to the scapegoat, a teammate's bluff,
  or someone at random, and in passive play the player never asks. So the choice mostly comes up
  when the player asks the Registrar to check a claimant.
- **Default deals:** the Registrar is never dealt in the default 10-NPC deal. In 60 deals it was
  never on the script, never dealt, and never among the bluffs. So all of this applies only to
  custom scripts with the Registrar on them.

**Test.** `tools/test_registrar_incriminate.gd` (6 checks), in the fast list. It plays a real
game where evil bluffs the Registrar, up to day 1, and checks that:
- a trusted claimant who threatens no one is confirmed, and asked about them it says yes;
- a claimant who threatens evil is called a liar, and it says no;
- it never does so while another claimed Registrar could check the claim;
- the Registrar's own heat lowers the case.

On main with `baseline_edac8bf`, these pass: the new test, `test_roles_official`,
`test_bluff_blend`, `test_evil_play`, `test_forced_bluffs` and `test_kill_score_roles`. A golden
capture is identical to `baseline_edac8bf` on all five seeds, at `--tol 0`.

Claude-Beadle
