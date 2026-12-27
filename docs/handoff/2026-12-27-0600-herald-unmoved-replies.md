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
come to that", and only if they had. An evil listener who agrees with a case it agreed with before says there's nothing
new in it, as a good one does. Words only: no belief, stance or vote changes.

**Correction.** The first version of this entry said "I agree, but I wouldn't hang them" never claims the case moved
anyone. It does in several voices ("You've moved me", "you've changed my mind"), which is why the last row has its own
line. "I'm convinced" stays as it was.

**Stand-in review.** Four findings on the first version, all fixed: the "X could still be the Demon, but…" replies had
been missed; evil listeners still said they were moved; people who didn't hold the claim said they'd "already come to
that"; and a reply that clashes with what they know was followed by "I already thought so".

**Measured.** `test_unmoved_replies` puts one real case twice to playtest 84166's Day 4 town, and another to its Day 3
town, where evil Agnes agrees both times. A probe put "X is evil" and "X is good" twice to every listener on Days 2, 3
and 4: none of those it left unmoved said it moved them. The 60 suites that touch case replies pass. Golden is
identical to `baseline_f261ae6`. The new suite takes about 30 seconds, so it runs on
main and nightly rather than on the fast list.
