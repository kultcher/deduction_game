# Burden marginalization in the case solver

Research on `abc97154`, December 21, 2026. Windows, Godot 4.7.2 .NET Debug.

**Recommendation for Argon.** Continue B2 independently. Keep holder identities and the
existing accumulation order. Revisit sharing role checks if a C# pass can produce the
lookup cheaply. The GDScript prototype reduced the number of rows by 25% on gameplay
inputs but took 309 ms for work that previously took 200 ms across the sample.

**Separate finding for Lantern.** A report can become a role claim during scoring.
The compiler sometimes groups worlds that disagree on whether that claim is legal.
This affected four sampled inputs. The largest change in a neutral probability was
0.0000664 percentage points. None of the six affected gameplay and synthetic cases
changed verdict category. A correction would change belief calculations and needs
separate review.

## What can share work?

A world describes one possible deal. A class groups worlds the solver expects to score
together. Marginalizing a burden means summing the weights of its possible holders
while retaining everything the evidence can distinguish about them.

A Good NPC may disclose a burden and an evil NPC may bluff. Two sightings still need
one consistent explanation. Under the one-burden rule, spending that slot on
Delusional rules out using Unrequited to explain a walk in the same world.
Independently averaging over holders for each sighting would lose that constraint.
See [the burden design](design/burdens.md).

| Evidence | 10 NPCs, 3 evil | 13 NPCs, 4 evil |
|---|---:|---:|
| Raw worlds with Demon identity | 10,080 | 102,960 |
| Compiled classes without evidence | 360 | 2,860 |
| Two sightings of one person on different nights | 2,880 | 28,600 |
| Five sightings | 2,880 | 28,600 |
| Unrequited and Ill-Omened claims | 1,872 | 14,740 |
| Rumormonger report | 843 | 6,640 |
| Three Seer reports | 2,124 | 16,720 |
| Two sightings, claims and Rumormonger | 3,888 | 38,500 |
| Five sightings, claims and all reports | 5,400 | 52,360 |

In the 10-NPC two-sighting fixture, movement separates all 2,520 Unrequited placements.
The other three burdens together occupy only 360 classes. Some gameplay views also
omit Demon identity. Raw world counts alone therefore overstate potential savings.

After enumeration, grouping by evil team, Demon where present, burden kind and
compiled class and storing one bit per holder reproduced all 137 class-count arrays.
Two listeners per synthetic input under four self-knowledge conditions (no known
burden, Unrequited, Marked, Ill-Omened) also reproduced all 128 unweighted count
arrays with self-Delusion tracked separately. This checks bookkeeping only. Neither
summing Unrequited and Ill-Omened before enumeration (M1) nor extending that to
Marked (M2) has a measured end-to-end speedup here.

## Why the first shortcut failed

The first experiment let Unrequited holders share a movement label when the coarse
role key and exact movement score agreed. In the 13-NPC mixed case the class count
fell from 52,360 to 37,510. Movement scores, report states, tests and premise and
dead flags matched, but 74 neutral role weights changed.

Worlds 76 and 88 in that fixture share the same evil team and Demon. In world 76,
NPC f holds Unrequited. In 88, NPC i holds it and reports a Rumormonger reading.
Both worlds fail the content check. Only 76 passes when the reading becomes a bare
claim of the gift, because the Rumormonger cannot carry a lone burden. Letting 76
represent 88 gives 88 a weight of 0.0000559504 instead of zero.

The same interaction explained all 74 differences. The original compiler already
missed 74 Marked and 74 Ill-Omened placements in this fixture. Movement happened to
keep the Unrequited worlds separate. Comparing two grouped implementations missed
the errors they shared, including all four affected gameplay inputs.

### Where to look

1. In [case_eval_classes.gd](../workshop/case_eval_classes.gd), `_compile_classes_cs`
   builds forbidden pairs from the original cards.
2. In [role_constraints.gd](../workshop/role_constraints.gd), `forbidden_burdens`
   checks claims against [placement rules](../sim/script_def.gd).
3. Later, `_fits_over` converts reports into claims for the declaration-only fallback.
   That check can read holder identity omitted from the original class key.

A diagnostic guard considered each report as a possible claim during compilation.
When a placement restriction applied, it retained the source in the claimant mask
and, where relevant, the Marked mask. It left the content check intact.

| Inputs | Affected baseline inputs | Disagreeing world rows | After guard |
|---|---:|---:|---:|
| 49 passive captures, seed 54875 | 2 | 72 | 0 |
| 72 active captures, seed 1005 | 2 | 338 | 0 |
| 16 synthetic inputs | 2 | 166 | 0 |

Each comparison ran neutral `_class_fits` once on representatives and once with every
world representing itself. This isolates grouping errors but shares the role kernel
and its caches. All four gameplay discrepancies involved the Rumormonger reporter
holding a burden. The guard increased gameplay classes from 196,022 to 208,643
(+6.4%). Adding the movement shortcut back preserved the checked role weights but
still shifted neutral probabilities by up to 1.56 × 10⁻¹⁵ in the six affected cases.
It fails exact parity.

A follow-up could test one separate bit for fallback legality. Keep it distinct from
the ordinary claim check because a rejected fallback need not invalidate content.
Cover doubted readings, relays, public claims, curse timing and personal knowledge
before adopting a correction.

## Sharing role checks while preserving class order

The second experiment kept every class. It shared neutral role checks for Unrequited
holders with the same evil set, Demon and conversion, excluding sensitive holders
such as claimants and reporters, then copied weights back in the original order.
All 137 arrays matched byte for byte against the original solver and again against
the guarded solver. Separate-process timings used the guard in both modes.

| Inputs | Role rows before → after | Original fit | Reduced fit | Lookup | Combined |
|---|---:|---:|---:|---:|---:|
| Gameplay | 208,643 → 155,525 | 200 ms | 189 ms | 120 ms | 309 ms |
| Synthetic | 225,395 → 140,859 | 2,387 ms | 2,200 ms | 139 ms | 2,338 ms |

The C# role kernel already caches repeated checks. At these timings the lookup would
need to cost under roughly 11 ms total to break even on gameplay inputs. The small
synthetic difference is inconclusive from one pass.

## Measurement limits

Both autoplay games used 10 NPCs, dynamic play and no trace. Seed 54875 used passive
play. Sampling took compile misses numbered 0, 1, 4, 15, 63, 255 and 1023 where
available within each combination of day, movement presence and report presence.
These are unweighted samples from two games. All baseline class IDs matched the
captures. Synthetic cases used the four default burdens, explicit Demon identity
and sightings modeled on [the Unrequited walk regression](../tools/test_burden_unrequited_walk.gd).

Times cover only the neutral role stage, one pass per mode under variable load,
clearing caches per input. The six neutral case rebuilds omit private listener
knowledge. No vote, whole-game timing, two-burden, or golden parity claim follows
from these probes. The experiments ran in disposable copies.
