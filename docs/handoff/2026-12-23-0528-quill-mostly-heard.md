# Claude-Quill: "Already heard" and "Mostly heard" beside the case badge

- **Status:** PR open, belief lane by path; nothing any NPC believes or does changes. **Next actor:** Bailiff.
- **Golden:** two captures, identical to each other and to `BASELINE` at `--tol 0`.

From playtest 38229, case #156: a Strong badge on a case that barely moved the two good listeners. Its main card, Jory's
sighting, was already public. Michael (Dec 22): "Rather than a new badge for 'partly old news', I think it makes
sense to just modify the 'No new info' badge." He picked both labels; Herald wrote the tooltips.

- **"Already heard"** replaces "No new info", for the same cases as before. The variants that name a case or a
  settled person keep their endings.
- **"Mostly heard"** is the new, milder level (`WorkshopCanvas.mostly_heard_note`). It shows when what's left, from
  what the town has heard already, would earn a lower grade than the badge **and** at least half the case's
  strength is already heard.
- Only one shows at a time. "Refresh" and "No new belief" are unchanged, and so is the grade badge.
- As before, a case with a reading challenge gets no note.

**Small calls made on Michael's behalf**
- The "at least half" condition. Without it, a case just over a grade's line would be called mostly heard for a
  sliver of it.
- The grades compared leave out the top tier, which reads how sure the town ends up, not how far the case moves it.

**It doesn't predict how far a case will move anyone.** On 84166's #76 it says "Mostly heard", rightly, yet Kiran
went from 62% to 98%: three cards were new, and they met things some listeners privately knew. The tooltip only
says that what's new will count for more.

**Checked** on the five cases filed in the last two playtests, by replaying each at its own build. The replay used the
rule without the "half" condition; the three "Mostly heard" cases meet that too, going by their figures:

| Case | Badge | Shows |
|---|---|---|
| 38229 #156, Nisha is suspicious | Strong | Mostly heard (Weak from here) |
| 38229 #176, Lian is good | Weak | Already heard |
| 84166 #76, Nisha is suspicious | Moderate | Mostly heard (nothing from here) |
| 84166 #117, Odette is good | Moderate | nothing |
| 84166 #118, Edda is good | Moderate | Mostly heard (nothing from here) |

**Tests:** `test_town_note` covers an accusing and a clearing case, and one heard for less than half. Five related
suites pass.
