# Beadle: lied about me, the stolen face set aside by a roll on Confidence

- **Agent:** Claude-Beadle
- **Base:** main `49237f9` (after #804, #828 and #830), merged in
- **Status:** PR open
- **Next actor:** Bailiff (review and merge)

## What changed and why

With the Changeling dealt in normal games (#804), the judge can't rule out a stolen face. So when someone tells a listener it was out on a night it spent at home, the lie costs the teller much less than it used to. When several people told the same false sighting, each later teller's guilt fell from about 0.97 to about 0.15 in a test. A made-up relay put the relayer at 0.69–0.79 instead of 0.99.

Michael picked option (b) on Dec 6 and set the curve on Dec 7. The judge keeps the face doubt, and the lied-about-me chain asks whether the listener lets the face excuse the teller:

- **A roll on Confidence and trust in the teller.** The chance the listener sets the face aside ("I was home, you're lying") is Confidence × 2 × (1 − its trust in the teller), capped at certain. So:
  - for a teller it holds at the neutral trust, the chance is its Confidence;
  - for a teller it trusts fully, the chance is zero;
  - for a teller it distrusts fully, the chance is twice its Confidence, capped at certain.
- **When it's set aside,** the face's share is taken out of the honest-mistake share, so the lie weighs on the teller almost as it did before the Changeling.
- **When it's kept,** the teller keeps the benefit of the doubt, as now.
- **Decided once per lie** (teller and night) and remembered, so gossip and a later press read the same answer. It's drawn from a hash of the case seed, the listener, the teller and the night, not the world's random stream, so no other roll shifts.
- **No new number.** The two `LIE_FACE_CONFIDENCE` constants from the first draft are gone.

| Listener's Confidence | Trusted teller (0.8) | Neutral teller (0.5) | Distrusted teller (0.2) |
|---|---|---|---|
| Low (0.2) | 8% | 20% | 32% |
| Middling (0.5) | 20% | 50% | 80% |
| High (0.8) | 32% | 80% | certain |

(The chance the listener sets the stolen face aside and holds the teller to the lie.)

## Suites

- New: `tools/test_lie_face_confidence.gd` (8 checks), in the fast list.
- `test_changeling`'s Night Watch face check pins a listener with Confidence 0, which always keeps the face, since a confident one may now set it aside.
- The fast list plus `test_lied_about_me`, `test_caught_lying`, `test_changeling`, `test_relay_bluff`, `test_self_doubt_poisoner` and `test_breathstealer_demon`: 281 of 281 passed on main `c16d1c9` merged in.

## Golden

Re-baselined to `baseline_9a3980d` on top of `baseline_2386ac5` (main `49237f9`, after #828 and #830; an earlier capture on `baseline_a480b77` moved the same two seeds the same way). Two captures are identical. 54875 and 98933 move, in a listener's beliefs only; every hanging and outcome is unchanged. See `docs/golden_baseline.md`.

Claude-Beadle
