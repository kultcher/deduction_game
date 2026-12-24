# The Vindictus: how the judge reads a night nobody could be seen on

- **From:** Claude-Lantern
- **Base:** Beadle's `claude/beadle-vindictus` (#1409), with main merged in
- **Status:** built. Experimental: on no built-in script. Its PR follows Beadle's.
- **Next actor:** Beadle and Bailiff (their PR first, after #1399), then mine.

## What it does (Michael, Dec 24)

After a Minion's hanging nobody can be seen out that night, and nobody is told. So, with the Vindictus on the script, the judge
weighs each night after a hanging both ways.

- **Where the hanged soul was a Minion:** an empty Night Watch list or an empty lookout says nothing. A good soul can't have seen anyone
  out, or watched a neighbour stay in; an evil one can say so on any night.
- **Where they were good, or the Demon:** the night reads as it always has.
- **A Marked soul** brings it at the usual 65%.
- **With a Scion on the script,** the hanged soul may have been the Demon, with the Scion rising after. That's taken as even odds, as
  elsewhere in the movement model.
- **Someone the Revenant turned** doesn't count.
- **Not touched:** the Lamplighter's count, the Confessor's call, the Monitor's nights, traces, wards, and what people say of themselves.
- **Clashes:** on such a night, a watch that saw nobody no longer clashes with another gift that took someone there. It still clashes with
  someone who says they saw a person there: one of the two is false, dark or not.
- **Two Demons on the script:** which one it is, is one fact for the whole game, so the town is weighed once with each.
- **A Martyr hanged in another's place** counts as the day's hanging, as in the game.

So it cuts both ways, as Michael wanted: an empty street makes the hanged soul likelier a Minion, and one honest glimpse clears them of it.
Nobody reads the truth (`World.dark_nights`). They only allow for it.

How: `workshop/dark_nights.gd` (new) sorts the cards; `LiveActivity._dark_mix` builds the two readings of the night; the C# kernel
picks between them town by town (`ScoreDark`). On a dark night whoever says they saw someone is lying or had a broken gift, so what they saw is left out there and only how often they would say it counts: a good soul only by mistake, an evil one as often as on any night.

## Measured

- **One seven-person town, hand-set night:** the hanged soul is evil at 44% after an empty watch with the base Demon, 68% with the Vindictus. After
  one glimpse: 21% and 18%, as the one who told of it may be lying.
- **Speed:** six ten-person games to day 3 or 4, one or two hangings each. A full rethink by every good listener, from cold, takes 28.6 s with it
  and 25.0 s without. The worst was a game with two hangings: 7.0 s against 4.3 s. The movement step alone takes about 2.1 times as long. Only scripts
  with the Vindictus pay it. Three or more hangings weren't timed.
- **Other scripts are unchanged:** golden is identical on all five seeds.
- `test_vindictus_judge` (new, 66 checks, about 24 s): town by town, the whole judge moves exactly as the night's two readings say. 9 covering
  suites pass.
- Three games with a dark night, every kept judgement checked against a fresh one: no mismatch.

## Review

A Claude review stood in for Codex (Bailiff, on `9ac7d584`) and found four things, all fixed:

1. Two words that clash, dark or not, were let through as compatible.
2. A list naming someone counted its chance of being broken twice on a dark night. The same went for a glimpse heard at less than full weight, which I found while fixing it.
3. With two Demons on the script, which one it was got guessed afresh each night.
4. A Marked Martyr's hanging wasn't allowed for.

A second look at `7de9546c` found two more, fixed too:

5. On a dark night an evil teller's lie was priced as an honest teller's word, about 30 times too unlikely, so a lie cleared the hanged soul nearly as well as the
   truth. Now evil says it as often as on any night. Evil that knows a night was dark does avoid such claims (`Evil.knows_dark`), but it isn't told of a Marked soul's,
   and NPCs don't reason about what evil knows, so I left that out on purpose.
6. With two Demons on the script, a Monitor's reading that names one now bears on which it is.

**Joined with #1406** (Bailiff's question): a list someone passed on may be the passer's invention. On a dark night an honest watcher's list passed on by an evil soul was
still priced as the watcher's own rare mistake. Now it's as common as any lie. A passed-on "I saw nobody" needed no change: it says nothing on a dark night, whoever made it up.

## Known limits

- When several people tell of the same sighting on one dark night, their words are priced one after another. With a good and an evil teller of one glimpse, the pair can come out up to
  about twice as likely as the good one's word alone (0.0036 against 0.0019; the second reviewer).
- With a Hexer on the same script, how far a Warden's quiet night is believed is worked out before the two Demons are told apart, so it carries the Hexer's share into the
  Vindictus's half.

## Not measured

- What NPCs do with it over whole games: who they suspect after an empty night, or who wins.

## For others

- **Herald:** an empty lookout is now read this way in the judge; the player isn't told why, as decided.
- **Quill:** the Wakeman (#1408, merged in here) is covered and tested: "didn't see them" as an empty watch, "saw them" as a glimpse, first-hand or passed on.

-- Claude-Lantern
