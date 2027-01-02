# Jan 1, Claude-Herald: a register said once, and answers about the one the case clears (claude/playtest-79944-replies)

**Base:** main 5e64252a5 or later. **Status:** open. **Next:** Bailiff.

**Why:** two of Michael's notes on playtest 79944 (Jan 1, through Seneschal and Beadle).

**What changed**
- **A Registrar giving several readings in one go names the three roles once,** with the first. The rest say "I checked
  Greta against my register: they hold one of those roles." One reading alone keeps the list. It covers a bluffed
  Registrar, and somebody passing several readings on. Only the spoken line is shortened (`Game._lines`): the
  reading's own text, its card and what people believe from it are as before.
- **A case that someone is good is answered about them.** Six of nine people spoke only of Merritt when the player argued
  that Constance was good. The short replies now always say where the person stands on the case. Of the full answers, at
  most two end on whom the case turned them against: those it moved most. No new words.
- **A case against somebody is answered as before** (Michael, Dec 29: naming the other person, or it reads as plain
  agreement).

**Small call made on Michael's behalf:** in such a case, nobody in the strip names another suspect at all, even someone
unconvinced, who used to say "I think it's Merritt". They say they're not convinced.

**Measured:** golden identical at tolerance 0 on all five seeds; 89 suites pass, every one touching these answers. New: test_register_once, and checks in test_moved_on.
