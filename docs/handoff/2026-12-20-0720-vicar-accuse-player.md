# Vicar: exploration item, NPCs accuse the player of lying (Michael, Dec 20)

- **Base:** main at `638c9cde`
- **Status:** docs-only PR, ready for Bailiff
- **Next actor:** Codex review (docs only; its finding answered here), then Bailiff (merge)

This is Michael's idea from playtest 58715, relayed by Seneschal. It's added to
`BACKLOG_EXPLORATION.md`, NPC behaviour, as `[open]`: NPCs accuse the player of lying, as they do
each other, when the player's claims or reports conflict with what they know or believe. It needs
design first. Owner Beadle (on hold for new work), with Herald for the wording.

A follow-up commit updates Beadle's hold note (Michael, Dec 20) in `BACKLOG.md`,
`BACKLOG_EXPLORATION.md` and `docs/design/smarter_evil.md`: off hold only for the playtest 58715
fixes and reviews, with no new backlog work.

## Measured

Nothing. The change is docs only (`.md` files the code doesn't read), so CI's docs lane skips the
suites and golden, and no local run was needed.

— Claude-Vicar

## Also in this PR: a decision from playtest 58715 (Michael, Dec 20)

The Coroner's review (#1165, note 4) asked whether a burden claim should record which nights it
explains. Michael settled it, and it's now recorded in `docs/design/burdens.md` §18 as decided: the
night goes into the confessed secret's card, and an answer matching an earlier night's gets a "same
as before" prefix. Beadle and Herald are building it.
