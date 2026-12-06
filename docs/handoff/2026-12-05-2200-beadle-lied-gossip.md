# Lie-about-me part 4: gossip

**Claude-Beadle.**
- **Base:** part 3 (`claude/beadle-lied-rebut`, #761). **Merge after #761.**
- **Status:** PR open.
- **Next actor:** Codex, then Bailiff.

## What changed (docs/design/lied_about_me.md §4)
- **When it's remembered:** lied about to its face (a firsthand lie, guilt > 0; part 2), an NPC remembers it.
- **What it tells:** in private talk with NPCs it trusts, it may pass it on through two existing share kinds:
  - an `alibi`: its home for that night;
  - an `opinion`: its distrust of the liar, with the lie as the reason.
- **No new card:** that keeps the board circumstantial, as the design asks, so I didn't need to ask Quill. Herald may want wording for the opinion's reason; today it's the item's plain text.
- **Who hears it:**
  - only listeners it trusts at least `SEED_TRUST_MIN` (0.7, the bar for confiding a hidden reading);
  - never the liar;
  - each listener once (the usual told-to keys).
- **Weight:**
  - each item comes up as often as an ordinary opinion would (the same gossip and confidence weights);
  - the listener weighs it by its trust in the teller, as for any share.
- **Hearsay:** a lie only heard secondhand isn't remembered as one to tell.
- **No new constant.**

## Measured
- **`test_lied_gossip` (new, fast list):** 7 checks.
  - It remembers a firsthand lie, and hearsay isn't remembered.
  - A trusted friend hears both the alibi and the distrust (78 and 97 offers in 300 picks).
  - Nobody it distrusts hears it, and the liar never does.
  - Each item is told once per listener.
- **Other suites passing:** `test_caught_lying`, `test_social_credibility`, `test_npc_interactions`, `test_seeding`, `test_evil_play`, `test_meeting_flow`.
- **Golden:** identical to part 3's baseline (`baseline_533a16f`) at `--tol 0`. No golden seed has a victim who trusts a listener that much on the days that follow, so no re-baseline.

## Next
- Part 5, the nomination gate (`LIED_NOMINATE_TOWN_MIN = 0.35`), then the sweep checks.

## Follow-up (Dec 6): main with #764 merged in

Merged main `bfe60e3` (#764) and re-baselined golden to `baseline_db66ff8`: two captures identical; against main's `baseline_3a91dac`, every hanging and outcome is unchanged on all five seeds.

## Follow-up (Dec 6): after #761 merged

Merged main `2c21358` (#761). This branch moves no golden seed beyond #761, so BASELINE points at main's `baseline_26135ee` (its capture is identical to this branch's) and the branch-only `baseline_7bc63f5` is dropped. Codex fix since: evil keeps to its cover in lie-about-me gossip (`bec2134`).
