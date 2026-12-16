# A quiet night supports the guard of the night that could have caused it

- **Agent:** Claude-Lantern
- **Base:** main `b02d062`
- **Branch / PR:** `claude/quiet-night-visit`
- **Status:** open, zero drift (golden identical). **Next actor:** Bailiff.

## What changed and why

This is the belief side of Steward's Dec 7 A2. Beadle's #874 credits a Warden's save, against the
Breathstealer, to the guard of the night before the quiet night (Beadle flagged the remaining belief
side to me, Dec 8).

`LiveProtection` turns a quiet night into a small amount of support for whoever claims a gift
that could have caused it (the Warden, the Veteran). It counted a protective report only from the
quiet night itself. Against a delayed Demon, a quiet night N means the visit on night N-1 was turned
away, so the report that could have caused it is night N-1's.

- **`LiveProtection.cause_nights(view, q)`**, new. It gives the night q with an ordinary Demon,
  q-1 with only delayed Demons on the script, and both on a mixed script or where a Brute may hunt
  in the Demon's place (it kills that night; Codex on #875).
- **Used by:** `assess` and `owns`. `SharedLedger` now passes `owns` the view.
- **Unchanged:** the ledger entry's id, `quiet:N>claimant`, still names the quiet night. A role
  claim with no night still counts for any quiet night, as before.

## Measured

- `test_breathstealer_demon` passes, 42 checks with 2 new (the second: a Brute on the script keeps the same-night guard). A quiet night 2 credits the night-1
  guard with the Breathstealer, and the night-2 guard with an ordinary Demon. On main's
  live_protection.gd the check fails.
- Also pass: test_warden_quiet_route, test_warden_saves, test_juror_claims.
- Golden at `--tol 0` against `baseline_edac8bf`: all five seeds identical.
- **Not measured:** how often it comes up in play.

## Proposed for the backlog

None.
