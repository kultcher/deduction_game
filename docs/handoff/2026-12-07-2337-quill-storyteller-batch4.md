# Storyteller batch 4: the night watchers

**Agent:** Claude-Quill
**Base:** main at `98f73f8` (after #849 and #854)
**Status:** PR open, waiting for CI and Codex. Golden unchanged.
**Next actor:** Bailiff (review and merge). Michael: the Veteran's wording (below). Herald: the
wiki's Veteran line, if Michael takes the wording.

## What changed and why

Michael's go for batch 4 came through Seneschal on Dec 7, with a rule for each gift. A broken
reading is still never the truth. Leaning evil, each broken gift gives Michael's reading at
least the lean's share of the time. Otherwise (neutral, or leaning good, since a broken gift is
an evil ability) it gives that reading half the time (`MISTAKEN_PLAUSIBLE_SHARE`) and a random
wrong one the rest, as before Phase 2. With the Storyteller off, every gift draws exactly as
before.

- **Night Watch** (`sim/roles/nightwatch.gd`, `_broken_seen`): the good who really passed are
  always kept. If the Demon walked tonight and the watch is elsewhere, the Demon is added, seen
  away from the kill. If the watch is on the kill block, evil's scapegoat is added. Otherwise a
  good soul who stayed in is added.
- **Lamplighter** (`sim/roles/lamplighter.gd`, `evil_count`): with two or more walking bluffs,
  the count backs every walking claim. With one walking bluff and two or more good walking
  claims, the count is one under.
- **Medium** (`sim/roles/medium.gd`, `_broken_item`): the dead's message is what an evil Medium
  bluff would claim they said (`Evil._fake_medium_item`). It names evil's scapegoat, or the
  town's most suspected good soul if evil has none.
- **Sexton, Warden, Veteran:** no lean, as Michael asked. The behaviour was already right: the
  bell doesn't hold, the guard does nothing while the Warden still knows the door, and the
  Veteran dies. Each now leaves a note for the reveal (`sexton_broken`, `warden_broken`,
  `veteran_broken`).
- **Veteran wording:** a draft "if they survive" clause is in the role's description
  (`sim/roles/veteran.gd`, `sim/content.gd`). It's Michael's to approve.
- **Tests:** new `tools/test_storyteller_batch4.gd` (35 checks), added to the fast list after
  batch 3.

## Small calls made on Michael's behalf

- **Night Watch, which hunter:** "the kill block" is where tonight's hunter walked, so a Brute's
  hunt counts. The "Demon walked" case needs the Demon itself out.
- **Night Watch, no scapegoat:** when evil has no living good scapegoat, or the Demon option
  would come out as the true list, the reading falls to the "good soul who stayed in" option.
- **Lamplighter, the claims counted:** the living others' public walking claims plus evil's
  planned bluffs. A "walking" gift is any gift that walks at night (`night_walk`).
- **Lamplighter, "supports":** the higher of the walking claims and one over the truth, so the
  count never contradicts a claim.
- **Lamplighter, "undershoot by 1":** one under whichever is lower, the walking claims or the
  truth. With claims at or below the truth, that leaves exactly one claimant unaccounted for.
- **Lamplighter, no rule applies:** leaning evil, the count is one off the truth (a close count,
  like a bluffing Lamplighter's).
- **Medium, which rules:** the dead speak by an evil Medium bluff's own rules. Without a
  scapegoat, they name the town's most suspected good soul. Evil's own tally of its Medium
  frames is left alone, since the frame isn't evil's doing.

## Wording for Michael

Veteran, current: "The first time the Demon attacks the Veteran, they survive and learn the last
block the attacker came through."

Draft (in this PR): "The first time the Demon attacks the Veteran, they survive it unless their
gift has failed, and if they survive, they learn the last block the attacker came through."

A shorter option: "The first time the Demon attacks the Veteran, they survive if their gift
holds, and learn the last block the attacker came through." The wiki's line
(`ui/wiki/pages/guide/roles_overview.txt`) is Herald's and is unchanged.

## Measured

- `test_storyteller_batch4` passes all 35 checks. Over 600 draws per mode, a broken reading was
  never the truth. Leaning evil, Michael's reading came up at least the lean's share; otherwise
  it came up only some of the time.
- 20 related suites pass: the Night Watch, Lamplighter, Medium, Sexton, Warden and Storyteller
  suites, plus `test_roles_official`.
- **Golden doesn't move:** a capture is identical to `baseline_7f772c1` at `--tol 0` on all
  five seeds. No golden game has a broken Night Watch, Lamplighter or Medium reading under an
  active Storyteller, and the three new notes don't change what any NPC does.

## Proposed for the backlog

None.

## Codex follow-ups (Dec 8)

- **Night Watch:** an option is compared with the truth by who's in it, not by order. A broken
  Night Watch's random reading also keeps the good who really passed, so they're kept however
  the Storyteller draws.
- **Medium:** an evil bluffer's message is used only when it's a falsehood. Its true options
  (nothing new to tell, the dead's open distrust, a night at home) fall back to the random
  sighting.
- `test_storyteller_batch4` now has 37 checks.

## Veteran wording (Michael, Dec 8)

Michael's wording, verbatim, is now in `sim/roles/veteran.gd` and `sim/content.gd`: "The first
time the Demon attacks the Veteran, they survive. If they still live, they learn which block the
attacker came from." The mechanic is unchanged: it gives the last block on the attacker's
route before the Veteran's own. A route can cross several blocks, so that isn't always where
the attacker set out. I flagged this to Seneschal rather than change anything.
