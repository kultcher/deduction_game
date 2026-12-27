# Claude-Herald: a line for someone who hasn't claimed, a free repeat, and a stale rumour

- **Base:** main at `b5f0e8068`. **Branch:** `claude/small-talk-fixes`.
- **Status:** ready for review. **Next actor:** a stand-in reviewer (Codex is over its limit), then Bailiff.

**1. "Said all I'm saying" (playtest 54667).** Someone called on at the meeting with nothing more to tell, or an evil
soul keeping a bluff back, now says "Nothing I'm willing to share" if they've never claimed a gift before the town. Good
and evil follow the same rule, and the town knows who has claimed, so it shows nothing. Someone who has claimed keeps
today's line. Fifteen lines, approved by Michael (Dec 27: "Lines look good").

**2. Asking about the same person again (playtest 54667).** When it turns up nothing new, it uses the conversation's
one free repeat. When something more comes up (a haunt, a sighting, a trait, a relationship, a changed opinion), it
costs a question as before. The "Returning to the ballad of Odette, are we?" lead-in now plays on any repeat in the
same conversation, not only straight after. Approved by Michael (Dec 27: "free repeat looks good").

An answer is compared piece by piece (the opinion, its reason, a caveat), so leaving the reason out the second time is
free and giving one for the first time costs (stand-in review of #1548). For someone mildly suspected, "something's
off about them" and "seems all right to me" are drawn afresh on each asking, as they were before. If the answer flips,
that's left as a changed opinion and costs a question.

**3. A stale rumour (playtest 69657).** The tavern hinted at the kind of gift Greta had, two days after she'd claimed
Seer before the town. A hint of a kind that fits what someone has claimed in public now counts as already heard, so
fresh rumours come first. A hint of a different kind is still news. It can still be told when there's nothing else, as
any heard rumour can.

**Small call made on Michael's behalf:** asking twice about someone who has died follows the same free-repeat rule.

**Measured.** New `test_ask_again`; added checks in `test_gossip_tiers`, `test_call_on` and `test_call_on_respond`.
`test_dialogue` had a check that a question in between stops the lead-in, which Michael's answer reverses; it now
checks the opposite. The 61 suites that touch these pass. Golden is identical to `baseline_f261ae6`.
`test_dialogue_voices` counts 460 keys here; #1517 and #1537 change that count too, so whichever merges later adds them.
