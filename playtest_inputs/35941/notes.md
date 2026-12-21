# Playtest 35941: Michael's notes and routing (Dec 21)

Log: `case_35941.jsonl` (build fba5138). Coroner already has this log for the full review.
This file tracks every item from Michael's notes and who has it. Seneschal keeps the status column current.

## Presentation and UI (Herald unless noted)

| # | Item | Owner | Status |
|---|---|---|---|
| U1 | Clicking a dropdown's button while its options are open doesn't close the dropdown (thought fixed) | Herald | merged |
| U2 | Button clicks inconsistent, most visible on the new-case population picker: a quick double click opens and closes, a slow one leaves it open | Herald | merged |
| U3 | A role hint should name the roles it refers to in the VN layer and the text log (may reverse an earlier decision; check the cited comment and flag) | Herald | merged (#1216, caption) |
| U4 | Breadcrumb shortcut buttons from the zoomed view: e.g. [Visit the Square] > [Check the Town Hall Records]; also for searchable cottages | Herald | merged |
| U5 | "Search here" becomes "Search <location>" (to trace a search flow issue next playtest) | Herald | merged |
| U6 | "Scroll to bottom" button in the text log once scrolled back about two pages | Herald | merged |
| U7 | Answering a question, privately or in Taking stock: hide the player's other options (declining stays available) | Herald | merged |
| U8 | Replace "(free)" tags on answers with a badge like the contextual-option badge, with a tooltip; pitch the "doesn't use a question" look | Herald | merged (#1219, option A) |
| U9 | Transition and announcement headlines (mainly meetings) centre on the main view (map or meeting area), not the screen | Herald | merged |
| U10 | Case picker (presenting a case): shortcut button to the case board / Workshop; when no case names that person, helper text pointing to the Workshop (wording drafted for Michael) | Herald | merged |
| U11 | Unrelated evidence cards pulled into a speaker's VN card row: Agnes approached at the Tavern; accepting moved the player there and the Tavern's sighting cards joined Agnes's dialogue | Herald | merged |
| U12 | A case filed on an earlier day against Hollis showed in the case display but not in the picker (no repro yet) | Herald | merged |
| U13 | Agnes's Medium reading line cut off mid-sentence ("...I learned only that they were home at their") | Herald | merged |

## Dialogue and NPC behaviour

| # | Item | Owner | Status |
|---|---|---|---|
| B1 | Responses to an "X is good" case phrased as if the player accused X of being the Demon; needs its own lines | Herald (lines, drafts to Michael), Beadle (selection) | merged (#1221) |
| B2 | Incongruent citations in nominations and defences: Hollis nominated Nisha citing Night Watch readings that never named her; Dorian added "Isolde said it was one of the two of us" after invoking her Rumormonger reading; possibly Lian's nomination of Hollis | Beadle | merged (#1218) |
| B3 | Isolde repeated someone else's "a now-dead soul told me..." relay; a repeat should become agreement: "They told me the same thing." (Michael's wording) | Beadle (Herald for the line) | merged (#1218) |

## Investigations (no change yet)

| # | Item | Owner | Status |
|---|---|---|---|
| I1 | Merrin (good Veteran) accused two people on day 1 with no evidence: had he heard something? | Beadle | routed |
| I2 | Lian named a hanged soul as the Revenant with no curse fired ("didn't realize their lie would turn the town against them"); the town wasn't as suspicious as it should be (Lian was in a possible Delusional reading) | Lantern (suspicion), Beadle (the lie) | routed; Coroner's first read below |
| I3 | Evil a little blatant: "Obviously this is the evil team voting" lines and spammed night sightings. Outlier or a small adjustment? | Beadle | routed |

## Decisions recorded the same day

- #1209 (3.3): option 2, evil invents for the dead who never claimed publicly.
- #1186: option (b), the seed-card reweighting is accepted as an approximation.
- Backlog: Lantern's "evil's invented content echoing a public claim shouldn't count as a lucky hit" [open], owner Lantern.
- Backlog (Exploration): Storyteller control over trace types, or an algorithmic limit to avoid too many scent traces.

## Coroner's notes (Michael has asked Coroner to hold its own routing during his deeper dive)

- I2: the cases against Lian were persuasive on their own. Case #131 convinced Nisha at 91% and Isolde at 92%, and both judged Lian's reading only 3–5% likely true. Their overall belief that Lian was evil still rose only from 13% to 18%. The cause: Hollis poisoned Isolde on night 1, and her false Rumormonger reading "one of Lian and Dorian is Delusional" let listeners explain Lian's false readings as Delusion. Poisoning Dorian on night 2 kept that doubt alive. Coroner reads this as an understandable wrong belief, not a bug.
- Not yet traced (Lantern): for three good listeners, the night cards read together count *against* Lian being evil, although they include the player's lookout seeing Lian out on a kill night.

## Argon's analysis (Michael's session with Argon): `argon_analysis.txt`

Passed as context to the owners of the items it touches:
- I2 (Lantern):
  - The town's suspicion score floors at 0, hiding headroom. Isolde's poisoned Rumormonger reading roughly halves Lian's and Dorian's chance of being evil, yet both show 0 suspicion. Nisha shows the same, although her own Psychologist reading flagged that Rumormonger reading.
  - A Gravedigger naming a hanged soul as a Minion earns trust from everyone who voted, even a Revenant claim when no curse fired.
  - The player's case on Dorian added nothing for good listeners, and its lookout card pushed Odette to hang Dorian.
- B2 (Beadle): the likely cause of Hollis's off-target citation. After rewriting his Night Watch reports, his cover still cited the old cards naming Nisha.
- U13 (Herald): the cause of Agnes's cut-off line. "on their last night" loses "last night" in the ordinal-night rewrite. Also new: a grammar glitch in Lian's podium defence, "Home all on the first night."
- Routed to Beadle (Michael, Dec 21: never fire the self-doubt line for a Veteran): Odette, a Veteran who survived the Demon's attack, says "something's been tampering with my gift" (38% self-doubt). The wording reads oddly for a Veteran.

## Beadle's report (Dec 21)

- B2 and B3 fixed on `claude/beadle-35941-fixes`. Also fixed there: Lian's window sighting was spoken for the third night but carded as the fourth. B1's line choice is with Herald (`dialogue_presentations.gd`).
- I1: Merrin is the Warden. He'd heard nothing; the meeting's silence check made a low-composure soul accuse twice. Working as designed.
- I2: a random Minion frame. Lian missed the roll to notice the risk. A hanged soul can be a Revenant without a curse.
- I3: the "Obviously this is the evil team voting" line wasn't found (Michael to point to it). Sightings: 4 of evil's 5 made-up ones hit Odette, after each of her public denials.
- Proposed for the backlog, awaiting Michael: (1) [tentative] a planter cooldown after a public denial; (2) [tentative] Gravedigger frames pick the Revenant rarely, or never when no curse fired; (3) [open] one bare accusation per soul per meeting in the silence pass.
