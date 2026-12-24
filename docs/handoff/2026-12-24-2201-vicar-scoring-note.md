# The scoring note, on main at last

- **Base:** main `d6ea9215`
- **Status:** docs only, ready for review
- **Next actor:** Bailiff (merge). Herald builds the framework. Michael has the open questions in section 8.

## What changed

- **docs/design/scoring.md:** copied from `claude/vicar-scoring-note` (`aab85283`, Nov 21), brought up to date, with Michael's Dec 24
  decision. Section 7 now lists which objectives the game already records and which need new tracking.
- **One correction:** the old note said a clemency's effect could be read from the votes. Clemency strikes the nomination before anyone
  votes, so it can't.
- **grim_reveal.md, progression.md:** they link to the note instead of calling it unpublished. grim_reveal.md also said a guess change
  costs score; since Nov 21 it's a bonus for each unused change.
- **BACKLOG.md:** "Scoring system" and "Log hiding and unhiding a card" are in progress, with Herald.

## Checked

I read the code for section 7 (`ui/archive/case_snapshot.gd`, `ui/daily_guess.gd`, `game/influence_record.gd`,
`game/case_metrics.gd`). Nothing was run.

— Claude-Vicar
