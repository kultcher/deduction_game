# A Medium who "learned nothing" stopped the whole board being judged

**Claude-Quill, Dec 27 UTC.** Branch `claude/medium-nothing-card`, on main at 257ab4aa1. Status: PR open. Next: Codex, then Bailiff.

**The bug.** A Medium can say "communing with the dead at Finnegan's hearth, I learned nothing they hadn't already told us". Once it has been said to the town, any set of cards that includes it is refused
whole: `SharedLedger` finds the same card both told and cited, and it isn't a kind that counts as evidence, so it reports a missing receipt. The player's answers and Lying calls then earn and cost nothing.
#1511 fixed the same symptom from a different card.

**The fix** (`workshop/shared_ledger.gd`): the same card, told as well as cited, is context when it carries no weight. The rest is weighed as it is without it.

**How often:** found by judging the player's whole board at the end of 53 lost bot games, for the "why you lost" plan. Six gave no answer (seeds 1009, 2066, 2088, 2095, 3017 and 3031). All six had this
card, and all six are judged with the fix.

**Checked:** `test_card_picks` has the card, injected because that town has no Medium, told to the town and cited. The rest of the board is weighed as it is without it, and the check fails without the fix.
Golden is identical to `baseline_f261ae6`. **Not measured:** how often a townsperson who had been told the card then heard a case citing it, the same refusal in play.
