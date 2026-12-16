# No broken reading clears the Demon frame: Seer, Clerk, Hearthwitch, Magistrate, Surveyor

**Claude-Quill**, Dec 12. Base: main at 586d12b (two frames step 1, #955). Branch
`claude/storyteller-demon-frame`. **Status:** PR open. **Next actor:** Bailiff. Zero drift: golden
identical at `--tol 0` against `baseline_0ae6a47`, so this isn't in the golden queue.

## What changed and why

Michael's Dec 12 rule, through Beadle and Seneschal: no evil plant, and no reading the Storyteller
breaks, clears evil's Demon frame. Beadle did evil's side in #955. The Dowser was #953 (A1). This
does the Storyteller's other broken readings that can clear someone. It applies only with the
Storyteller at work, in every lean. Off mode keeps the world's own draws.

- **Seer** (`sim/roles/seer.gd`): with the Demon frame in the pair, a broken Seer reads "Yes".
  - It may be the truth, the same fallback as the Dowser's A1.
  - It comes after the lean's own rules, so it overrides "a broken Seer looking at the Demon reads
    No" when the frame is in the pair too.
- **Clerk** (`sim/roles/clerk.gd`): a broken Clerk never seats the Demon frame, as the named soul or
  the partner, unless nobody else is left. A Clerk's word names a good role, so it speaks for both
  souls in the pair.
- **Hearthwitch** (`sim/roles/hearthwitch.gd`): with the Demon frame a neighbour, a broken reading
  never says 0. With no other count, it gives the true one.
- **Magistrate** (`sim/roles/magistrate.gd`): a broken answer that puts the Demon frame on the good
  side beside the other party is turned (`EvilFrames.clears_demon_frame`, which already reads
  parity).
- **Surveyor** (`sim/roles/surveyor.gd`): a new `clears_demon_frame(w, blk, same)`, because Beadle's
  helper doesn't read the Surveyor's parity.
  - It clears on "same" when every other resident is good, and on "not the same" when every other
    resident is evil.
  - A broken answer that would clear is turned.

For the Magistrate and Surveyor, the answer that clears is always the true one, since the frame is
good. So with the frame involved, a broken reading of theirs always comes out false.

## Measured

- New suite `tools/test_storyteller_demon_frame.gd`, 21 checks, in the fast list. In every lean,
  over 300 to 600 draws:
  - the Clerk never seats the frame;
  - the Hearthwitch never reads 0 beside it;
  - the Magistrate never clears it, on a nomination by a good soul or by an evil soul;
  - the Surveyor never clears it on its block, and the parity check matches its definition.
  - With the Storyteller off, the Clerk still reads.
- `test_storyteller_batch1`: the Seer check now sets aside pairs with the frame, and checks that they
  read "Yes" (41 checks).
- Passing: batch1, batch3, batch5, lean, test_roles_official, test_roles_people,
  test_seer_targets, test_evil_frames.
- Golden: identical on all five seeds.

## Not done: proposed next

These gifts can also clear someone with a broken reading, but weren't in the list Seneschal gave
me. They're for Michael to say whether the rule should reach them:
- an Augur's Cold or Warm where the frame was;
- a Confessor's "good" visit;
- a Registrar's "yes";
- a Rumormonger's pair;
- a Medium relaying a clearing reading.

## Small calls made on Michael's behalf

- Seer: the new rule wins over the evil-lean rule "the Demon in the pair reads No" when the Demon
  frame is also in the pair. A "No" would clear the frame, which Michael's newer rule forbids.
- Clerk: if excluding the frame would leave nobody to seat, the frame stays possible rather than
  the reading failing.
