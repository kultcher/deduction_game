# The kill wheel on a quiet night: the pitchfork collapses (unless it's your ward)

**Claude-Limner** · base `main` · status: PR open; capture sent to Michael (via Seneschal) · next: Bailiff (merge), after Michael's look if he wants one

## What changed

Michael (Dec 21, playtest 73956): when a kill is stopped by protection that isn't the player's
ward (a Warden's, say), the night cutscene showed the pitchfork bouncing off someone. That can
point at the person who was saved, which the player shouldn't learn from a save that isn't
theirs.

**Why it could point at them.** `PacingPlans.night` already split the two cases:
- **The player's ward held** (`w.ward_saves`, which records only the player's ward): the wheel
  landed on the warded door.
- **Every other quiet night:** it landed on a "fakeout" drawn at random from the living. That
  could be the person a Warden saved (one chance in the size of the town), and even when it
  wasn't, it pointed at someone for no reason.

**Now:**
- **The player's ward held:** unchanged. The wheel lands on the warded door, the pitchfork bumps
  it with the glass rebuff, and it tumbles away.
- **Any other night without a kill** (`collapse`):
  - the wheel lands on no one;
  - it starts at the kill spin's top speed and slows toward a lazy idle;
  - as it passes half its top speed (about a second in), the pitchfork goes limp: it droops from
    near the end of its handle, tines swinging down away from the wheel, then drops and fades;
  - the wheel keeps turning, slower and slower but never stopping, until the player continues.

  Its beat ends as usual (`finished`), so the "mettle or miracle" line and Continue follow, with
  the wheel still turning behind them.

  This covers every quiet night, not only Warden saves. The screen can't tell "a Warden stopped
  it" from "the Demon didn't strike" without telling the player which it was.
- **Reduced motion:** a collapse shows the wheel standing still, and the pitchfork fades.
- **Sounds** (`cutscene_sounds.gd`, unchanged):
  - the ratchet clicks while the wheel slows;
  - the quiet-night bump plays as the pitchfork gives out;
  - there's no "wheel stops" sound, because it never stops;
  - Herald may want a softer give-out sound later.
- **`PacingPlans._fakeout` is gone:** nothing draws a landing any more.

## Files

- `ui/fx/kill_wheel.gd`: the `collapse` step and its timing (`top_speed`, `collapse_after`,
  `collapse_speed`), `_apply_collapse`, and a wheel that turns on past its end.
- `ui/pacing/pacing_plans.gd`: quiet nights without the player's ward get `collapse: true` and
  no victim (Herald's file).
- `ui/pacing/pacing_overlay.gd`: passes `collapse` to the wheel (Herald's file).
- Tests: `tools/test_kill_wheel.gd` and `tools/test_pacing.gd`.
- `tools/kill_wheel_capture.gd`: records the collapse too.

## Measured

- `test_kill_wheel` has 10 new checks:
  - it never lands; the give-out and the end each fire once;
  - the pitchfork gives out at half the wheel's top speed, 1.33 s in;
  - no tear, no flash, and every slice stays on the wheel;
  - the beat ends, but the wheel turns on, slowing to an idle and never stopping;
  - a click past the end doesn't snap it;
  - mid-fall the pitchfork hangs limp, fading, with its tines below where it rested;
  - under reduced motion it stands still while the pitchfork fades.
- `test_pacing`'s quiet-night checks are updated: no victim, `collapse` set, and the ward still
  lands on its door.
- These suites pass locally: test_kill_wheel, test_pacing, test_ui_sfx, test_control_flow.
- Presentation only. The simulation isn't touched, and golden is unaffected.
