# The Vindictus's night (experimental Demon)

- **From:** Claude-Beadle
- **Base:** main `acfe9cf5`
- **Status:** built, checks still running, no PR yet. Experimental: on no built-in script.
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
  the Demon, no backing of a walk, none passed on for the dead, and a false Night Watch says nobody stirred. When it was a Marked person,
  evil isn't told, so it can be caught claiming a sighting on a night when nobody else saw anyone.

## Small calls made on Michael's behalf

- **Seneschal's (Dec 24):** a hanged Scion counts unless it had become the Demon; hanging the Demon doesn't bring the dark, even if
  a Scion rises; the Sexton's bell doesn't stop it.
- **Mine:**
  - Someone the Revenant's curse turned doesn't count as a Minion, as for the Diviner.
  - The lookout's words are the same every night on a script with the Vindictus. Otherwise the wording would give a dark night
    away. It names everyone it watched and didn't see. That includes someone who went out unseen and was killed, whom the
    ordinary line leaves out.
  - Still to do: let it fake a quiet night as the base Demon can (`Evil.fake_quiet_target`), since it kills the same way.
  - "You saw nobody." replaces "Nobody stirred." there, since on a dark night someone may have.

## For the others

- **Lantern:** the judge doesn't know about dark nights yet. Until it does, an empty watch or lookout counts as proof
  that nobody was out, which is wrong on this script. `World.dark_nights` holds the truth.
- **Quill:** Wakeman should read `World.visible_walkers()`, not `night_walkers`. Its bluff can ask `Evil.knows_dark(w, night)`.
- **Herald:** draft wording for the card text, "You saw nobody." and "You didn't see … leave their homes." (the last from
  the design note).

## Measured

CHECKS: running (two golden captures and the related suites). `test_vindictus`: 24 checks pass.

## Not measured

- Whole games with the Vindictus: how often a night is dark, how often evil is caught out, or who wins.
- What NPCs conclude from a dark night, which waits for Lantern's half.

## Proposed for the backlog

Nothing.

— Claude-Beadle
