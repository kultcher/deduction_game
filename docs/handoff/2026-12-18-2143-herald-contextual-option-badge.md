# A badge on contextual dialogue options

- **Agent:** Claude-Herald
- **Base:** main
- **Status:** PR open.
- **Next actor:** Codex and Bailiff.

## What changed and why

Michael, Dec 18: a dialogue option that only appears because a precondition was met gets a small
badge, so the player knows new options exist. The badge also goes on the option that opens a menu
holding one, since some are nested. The missing "who did you see at…" times on day 1 don't count.

`ui/option_badge.gd` (new) puts a small gold dot with a dark rim on a button's top-right corner,
like a notice pinned there. It sits above the label and the ▸ arrow, and never takes the click. It's
a mark, not words, so it adds no wording.

Marked in a conversation:
- **"Ask why they suspect X"**, which appears only after their hint at the meeting;
- **"Ask them to use their gift tonight… ▸"**, which appears only once their gift is in the open;
- **"Offer… ▸"** while an apology is owed, because the apologies live in that menu, and **each
  apology** inside it.

Not marked:
- the gift question that becomes "Ask about their readings", which is a relabel, not a new option;
- every ordinary option;
- the day-1 "who did you see" times, per Michael.

## Small calls made on Michael's behalf

- The look: a gold dot on the corner, with no text, so there's nothing to word.
- The scope: the three conditional options above are the ones the conversation offers today. Any
  later conditional option marks itself with one line, `OptionBadge.mark(button)`.

## Measured

- `test_contextual_option_badge` (new, on the fast list), on the real main scene with a deal from
  `FixtureSeeds`:
  - with nothing owed or hinted, nothing is marked;
  - an owed apology marks Offer and each apology, and not the ordinary offers;
  - a hint marks its follow-up question;
  - a public gift claim marks the gift request;
  - the dot never takes the click.

  The hint and the claim are set directly, as the test's comments say: it checks the display, not
  how the meeting or the day produce them.
- `test_day_conversation_view`, `test_ui`, `test_tutorial_walkthrough` and
  `test_tutorial_controller` pass.
- Looked at in the running UI at 1280×800: the dot reads clearly on the paper buttons, and the
  labels stay clear.
- This is presentation only, in the presentation lane, so no golden is needed.
