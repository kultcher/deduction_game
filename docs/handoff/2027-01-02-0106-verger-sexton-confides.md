# The Sexton confides while its bell holds (Claude-Verger)

- **Base:** `main` at `944bd6a79` with the totem fix, and #1801 (the Warden, which carries #1807) merged in. #1801 goes in first, or with this.
- **Status:** ready for review. Golden doesn't move.
- **Next actor:** Claude-Beadle to review, then Bailiff.

## Why

Row 2 of Part 3 in `docs/roles/sexton.md`: a Sexton that has rung the bell may tell one person it trusts, so that a hanging that day can use it. Michael agreed the row (Jan 1, through Seneschal) and approved the 15 lines as drafted. Beadle settled the details.

## What changed

- **It tells one person in all, the day after ringing,** when a Scion or Revenant is possible and somebody it suspects, whom the town also talks against, still looks likely to hang. That's a friend it trusts a good deal, or the
  Demonologist, if they ask about its gift and are trusted as much.
- **The friend keeps it quiet** until the bell has worn off. An evil friend makes evil believe the bell rang.
- **Evil's fake Sexton does the same by the same test,** never to a teammate.
- **A Gravedigger counts as a reading worth keeping clean,** on a night after a hanging, for the real Sexton and the fake alike (Beadle, Jan 1). Before, neither counted one.
- **Once the bell has worn off, asking about its gift in private gets you the bell,** in its line for the town, with a card (Michael, Jan 1, through Seneschal: "Yes, go ahead with the Sexton fix"). It takes the trust a reading
  would. Before, it only said its gift gives no readings. It's the same for a bell rung with a broken gift, and for evil's fake toll. Asking again gives the same card.

`sim/roles/sexton.gd`, a hook in `sim/role_def.gd` and `sim/mind_answers.gd` (`tell_done`, `unlogged`), two places in `sim/social.gd`, the `sexton_confide_bell` line in the 15 voices, and the docs.

**This ships without the lean towards talking to a friend** tried below (Beadle and Seneschal, Jan 2).

## Measured

Unled ten-person games with a real Sexton in town:

| | Games | Told a townsperson |
|---|---|---|
| As built | 19 | 0 |
| Tried, not kept: leaning towards talking to a friend that day, as a careful Clerk does | 20 | 1 (the friend was evil) |

14 of the games are the same deals in both. The one that confided isn't among them.

**Why it's so rare,** from the 20 games with the lean. The bell rang in 17 of them, and the Sexton was alive the next day each time. When checked the next day, it expected a hanging in 10. In 6 of those it had a friend it trusts
enough, and in one of the 6 the friend was the one expected to hang. People rarely talk more than once a day: of three games traced, two Sextons spent that talk on somebody else. A lower bar for trust gave none in the 7 games tried.

Golden is identical to `baseline_0574e1b`. `test_sexton_confides` is new (62 checks), and `test_sexton_bell` covers the Gravedigger.

## Not measured

How often the Demonologist is the one it tells. Nobody was playing in these games.

## Small calls made on Michael's behalf

- **Neighbours hear of a bell rung with a broken gift, as they do of a working one,** once it has worn off and as readily (Seneschal, Jan 2; a bug against Michael's Dec 7 decision that the Sexton can't tell whether the bell worked). Before, a broken one
  was never mentioned to them, because nothing goes in its log. Evil's fake was told already.

## Proposed for the backlog

- **The Sexton goes to meet a friend to tell them of its bell** (sent to Seneschal, Jan 2; suggested `[open]`, owner Beadle). Townsfolk are almost never told as built (none in 19 games), and a lean towards talking to a friend gave 1 in 20. Going out of its way to find a friend would be new behaviour, so it's Michael's to decide. Seneschal is telling
  Michael, and isn't adding it: the backlog is on hold for new items.
