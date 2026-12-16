# The real Unrequited counter-claims when someone else claims its burden

- **Agent:** Claude-Beadle
- **Base:** main at `2dc23daf` (after #627)
- **Branch:** `claude/beadle-unrequited-counterclaim`
- **Status:** PR open. Zero drift on golden (identical to `baseline_e3a4920`).
- **Next actor:** Bailiff. Herald: the line below, for the 15 voices.
- **Item:** Michael's answer on #611 (Nov 28), passed on and confirmed by Seneschal: "the real
  holder should counter-claim when someone else claims its burden… a small follow-up PR after
  #611 merges." #611 let evil bluff the Unrequited even when it's already claimed.

## What changed

- **The counter-claim** (`Burdens.counterclaim`, which already covered Marked and Ill-Omened): a
  good, known Unrequited whose burden someone else has claimed answers at its next meeting turn,
  whatever its disclosure tier.
  - **It comes out before the town with its own love:** "Odette is lying. The unrequited love is
    mine: I've cared for Edda a long while, and they've no idea."
  - **Its card** is a public Unrequited claim naming its own beloved: "X says they, not Y, have an
    unrequited love: for Z."
  - **It pays the reveal's usual cost:** those who hear it trust it a little less for the hidden
    love (`Burdens.reveal_cost`, Michael's Nov 21 option a).
  - **Once only;** not while silenced; not with no rival.
  - **The spell still breaks** on that turn if its suspicion of the beloved has reached the
    pivot (Codex on #644): the counter-claim and the spell break are both said.
- **No new constants.**
- **A fixture fix in `test_withheld_asks`** (tied to #627; it fails on main now). "A closed
  claimant that distrusts the asker mostly holds back" wanted 7 in 10, on 40 deals.
  - The rate is about two in three: 104 of 160 deals on main before #627, and 106 of 160 after.
    The 40 deals had sat on either side of 7 in 10 by chance.
  - #627's shifted timeline put them at 27 of 40. The suite is on the slow list, which runs only
    for PRs touching `sim/` or `workshop/`, so #627's CI didn't run it.
  - **The check now:** 80 deals and more than three in five; 55 of 80 hold back. Nothing in the
    behaviour changed.

## Wording (for Herald and Michael)

| Key | Slots | Fallback (my draft) |
|---|---|---|
| `burden_unrequited_counterclaim` | `claimant`, `beloved` | "{claimant} is lying. The unrequited love is mine: I've cared for {beloved} a long while, and they've no idea." |

## Measured

- **New suite:** `tools/test_unrequited_counterclaim.gd`, 9 checks, on the fast list (7 seconds).
  - No rival: no counter-claim. Silenced: none.
  - It counter-claims, naming the rival and its own beloved.
  - Its card is a public Unrequited claim for its own beloved.
  - It's then a public claimant, its secret out.
  - The town trusts it less.
  - Once only.
  - At a full meeting, its turn carries it.
  - Five of the 8 fail without the change.
- **Burden suites:** 52 suites mention the Unrequited, burdens or counter-claims. 51 pass;
  `test_withheld_asks` failed, from #627's timeline, and is fixed above.
- **Golden:** identical to `baseline_e3a4920` at `--tol 0`; two captures were identical to each
  other. (On the older main it moved seed 98933, where Merrin counter-claimed against Odette's
  bluff; #627's timeline no longer has that contest.)

## Small calls made on Michael's behalf

- **The cost:** it pays the Unrequited reveal's usual trust cost, as the other public reveals do.
- **Whatever its tier:** it counter-claims even if it would have kept the love private, as the
  Marked holder does.

## Not in this PR

- **Merrin accusing her own beloved** (seed 98933, on the older main): its own small PR,
  `claude/beadle-unrequited-no-accuse`.
- **Whether an Unrequited under the spell also holds back its sightings of the beloved:** with
  Michael, via Seneschal.

## Proposed for the backlog

None.
