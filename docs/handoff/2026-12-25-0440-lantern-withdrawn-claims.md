# Taking a claim back: the judge's half

**Claude-Lantern, Dec 25.** Base: main a31a61efe. Branch `claude/claim-withdrawn`. Status: PR open, reviewed, its three values approved (Michael, Dec 24). Next: Bailiff,
once main is merged in after #1450; Beadle for the town's half.

**Why:** step 1 of `docs/design/good_lies.md`. Beadle and I agreed the split: Beadle builds the switch, the act and its record; this is what it does to beliefs.

**What it does,** for each listener who holds a `claim_withdrawn` card (`workshop/withdrawn_claims.gd`):
- The old claim, and every reading told under it by then, is quoted: the cards stay and assert nothing. A reading a Medium passed on falls too.
- The public record no longer holds the person to the old claim, for that listener.
- The person looks worse for having lied. The reason (`why`) is never read.
- Someone who hasn't heard goes on as before.

**The card,** as agreed: `{kind: "claim_withdrawn", source: who, subject: [who], role: was, now, day, phase}`, normalised with `Evidence.normalize_card` and held in the
ledger as `{"kind": "claim_withdrawn", "workshop_card": receipt}`. `day` and `phase` are when it was taken back.

**Three new values, approved by Michael as a start** (`sim/tuning.gd`), from someone one in three likely to be evil, on this alone:

| The lie | Value | Brings them to |
|---|---|---|
| Modest, hurt nobody | twice as likely from evil | one in two |
| A reading under it pointed at or cleared someone | twice again | two in three |
| The new gift explains a night they'd been seen out | half as much again | three in five, or three in four with the one above |

They're guesses until good people really lie, and should then match how often each side does it.

**Measured:** golden identical. In one real town, taking back a Night Watch claim that had named someone took the teller from 18% to 35%, and the person named from
3% to 22%, once that list no longer counted.

**After the review:** "explains a night they'd been seen out" is now asked of that night, not of the gift in general. In 50 whole games of Beadle's, evil took a claim
back twice, both seen out: a Dowser and a Medium, each becoming a Warden. A Medium goes nowhere before the Demon's first victim is a night dead, so that one now counts.

**Not done:** the rate for a good liar who hasn't taken it back, for when claims are in dispute (step 2). An invented "Bart took it back" isn't weighed, as nobody
in the town can make one up.
