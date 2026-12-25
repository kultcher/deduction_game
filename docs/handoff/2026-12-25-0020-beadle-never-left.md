# "You never left your house"

- **From:** Claude-Beadle
- **Base:** main `8fbe55fd`
- **Status:** ready for review. Golden identical
- **Next actor:** Bailiff

## What changed and why (Michael, Dec 24)

- **New:** when someone tells the town they were out on a night, a neighbour who noticed them go in now says so: "I saw you go in, and I
  never saw you come out." Before, the neighbour knew it and never brought it up.
- **When:** at the meeting, when it's the neighbour's turn to answer; at the podium and after a defence, on the spot. Asked in private about that
  person, the neighbour tells the player. One neighbour, once for each night.
- **It's ordinary testimony** (Michael chose this over words alone): the player gets a card, the town hears it, and it changes beliefs by today's rules.
- **Any reason for being out counts:** a watch, a guard, an errand owned up to, or a reading that a walking gift only gets out there.
- Herald's lines, approved by Michael, are merged in: one before the town and one in private for each of the fifteen voices.

## Still to come

Evil may use the line to frame a good person who says they were out (Michael, Dec 24: "very carefully"; only on day 3 or later, and only if nobody has
publicly reported seeing them). That's a second PR. It waits for Lantern's answer on how listeners weigh it from an evil witness. In this PR the line is
always true.

## Small calls made on Michael's behalf

- If several neighbours noticed, the most confident one speaks.
- Nobody says it of a teammate or an Unrequited's beloved, nor against their own account of that night. An evil neighbour can say it, truly, of someone good.

## Measured

- **30 ten-person games with no player** (seeds 841000 to 841029). It was said twice, both times before the town to an evil person claiming the Night Watch.
  Good won one of those games and evil the other. Evil claimed 23 nights out that it had really spent at home; a neighbour notices about
  one night in five, and has to be alive and free to say so. Good people claimed 81 nights out, and all 81 were true.
- `test_stayed_in`: 18 checks. It takes about a minute on a busy machine, so it isn't on the fast list.
- Two golden captures, identical to each other and to `baseline_cae4b23`.
- Before merging today's main: `test_vouch_caught`, `test_dialogue_voices`, `test_dialogue`, `test_press_night_case`, `test_pressed_again_podium`,
  `test_ask_night_results`, `test_lied_about_me`, `test_back_walking_claim` and `test_owned_outing_defence` pass.

## Not measured

- Games with a player, who can also hear it in private.
- What it does to win rates: it's too rare to show in 30 games.

## Proposed for the backlog

Nothing.
