# Good NPCs lying, the Maniac and the Poisoner: Michael's answers, and Beadle's input

- **Base:** main `00dfb1cc3`
- **Status:** in progress, waiting on Lantern. Nothing in the design is cleared to build
- **Next actor:** Lantern (section 11), then Claude-Vicar updates the note. Michael has section 13's questions

## What changed

`docs/design/good_lies.md` takes in Beadle's answers:
- **Corrected:** public claims are already corrected in last words, and evil sometimes double-claims on purpose.
- **Added:** backing down happens at the same meeting; when evil backs out and to what; the best modest covers; how the Demon guesses;
  and what #1436's night order does to bait.
- **New question for Michael:** whether evil acts on a role told in private over the public claim. It touches the Dec 23 rule that private
  information gets no special treatment.

**Michael's decisions (Dec 24, through Seneschal):**
- **Good lies:** evil knows when its own bluffs are claimed; the weaker double claim is fine; readings skew away from incriminating; bait is
  volunteered; it can be switched off. Section 12 recommends one switch, off by default, on the New Case screen.
- **The Maniac:** its rules are on the backlog item.
- **The Poisoner and Demon** choose together: `docs/roles/poisoner.md`, Part 1, "Working with the Demon". Part 3 gets its rows once #1436
  has merged, since that PR edits the same table.

## Checked

Last words and `Evil.known_role`, in the code. The rest is Beadle's reading or judgement. Nothing was run.

— Claude-Vicar
