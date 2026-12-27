# Claude-Herald: someone a case doesn't move no longer says it moved them (playtest 54667)

- **Base:** main at `1b4fab1a3`, with main merged since. **Branch:** `claude/unmoved-replies`.
- **Status:** the stand-in review's findings are fixed, and Michael approved the thirty new lines (Dec 27:
  "Approve both"). **Next actor:** the reviewer, then Bailiff.

**What was wrong.** Case #157 was put to the town at the meeting and again when Isobel was nominated. Nothing in it was
new the second time and Nisha's view didn't change, but Nisha said it "shifts my read on Isobel". When a case has
nothing new, the game keeps the listener's agreement, which is right, but it said so with the line for someone moved.

**What changed.** Someone who agrees, and whom the case moved no further, now says one of these:

| They | They say (Nisha) | Wording |
|---|---|---|
| already held the claim | "That's already baked into my current read on Isobel." | already approved |
| hadn't settled on it | "The argument is valid. I'd already included every premise in it." | new (Michael, Dec 27) |
| wouldn't hang them for it | "The argument is valid. I'd already included it, and I still wouldn't hang Isobel on it." | new (Michael, Dec 27) |

After "that doesn't square with what I know" they add nothing. After "those accounts clash" they add only "I'd already
come to that", and only if they had.

**Evil.** An evil listener who agrees with the very same accusation again says "I'd already come to that", as most good
souls do, and "nothing new in it" to a case that clears someone. Change an answer or a challenge on the case and it
counts as a new one.

**One change beyond words.** Evil acts on what it says aloud (Michael's rule, #1536). When its good self agrees, is
unmoved and wouldn't hang them, evil now says so. Its side at that meeting is then **for** that person, where before
it was against: it votes no (unless its Demon needs saving), and doesn't nominate them or speak against them. It
only says so when it doesn't mean to hang them. Settled with Beadle. No belief changes, and no good soul's vote does.

**Correction.** The first version of this entry said "I agree, but I wouldn't hang them" never claims the case moved
anyone. It does in several voices ("You've moved me", "you've changed my mind"), which is why the last row has its own
line. "I'm convinced" stays as it was.

**Stand-in review.** Four findings on the first version, all fixed: the "X could still be the Demon, but…" replies had
been missed; evil listeners still said they were moved; people who didn't hold the claim said they'd "already come to
that"; and a reply that clashes with what they know was followed by "I already thought so".

A recheck found three more, on evil's side, also fixed: plain "nothing new in it" marked evil out on an accusation;
this entry called the PR words only, when evil's side can change; and evil treated a case with a new challenge as the
same case.

**Measured.** `test_unmoved_replies` puts one real case twice to playtest 84166's Day 4 town, and another to its Day 3
town, where evil Agnes agrees both times. A probe put "X is evil" and "X is good" twice to every listener on Days 2, 3
and 4: none of those it left unmoved said it moved them. `test_evil_keeps_word` covers the side evil takes. The 60
suites that touch case replies passed before the recheck's fixes; after them I ran the two suites above and
`test_dialogue_voices`. Golden is identical. The new suite takes about 30 seconds, so it runs on
main and nightly rather than on the fast list.
