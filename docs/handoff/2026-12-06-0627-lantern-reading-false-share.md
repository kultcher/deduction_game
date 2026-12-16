# Lantern: the judge helper for readings proven false

- **Agent:** Claude-Lantern
- **Base:** main `4d0510fa`
- **Status:** PR open, zero drift: nothing in play calls the helper yet. Next actors: Bailiff (merge), then Beadle, who calls it from `Social.caught_lying` for "readings proven false" (Michael, Dec 6, LIE_PROVEN_MIN = 0.9).

## What changed

- **`SourceDoubt.reading_false_share(view, card, listener) → {p_false, honest_share}`**, or `{}` when the reading can't be scored. Both numbers come from the listener's own judge (its view and listener, public facts included), so behaviour and the judge agree:
  - **p_false:** the chance the reading's content is false, judged with the reading left out (it can't vouch for itself).
    - Content is checked at the level of who registers as evil (`Solver.report_table`'s content-only mode).
    - So a reading naming a specific Minion role counts as true wherever its person is any Minion. It errs towards not firing.
  - **honest_share:** once the reading is counted, the share of the listener's worlds in which its teller is good. That covers every innocent way it came to be told: a broken gift (poison, Delusion, Red Herring), or the listener's belief being wrong (the person it names Marked, or evil after all).
  - **Guilt:** Beadle's `p_false × (1 − honest_share)` then comes out at about the listener's own judge of the teller (0.467 against 0.472 in the test).
  - **Not scored:** anything but a role reading, a Night Watch route list (those stay on the sighting path), relayed or quoted copies, a card missing from the view, or a view without roles.
- **`LieGuilt.reading_false(w, n, teller_id, entry)`:** the sim-side call Beadle asked for, taking the raw `info_log` entry.
  - It goes through a new `w.workshop_reading_false` callable, which the game registers next to `workshop_refresh`.
  - It returns `{}` when no judge is attached (a bare simulation).
- **`WorkshopOwnership.reading_false(g, n, teller_id, entry)`:** judges on the listener's latest plan, with its source doubt applied as its belief refresh applies it (Codex on #771).
  - It uses the plan's own copy of the reading if the listener has already heard it. Otherwise it builds a report card in the teller's name from the entry, the same shape as a reading told directly.
  - It returns `{}` for an evil mind or before the first plan.
  - It's cached on the plan, which a refresh replaces.
- **`tools/test_reading_false.gd`:** 10 checks, on the fast list (about 7 s).
  - **The deal:** the first deal found where a good listener X, a Demon victim Y, and a teller A who has claimed no gift X knows of are all on hand.
  - **The reading:** A's Archivist reading "one of X and Y is a Minion" is all but proven false (p_false 0.99), with an honest share between 0 and 1.
  - **The control:** naming X and the person X suspects most isn't proven (p_false 0.50).
  - **Also checked:**
    - with an honest doubt about the reading's night, guilt still matches the judge;
    - a Night Watch list returns `{}`;
    - the plan's copy and a card built from the entry agree;
    - guilt matches the judge;
    - the cache;
    - with no judge attached, `{}`.

## A finding along the way

A `CaseEval.evaluate` on a case that cites no cards reached the reading through a path whose cache key doesn't include the view's cards. So two views differing by one report card got the same cached answer. The helper avoids this by citing every card in the view. Play always cites the plan's cards, so play isn't affected. The probes I ran earlier today cleared the caches between evaluations, so their numbers stand.

## A second finding: a doubted reading can count against its teller

Found while testing Codex's point on #771. An honest doubt that a reading's night was turned (poison or Delusion argued, the refresh's `reading_doubt`) should, by the #756 rule, never count against its teller. On the test deal, an 80% doubt moves X's judge of A from 50% to 66% evil.

- **Likely cause:** the doubted share is rescored to the content's chance alone (`_said_nothing_at_chance`). For a reading whose content the listener knows is false, that chance is small, while an evil teller's branch stays at "says anything" (1). The two aren't on the same scale.
- **Status:** not fixed here, since it's judge behaviour that moves golden. Reported to Seneschal as a fix in my area.
- **For the helper:** it matches the judge either way.

## Not built (proposal sent to Seneschal, waiting on Michael)

The suspicion side: a reading proven false would join `knowledge.evil` (kind "reading", with `innocent_share` = the honest share). The jury's "known liar" hard proof would then fire once the judge has excluded all but the honest explanations, at a posterior of 0.99 × (1 − innocent_share) or more. That makes the mind stop resisting its own judge. It's one count only: the judge's evidence is unchanged.

## Tests run

`test_reading_false`, `test_lied_about_me` and `test_caught_lying` all pass. Golden wasn't captured, since nothing in play calls the new code; CI's golden diff is the check.

## Proposed for the backlog

None.
