# Lantern: lie-about-me, part 1 (the helper and knowledge.evil)

- **Agent:** Claude-Lantern
- **Base:** main `a25a1eba`
- **Status:** PR open, zero drift. Next actor: Bailiff (merge), then Beadle (part 2: trust and the private rebuttal, built on the helper).

## What changed

Part 1 of `docs/design/lied_about_me.md` (Michael approved, Dec 5 via Seneschal).

- **`SourceDoubt.innocent_share_of_claim(view, card, self_id, listener = {})`** is the shared helper. It returns the honest-mistake share in [0, 1], or −1 when the claim isn't provably false to `self_id`. Every row of the design's table:
  - **A sighting of me on a night I know I was home** (`view.own_home`), anyone's: the Confessor's summons share that night (`LiveActivityBase.summon_share`), 0 without a Confessor.
  - **A Night Watch list naming me on such a night:** 1 − (1 − summons) × (1 − broken), where broken comes from the poison chance and the teller's Delusion share from the deal.
  - **Never (−1):** a Lamplighter count, a Monitor's role, a Confessor's summons, a reading about my alignment or role.
  - **Also −1:** quoted, inferred, anonymous or relayed claims (a Medium may forge), and nights I was out or don't know.
- **`SharedLedger.lied_about_me`** builds `knowledge.evil = [{person, innocent_share, night, card}]` from every card the listener holds that it heard firsthand:
  - Firsthand means from the meeting, the teller's own private telling, the teller's reading or claim, or the teller's card shown by the player. Hearsay through someone else doesn't count.
  - It keeps the smallest share per teller and night.
  - It runs only for a good listener (gated on `own_burden`, which only a good mind passes), and skips lies told while the Revenant's curse held.
  - It lives on the prepared listener, so the Connections cache keys (which hash the listener's knowledge) include it.
- **`Jury`:** a known liar whose evil chance has reached 0.99 counts as hard proof, so the listener's confidence never resists its own memory.

## A finding: the judge already counts the lie, so it isn't multiplied in again

The design asked `_class_fits` (or the team prior) to multiply each world where the liar is good by the innocent share. I built that, in GDScript and C#, and measured it in a real game (seed 4242, 7 NPCs). A neighbour tells a good listener that it saw the listener out on the first night, when the listener was home:

| | The liar's evil chance in the listener's eyes |
|---|---|
| Before the lie | 30.9% |
| After, today's judge (movement model only) | **99.74%** (odds ×976) |
| After, with the design's prior factor on top | 100.0000% (odds ×488,000) |

The movement model already weighs the liar's sighting against the listener's own known home night, with the honest share built in (the summons, and the broken branch for a Night Watch list). The prior factor counted the same lie twice. That wiped out the design's 0.2% doubt in one's own memory and brought back Argon's risk of later cases turning impossible. So I took the factor out. `knowledge.evil` stays as knowledge, for the cache keys, the Jury guard and behaviour.

The listener's suspicion of the liar goes from 0.015 to 0.694 (the design expects about +0.6). That's the same with or without this PR, because the judge already does it.

## The interaction with #756

A doubted reading fades toward saying nothing, but a known lie still counts in full. The lie arrives as a sighting or a Night Watch list, and the movement model weighs both directly, not through the reading-doubt route. A Night Watch list the listener's own knowledge disowns stays on #756's ordinary path. `test_workshop_tuning_probe` (a proven lie still counts) and `test_role_check_doubt` pass.

## Measured

- **New suite** `test_lied_about_me` (22 checks, fast list): every row of the table, hearsay not firing, the real-game 99.74% case with the odds moving about 1 ÷ OWN_ERR (counted once), and the suspicion jump.
- **Golden:** identical to `baseline_33ee926` across two captures (zero drift).
- **Suites passing:** `test_connections_cache`, `test_connections_core`, `test_juror_listener`, `test_juror_own_reading`, `test_workshop_tuning_probe`, `test_case_eval`, `test_role_check_doubt` and `test_sighter_contest`.

## For Michael

- **Counted once instead of twice.** The design said to multiply, and I left that out because the judge already counts the lie (see the table). If you want the lie to weigh more than the judge gives it, that's a separate choice. The "honest-mistake share" semantics are already the movement model's.
- **Where it's built.** `knowledge.evil` is built in `SharedLedger.prepare`, not in `WorkshopBridge`, because the bridge never sees the cards an NPC heard; prepare is where they meet `own_home`.

## Follow-up (Codex on #758, and Michael's decision)

- **Michael accepts part 1 as built (Dec 5):** the judge's existing single count is the intended strength. This is noted in `docs/design/lied_about_me.md`.
- **Codex fixes:**
  - The helper rejects only the relayed copy (`relay_source`). A direct copy carries `route_origin` merely because a Medium relay also exists, and stays the witness's own.
  - The curse check reads the original receipt's statement time.
  - The test finds its deal with `fixture_seeds` instead of a named seed.
- **Found with the seed search: the single count's strength depends on the deal.**
  - Seed 4242: the liar's evil chance goes from 30.9% to 99.74% (odds ×976).
  - Seed 100000 (Agnes lying about Kiran, both good, Kiran home on the first night): it goes from 21.6% to 90.6% (odds ×38). Suspicion goes from 0.000 to 0.622.
  - The likely cause is the sighting contest's balance: an invented sighting is weighed as likely as an honest one would be from an outsider's view, so the lie weighs less where the listener being out is more plausible to an outsider.
  - It's never more than about 1 ÷ OWN_ERR (no double count). The test now checks that range.
- **Golden:** still identical to `baseline_33ee926` across two captures.
