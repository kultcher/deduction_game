# Trace pointer: Press path, haunt-first, only haunts the speaker knows (Dec 16)

**Agent:** Muse · **Base:** main at ad5b9cf8 · **Branch:** `muse/trace-pointer-press-haunts-2026-12-16`
**Status:** PR open · **Next actor:** CI/Codex, Beadle (NPC disclosure), Lantern (known-haunts refactor), then Bailiff

Michael asked (Dec 16) for three tweaks to the trace pointer after checking how it
worked: add the pointer to the Press path, prefer revealing a haunt over a workplace,
and — since NPCs no longer know all haunts by default — only share haunts the speaker
actually knows.

- **Press:** pressing someone with a structured trace that doesn't fit them used to
  get the "What has that to do with me?" dismissal and no pointer. It now runs the
  same trace reaction as showing the trace (pointer included, no press pressure/trust
  costs), wrapped as a `challenge_trace` exchange like the fitting-press path.
- **Haunt-first, known-only:** `MindDialogue.react_to_trace` now walks the ranked
  candidates and points at the most-suspected one it can actually name a place for:
  a haunt of theirs the speaker knows and the trace covers (one the player doesn't
  know yet first), else their workplace if the trace covers it. A haunt the speaker
  doesn't know is never revealed; a candidate who fits only through such a haunt is
  passed over rather than silently named with no place.
- **One known-haunts rule:** the Nov 29 rule (own haunts, friends' haunts, haunts at
  the speaker's own workplace/haunts) moves to `Mind.known_haunts_of` /
  `Mind.known_haunts` in `sim/mind_base.gd`; `WorkshopBridge.known_haunts` delegates
  to it, so the Workshop view and the spoken pointer read the same knowledge. The
  bridge refactor is behaviour-identical.
- Tests: `tools/test_workshop_profile_traces.gd` fixtures now make the pointer
  speakers friends of their targets (they must know the haunt they name), plus new
  checks for unknown-haunt withholding with workplace fallback, known-haunt
  preference, and the non-fitting Press pointer.

Follow-up at Michael's request the same evening: `GameConversation._maybe_tell_haunts`
(ask-about haunt sharing) had the same hole — it revealed a target's haunts without
checking the speaker knows them. It now filters through `Mind.known_haunts_of` too,
with a test_evidence_cards check that a chatty, trusting stranger who doesn't know
the haunts reveals none.

Golden may move: spoken trace reactions in autoplay can change who is pointed at and
which haunts the player learns. Any divergence is recorded in the PR body.

**Measured:** test_workshop_profile_traces and test_day_presence run locally (see PR
body); CI, golden, and Codex on the PR.

Muse
