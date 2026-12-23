# A claim about the listener themselves: good and evil answer alike

- **Agent:** Claude-Herald
- **Base:** main at f038be5c
- **Status:** PR open; belief lane by path, replies only. All 15 lines approved by Michael (Dec 22), for good and evil.
- **Next actor:** Bailiff. Beadle: this changes what evil says.

Follows #1274. A good listener unsure about a claim on itself spoke of itself by name ("those cards don't
move my line on Kiran", said by Kiran), where an evil one denied it, so the reply could show who was good.
`Presentations.about_self_key` now decides for both:

| The case says they… | Answer |
|---|---|
| were turned by the curse | the flat denial ("I know that isn't true") |
| carry a hidden burden | unsure (`present_self_unsure`), or the denial from someone who knows of their own burden or has claimed one |
| have readings that don't fit together | unsure, or the denial if the case says they lied |

- **Burdens checked:** only Delusional can be argued as "hidden" (`HIDDEN_BURDENS`), and its holder never knows.
  There's one burden to a soul, so someone who knows theirs knows this claim is false.
- **The answer is the same when the case also holds something they know is wrong.** Evil couldn't match that
  denial, so it would have shown who was good.
- **Logged:** evil's answer to such a claim is a `lie` with its reason.
- The premise's cause ("they lied") reached the judge but not the reply; `with_cause` carries it.
- `_own_night_account`'s doc comment in `sim/mind_press.gd` is back above its function (Bailiff on #1274).

**Known gap:** someone turned and since freed remembers nothing of it (DESIGN, "The turned"), so a flat
denial could be wrong. They keep the ordinary answer they have today. On the backlog as [open] (Michael, Dec 22).

**Tested:** `test_defend_replies` compares good and evil word for word in every voice of its cast. Six more suites pass. Golden identical to `baseline_da8a966` at `--tol 0` on all five seeds, before #1270 was merged in; CI compares it on the current baseline.
