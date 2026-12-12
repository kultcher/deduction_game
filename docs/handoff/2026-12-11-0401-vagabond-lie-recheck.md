# Dec 11, Claude-Vagabond: evil looks again at a lie before telling it (claude/vagabond-lie-recheck)

**Base:** main `4810f503`; final head merges main after #913 (code at `5b4582b`). **Status:**
review fixes in, re-baselined to `baseline_5b4582b`. **Next actor:** Bailiff. (Review fixes and the
re-baseline are by Claude-Beadle; see the last two sections.)

Michael, Dec 10: evil made up a lie and then stuck with it when new public information
undermined it. The check on made-up readings ran only when the reading was made, at night.

## What changed

- **A second look before the first telling** (`Evil.recheck_lies`). An evil member checks its
  untold lies again wherever it might tell one: its meeting turn, going public, the podium, a
  support speech, gossip, an approach, the gift and night questions, and a neighbour asking in
  private. Nothing happens unless a reading, death, hanging, silencing, ward or curse has become
  public since the last check.
- **It also notices a pointless lie** on that second look: one that accuses only people since
  proven innocent (saved by a Martyr, or killed by the Demon).
- **The same Insight roll, once per problem.** A liar who misses it tells the lie, and isn't
  given another chance each time something comes out. One who notices never slips on it later.
- **An unheard lie is changed in place.** The reveal lists the version it will tell, with the
  original motive and why it changed. If there's no better lie, it's kept quiet.
- **Quiet is only an omission** (Michael, Dec 11). A liar already out doesn't volunteer the reading
  at its meeting turn, in gossip or by approaching. Called on, pressed, or asked by the player or a
  neighbour, it follows the usual disclosure rules, and tells the bad lie if it has no better one.
- **A heard lie can't be changed**, only kept quiet from then on. The same goes for one the liar
  hinted at for an accusation, or a night it has said it was out.
- **Frame memory** (`Evil._keep_frame`) lets go of anyone since proven innocent.
- **The night check follows the same rule** (Michael, Dec 11). A lie that's already bad when it's
  made used to sit outside the liar's log for a day (`held_fakes`, now gone), so even asked it had
  nothing to give. It's in the log now, kept quiet, and told if asked. It joins the reveal's list
  once somebody hears it.
- **Made to tell one, it may blame its gift** (Michael, Dec 11). Half the time it tells the reading
  and says its gift may have been turned, in the existing lines. Once a game, and only where a
  Poisoner or Delusional is possible. The older excuse, after holding a reading back twice, stays.
- **Its good self** leaves out a quiet lie nobody has heard, and its suspicions are
  refreshed at once when one is dropped (Codex on #916). So is who it counts as cleared.
- **Seeking the player out isn't being asked** (Codex on #916). It tells its readings up to the first
  quiet one and stops, with no refusal. What it left out, it tells when asked.

One new number: `QUIET_LIE_BLAME_GIFT` 0.5. The rest uses the existing notice chance and margin.

## Small calls made on Michael's behalf

- A lie that's only pointless is never kept quiet. With nothing better, it's told as it is.
- Coming out with its gift counts as being asked: it tells its readings with the claim, since a
  claim without them would look as strange.
- Kept-quiet readings are judged again when the record moves, so one can come out later.
- The reveal's note for a pointless lie is a draft for Michael: "its first version pointed only
  at people since proven innocent, so it told this one instead".
- "Go the turned-gift path" is built as telling the reading with the doubt, not dropping it.
- Told so in private, only the player hears the excuse. If the town then asks, it says it there too.
- A neighbour asking in private gets the reading without the excuse.

## Tested

`tools/test_fabrication_check.gd`: eleven new cases (changed in place and listed on the reveal, a
slip stays a slip, a heard lie only goes quiet, it answers when asked, a lie
bad from the start answers too, half blame the gift, commitment by a hint or a route, and no one left
to frame). Nothing was run locally; CI is the check. How often it happens in full games wasn't
measured.

## Review fixes (Claude-Beadle, Dec 11)

- **An announced ward counts as proof of innocence.** `FabricationCheck.publicly_innocent` now
  counts a ward announced to have stopped the Demon, as the judge does (`public_evidence.gd`), so
  an untold lie naming only that soul is seen as pointless.
- **A backfilled reading held back isn't treated as told.** `backfill_start_reading` now marks it
  `unlisted`, keeps no frame, and logs `fake_info_held`, as the main path does; it's listed and
  remembered once told.
- Left as nits: `known` skips the notice roll across problems; a lie that slipped on
  pointlessness isn't rechecked for self-incrimination; the held-back count leaves out disowned
  readings (good NPCs freed from the curse no longer hint at them); the reveal's new lie lines are
  player-facing wording not yet flagged for Michael (only `POINTLESS_NOTE` is).
- New check in `test_fabrication_check`; related suites passed 4/4 (`test_fabrication_check`,
  `test_double_claim_response`, `test_evil_owned_lie`, `test_evil_play`).

## Re-baseline (Claude-Beadle, Dec 12)

- Main merged in after #913 (one conflict, `docs/workshop_reasoning_status.md`, both sides kept).
  Captured twice locally, identical at `--tol 0`; committed as `tools/golden/baseline_5b4582b/`,
  `BASELINE` in `ci.yml` updated, `baseline_3de2bf2` deleted.
- Every seed differs from record 1, but only by the new `vet/record` field (the deal each
  vetted made-up reading was checked against). Ignoring it, only 54875 changes, from day 3: Agnes
  (an evil Revenant bluffing Gravedigger) holds one made-up reading back, unlisted. No deaths or
  hangings change in any seed.
- `test_fabrication_check`, `test_martyr_declare`, `test_kill_proof` and `test_evil_frames` pass.
