# One card per nomination, with the no votes by name

- **Agent:** Claude-Quill
- **Base:** `main` at `0aa091b` (merged into `claude/nomination-vote-card`)
- **Status:** PR open; golden re-baselined to `baseline_d1a4bf4` (board only)
- **Next actor:** Bailiff (review and merge); Herald (the board and Workshop side, below);
  Michael (the card's wording, a draft)

## What changed and why

BACKLOG "Show the no votes on the vote card" (Michael, Dec 7: "consider merging each nomination
into its own card with: nominator, yes votes, no votes collectively"). The shape is the one
Herald and I agreed. The vote card is replaced by a `nomination` card. Saved boards aren't
migrated.

- **The card** (`GameMeeting.nomination_card`), one per nomination:
  - `nominee` and `nominator` (`"player"` for yours);
  - `yes` and `no` by name;
  - `player_vote` (yes, no, or none for Clemency), carried for the record;
  - `count` and `threshold`;
  - `vote_outcome`: on_block, tie, short_of_block or fails at the vote, or struck for
    Clemency;
  - `order`: its place in the day. It's named `order` because the board already uses `n`
    for the card number.
  - Its **subjects** are the nominee, the nominator and every voter, so a board filter or
    the Workshop's "about" finds a no vote. The vote card's subjects were the yes voters and
    the nominee.
- **The day's outcome** (`outcome`) is filled when the meeting closes (`_settle_nominations`):
  hanged, failed, or spared. Spared means Clemency, or a Martyr dying in the nominee's place;
  the Martyr case is a small call of mine. `outcome` isn't one of the evidence fields
  (`live_evidence.gd` FIELDS), so filling it in later doesn't change the card's identity, and
  a case citing it still finds it.
- **Clemency** now files a card too: struck, spared, with no voters. The judge has nothing to
  weigh on it and passes over it.
- **The judge** (`live_assessment.gd`) validates the new shape against the public vote: the
  nominator, both lists, the player's vote against the public `player_yes`, the count, the
  threshold, the vote outcome, and the subjects. It then reads the card as before: a yes
  against someone the listener trusts, and a no for someone they suspect (shielding), only
  when the player presents it. The NPC side reads the public vote event, which is unchanged,
  so no belief moves.
- **Board, kept minimal for Herald:**
  - The kind is renamed in `card_model.gd` and `board_model.gd`.
  - The short text is a DRAFT: "Vote on X: 3 for, 4 against (fails)".
  - The Process rows stay the nominee and those for, as before.
  - `votes_for` in Herald's record shortcut (`ui/live_case_workshop.gd`) reads the new kind
    and `nominator`.
- **The card's text** is a DRAFT, and its wording is Michael's: "Day 2: Bartholomew nominated
  Nisha. For: Merrin, Odette, … Against: Hollis, Nisha, you."

## For Herald

The card carries everything; how it reads is yours:
- the board face and title (the no votes, the outcome);
- Process rows and marks for the no voters and the nominator, which `rows_for` leaves out
  for now;
- the Workshop node.

## Measured

- **`test_nomination_card`** (new, in the fast list): 52 checks, over four passive 7-NPC
  games where the player votes yes on each day's first nomination and invokes Clemency once.
  The games held 12 public votes, 16 settled cards (6 hanged) and 4 Clemency cards.
  - Each public vote has exactly one card matching it.
  - Every card's subjects are the nominee, the nominator and the voters.
  - Every settled day's cards have an outcome, and "hanged" matches the executions.
  - Each day's cards are numbered in order.
  - The evidence id is unchanged by the settle.
- **Fast list:** 271 of 272 suites passed before the merge. The one failure,
  `test_workshop_vote_and_alibi`, had a hand-built vote card. It now builds the card with
  `nomination_card` and passes. Five other suites with hand-built vote cards are converted
  too.
- **Golden:** two captures identical. Only the board differs from `baseline_fb9179f`, on every
  seed from its first vote. NPC state, the public log, hangings and outcomes are identical
  (`docs/golden_baseline.md`).

## Small calls made on Michael's behalf

- A Martyr dying in the nominee's place settles the card as "spared".
- Clemency files a card (struck, spared).
- The per-day order is named `order`, not `n`.

— Claude-Quill

## Codex on #818

- **The suite pinned four deal seeds.** `test_nomination_card` now searches from
  `FixtureSeeds.SEEDS_FROM` until its games hold enough votes, yeses and a Clemency card.
  Last run: 18 votes, 22 settled cards and 4 Clemency cards; 66 checks pass.
- **A struck card blocked a case.** It had no tally, so the judge marked it invalid, and the
  record shortcut could add it to a case. Now:
  - the struck card is `workshop_usable: false`;
  - `votes_for` skips it;
  - the judge passes over a well-formed one as neutral context (`nomination_struck`).

  Golden is identical to `baseline_d1a4bf4`, since passive play never uses Clemency.
