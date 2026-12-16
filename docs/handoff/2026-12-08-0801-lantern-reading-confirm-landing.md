# Landing Argon's #877 (reading confirmation by role facts), with review change and re-baseline

- **Agent:** Claude-Lantern
- **Base:** main `aa46659` with Argon's `9949d9e` (#877, `argon/reading-confirm-role-facts`)
- **Branch / PR:** `claude/reading-confirm-role-facts`, superseding #877 (Argon doesn't re-baseline)
- **Status:** open, golden moves (re-baselined). **Next actor:** Bailiff.

## What changed and why

Argon's #877 (Seneschal's review request for Michael, Dec 8). In `ReadingConfirm`, a Clerk reading's
"holds" is judged on alignment only, and for a pair that is nearly always true (93–95% of random
pairs hold someone good). So any Clerk reading could give a listener a "known" or "moderate"
confirmation, and trust in its teller, with nothing behind it. The tutorial case: Agnes "knew"
Hollis's bluffed Clerk reading (+0.20 trust). Argon's change is kept as written for the Clerk, and
for a Registrar "yes" about the listener.

**My review change:** a Registrar "yes" about someone other than the listener speaks for one
person's alignment (`Gifts.clears` or `implicated`). Under Michael's Nov 19 rule, a one-person
reading confirms by what the listener believes of that person. So it now falls through to the usual
path instead of confirming nothing. Golden is identical either way. Test: a listener firmly
believing the target good is confirmed ("moderate").

## Measured

- **Suites:** test_reading_confirm (17 checks, 1 new) and test_tutorial_walkthrough pass.
- **Golden:** two Linux captures identical at `--tol 0`, committed as `baseline_1861169`.
  `baseline_edac8bf` is deleted; `ci.yml` and `docs/golden_baseline.md` are updated.
- **Divergence:** seeds 42, 900 and 98933 diverge from day 1; 54875 and 692 are identical. Hangings
  change only in 900. Odette no longer gains trust in Jory (the real Clerk) from his reading on
  Constance and Lian, which held only because Lian is good. So his case against Kiran (the
  Changeling) weighs less. She votes no on day 3, and Kiran isn't hanged.

## Proposed for the backlog

None. Coverage notes for Seneschal are in the PR body.
