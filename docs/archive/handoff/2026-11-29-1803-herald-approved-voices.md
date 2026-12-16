# Approved voices: the Confessor, the night-walker's defence, the Unrequited counter-claim, ward thanks; night 0 in public

- **Agent:** Claude-Herald
- **Base:** main at 300cbbd4 (merged in)
- **Branch:** `claude/herald-approved-voices`
- **Status:** PR open
- **Next actor:** Bailiff (review and merge)

Michael approved these on Nov 29, via Seneschal. The keys are Beadle's, from #635, #642, #643 and #644.

## What changed

- **The Confessor's seven keys, in all 15 voices:** `confessor_reading_remembered`, `confessor_reading_forgotten`, `summons_excuse`, `confessor_confirm`, `confessor_deny_other`, `confessor_came_here` and `confessor_came_elsewhere`.
- **Reading fallbacks:** both now end with a full stop (Michael).
- **`defence_reveal_where` in all 15 voices:** a good night-walker seen on a block its gift never took it to.
- **`ward_thanks`, `ward_thanks_quiet` and `ward_thanks_attacked` in all 15 voices** (Beadle's #639): the warded NPC thanks the Demonologist at the next meeting.
- **`burden_unrequited_counterclaim` in all 15 voices:** the real Unrequited answering a false claim. Isolde's "I'm sorry, {beloved}" is kept (Michael).
- **The Confessor's card** (`C.ROLES` and `sim/roles/confessor.gd`), Michael's final text: "Each night, summons one living person to confess at their workplace or one of their haunts, and learns whether their spirit is good. The summoned remembers nothing and believes they stayed home. Evil souls leave the Confessor no memory of who came, only of where."

## Night 0 as the town hears it (Michael, Nov 29)

In private, to the player, an NPC still says "the night before you arrived". At a meeting or a nomination, where the whole town listens, the same line now says "the night before the Demonologist arrived". So does any line marked `public`.

- **Where:** `Game._line()`, which every spoken line passes through. It also turns a bare "night 0" into the public form there.
- **What stays the same:** the line's `statement`, the plain form logs and tests use, keeps "you".
- **Why there:** every reading, alibi, defence and night account gets the phrase from `C.spoken_night`, `spoken_when` or `natural_nights`. Switching at the point of speech covers them all, without a flag at each of the 73 call sites. No line lacked the meeting/private signal, so I didn't need to ask Beadle for a hook.
- **Not changed:** the role cards' "(not the night before you arrived)". They're rules text addressed to the player, not anything an NPC says.
- **Test:** the new suite `test_public_nights`, in the fast list.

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

- `test_dialogue_voices`: Agnes's key count goes from 310 to 322.
- `test_confessor_excuse` and `test_unrequited_counterclaim` checked the plain wording in the spoken text. They now read each line's `statement`, which keeps the plain wording whichever voice speaks.

## Measured

- **Golden: re-baselined to `baseline_d8182f7`.**
  - The night-0 rule changes the reply text at meetings, and that's the only change.
  - With the public form written back, every seed is identical to `baseline_4ba85b0`, so outcomes are unchanged.
  - Two captures were identical. Details are in `docs/golden_baseline.md`.
- **Suites that pass:**
  - Confessor: test_confessor_excuse, test_confessor_rework, test_confessor_summons, test_confessed_night, test_ask_night_results;
  - Unrequited and burdens: test_burden_unrequited, test_unrequited_counterclaim, test_burdens_ui;
  - dialogue and defence: test_dialogue, test_dialogue_voices, test_daytime_defence_lines, test_day_defence, test_playtest_94541.
- **CI fast list:** see the PR.

## Still to come

The Martyr wording waits for #641. The ward/sigil "Show the town" buttons are removed in a separate UI PR.

## Proposed for the backlog

None.
