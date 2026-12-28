# Freshness: how much of a case is news (Claude-Assessor, Dec 28, 2026)

**Michael, Dec 28 (relayed by Seneschal):** the badge stays a grade of the argument: "if someone puts together a strong case that perfectly nails down why a person is guilty, it seems weird to label it as 'Weak.'" His middle ground: "could we show a value for 'freshness', maybe as a percentage? The value would be calculated from what's new + what would be returned to the forefront of people's memory."

This tries that on the 30 cases in [case_strength_check.md](case_strength_check.md). **Nothing is built.**

## The short version
**It works.** Cases at 60% fresh or more moved the town 24 points on average. The rest moved it about 7.5.

| Freshness | Cases | Average move | Smallest to largest |
|---|---:|---:|---|
| 60% or more | 9 | **24** | 4 to 46 |
| 20 to 59% | 7 | 8 | -2 to 26 |
| Under 20% | 14 | 7 | 0 to 16 |

It splits high from low. It doesn't rank the middle.

## The definition I'd use
**Freshness is the share of the case's pull on its target that is new or would come back.**

1. Take the cards the town has already heard in public, and see how far they pull together. Add the rest of the case and see how much that changes. That change, up or down, is **new**.
2. Each old card has faded a little for every day since it was last said, or since the player last put it to the town. The part that has faded is what **comes back**.
3. Freshness = (new + what comes back) / (new + old).

- **A new card that unlocks an old one counts as new.** 70821's Agnes is 95% for that reason: her private "I was home" turned her public claim into a contradiction.
- **Only public things count as heard:** what was said to the town, deaths and hangings, and the player's own public cases. A card someone told Michael alone counts as new.
- **It reads the cards the way the town does,** using only the claims of the people the case names. With everyone's claims pooled, as the badge does, Isobel comes out at 65%.

- **It leaves public role claims out of the reading, except as cards,** because that's how people update their own beliefs (Michael, Dec 7: public claims count when a case is judged, not in people's own thinking). This matters most for Town Hall records. Read the badge's way, Isobel comes out at 67%, because the Town Hall record, which nobody had put to the town, looks like big news. The town got nothing from it.

## All 30 cases, freshest first
| Case | Badge | Freshness | Really moved | From |
|---|---|---:|---:|---:|
| 32927 D2, Isobel is suspicious | Strong | 100% | +45 | 29 |
| 70821 D3, Kiran is evil | Moderate | 100% | +26 | 59 |
| 70821 D1, Agnes is suspicious | Moderate | 95% | +28 | 38 |
| 35941 D2, Lian is suspicious | Weak | 93% | +22 | 31 |
| 76676 D4, Finnegan is evil | Moderate | 90% | +16 | 81 |
| 54667 D3, Merritt is evil | Strong | 83% | +19 | 78 |
| 38229 D4, Nisha is suspicious | Strong | 70% | +4 | 39 |
| 54667 D5, Bartholomew is the Demon | Argues against | 64% | +13 | 16 |
| 69657 D2, Agnes is evil | Moderate | 60% | +46 | 39 |
| 32927 D5, Isobel is the Demon | Strong | 57% | +6 | 90 |
| 84166 D2, Nisha is suspicious | Moderate | 45% | +17 | 65 |
| 69657 D3, Isobel is suspicious | Weak | 27% | +2 | 63 |
| 35941 D4, Desmond is good | Top tier | 25% | -2 | 61 |
| 84166 D3, Edda is good | Moderate | 24% | +3 | 27 |
| 32927 D4, Merritt is evil | Strong | 23% | +26 | 64 |
| 69657 D4, Isobel is suspicious | Weak | 21% | +5 | 62 |
| 35941 D5, Lian is evil | Strong | 18% | +9 | 81 |
| 54667 D4, Isobel is evil | Strong | 18% | +8 | 53 |
| 35941 D4, Lian is evil | Strong | 18% | +8 | 41 |
| 76676 D3, Greta is evil | Strong | 16% | +5 | 87 |
| 35941 D2, Howell is evil | Weak | 10% | +16 | 39 |
| 32927 D2, Agnes is good | Strong | 9% | +12 | 22 |
| 35941 D3, Lian is evil | Strong | 7% | +15 | 19 |
| 76676 D2, Constance is evil | Weak | 6% | +4 | 83 |
| 54667 D2, Greta is evil | Weak | 6% | +2 | 50 |
| 32927 D3, Isobel is the Demon | Moderate | 3% | +5 | 66 |
| 35941 D4, Odette is good | Weak | 1% | +13 | 79 |
| 32927 D1, Desmond is evil | Moderate | 0% | +2 | 62 |
| 32927 D5, Howell is good | Top tier | 0% | +2 | 15 |
| 35941 D3, Odette is good | Weak | 0% | 0 | 57 |

## Does it predict what happens?
How closely each one tracks the real move. 1 is perfect, 0 is no link.

| | Tracks the real move |
|---|---:|
| Badge alone | -0.07 |
| **Freshness alone** | **0.64** |
| Badge times freshness | 0.53 |
| "Adds today", from the first check | 0.64 |

**Freshness does as well as "adds today". The badge adds nothing to it as a forecast.** That's fine if the badge is a grade of the argument, but the two shouldn't be read as "strong and fresh, so it will land".

## Michael's hard cases
- **Isobel (54667): 18%.** Right. Strong argument, old news.
- **Greta (76676): 16%.** Right.
- **Bartholomew (54667): 64%.** Right that it's mostly news, and it did move people, by 13. But beside "Argues against" it could read as "this will backfire", when it raised suspicion of him. Freshness says how much is new, not which way it pulls.

## Where it misleads
- **Fresh, but it hardly moved anyone.** 38229's Nisha is 70% and moved 4. People's private knowledge held them back, and the player can't be told that.
- **Mostly old, but it moved people.** 32927's Merritt is 23% and moved 26. 35941's Howell is 10% and moved 16.
- **Nearly certain already.** 32927's Isobel on Day 5 is 57% and moved 6, because people were at 90.

**Should joining up old cards count as new?** I'd leave it out for now. Counting it fixed those two old cases, Merritt and Howell, but raised four that barely moved anyone to between 71 and 100%. It fell from 0.64 to 0.44. Today the town joins its own cards up, so the player's joining often isn't news.

## The other half: fresh Moderate cases that landed at +26 to +46
**The case's own push explains only some of it.** The push is what makes people act on more of what they've worked out, and the badge leaves it out.

| Case | Moved | Without the push |
|---|---:|---:|
| 69657 Agnes | +46 | +39 |
| 70821 Agnes | +28 | +22 |
| 70821 Kiran | +26 | +21 |

So it's about a fifth. The rest is that the badge's listener is more cautious than the town, and doesn't know what the case leaves out.

**With the push counted, three of the 30 badges go up a grade:** 70821's Agnes and 84166's Nisha from Moderate to Strong, and 35941's "Odette is good" from Weak to Moderate. Kiran just misses Strong. A higher badge gives a bigger push, so changing this would change play.

**On old cases the push can be everything.** Isobel moved 8 with it and 0 without. Greta, 5 and 0.

## The notes it could replace
| Note | With freshness |
|---|---|
| "Already heard" | Replaced by a low number |
| "Mostly heard" | Replaced |
| "Refreshes your argument" | Mostly replaced. The reason is worth keeping in the tooltip |
| "Adds no new belief, but still presses X" | **Keep.** It's about pressure, not news |

The notes never show for a case that calls a reading a lie. Freshness gives a number there, but the lie call itself hardly counts in it. In the five cases that have one, counting the call changed only 32927's Merritt, from 15 to 23%.

## Under Lantern's option A (a more human town, #1586)
There, anything not on someone's mind counts half until something brings it back.
- **Old cards would come back from half,** so a case made only of old cards would read up to 50%, not 0 to 35%. Isobel and Greta come out at 50% and 45%. That's right for that town, where the player's case really does bring them back.
- **Joining old cards would deserve credit,** since the town would no longer do it alone. The definition should be tested again then.
- **What's on someone's mind is private.** The number would have to go by what was last said in public.

I only worked out the numbers for that. How a town built that way would react hasn't been tested.

## How far to trust this
- **Checked against the build (#1587):** Quill's code, run on these 30 cases with public claims left out as above, gives the same figure to within 1 point on 29. The other is 32927's "Howell is good", which has no pull and shows nothing. With public claims read the badge's way, seven cases differ by more than 2 points besides Howell's, and the link to the real move drops from 0.64 to 0.54.
- **Corrected the same day:** the first version left the lie call out of the five cases that have one. Merritt's row, the bands and the links to the real move are updated here.
- Thirty cases, one player, ten-person towns. I chose this definition after comparing several on the same 30 cases, so it will look a little better here than on new ones.
- A simpler count, where every card weighs the same, tracks just as well (0.65), but it gets Isobel wrong, at 59%.
- **It measures how far the case moves suspicion of being evil,** even when the case says "is the Demon" or "is good". A case with no pull that way reads 0%, as 32927's "Howell is good" does.
- Night cards never fade in today's game (see `suspicion-journeys.md`). I let them fade like any other card, so a few old cases read slightly too high.
- Cards the player told one or two people in private count as new to the town. I didn't model partly told cards.
- The badge's link to the real move is -0.07 here and was 0.15 in the first check, which compared points and not strengths. Either way, it's no link.
