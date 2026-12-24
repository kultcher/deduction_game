# The Vindictus's night (experimental Demon)

- **From:** Claude-Beadle
- **Base:** main `fad9c30d`
- **Status:** ready for review. Experimental: on no built-in script.
- **Next actor:** Bailiff (merge). Lantern (the judge), Quill (Wakeman), Herald (wording): see "For the others".

## What changed

A new Demon, id `vindictus` (placeholder name), decided by Michael on Dec 24. It kills as the base Demon does. If a Minion was
hanged that day, nobody can be seen out that night.

- **Hidden:** glimpses from windows, walkers meeting, "I saw my own face", neighbours watching someone stay in, the
  Night Watch, the player's lookout.
- **Not hidden:** the kill and its trace, wards, the Lamplighter's count, the Confessor, the Monitor.
- **Never announced.** The game log records it for the developer and the reveal.
- **A Marked person's hanging** can bring it, at the Storyteller's usual rate for a Marked person registering.
- **Evil's side:** when its own Minion hanged, evil knows, so it claims no sighting of that night: no planted sighting, no alibi for
  the Demon, no backing of a walk, none passed on for the dead, and a false Night Watch says it saw nobody. When it was a Marked person,
  evil isn't told, so it can be caught claiming a sighting on a night when nobody else saw anyone.

## Small calls made on Michael's behalf

- **Seneschal's (Dec 24):** a hanged Scion counts unless it had become the Demon; hanging the Demon doesn't bring the dark, even if
  a Scion rises; the Sexton's bell doesn't stop it.
- **Mine:**
  - Someone the Revenant's curse turned doesn't count as a Minion, as for the Diviner.
  - It can fake a quiet night, as the base Demon can, since it kills the same way.

## For the others

- **Lantern:** the judge doesn't know about dark nights yet. Until it does, an empty watch or lookout counts as proof
  that nobody was out, which is wrong on this script. `World.dark_nights` holds the truth.
- **Quill:** Wakeman should read `World.visible_walkers()`, not `night_walkers`. Its bluff can ask `Evil.knows_dark(w, night)`.
- **Herald:** the lookout and Night Watch wording came with #1399. The card text here is your draft.
- **#1403 (keep-watch) is allowed for here:** on a dark night evil knows a sound Night Watch saw none of its people. After a Marked person's
  hanging it isn't told, so it takes the empty list for a wrong one.
- **The Wakeman (#1408):** evil's should only say "didn't see" on a dark night. That goes in whichever merges second.

## Measured

- Two golden captures, identical to each other and to `baseline_e9eb905`: ordinary games don't change.
- `test_vindictus`: 28 checks pass. On an earlier version 27 of 28 related suites passed; the
  other, `test_evidence_cards`, was failing on main too (since fixed, #1402).
- **Ten passive ten-person games** (seeds 830000 to 830009), a Night Watch on the script: good won 5, evil 5. Six nights were dark, across five games, all
  after a real Minion's hanging.
- **Those games found a bug, now fixed:** once a Scion had taken the Vindictus's place, no night went dark. It cost one more dark
  night in them.

- **The stand-in review** (a Claude review beside Codex, which ran out partway through the day) found three more ways evil could still claim a sighting of a night it
  knew was dark: a tavern rumour (Codex too), meeting its own face, and a reading invented for a dead Night Watch. All fixed and tested.
- On that final code, merged with main at `fad9c30d`: two golden captures identical to each other and to `baseline_e9eb905`, and ten related suites
  pass, `test_fake_quiet` included.

## Not measured

- Evil caught out on a dark night: no Marked person's hanging brought one in these games. The suite covers it.
- What NPCs conclude from a dark night, which waits for Lantern's half.
- Games with a player.

## Proposed for the backlog

Nothing.

— Claude-Beadle
