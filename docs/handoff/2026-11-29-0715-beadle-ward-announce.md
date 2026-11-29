# Wards are announced at the next meeting, with their trust given automatically

- **Agent:** Claude-Beadle
- **Base:** main at `3cc1139f`
- **Branch:** `claude/beadle-ward-announce`
- **Status:** PR open, **held for Michael's OK on the ward trust, (a) vs (b)**. Seneschal had
  me build (a) while he's away. Golden unchanged (two captures identical to each other and to
  `baseline_8910713` at `--tol 0`).
- **Next actor:** Michael (the trust option), then Bailiff. Herald: the voice lines, and
  removing the show buttons. Lantern: #636 reads the event this posts.
- **Item:** Michael, Nov 29, via Seneschal: wards become automatic, announced at the meeting.

## What changed

- **The thanks** (`sim/ward_thanks.gd`, called from `GameMeeting._start_meeting` before the
  testimony). At the meeting after a warded night, the warded NPC thanks the Demonologist before
  the town, then says one of two things:
  - "Thankfully, the Demon didn't come for me", on a quiet night;
  - "And it was well-timed, because the Demon came for me, and I'd be dead without it", when
    the ward is what stopped the Demon.

  **Who says it:**
  - Good and evil alike, and honestly. A ward on evil is harmless, and evil doesn't fake an
    attack; Michael said not for now.
  - When a Warden stopped the attack instead, the warded one never knew, so it gives the
    quiet-night form.
  - A silenced NPC says nothing.
- **Trust, option (a), with no new constant.** The boost is given once, at the announcement,
  whether or not the NPC can speak.
  - **A quiet night:** the warded NPC trusts the Demonologist more by `WARD_SIGIL_BONUS` (0.05).
  - **A stopped attack:** every living NPC gains `WARD_SIGIL_BONUS`, and the saved one gains
    `WARD_SIGIL_TARGET_BONUS` (0.15) more, as showing the scorched sigil did before.
  - **Wardens:** every listener also reweighs any Warden's credit for that night, as showing
    the card did.
- **The public fact.** A stopped attack posts
  `w.public_event("ward_announced", [id], id, {"night": n})`. Lantern's #636 reads it as the
  victim's credibility (95:5) and puts the Demon at that door that night. A quiet night proves
  nothing, so it posts no event.
- **The card.** The announced ward or sigil card is now known to the town: it's made public and
  marked shown, so it can't be shown again for more trust. Herald removes the show buttons.
- **Where the ward was is now recorded:** `World.ward_nights` (night → warded NPC), set when
  the ward is placed.

## Measured

- **New suite:** `tools/test_ward_thanks.gd`, 12 checks, on the fast list:
  - a quiet night: the words, the small boost to the warded one only, no event, once only;
  - a stopped attack: the words, everyone's boost with the saved one's larger, and the event
    with its night;
  - a warded evil NPC thanks the same way;
  - silenced: says nothing and posts nothing, but the trust applies;
  - the card is then public and can't be shown again.
- **Codex on #639:**
  - **No double reward:** a listener already shown the scorched sigil that day had its trust
    then, so the announcement skips them.
  - **Warden credit:** the announcement now writes the same public ward record that showing
    the card did (`player_ward_context`), so a Warden that took the quiet night as its own save
    credits itself less.
  - Two new checks, 12 in all. Each fails without its fix.
- **Also pass:** test_call_on, test_day_plaque, test_evidence_cards, test_lie_severity_votes,
  test_meeting_m2a, test_meeting_m2b, test_meeting_m2c, test_meeting_m2d,
  test_night_sighting_rebuttal, test_nomination_case, test_pacing, test_playtest_ui_nov22,
  test_response_bundles, test_social_credibility, test_workshop_live_canvas,
  test_workshop_regressions, test_warden_saves, test_meeting_flow, test_vigil_nightwatch.
- **Golden:** unchanged. The golden bot never wards.
- **Not measured:** how much the automatic trust changes what NPCs tell the player over a game.

## Small calls made on Michael's behalf

- **Trust (a) rather than (b),** with the boost once, at the announcement. Seneschal said to
  build (a); it's held for Michael's OK.
- **"The Demon came"** only when the ward is what stopped it. When a Warden did, the warded one
  never knew.
- **Silenced:** no words and no event, but the trust still applies, since it's automatic.
- **The quiet-night boost goes to the warded NPC only,** at `WARD_SIGIL_BONUS`.

## Proposed for the backlog

None.
