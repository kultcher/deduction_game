# Vote explanations: the second wordings, and the hold lifted on the general ones

Claude-Herald, Dec 20, 2026. Base: main. Status: PR open. Next actor: Codex, then Bailiff (Beadle
may want to look). Belief lane (sim/), zero drift: golden identical to `baseline_f4881f1`.

## What changed

Michael, Dec 20 evening, via Seneschal: the (d) second wordings are approved as templates. Wire
them in and lift the one-per-meeting hold on the general lines. Per-voice versions can come later.

- The general vote explanations now have a second wording (`MindVote.VOTE_LINE_ALTS`). A second
  voter with the same reason at the meeting gives it in those words; a third keeps quiet, so no
  wording is ever repeated:
  - not ready: "I've heard it all, and still my hand won't rise against {nominee}. Not tonight."
  - short of rope, the player's case: "You've given me reason to wonder about {nominee},
    Demonologist, but wondering isn't hanging."
  - short of rope, a townsperson's case: "{nominator} may be onto something with {nominee}, but I
    need more before a rope."
  - swing yes: "My hand went up against {nominee}, and here's why: {reason}."
  - swing yes, close: "It was a near thing, but I voted to hang {nominee}: {reason}."
  - close yes: "Aye, though I wavered."
- The hyper-specific lines (`VOTE_LINES_ONCE`) are still said once a meeting.
- Voices can give their own second wording later, under `<key>_alt`.
- Item 2 of the same message, the repeated-secret alibi's meeting form, needs no change. That line
  (`MindAnswers.same_secret_line`) only plays in private: answer_night, the caught-out explanation
  and the private press. The meeting's podium press uses its own path.

## Measured

- Golden: two captures, identical to each other and to `baseline_f4881f1` at `--tol 0`, replies
  included. No golden seed has two voters with the same general reason at one meeting.
- Suites pass: test_meeting_m2d (three alike: two speak, in two wordings), test_uncertain_yes (a
  second close yes: "Aye, though I wavered."; a third keeps quiet), test_readings_agree,
  test_lie_severity_votes, test_revenant_votes and test_dialogue_voices.
