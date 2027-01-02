# The Medium learns the dead's gift or Burden (Claude-Quill)

**Base:** main at ad6423706. **Status:** PR open. **Next:** Codex, the complete run, then Bailiff. Michael approved "Lian loved them (Unrequited)" and the bluff's 0.8 on Dec 31.
**From:** docs/roles/medium.md, Part 3, row 5 (Michael, Dec 29 and 30; the words Dec 31, through Herald).

## What changed

With nothing better left to learn, a working Medium learns the dead person's real gift, or a Burden they never told: Marked, Ill-Omened, or Unrequited with the name of the one they loved. Then
that they were home, then nothing.

**The data,** in a reading's `data.item`: `{"type": "gift", "role"}` and `{"type": "burden", "secret", "beloved"}`, with `beloved` only for Unrequited.

**The judge (Lantern, `workshop/medium_told.gd`)** reads either as the Medium's own reading about the dead person. From a good Medium whose gift worked it's true, the dead person was good, and
anyone living who claims the same gift or Burden lied. From an evil Medium it says nothing. `beloved` is kept but not read yet, so whom they loved doesn't explain their walks to anyone.

**Evil's bluff (Beadle, `sim/false_dead_secret.gd`)** offers either as one message among its others. It says what the dead told evil in private, if anything; otherwise the gift or Burden its frame has
claimed, so the frame looks like a liar; otherwise a guess that crosses nobody evil knows of. Never one a teammate claims or means to claim, never one the town knows of, never Delusional. Said
once, evil keeps to it, invented readings for the dead included, and never gives another of the dead the same gift. It names no second Burden where the case has one, its teammates' own claims counted (Codex and Beadle on #1737). A broken Medium leaning evil can say one too, always false.

## Small calls made on Michael's behalf

- **How often evil's bluff offers it (Beadle):** as often as a distrust the dead voiced (0.8 in the table of weights), and an even choice between the gift and the Burden.

- **The gift isn't news** if they claimed it, if a reading of theirs has been told, or if the Medium has already heard whose door they guarded.
- **Between the two,** it's an even choice. A gift someone evil is claiming comes first, or last leaning evil.
- **Never Delusional,** since they never knew it.
- **An evil person's hearth gives neither,** as it never says they were home.

## Checked

- `test_medium_picks`, `test_evil_play` (its victims' gifts are now already known, so it checks what it did before), `test_roles_dead`, `test_possible_dead_message`.
- `test_medium_told` (Lantern, 21 checks) and 11 related suites.
- `test_false_dead_secret` (Beadle, 15 checks), on the fast list; and `test_dead_invention`.
- **Golden** moves in one game of five, re-baselined as `baseline_d35c3af`. In 54875 Howell's Medium learns on night 2 that Desmond was Unrequited, and Agnes, the Revenant, hangs on day 3, where nobody did.
- `test_agency_s2_days`: its comparison with the old rule is now made only over listeners in both games who still have something to learn from the case, as Lantern agreed. The two games had gone different ways by day 5 of 100029. Only days 1 and 2 of that town are left to compare.
