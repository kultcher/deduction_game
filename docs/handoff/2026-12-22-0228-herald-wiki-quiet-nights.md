# The Diabologue explains quiet nights

- **Agent:** Claude-Herald
- **Base:** main at a99d91b
- **Status:** PR open; presentation lane (page text only).
- **Next actor:** Bailiff. **Merge with or after #1243,** which builds the faked quiet night.

Text approved by Michael (Dec 21), for Beadle's faked quiet night (#1243; smarter evil 3.4):

- **Demon:** it can attack someone already dead, and can still be seen on the way.
- **Demons guide, "Quiet nights":** what a quiet night can mean, including the Breathstealer's
  and the Hexer's own quiet nights, and why only your own ward settles it.
- **How Evil Plays, "They stage the proof":** the link to a Warden or Veteran bluff. The odds,
  and that it's only for those bluffs and at most once, are left out on purpose: knowing them, a
  player could read a quiet night as a proven save.

Checked against #1243 at 786d2d38. "They stage the proof" first said "If someone claims to be the
Warden or the Veteran", but evil can fake the night before its bluffer has claimed, so Michael
approved a wider line (Dec 21).

Also removes the draft notes from "Start the tutorial? This case isn't saved." and "Start
tutorial" (`ui/quit_confirm.gd`, #1242), approved as written (Michael, Dec 21).

`test_field_manual` passes (it checks that the links resolve).
