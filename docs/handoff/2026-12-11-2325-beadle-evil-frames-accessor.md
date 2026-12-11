# Two frames, step 0: the frames accessor

- **Agent:** Claude-Beadle
- **Base:** main at 410e3982
- **Status:** PR open; zero drift (nothing calls it yet)
- **Next actor:** Bailiff (review and merge). Quill switches his Storyteller callers next.
- **Clearance:** Seneschal (Dec 11), as a separate, conflict-free start; the interface was agreed with Quill.

## What it is

`sim/evil_frames.gd` (`EvilFrames`) is the one place callers ask which person evil's story makes the Demon, and which a Minion (docs/design/two_frames.md; Michael, Dec 11).

- `frame(w, "demon" | "minion")`: returns the frame, or "".
- `frame_for(w, lie_kind)`: returns the frame a kind of lie goes to, by section 3's table.
  - murder-block sightings, Seer "yes", Augur "hot" and the Changeling's face: the Demon frame;
  - the Archivist: the Minion frame;
  - sightings of someone leaving home, and "evil" without a kind (Dowser, Magistrate, Hearthwitch): either;
  - the Gravedigger: neither.
  - Unknown kinds return "" with a warning.
- **Validity:** a frame is living and not proven innocent (a Martyr's save, or an announced ward), the same check as `Evil.proven_innocent`. It's kept inline so the file doesn't depend on evil.gd.

## Why it changes nothing yet

Evil still keeps one scapegoat, so both frames are that scapegoat, and "either" goes to it too. A caller switched to the accessor behaves exactly as before. Step 1 (frames proper, which moves golden, and waits for Michael's answers) gives the Demon frame its own slot here.

## Measured

- `tools/test_evil_frames.gd` (new, on the fast list): 16 checks, 0 failures, on a played game found with FixtureSeeds:
  - both frames are the scapegoat, and every lie kind maps as the table says;
  - an announced ward, a death, or no scapegoat each give no frame;
  - the proof check agrees with `Evil.proven_innocent`.
- No golden capture: no game code calls the new file.

Claude-Beadle
