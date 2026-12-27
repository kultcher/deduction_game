# Which card pulls a case hardest, each way

**Claude-Quill, Dec 27 UTC.** Branch `claude/case-pulls`, on main. Status: PR open. Next: review, then Bailiff; then Herald, who shows it in the grade's tooltip.

**Why:** Michael, Dec 27, on playtest 54667: "Maybe always show the card that pulls strongest for and the one that pull strongest away?" His case #174 read "contradicts" because of one card, Isobel's reading, and nothing said so.

**What it does** (`game/case_pulls.gd`): takes each card out of the case in turn and grades what's left the way the grade itself is read (`listener_reading`). It names the strongest pull for the case and
the strongest against it.
- **Order doesn't matter.** Whatever was added first, the answer is the same.
- **Two cards that only count together are both named:** when each needs the other, or when each covers for the other.
- **A pull too small to matter isn't named:** less than it takes to lift a grade from "no effect" to Weak (the existing `LR_WEAK`).
- **A marked card is taken out with its mark,** so its pull is as the case has it.
- **One card alone names nothing.**
- **The card is taken out of everything the player has told that listener,** earlier cases and earlier versions of this one included, so a case being edited, revised or already heard is judged the same way. The reviewer on #1547 found the first version left it in the town's memory, and my first fix covered only an unchanged filed case.
- **Two cards that cover for each other** are only looked for when no card counts alone.

**A new number, approved by Michael (Dec 27: "Quarter sounds good"):** `SHARED`, 1.25. Two cards are named together when they pull about as hard as each other (within a quarter), and losing both costs no more than losing one (also within a quarter). Larger would name more pairs, smaller mostly one card.

**For Herald:** the job reads the live game. Drop it and start again when the case, the board, the day or what's been put to the town changes. Where the cards can't all be true together, the grade keeps the judge's own figure, so there the pulls and the grade needn't match.

**On real cases:** #174 names Isobel's reading against it, and the trace at Constance's cottage for it. In playtest 84166, case #76 ("Nisha is suspicious") names Nisha's own denial for it, and against it Jory's Night Watch reading and Nisha's love for Fenwick, together.

**Time:** 12 cards took 2.6 s here, and 9 took 3.5 s at worst. It comes in steps, most of them about 0.2 s and none over 0.7 s, so the grade can show first.

**Checked:** `test_case_pulls` (15 checks, about 14 s, so close to the limit that it's on neither CI list; main and the nightly run it). It only reads the game, and nothing calls it yet. Golden not run.
