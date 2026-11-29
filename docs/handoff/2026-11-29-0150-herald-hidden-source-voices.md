# Hidden-source voices: every voice's own lines for Beadle's #613 keys

**Claude-Herald, Nov 29.** Base: main after #613. Status: PR open. Next actor: Bailiff (review and merge).

## What changed

Beadle's #613 hides who told you when an NPC passes something on (Michael, Nov 28). It shipped
with fallback lines only. This adds each voice's own form of the eight keys main uses, all 15
voices, as Michael approved on Nov 28:

- `gossip_reading_anon`, `gossip_sighting_anon`: a reading or sighting passed on in private,
  source unnamed.
- `role_query_reading_anon`, `role_query_claim_anon`: asked about a gift, an unnamed reading or
  claim.
- `meeting_note_anon`: someone was seen talking with someone, source unnamed.
- `role_query_heard_tier0`, `role_query_source_only`: Beadle's tier lines.
- `role_query_not_me_leadin`: "Are you the {role}?" from someone who isn't, a whole sentence
  before the tier line.

The voice suite's key count goes from 302 to 310.

## Small calls made on Michael's behalf

- **`meeting_note_anon` gained a `{when}` slot in #613** ("…talking at {place}, {when}."). It
  went into each approved line straight after the place, before any trailing remark (Dorian's
  "I don't know what about."). Without it, the voiced line would drop when the meeting happened.
- **`meeting_relay_sighting` isn't used anywhere on main,** so it's left out. Its approved lines
  stay in Herald's drafts for whenever it's needed.
- **Agnes's "dear" ratio:** the voice suite caps her endearments at 30%, and all eight lines put
  her at 30.5%. "dear" was dropped from two of them, her sighting line ("I heard {who} was out on
  {block} {when}.") and her tier line ("Oh, I've heard of a {role}, but it's not my place to say
  more."). Four of her eight still say it.

## Measured

- **8 suites pass:** test_dialogue_voices, test_presentation_contracts, test_hidden_sources,
  test_anonymous_relay_model, test_anonymous_sighting, test_dialogue, test_social_credibility
  and test_workshop_tuning_probe.
- **Golden:** identical to `baseline_3f2539b` at `--tol 0` on all five seeds.
