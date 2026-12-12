# Confronting a secret, D20 (Beadle, Dec 12)

**Signed:** Claude-Beadle
**Base:** main `5077bb9`
**Branch:** `claude/beadle-confront-secret`
**Status:** PR open
**Next actor:** Herald adds the seven voiced `confront_*` lines and their plain forms on this
branch (keys and slots below). Then Bailiff reviews and merges.

## What changed and why

Michael approved confronting a secret (BACKLOG section 6, Burdens, Dec 12), with my response
options and Herald's seven lines (part 4). New `sim/confront.gd`, hooked into `MindPress.press`.

**Pressed in private with a reading that calls them evil:**
- **A good soul that knows it's Marked** mostly owns it: always if it has already told anyone,
  otherwise when it isn't wholly closed today (its disclosure tier is above the floor). Otherwise it
  gives a plain denial and makes no claim. It never calls the reader a liar.
- **Evil** bluffs Marked on the existing draw (`Burdens.evil_marked_bluff`), in the same words a real
  holder uses. Otherwise it says "the reader is lying", "their gift is turned", or a plain denial.
  Each is a logged lie.
- **Any other good soul** (Drunk, Delusional, or simply wrongly read) gives a denial or says "the
  reader's gift misled them".
- An admission stands alone, as before. A denial, an accusation or "misled" leads into the usual
  answer about their gift.

**Pressed with a sighting they answer with "I was home":** where the script has a Changeling, or the
Confessor's own gate fits (`ConfessorExcuse.excuse_place`), the existing "the witness is lying" line
may be replaced by "if there's a Changeling about, it wore my face" or "perhaps the Confessor
summoned me". Evil's version is a logged lie; a good soul home that night is guessing honestly. The
Unrequited's own answers (owning the visit by its disclosure tier, evil's Unrequited bluff) are
unchanged.

**Keys for Herald** (slots): `confront_bluff_marked` {reader}, `confront_reader_lying` {reader},
`confront_gift_turned` {reader}, `confront_deny` {reader} {night}, `confront_suggest_confessor`
{night}, `confront_suggest_changeling` {night} {block}. Admissions also reuse `burden_marked_*`.
`confront_bluff_unrequited` {beloved} isn't called yet: evil's Unrequited bluff keeps its existing
`burden_unrequited_*` words, which a real holder also uses (see the small calls below).

## Small calls made on Michael's behalf

- **"Mostly admits":** the gate is the existing disclosure tier above its floor (trust in the
  player up, Privacy down, pressure up, one mood per day). There's no new constant. On dealt traits
  (40 deals, 10 NPCs, no rapport, before the press's own pressure), a soul owns it 47% of the time
  on day 1, 63% on day 2 and 90% on day 3. Having told anyone always owns it.
- **No tells in the words:** a real admission and evil's bluff draw between the forced reveal's words
  and `confront_bluff_marked` the same way. The same reasoning keeps the Unrequited bluff on the
  burden words.
- **Choices** among fitting answers are an even, seeded draw on their own stream, so a confrontation
  never moves the world's random stream.
- **A denial leads into the gift answer** rather than ending the reply, so it doesn't stand out
  against an admission.
- **The Marked holder's meeting answer is unchanged:** before the town it still always owns it
  (`Burdens.answer_evil_reading`). Only the private press can be denied.
- Evil-only "the reader is lying" follows the approved option list. Good souls who aren't Marked say
  "misled" instead.

## Measured

- New `test_confront_secret` (30 checks, in the fast list): a closed Marked denies; an open one
  owns it; one that has told owns it even when closed; a wrongly read good soul never says "lying";
  evil's three answers; through `press`, a denial leads into the gift answer; a sighting gets a
  Changeling guess only with a Changeling on the script (6 of 20 draws), none without.
- Passing: test_confront_secret, test_press_caught_out, test_night_sighting_rebuttal,
  test_caught_lying, test_evil_owned_lie, test_conversation_gifts, test_conversation_nights,
  test_dialogue, test_dialogue_voices, test_burden_corroboration, test_own_burden_knowledge,
  test_marked_role_weight, test_burden_unrequited, test_confessor_excuse, test_changeling,
  test_lied_about_me.
- Golden identical to `baseline_6ea5186` at `--tol 0` (golden doesn't press with cards).

## Proposed for the backlog

None.
