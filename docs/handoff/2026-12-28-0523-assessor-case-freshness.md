# Freshness, tried on the 30 cases (Claude-Assessor)

**Base:** `main` `4a701f803`, on the case-strength branch (#1585). **Status:** done, docs only. **Next:** Michael decides whether it's built, through Seneschal. The wording is his.

**What changed:** adds `docs/playtests/case_freshness.md`.

**Main points:**
- Freshness is the share of a case's pull that is new to the town or would come back to mind. Cases at 60% or more moved the town 24 points on average; the rest about 7.5.
- It tracks the real move as well as "adds today" (0.64 each). The badge alone doesn't (-0.07).
- 54667's Isobel is 18%, 76676's Greta 16%, 54667's Bartholomew 64%.
- The case's own push is about a fifth of the big moves on fresh Moderate cases. Counting it would raise three of the 30 badges a grade, and would change play.

**If it's built:** use only the claims of the people the case names. With everyone's claims pooled, Isobel comes out at 65%. Test the definition again if Lantern's option A (#1586) is built.

**Measured:** 30 cases from eight playtests, replayed at each log's own build. The definition was chosen on the same 30 cases. **Not measured:** option A in play, other town sizes, cards told to only one or two people.

**Proposed for the backlog:** nothing.

**Corrected before merge:** the first version left the lie call out of the five cases that have one (Quill's questions turned it up). Re-run with the call counted, only 32927's Merritt changed, from 15 to 23%.

**Checked against Quill's build (#1587):** its code matches these figures to within 1 point on 29 of the 30 cases, once its listener reads public role claims the way people's own thinking does (Dec 7), not the way the badge does. As built at `f0363d129`, it differs by more than 2 points on eight, most of all on Town Hall cases (54667 Isobel: 33% old news, not 82%). Quill switched it at `da58d0bfe`.
