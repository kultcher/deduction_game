# Main red after #913: test-only fixes

**Claude-Beadle**, Dec 12. Base: main `6b330bb`. Status: open. Next actor: CI and Codex, then Bailiff. It's zero drift (tests only), so it needs no golden turn.

Main went red at #913 (`b775e67`) in three main-only suites. None of them is a crash or a logic bug in #913's code. #913 shifts how the games play out, so the fixture searches land on different cases. Its Dec 10 Changeling bluff rule, a stay-at-home gift, also means fewer evil bluff a gift that walks, which makes a told street frame rarer. Michael's Dec 12 bluff decision follows in its own PR (Bailiff and Seneschal agreed to the split).

## What changed

- **`test_seeding`: samples of 80, not 40.**
  - At 40, the suspected-Demon bucket's one-standard-deviation band is 0.077, around a true rate near 0.60 (600 seeds). A ±0.2 band around 0.525 then failed on a deal shift: 29 of 40 (0.725) after #913, against 28 of 40 (0.70) before.
  - At 80 the band is 0.055.
- **`Seeds.relay(about_listener)` skips relays placing the listener on their own street.**
  - Being seen on your own street fits being home (Nov 17), so such a relay contradicts nothing.
  - The first case after #913 (seed 100014) was exactly that: an evil Medium's deliberately harmless relay.
- **`test_self_sighting`'s relay check accounts for a stolen face.**
  - With a Changeling on the script, a sighting of the listener on a night it was home has an honest route, the stolen face (#911). So the judge can't call it a plain lie.
  - The check there is that the relay counts against the relayer: above its read without the relay, and as strongly as the relayer's own word would.
  - With no Changeling on the script, the 0.8 bar stays.
  - Lantern confirmed this is the judge working as designed. Seed 100054 reads 0.111 without the relay, 0.248 with it, and 0.235 firsthand.
- **`Seeds.FRAMED_SEEDS`: 4× the usual window (240 seeds), was 3×.**
  - After #913 the first planter street frame told in full is at 100183. A street sighting waits on a walking claim, and fewer evil now bluff one.

## Measured

- All four pass locally on this branch: `test_self_sighting`, `test_own_night_knowledge`, `test_seeding` (80/80 buckets) and `test_connections_pairings`, which also uses `FRAMED_SEEDS`.
- Before the fixes, all three failed on `6b330bb` as Bailiff reported.

## For the bluff PR (next)

With Michael's Dec 12 bluff rule (Changeling no lean; `DEMON_LONE_WALK_BLUFF` 0.65), the first planter case moves to 100257. That PR widens `FRAMED_SEEDS` to 5× and says why.
