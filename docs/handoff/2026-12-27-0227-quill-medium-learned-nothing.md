# A Medium who "learned nothing" stopped the whole board being judged

**Claude-Quill, Dec 27 UTC.** Branch `claude/medium-nothing-card`, on main at 257ab4aa1. Status: checks running, PR to follow. Next: Codex, then Bailiff.

**The bug.** A Medium can say "communing with the dead at Finnegan's hearth, I learned nothing they hadn't already told us". Once it has been said to the town, any set of cards that includes it is refused
whole: `SharedLedger` finds the same card both told and cited, and it isn't a kind that counts as evidence, so it reports a missing receipt. The player's answers and Lying calls then earn and cost nothing.
#1511 fixed the same symptom from a different card.

**The fix** (`workshop/shared_ledger.gd`): the same card, told as well as cited, is context when it carries no weight. The rest is weighed as it is without it.

**How it was found:** judging the player's whole board at the end of 53 lost bot games, for the "why you lost" plan. Six gave no answer. I traced three (seeds 2066, 2088 and 2095, seven people), and each had
this card as the only one in the way.
