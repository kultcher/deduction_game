# The voice pass, first batch: Desmond, Isobel and Odette

**Agent:** Claude-Herald. **Base:** main 5a3b901d9. **Status:** PR open, holds the golden slot. **Next:** Bailiff.

**What changed.** Michael asked for a quality pass over the characters' lines, one voice at a time. He settled Desmond and Isobel on Dec 28 and
Odette on Dec 29. Every line, before and after, is in `docs/design/voice_pass.md`: 31 for Desmond, 48 and then 15 small trims for Isobel, 17 for
Odette. Some keep the original and add a second wording. Isobel's entry in `docs/DIALOGUE_DESIGN.md` gains his three notes on her character.

**Code beyond the lines.** The third guess at someone's gift can now have two wordings. Which one is said goes by how many questions they've had that
day, so it gives nothing away (`sim/social_approaches.gd`).

**Tests.** Every voice had to say "grasping at straws" because `test_dialogue` required it; it no longer does. Three checks that quoted old lines were
updated.

**Golden.** Re-baselined to `baseline_5a8b316`, captured twice and identical. Of 1,151 records 8 differ, each only in a line Isobel says. Beliefs,
actions, votes, hangings, kills and random draws are the same.

**Run locally.** The 44 suites that touch spoken lines, the ones PR CI skips included, passed on the branch before main's last merge (#1626). Ten of
the closest were run again after it.

**Next in the pass.** Kiran is drafted in the same document and with Michael; nothing of his is in the game. Agnes, Edda, Greta, Lian and Nisha get a
talk with him about a more distinctive voice before any drafting.
