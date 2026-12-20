# Playtest 58715: repeated answers, the pair rebuttal, and presses that ignored the card

**Agent:** Claude-Beadle · **Base:** main `f284f17` (merged in; first opened on `d5e73c3`) · **Status:** PR open, golden-moving (`baseline_60754c1`) · **Next actor:** Bailiff (review and merge). Herald's #1164 also moves golden; whichever merges second re-baselines.

## What changed and why

Michael's playtest 58715 fixes (Dec 20, via Seneschal and Herald; the Coroner's review is #1165):

1. **Isolde's triple rebuttal (note 3).** `MindMeeting._queue_pair_rebuttals` keyed each rebuttal by reading. Merrin had told three readings of the same pair, so Isolde gave the same rebuttal three times in a row. It's now keyed by accuser, partner and proof: one answer per pair, however often it's read.
2. **A press with a sighting only repeated the alibi (note 5; Michael: "make sure it fires").**
   - At the podium, when no death-record rebuttal applies and the answer is a home alibi, the alibi now opens by acknowledging the sighting (`press_first_account_seen`: "Whoever says they saw me is mistaken." and variants).
   - The private sighting press does the same on a first account.
   - My first reading of Herald's diagnosis was that meeting accounts weren't counted. In fact they already are: `night_accounts` is written by the podium and by a meeting rebuttal. The gap was the podium press path, as the Coroner found.
   - **The podium no longer replays a stored account (note 9).** When a home account of the night was already given, the podium stands by it with the private press's lines (`pressed_home_stand` / `_alt`) rather than replaying `_home_alibi`. Jory had repeated his afternoon account word for word in the evening. The sighting prefix goes only on a first account.
3. **An empty lookout couldn't press Odette (note 6).** The podium's `card_category` now accepts an empty lookout card on the nominee's home block when the nominee publicly claims a gift that walks by night. The press then asks about that night as a sighting would.
   - Following Quill, it's one venue-free helper, `MindPodium.empty_lookout_bears`. The card counts only for its own night and only for a living nominee, and only when the nominee's own account of that night has it out: a shared reading of the claimed gift, or an "out" account. On any other night the card agrees with them.
   - The private press is a one-line follow-up (`private_ok` counts a gift claimed to the player in private).
4. **The same answer for a different night (note 4; Michael: put the night into the card).**
   - An Unrequited confession that answers for a night keeps the night in its card text, so two nights make two cards (Merrin's Night 3 confession had rejoined card #114).
   - The same secret confessed for another night says `night_account_same_secret` ("Again, I {secret}…" / "As before, I {secret}…").
   - A home alibi after a home account of the night before says `night_account_same_as_before` ("The same as the night before, I'm afraid:" / "No different from {earlier}:" + the alibi).

Michael approved the wording (option 1 of each group as the main line, plus a variant). Herald will add per-voice lines under these keys. Variants are picked by speaker, key and slots, with no draws, through a local picker; it can switch to Herald's `Dialogue.variant` (#1164) once that lands. The card text "(out on night N)" is a draft for Herald.

5. **The Unrequited burden made visible (Michael, Dec 20, via Herald).** Every Unrequited-driven line now carries `"burden": "unrequited"`, which Herald's #1166 shows beside the words:
   - the reveal and grave lines, the counterclaim, and the spell breaking;
   - every confession of an Unrequited secret: in private, before the town, at the podium, in the defence, and the repeat.

   The burden's card texts capitalise "Unrequited", so they get its styling. Spoken lines stay lowercase.

## Measured

- **Golden** (`baseline_60754c1`, captured twice, identical):
  - Only seed 900 differs, and only in two replies. Constance, the Demon bluffing Seer, no longer rebuts Greta's pair reading a second time at the day-3 meeting, so the reveal counts 7 of her lies, not 8.
  - The other four seeds are identical.
- **Suites** (local): all pass.
  - New fast suite `test_repeat_answers` (15 checks, about 6 s).
  - `test_pair_reading_rebuttal` (12 checks), with a new check that a repeated pair draws one answer.
  - test_pressed_again_podium, test_pressed_again, test_unrequited_counterclaim, test_night_sighting_rebuttal, test_meeting_m2b, test_caught_out_ladder, test_confessed_night, test_dialogue_voices, test_burden_unrequited and test_dialogue.

## Small calls made on Michael's behalf

- **When a home alibi counts as a repeat:** "the same as before" applies only when the night before's account was a home alibi the NPC itself gave, not to any matching night.
- **Which presses acknowledge the sighting:** only sighting cards, at the podium and in private; lookouts and deductions keep their own lines.
- **Card text for a night confession:** "(out on night N)", a draft for Herald.
