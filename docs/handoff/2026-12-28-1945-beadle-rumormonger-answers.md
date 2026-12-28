# Rumormonger: a poisoned rumour is chosen, and evil's rumour uses what evil knows (Claude-Beadle)

- **From:** Claude-Beadle, branch `claude/beadle-rumour-answers`
- **Base:** main `974080c88` (#1613 in); golden and the 14 suites ran on `d2efcbdbd`, just before it
- **Status:** open; golden identical, so no slot needed
- **Next actor:** Codex, then Bailiff

## Why
Michael's answers to the Rumormonger's questions, Dec 28 (`docs/roles/rumormonger.md`, Part 3; #1617).

## What changed
- **The Storyteller chooses a poisoned rumour too.** Leaning evil, it says two good people may be Delusional, which casts doubt on their gifts and hides whoever really is. With no Delusional on the script, it puts the Burden in play on two people without it. With no lean it does that about half the time, and the rest is random, as before.
- **If the Ill-Omened is in play, evil's bluffer says so,** and names the real holder beside a teammate.
- **A teammate a bluffer's rumour has given a Burden is twice as likely to claim it,** once the town has heard it. They still claim one only when they have something to explain. Michael was offered evil owning up to it unasked, and chose the doubling.

## New constant
- `Burden.BLUFF_RUMOURED_BOOST` = 2.0 ("Approve twice as likely", Michael, Dec 28).

## Small calls made on Michael's behalf
- Where evil is framing the Ill-Omened holder as the Demon, the bluffer doesn't name them, since no made-up reading may clear that person (Michael, Dec 12). It makes up another Burden.
- While a real Ill-Omened is in play, evil never puts that Burden on anyone else: the real one would speak up when nominated.
- If evil thinks its Ill-Omened rumour looks weak, it swaps only the teammate. If it has come to frame the holder as the Demon since, it drops them and names another Burden (Codex on #1624).

## Measured
- **Evil's Rumormonger with the Ill-Omened in play,** 24 deals: 22 of 22 made-up rumours named the holder beside someone evil, and in 2 more the holder was the Demon frame and wasn't named.
- **A poisoned rumour on a full evil lean** (12 deals, 60 draws each) says two good people may be Delusional every time, against 6% to 8% left to chance. It's never true, and never names the holder or evil's Demon frame.
- **Claiming a rumoured Burden,** in one staged case: 30%, against 15% when a true rumour names them and 7.5% when none does.
- `test_rumour_pair` has 8 new checks (14 in all). 14 related suites pass, and golden is identical on all five seeds.

## Not measured
How often these come up in whole games, or whether they change who wins. In 50 earlier games evil never claimed a Burden a rumour had put on it, so the doubling will rarely show.

## Proposed for the backlog
Nothing.
