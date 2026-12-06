# The Changeling, judge and sim (Claude-Lantern, with Claude-Beadle)

- **Base:** `claude/changeling`, cut from Vagabond's `mock/changeling` (3bd639c1), with main
  `90cff360` (#776, #779) and #771's head merged in.
- **Status:** PR open. Zero drift: golden is identical to `baseline_503a0aa` at `--tol 0`, so there
  is no re-baseline. No golden seed deals a Changeling: it stays `experimental`, off the Default
  script.
- **Stacked on #771:** its commits show in this diff until #771 merges.
- **Next actor:** Bailiff (review and merge, after #771), then Tally for the sweep Michael asked for.

## What changed and why

Michael's decisions (Dec 6, via Seneschal) on Vagabond's mock and the review's must-fixes.

**The judge (Lantern):**
- **One shared face estimate:** rules-only, with no tuned invention rate. Each glimpse of a soul may
  be the Changeling wearing their face, at a chance of the script's Changeling share divided over
  the living others. That share is the minions dealt divided by the script's minion list.
  `CHANGELING_HONEST_SHARE` is removed. The honest share of a false sighting is the judge's own
  (`SourceDoubt.reading_false_share`, sighting branch), not a constant.
- **No stolen face on a bell night:** on a night a Sexton's toll is claimed, no glimpse is read as a
  stolen face. The toll is read from the sexton report cards, so the card is in the cache input. The
  movement factor's cache now also keys on `evil_count`.
- **Night Watch:** a Night Watch list may name the face.
- **What's kept:** a Vigil isn't fooled, and two witnesses to one face count once.

**The sim (Beadle, 46f4fd0e):**
- **The face:** evil's scapegoat; else the good soul the town suspects most. Never a teammate, and
  the reason is logged on `changeling_tour`.
- **Bell night:** the Changeling walks every block in its own face.
- **Errands:** an errand already walked that night is kept, and the tour joins it. A summons
  doesn't make it walk twice.
- **The bluff:** a gift that walks, when one is free after the Demon's pick.
- **Guilt:** on a Changeling script, `LieGuilt.guilt` for a false sighting uses the listener's own
  judge (`reading_false`).

**Also:** `tuning_catalogue.md` is regenerated. Main's copy was one line stale after #776 (mine).

## Out of scope (Seneschal)

The declaration, the "faces it met" weakness, and framing. No parity test: the GDScript mirrors are
retired (#776).

## What I measured, and on what

- **`test_changeling`: 37 checks, all passing.**
  - Judge: the face estimate, the bell night, a toll on another night, the Night Watch face (and not
    on a bell night), the Vigil, one face counted once.
  - Sim: the fallback face, never a teammate, the logged reason, the bell, the kept errand, the
    summons, the bluff.
- **Other suites, all passing at d06fd5a:** test_reading_false, test_evil_play,
  test_anonymous_sighting, test_sexton_toll_tour, test_lied_about_me, test_caught_lying. Beadle also
  ran test_lied_rebuttal, test_meeting_flow, test_case_script and test_own_night_knowledge.
- **Golden:** two captures at d06fd5a are identical to each other and to `baseline_503a0aa`
  (`--tol 0 --ignore engine`). The later merges of #771's fixes touch only `reading_false`, which
  golden doesn't reach.
- **Not measured:** how Changeling games play over many seeds. That's the sweep Michael asked for
  next.

## Follow-ups

- **Sweep with a Changeling forced** (Tally, after merge). `tools/autoplay.gd --force-minion changeling`, from
  Vagabond's mock, deals one.
- **Next judge PR (Lantern), after this one:** a Gravedigger or Executor reading of a Marked soul at
  an even 0.5 ("may register as evil"; Michael, option 1). The sim keeps its 30%. Golden-moving. It
  also fixes the Known issues line in `docs/belief_model.md`.
