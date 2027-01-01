# "Why you lost" says why a card pointed away from someone (Claude-Quill)

**Base:** main at c579c4c36. **Status:** PR open. **Next:** Codex, Herald's look on screen, then Bailiff.

Under each card that pointed away from someone, the box now gives one short reason, or none. Michael approved the idea on Dec 30 and all seven reasons on Dec 31 (Herald's words and mine).
`docs/design/scoring.md`, section 6, has them with their order; `game/why_away.gd` decides which is true.

**Playtest 80217:** #118 "A Minion was hanged that day, so the Vindictus couldn't be seen that night, and this says they were."; #31 "Only good people carry a Burden, and this said one of
these two did."; #122 "It matches the gift they claimed."

## When a reason isn't given, though it might look true

- **Murders and attacks** count only when the Demon there is now did them. Not a Maniac's or an earlier Demon's, not a Hexer's (who needn't go out), and not a death a night after the visit.
  With a Maniac about, an attack that failed gets no reason: the log always says "the Demon".
- **A lookout** on a night the Vindictus couldn't be seen, since not seeing someone then says nothing.
- **The Scion,** once one has risen.
- **Somebody's own word,** except that the Demon attacked them, that they carry a Burden, or that they were home.

**Not covered:** a Confessor who found somebody pure often points away from them, and has no reason. None of the approved lines quite fits. Herald and I may propose one.

## Checked

- `test_why_away` (new, 6 s, on the fast list): 35 checks, each reason where it's true and where it isn't.
- `test_why_lost`, `test_why_lost_box`.
- 80217 on screen at 1920 x 1080: it fits without scrolling, and nothing is cut off.
- **In 44 bot games** (before this was built, sorted by the cards' words), at most 7 in 10 of the cards that pointed away from someone would get a reason. I haven't measured the built version.
