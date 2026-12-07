# Character voices: which sounds each character needs, and when they play

Herald, Dec 7, at Michael's request. Companion to `docs/audio/sfx_catalog.md` (section 8). It
narrows "a short non-verbal sound per line" to a concrete list, tied to the lines and triggers
the game already has. Michael decided on a set per character, generated.

## The list

Each character needs **ten sounds tied to lines**, plus **one gasp for events**. Each sound comes
in two variants, **soft** and **strong**.

| # | Sound | What it says without words | Examples to generate | Pri | Lines |
|---|---|---|---|---|---|
| 1 | **Acknowledge** | "I hear you", and here's what I know: a greeting, a plain answer, sharing what they saw | "Mm.", "Hm?", "Ah.", a breath in before speaking, a throat cleared | 1 | 73 |
| 2 | **Agree** | Yes, I'm with you | "Mm-hm!", "Aye.", a nod in the voice | 1 | 16 |
| 3 | **Doubt** | Not convinced; partial agreement; "I'm not sure about them" | A drawn-out, sceptical "Hmm…", "Mm-mm.", a tongue click | 1 | 28 |
| 4 | **Indignant** | How dare you: an accusation, being called a liar, a defence, anger at what the player did | "Hmph!", a sharp scoff, an offended "Ha!", a tut | 1 | 66 |
| 5 | **Sorrow / resignation** | A death, a loss, a confession, giving up a point | A long sigh, a soft "Oh…", a catch in the throat | 1 | 22 |
| 6 | **Fear / plea** | Frightened: begging, asking for protection, refusing out of fear | A shaky breath, a whimper-gasp, "Oh no…" | 1 | 14 |
| 7 | **Warm / thanks** | Fond, grateful, relieved: a warm greeting, thanks for a ward, "they're all right" | A pleased "Ah!", a small laugh, a warm "Mm!" | 2 | 16 |
| 8 | **Refuse** | I won't say: keeping a gift, a reading or their whereabouts to themselves | A closed-mouth "Mm-mm", "Nnh.", a curt exhale through the nose | 2 | 32 |
| 9 | **Confide** | Lowering their voice: a secret, a confidence, a tip-off | A hushed breath in, "Psst", a soft "Listen…" (breathy, not a word) | 2 | 21 |
| 10 | **Confused** | That doesn't add up: lost the thread, a case that clashes with what they know | "Huh?", "Eh?", a puzzled "Hm?" rising | 3 | 10 |
| 11 | **Gasp** (event) | Shock, not tied to a line | A sharp intake of breath | 1 | Events below |

**Clip count:** 11 sounds × 2 variants × 15 characters = **330 clips**, each 0.3 to 1 second.
Priority 1 alone (sounds 1 to 6 and the gasp) is 7 × 2 × 15 = **210**.

Your six map straight on: Acknowledgement is 1, Agreement 2, Disagreement 3, Indignation/anger
4, Sorrow/resignation 5, Confusion 10. Reading the lines turned up four more:
- **Fear:** pleas and requests for protection are common, and don't sound like sorrow or anger.
- **Warm:** greetings from friends and thanks for a ward.
- **Refuse:** 32 lines are someone declining to tell you something, a distinct "closed" sound.
- **Confide:** the quiet, leaning-in tone of a secret.

Confusion is niche, as you thought: 10 lines, so it's priority 3. Until it exists those lines can
use Doubt.

**Why two variants, soft and strong, rather than two random takes:** it lets one sound carry
how much it shows. The game already knows this from the line's expression strength and the
character's composure (below). If there's budget later, a third variant can rotate in to stop
repeats.

## When a sound plays

**One sound per speech turn, at its start.** Never one per sentence: a turn is often several
lines joined (a reading, then "but…", then a caveat). Only the first line's key chooses the
sound, and the joined fragments are marked "No sound" in the appendix.

### How a sound is chosen

1. **The line's expression, if it has one, wins.** Some lines already set a portrait expression
   (`sim/mind.gd` `say_voiced` and a few others). It maps as:
   - **warm** → Warm;
   - **harsh** → Indignant;
   - **concerned** → Fear;
   - **sorrowful** → Sorrow.

   The sound then always matches the face.
2. **Otherwise the line's key decides**, by the table in the appendix.
3. **Soft or strong:**
   - **Strong** when the line's expression strength is 2.
   - **Soft** when the character's composure is high (0.7 or more: Bartholomew, Edda, Hollis,
     Kiran, Lian, Nisha), unless it's a strong expression.
   - **Strong** when composure is low (0.3 or less: Agnes, Dorian, Isolde, Merrin) and the sound
     is Indignant, Fear, Sorrow or the gasp.
   - **Soft** otherwise.
4. **Composure also mutes some Acknowledges.** The game already rolls composure to decide
   whether a mood shows on the face at a greeting (`greeting_cue`). Acknowledge follows the same
   result: when the face stays neutral and composed, so does the voice. This keeps
   Bartholomew mostly silent and Merrin always audible.

None of this reads anything hidden. A lying NPC gets the sound its line and face already show,
and an evil NPC answers as its good self, with that self's sounds.

### Events (the gasp, and a few others)

| Event | Who | Sound |
|---|---|---|
| **You're nominated** | The nominee | Gasp (strong) |
| **You're named in an accusation at the meeting** | The accused | Gasp (soft), then their defence line plays its own sound |
| **A death announced at dawn** | The townsfolk on screen, staggered, at most three | Gasp (soft), then Sorrow from the victim's friends |
| **On the block** | The one on the block | Fear (strong) |
| **Clemency granted** | The one spared | Warm (strong), a relieved breath |
| **The hanging** | The crowd, then silence | Crowd gasp (from the SFX catalog), no individual voices |
| **A vote for** | Nobody | The token in the pot (SFX catalog); no voice, so the count stays clean |
| **Meeting chime-ins** (the small portraits agreeing) | Each, staggered by about 0.2 s, at most three | Agree (soft), or Doubt when the chime-in adds "but I still have some doubts" |

## Who leans which way

Generated clips should be written per character. A one-line direction for each, built from the
art guide and the voice files:

| Character | Composure | Direction for the generator | Their loudest sounds |
|---|---|---|---|
| Agnes | 0.30 | Older woman, warm and maternal; clucks, "oh"s, "dear" in the breath | Sorrow, Warm |
| Bartholomew | 0.70 | Deep, terse man; grunts and "hm"s, almost no voice | Indignant (a low growl) |
| Constance | 0.50 | Older woman, crisp and dignified; cool "hm", restrained sighs | Indignant (an offended "Well!") |
| Dorian | 0.15 | Twitchy young man; quick breaths, nervous swallowing | Fear |
| Edda | 0.85 | Cheerful, practical woman; bright "ah!", rarely rattled | Warm, Agree |
| Fenwick | 0.40 | Jovial older storyteller; chuckles, theatrical sighs | Warm (a laugh), Sorrow |
| Greta | 0.60 | Sharp-eyed woman; clipped "hmph", tuts | Doubt, Indignant |
| Hollis | 0.80 | Old scholar; long, thoughtful "hmm", rarely more | Doubt |
| Isolde | 0.25 | Soft-spoken, easily frightened woman; small gasps, quiet | Fear, Sorrow |
| Jory | 0.45 | Cheerful lad, breathless and quick; a quick laugh | Warm, Fear |
| Kiran | 0.70 | Affable wit; a dry chuckle for nearly everything, even Doubt | Warm |
| Lian | 0.70 | Blunt, practical woman; short exhales, no fuss | Refuse, Indignant |
| Merrin | 0.15 | Comic catastrophist; big gasps, dramatic wails and sighs | Fear, Sorrow, Gasp |
| Nisha | 0.75 | Patient, observant woman; measured "mm" | Doubt |
| Odette | 0.60 | Quiet, dry woman; a sparse, low "huh" | Refuse |

**Tips for generating:**
- Ask for the bare sound, with no words except a single "aye" or "oh".
- Keep the same voice across all 22 of a character's clips: generate them in one session, from
  one voice reference.
- Trim each clip tight at the start. A sound that starts late feels laggy against the text.

## What it needs in code (Herald, once clips exist)

- A table of key → sound: the appendix, kept as data beside the voices.
- The expression override and the soft/strong rule above.
- Playing a sound at the start of each speech turn, in conversations and on the meeting stage.
- The event triggers.
- A **Voice** bus with its own volume.

All presentation, so golden can't move.

## Appendix: every line key, by vocal sound

Generated from the line keys every voice defines (`sim/voices/*.gd`, 330 keys). Regenerate it if keys are added. Where a line carries a portrait expression, the expression overrides the key's sound (see "How a sound is chosen").

**Acknowledge** (73): `alibi`, `approach_open_gift`, `approach_open_gossip`, `approach_word`, `augur_reading_cold`, `augur_reading_hot`, `augur_reading_warm`, `circumstantial_hub_landed`, `confessor_came_elsewhere`, `confessor_came_here`, `confessor_reading_remembered`, `conversation_gift_after_challenge`, `conversation_opinion_after_accusation`, `conversation_opinion_again`, `day_only_here`, `day_saw_nobody`, `defence_night_no_death`, `duty_lamplighter`, `duty_medium_hearth`, `duty_medium_plain`, `duty_nightwatch`, `duty_warden`, `gossip_empty`, `gossip_meeting`, `gossip_reading`, `gossip_reading_anon`, `gossip_sighting`, `gossip_sighting_anon`, `greet_neutral`, `guess_1`, `guess_2`, `guess_3`, `lookout_none`, `meeting_note_anon`, `meeting_relay_reading`, `night_saw_nobody`, `nomination_held_reason`, `presence_first`, `press_withheld`, `pressed_lamplighter_night`, `pressed_lamplighter_night_alt`, `pressed_medium_night`, `pressed_medium_night_alt`, `pressed_nightwatch_night`, `pressed_nightwatch_night_alt`, `pressed_warden_night`, `pressed_warden_night_alt`, `private_night_no_death`, `private_night_other_block`, `public_claim`, `readings_stand`, `role_already_claimed_none`, `role_query_claim_anon`, `role_query_heard_tier0`, `role_query_not_me_leadin`, `role_query_private_direct`, `role_query_private_via`, `role_query_public`, `role_query_reading`, `role_query_reading_anon`, `role_query_self`, `role_query_source_only`, `silence_breaker`, `tell_haunt`, `tell_trait_neutral`, `tell_trait_self`, `trace_fit_connection`, `trace_fit_locations`, `trace_point_connection`, `trace_point_haunt`, `trace_point_work`, `warden_doors_report`, `warden_saves_claim`

**Agree** (16): `agree_short_a`, `agree_short_b`, `call_on_share`, `confessor_confirm`, `gift_req_agree_seer`, `gift_req_agree_warden`, `gift_req_agree_watch`, `meeting_agree_accuse`, `opinion_readings_agree`, `present_accept_open`, `present_accept_solid`, `present_already`, `present_alt_accept`, `present_alt_accept_solo`, `report_answer_warm`, `report_volunteer_warm`

**Doubt** (28): `apology_skeptical`, `confessor_deny_other`, `doubted`, `doubted_visual`, `gift_req_counter`, `opinion_doubt`, `opinion_friend_suspect`, `opinion_rival_clear`, `opinion_vibes`, `present_alt_partial`, `present_alt_partial_solo`, `present_alt_reject`, `present_alt_reject_solo`, `present_circumstantial_only`, `present_conflict_weighing`, `present_partial`, `present_partial_attention`, `present_points_elsewhere`, `present_repeat_meeting`, `present_repeat_private`, `present_seen_elsewhere`, `present_unmoved`, `present_weighs_against`, `rebut_lied_about_me_private_unsure`, `rebut_lied_about_me_unsure`, `support_doubt_for`, `tell_trait_rival`, `vote_resist_readings_agree`

**Indignant** (66): `anger_accused_my_friend`, `anger_argued_against_me`, `anger_backed_hanging`, `anger_broke_my_confidence`, `anger_broke_your_word`, `anger_guessed_my_gift_wrong`, `anger_hanged_my_friend`, `anger_nominated_me`, `anger_nominated_my_friend`, `anger_overruled_my_nomination`, `anger_padded_case`, `anger_pressed_before_town`, `anger_pressed_with_evidence`, `anger_spared_my_suspect`, `anger_spread_my_secret`, `anger_too_many_questions`, `anger_voted_to_hang_me`, `burden_denial`, `burden_double_claim`, `burden_ill_omened_counterclaim`, `burden_marked_counterclaim`, `burden_unrequited_counterclaim`, `burden_unrequited_defend`, `circumstantial_smear_pushback`, `defence_day_alone`, `defence_day_other_one`, `defence_day_others`, `defence_day_others_pointed`, `defence_day_others_pointed_stand`, `defence_group_named`, `defence_group_others`, `defence_lied`, `defence_line`, `defence_lying`, `defence_lying_alone`, `defence_misled`, `defence_night_other_block`, `defence_pair_other`, `defence_red_herring`, `defence_reveal`, `defence_reveal_where`, `defence_true_sighting`, `distrust_action`, `distrust_outsider`, `gallows_parting_suspect`, `greet_after_friction`, `greet_cold`, `meeting_accuse_hint`, `meeting_accuse_reason`, `meeting_accuse_vibes`, `opinion_accuse`, `opinion_rival_suspect`, `present_false_known`, `present_false_self`, `press_counter_claim`, `press_not_about_me`, `press_witness_lying`, `pressed_home_stand`, `pressed_home_stand_alt`, `pressed_multi_trace_case`, `pressed_refusal_stand`, `pressed_refusal_stand_alt`, `rebut_lied_about_me`, `rebut_lied_about_me_private`, `role_already_claimed`, `trace_not_me`

**Sorrow / resignation** (22): `admitted_plain_account`, `apology_grudging`, `ask_about_dead`, `burden_marked_since_birth`, `burden_unrequited_grave`, `burden_unrequited_spell_breaks`, `confess_secret_public`, `doubt_own_gift`, `doubt_own_gift_one`, `empty_readings`, `gallows_confirm_role`, `greet_after_execution`, `greet_after_murder`, `greet_friend_killed`, `martyr_declare`, `martyr_declare_failed`, `own_night_lie`, `reconsideration`, `request_declined`, `tell_haunt_dead`, `tell_sighting_dead`, `vote_yes_doubtful_friend`

**Fear / plea** (14): `burden_ill_omened_early`, `burden_ill_omened_nomination`, `burden_marked_public`, `defence_desperation`, `defence_fear_plea`, `fear_gift_refusal`, `repeat_fear_1`, `repeat_fear_2`, `request_vigil`, `request_vigil_suspect`, `request_ward`, `trapped_night_out`, `withhold_readings_fear_all`, `withhold_readings_fear_rest`

**Warm / thanks** (16): `apology_accept`, `greet_after_protection`, `greet_warm`, `offer_thanks`, `opinion_clear`, `opinion_fine`, `opinion_friend_clear`, `protect_kept_word`, `protect_trust_now`, `protect_wait_tomorrow`, `self_support_thanks`, `self_support_weak`, `tell_trait_friend`, `ward_thanks`, `ward_thanks_attacked`, `ward_thanks_quiet`

**Refuse** (32): `call_on_nothing`, `conceal`, `conversation_opinion_refusal_again`, `day_sightings_refuse`, `deny_any_gift`, `gift_refusal`, `gift_req_refuse`, `hint_stall_wait`, `hint_stall_watch`, `hint_why_empty_1`, `hint_why_empty_2`, `lookout_declined`, `night_sightings_refuse`, `nightwatch_withhold`, `nomination_no_reasons`, `opinion_refuse`, `repeat_gift_1`, `repeat_gift_2`, `repeat_gift_confirm`, `repeat_guess_1`, `repeat_guess_2`, `repeat_withheld_1`, `repeat_withheld_2`, `role_query_refuse`, `whereabouts`, `withheld_defer_burden`, `withheld_defer_distrust`, `withheld_defer_friend`, `withheld_deflect`, `withhold_readings_privacy`, `withhold_readings_public`, `withhold_readings_trust`

**Confide** (21): `approach_frame_warn`, `approach_teaser_gift`, `approach_teaser_gossip`, `ask_reading_private`, `burden_marked_private`, `burden_unrequited_reveal`, `confess_secret_private`, `confess_secret_private_alt`, `gossip_secret`, `hint_pkg_night_sight`, `hint_pkg_official`, `hint_pkg_people`, `hint_pkg_shelter`, `hint_pkg_the_dead`, `hint_why_confidential`, `hint_why_lead`, `lookout_offer_suspect`, `private_reveal`, `private_reveal_early`, `release_confidence_public`, `request_confidence`

**Confused** (10): `confessor_reading_forgotten`, `day_forgot_others`, `opinion_unfamiliar`, `present_clashes_moved`, `present_clashes_own`, `present_conditional`, `present_lost_thread`, `role_query_unknown`, `sleepwalk_excuse`, `summons_excuse`

**No sound (a fragment joined to another line)** (32): `description`, `flow_contrast`, `flow_correction`, `flow_development`, `flow_transition`, `friend`, `guarded`, `guarded_answer`, `guarded_volunteer`, `nomination_recap`, `opinion_word_doubt`, `passive_gift_note`, `presence_more`, `present_alt_marked`, `present_move_trace_lean`, `present_role_fit`, `pressure`, `pressure_answer`, `pressure_volunteer`, `private`, `relay_claim_authorship`, `repeat`, `report`, `report_answer`, `report_volunteer`, `revise`, `rival`, `self_support_repeat`, `tell_bond_self_close`, `tell_bond_self_rival`, `tell_bond_third_close`, `tell_bond_third_rival`
