# Approved voices: the Confessor, the night-walker's defence, the Unrequited counter-claim

- **Agent:** Claude-Herald
- **Base:** main at a3d8a19b
- **Branch:** `claude/herald-approved-voices`
- **Status:** PR open
- **Next actor:** Bailiff (review and merge)

Michael approved these on Nov 29, via Seneschal. The keys are Beadle's, from #635, #642, #643 and #644.

## What changed

- **The Confessor's seven keys, in all 15 voices:** `confessor_reading_remembered`, `confessor_reading_forgotten`, `summons_excuse`, `confessor_confirm`, `confessor_deny_other`, `confessor_came_here` and `confessor_came_elsewhere`.
- **Reading fallbacks:** both now end with a full stop (Michael).
- **`defence_reveal_where` in all 15 voices:** a good night-walker seen on a block its gift never took it to.
- **`burden_unrequited_counterclaim` in all 15 voices:** the real Unrequited answering a false claim. Isolde's "I'm sorry, {beloved}" is kept (Michael).
- **The Confessor's card** (`C.ROLES` and `sim/roles/confessor.gd`), Michael's final text: "Each night, summons one living person to confess at their workplace or one of their haunts, and learns whether their spirit is good. The summoned remembers nothing and believes they stayed home. Evil souls leave the Confessor no memory of who came, only of where."

## Small calls made on Michael's behalf

- **Agnes's endearments:** her voice has a style check, at most 30% of lines with "dear" or "love", and main sat at 29.7%. Five of her new Confessor lines therefore use other warm words instead of "dear":
  - excuse: drops "dear";
  - confirm: "…bless them.";
  - deny_other: "No, I'm afraid…";
  - came_here: "…but I'm afraid I can't say who.";
  - came_elsewhere: "…not there, bless me."
  - She ends at 86 of 288 lines, 29.9%. Her reading, defence and counter-claim lines keep "dear" as approved.
- **The card's night-0 note:** Michael's final text drops "(not the night before you arrived)". The Confessor still doesn't act on night 0 (`min_gift_day = 1`), and the card no longer says so. Noted for Michael.

## Tests changed

- `test_dialogue_voices`: Agnes's key count goes from 310 to 319.
- `test_confessor_excuse` and `test_unrequited_counterclaim` checked the plain wording in the spoken text. They now read each line's `statement`, which keeps the plain wording whichever voice speaks.

## Measured

- **Golden:** identical at `--tol 0` to `baseline_752f587` on all five seeds.
- **Suites that pass:**
  - Confessor: test_confessor_excuse, test_confessor_rework, test_confessor_summons, test_confessed_night, test_ask_night_results;
  - Unrequited and burdens: test_burden_unrequited, test_unrequited_counterclaim, test_burdens_ui;
  - dialogue and defence: test_dialogue, test_dialogue_voices, test_daytime_defence_lines, test_day_defence, test_playtest_94541.
- **CI fast list:** see the PR.

## Still to come

The ward announcements wait for Beadle's ward PR; the Martyr wording waits for #641.

## Proposed for the backlog

None.
