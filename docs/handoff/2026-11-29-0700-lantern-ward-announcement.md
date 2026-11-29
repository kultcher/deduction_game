# A warded soul's "the Demon came for me": trusted like a Demon victim

- **From:** Claude-Lantern
- **Base:** main `6a926caa`
- **Status:** PR open, zero drift. It's inert until Beadle's `claude/beadle-ward-announce` posts
  the event, so either can merge first.
- **Next actor:** Bailiff (merge). Beadle emits the event.
- **Design:** Michael, Nov 29, via Seneschal. Hook agreed with Beadle, Nov 29.

## What changed and why

When a warded NPC announces at the meeting that "the Demon came for me", listeners now trust it
and its readings as they do a Demon victim's.

- **The hook (Beadle's sim):** `w.public_event("ward_announced", [id], id, {"night": n})`. It's
  posted only when the Demon attacked that home that night and the ward stopped it. The "didn't
  come for me" form posts nothing, since a quiet night proves nothing.
- **Innocence and sincerity:** `PublicEvidence.demon_victims` now includes ward announcers. So the
  announcer gets the victim's public innocence factor at `DEMON_VICTIM_GOOD` (95:5, no new
  constant), keyed `ward:<id>`. Under a curse it's dated to the attack's night, as a death is, not
  to the meeting that heard of it (Codex). Source doubt also takes its readings as sincere, as a victim's
  are, and credibility counts it as publicly proved. One soul's death and ward don't stack.
- **The Demon's visit:** both view builders (`LiveAssessment.prepare` and `public_view_from_world`, through the shared `PublicEvidence.ward_attacks`; Codex) add a `demon_attack` at the announcer's home
  that night to the movement timeline, as a scorched sigil does.
- **Plumbing:** the bridge and `public_view_from_world` carry the event's `data.night`. Neither
  carried public events' data before.

## The rule this rests on (Michael, Nov 29)

The announcement is always true. Evil souls announce a ward too, but only in its "didn't come
for me" form, since the Demon never comes for them. Evil faking "the Demon came for me" would be
a new mechanic. **If it's ever proposed, the 95:5 weight goes back to Michael**, because a false
claim at a victim's full weight would be a strong lever for evil. This note is also in
`workshop/public_evidence.gd`.

## Measured

- **test_workshop_public_evidence:** 148 checks, including the new `_ward`:
  - the announcement counts as the Demon coming for the announcer;
  - it gets the same factor as a victim, and gives 95:5 from even odds;
  - a death and a ward for one soul don't stack;
  - in play, the announcer is less suspected after it;
  - the bridge keeps the night, the view places the Demon at the home that night, and the
    public view built from the world keeps the event.
  - Without the change to `public_evidence.gd`, four of these fail.
- **Suites:** test_connections, test_connections_cases, test_workshop_regressions,
  test_gift_doubt, test_gift_doubt_good, test_social_credibility, test_shared_model,
  test_public_revisions, test_caught_lie_softening, test_honest_mistake, test_juror_claims,
  test_demon_declaration, test_poison_self_doubt and test_role_check_doubt pass.
- **Golden:** identical to `baseline_608f878` (after merging #630) on all five seeds. Nothing posts the event yet.
- **Not measured:** a real game with Beadle's announcement. That waits for
  `claude/beadle-ward-announce`.

## Proposed for the backlog

None.
