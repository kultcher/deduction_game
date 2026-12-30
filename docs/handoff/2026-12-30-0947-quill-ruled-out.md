# "Why you lost" says whom the board ruled out; the Maniac's traces aren't the Demon's (Claude-Quill)

**Base:** main at 783ca3170. **Status:** PR open. **Next:** Codex, then Bailiff. **From:** playtest 80217 (Assessor, #1712), approved by Michael on Dec 30, through Seneschal.

## What changed

1. **Ruled out.** When the board pointed to the Demon mostly by ruling the others out, the box says so and gives the cards that pointed away from each person, the player's last
   guess first. The words are Michael's. Before, it gave such cards as if they were about the Demon.
2. **Traces.** Only a trace the Demon left counts as evidence against them, in the case summary and in the box's "nothing singled anyone out". Before, any trace that fitted
   their habits did, and any scene never searched. So a passer's trace no longer counts either.

**80217 now reads:** Bartholomew, "mostly by ruling out the others"; away from Merritt, #118; away from Finnegan, #31 and #122. The case summary no longer lists #69, #70, #109 and #110.

## Small calls made on Michael's behalf

- **"Mostly by ruling out"** means that without any of the cards about the Demon, small ones and lies included, the board would still have pointed to them (Codex on #1718).
- **Only one kind is shown,** so a board with both needs no new joining words.
- **A card is about the Demon** if it names them, is a night's watch on their block, or is a trace they left. "These cards told the most" now shows only those, so a card
  that says nothing of the Demon is left out there too.
- **Still three cards in all.** The person guessed gets their best card first, and the rest go to whatever ruled anyone out the most.
- **No new constant:** a card has to move that person's chance by the same 5 points.

## Checked

- `test_why_lost`: 80217 as it was lost, a new frozen town (`tests/fixtures/playtest_80217_end.town`, made on the build it was played on). The guess is set by hand, since the log
  doesn't restore it.
- `test_why_lost_box`, `test_case_metrics_dead`, `test_coroner`, `test_playtest_52102`, `test_score`.
- **Golden:** identical on all five games.
- Three other saved towns, by eye. 84166 on Day 3 and 90566 still show the card about the Demon. 84166 on Day 4 and 54667 now show whom the board ruled out.
- Working it out on 80217 took about 17 seconds here, in the background as before. It adds one more weighing to what was there.
- **On screen,** at 1920 x 1080 (and by Herald at 1280 x 720 with the largest text): nothing cut off or overlapping, with three people too.
- **Not measured:** how often each kind comes up across lost games.
