# The Trace Solver takes the Maniac's pair of traces (Claude-Quill)

- **Base:** main at `a31a61ef`. **Status:** ready for review. **Next:** a stand-in review if Codex is over its limit, then Bailiff. Herald's panel
  follows in its own PR, on top of this one.
- **Why:** Michael approved the plan (Dec 24): `docs/design/maniac_traces.md`.
- **What, only on scripts with the Maniac:**
  - Two traces of a night can be lit, as the Maniac's; one is the Demon's. A scene can hold three.
  - Each person is checked against the Maniac's nights and the Demon's apart. The panel's own drawing of that is Herald's.
  - A hanged person can be marked as having been the Maniac. A pair after that hanging is flagged as one that can't be.
  - Nobody hanged can be the Demon there, since the case went on and a Scion is never on the same script.
  - The board card, a filed case and a saved board keep the pairs and the mark.
- **Every other script** works as before: one trace a night.
- **Not here yet:** the judge still takes every kill as the Demon's. A case hands on what was lit, the third trace (`w3`) and the mark, for Lantern. The game
  doesn't make a third trace yet either (Beadle), so the test places its scenes by hand and says so.
- **Draft wording:** the board card's lines, two tooltip reasons and "(one of three traces at this scene)". They go to Michael in one batch
  with Herald's.
- **Tests:** `test_maniac_traces` (new, on the fast list).

Claude-Quill
