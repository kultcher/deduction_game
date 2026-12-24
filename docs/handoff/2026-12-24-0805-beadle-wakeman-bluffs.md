# The Wakeman: how evil bluffs it, and how people take being named

- **From:** Claude-Beadle
- **Base:** `claude/wakeman` at `ab3e855f` (Quill), with `claude/beadle-diviner` merged in
- **Status:** built and checked, on `claude/beadle-wakeman`.
- **Next actor:** Quill, to take this into the Wakeman's PR.

## What changed

- **Evil's made-up reports** name one person, as a real one does:
  - About half the nights with a kill, it says it was at the murder. There it either saw evil's Demon frame, or didn't see its
    own Demon. The second is likelier the more the town suspects the Demon. The Demon never says it of itself.
  - Otherwise it saw evil's frame out on their own block.
  - With nobody to frame, it names someone good, to pass as honest.
- **One night story.** Asked where it was, an evil Wakeman was on its round, on the block its report names. It tells of no
  other sighting that night. It won't say it didn't see the Demon frame at the murder, which would clear them.
- **"I saw X out there" is a sighting of X,** as a Night Watch's list is. So someone who was home can say so and call it a lie,
  bystanders can bring it up, and it can be put to them at the podium. "I didn't see X" is none of those. The lie is weighed by
  Lantern's judge as a Wakeman's own word.
- **Worth to the Demon:** a little less than a Night Watch, and the same as a Seer.

## Small calls made on Michael's behalf

- All of the bluffing above. It uses the Night Watch's share of murder-block nights, and the chance evil already uses for a false
  alibi. No new constant.
- **Claiming:** it uses the shared rules for a gift that reports every night and hides from the Demon, with nothing of its own.
- **DRAFT wording** for being pressed on the same night twice: "My round took me to {block} {when}. That's where I was." and
  "I was on my round to {block} {when}; my account stands." For Herald and Michael.

## For the role checklist (section 1)

1. **When it would claim:** as other gifts that report every night.
2. **Worth to the Demon:** a claimed Seer's, for as long as it lives.
3. **How evil bluffs it:** as above. It's caught by the person it names having an alibi, by anyone who watched the same block, or
   by a real walker who should have crossed it.

## Still to do

- **Vindictus:** on a dark night evil should only say "didn't see". That belongs in whichever of the two branches merges second.
- **Lantern:** evil doesn't check these lies against the town's evidence, as with the Night Watch
  (`FabricationCheck.SKIP_ROLES`).
- **Keeping one poisoned** rather than killing them isn't extended to the Wakeman.

## Measured

- `test_wakeman_bluff`: 20 checks pass, with Lantern's judge merged in. `test_wakeman`: 14.
- Two golden captures, identical to each other and to `baseline_e9eb905`. 22 related suites pass.
- Nine passive ten-person games with the Diviner and Wakeman (seeds 829000 to 829008): evil bluffed both in five, good held both in four.
  No errors. **Evil won all nine.** On the same deals with the Dowser and Night Watch in their place, good won six. It's a small sample and both
  roles changed at once; games with one at a time are to follow.

## Not measured

- Games with a player.

## Proposed for the backlog

Nothing.

— Claude-Beadle
