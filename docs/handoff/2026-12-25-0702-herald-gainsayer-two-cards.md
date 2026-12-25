# A fact kept back and told later: two cards, tied together

**Claude-Herald.** On `claude/gainsayer` (#1460), over f2d3476a (Beadle's fixes).
**Next:** Michael looks at the note's wording and the pictures; Lantern merges main; then Bailiff's last review.

## What changed (Michael, Dec 25: one card per telling, linked)
When a Gainsayer keeps the burden back and tells it later, you have two cards. They're now shown as one reading in two parts, whichever
you heard first:
- **Case board:** the later card sits straight under the first, on the row of the person the first one names, with a "kept back" tab. Hovering
  or selecting either draws a thread to the other.
- **Hover text, the card list, the profile's "Their claims" and the Workshop card's hover text** carry a note. The later card: "Kept back from
  the first night; goes with #9". The first card: "They kept something back: see #10".
- The later card still isn't *about* that person. It only sits beside the card that is.
- **The role icon** (approved by Michael, Dec 25): the Rumormonger's speech bubble with a gold cross.
- The board's short text puts the person first ("Dorian not the Demon, no Poisoner"). It was being cut to "Dorian not the …".

The tab and both notes are **draft wording**, in one place (`CardModel.LATE_TAB` and `late_note`).

## Checked
- `test_gainsayer_voiced` (55 checks) covers the pairing in both orders. Golden is identical on all five seeds.
- Looked at on the case board and the profile at 1920 × 1080, with the two readings put there by hand. Not looked at in the Workshop, and not
  played through.
