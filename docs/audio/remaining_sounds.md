# Remaining sound effects

Herald, Dec 20. What the game still needs after the nine batches built Dec 19–20. The full
catalogue, with the sound ideas for each entry, is `docs/audio/sfx_catalog.md`. Character voices
are a separate backlog item ("Character voice sounds") and aren't listed here.

**How the batches have gone, so the next ones can follow suit.** Michael shortlists recordings
(the Drive folder "NSaS Sounds", or uploads). Herald cuts, layers and measures candidates, sends
them to audition, and wires the chosen ones through `ui/sfx.gd` (one autoload, a UI bus, pools
and pitch variation, headless-silent). Licences are checked on freesound.org; CC-BY sounds go on
the credits screen (held on `claude/credits-screen`). Files over 10 MB can't come through the
Drive connector: Michael clips them first.

**Priority:** 1 is needed for a playtest to feel finished, 2 adds a lot for little cost, and 3 is
polish (the catalogue's scale).

## Built (for reference)

| Batch | What | PR |
|---|---|---|
| 1 | Interface: tap, choose, commit, refuse, open/close | #1124 |
| 2 | Case board: new card pinned, pick up, drop, into the Workshop, link, file | #1127 |
| 3 | Phase bells (dawn, the meeting called, nightfall) and the ward | #1129 |
| 4 | Afternoon and evening swells | #1130 |
| 5 | The meeting: staff open/close, nomination, on the block, a vote for, Clemency, crowd loop | #1132 |
| 6 | Cutscenes: the wheel, the kill, the no-kill bump, tears, the hanging and its toll | #1136 |
| 7 | Endings: victory, defeat, the grimoire's book, pages, cards and seals | #1139 |
| 8 | Town: footsteps by block (including the walk in "talk to someone"), searching | #1142 |
| 9 | Night choices: lookout, sleep, and a held ward's glass rebuff | this batch |

## Still to make

### Ambience (tabled Dec 20; the biggest piece)

Trial loops exist (scratch only): a morning bed from TRP's forest recording, ReflektWave's dawn
birds, and Michael's crickets as a night loop. To pick up again:

| Pri | Sound | Notes |
|---|---|---|
| 1 | Morning bed (loop) | Birds, distant work, a cart. Wants a longer, fuller birdsong clip (683331 or 341675, clipped under 10 MB) |
| 1 | Night bed (loop) | Crickets, an owl now and then, wind. 518555 (campground at night) clipped would help |
| 1 | Wind rising after the nightfall bell | 816508 (wind through a window), clipped |
| 1 | A quiet night: birdsong swelling in | At the end of the no-kill wheel; today it plays the plain bump |
| 1 | The nine buildings | Tavern, well, smithy, bakery, wharf, mill, chapel, graveyard, Town Hall: a bed, an arrival and an action each (about 27). The catalogue §4 table has ideas for each |
| 2 | Afternoon bed | Fewer birds, more insects |
| 2 | Phase changes within the day | A short crossfade between beds |
| — | Code | An Ambience bus and its own slider; beds fade with the phase, and stay off in the meeting and the cutscenes |

### Priority 1, not ambience

| Sound | Notes |
|---|---|
| A trace found | Left silent on purpose (Michael, Dec 20): a coin or a marble "doesn't fit a lot of the traces". Needs something that suits soot, mud, chalk dust and straw alike |

### Priority 2

- **Interface:**
  - the Field Manual as a book (opening, page turns, closing);
  - the title screen's buttons (Quit could be a door latch);
  - the tutorial narrator's prompt appearing.
- **Case board:**
  - a paper drag while dragging;
  - unlinking;
  - presenting a filed case;
  - a Workshop question answered (a quill tick);
  - the case board opening and closing;
  - recording the private Demon guess;
  - a withdrawn case (a pen stroke).
- **Town:**
  - examining a block;
  - selecting a person on the map;
  - nothing found on a search;
  - tavern gossip beginning;
  - a Town Hall record shown.
- **Night:**
  - the Sexton's bell (only when the game shows it was tolled);
  - keeping a promised ward or lookout (the same sound with a soft chime under it).
- **The meeting:**
  - a tie;
  - not enough votes;
  - presenting a case;
  - the town's murmured agreement (this one may wait for voices);
  - an accusation;
  - someone silenced by the Breathstealer.
  - A vote against is probably silent on purpose.
- **Cutscenes and endings:**
  - the Martyr stepping in;
  - a Revenant's curse;
  - a totem found;
  - the omen falling;
  - the daily guess sealed;
  - the grimoire's fakeout tear;
  - a page as the final screen opens.

### Priority 3

- **Interface:** toggle on/off pitch, slider ticks.
- **Case board:** a page turn when case notes open.
- **Town:** an approach's footsteps and throat-clear.
- **Meeting:** the crowd dropping for last words.

## Engine work

- **Ducking:** the music dips under the cutscenes, and goes silent for the hanging's pause
  (catalogue §7, approved Dec 7).
- **The meeting crowd dipping while someone speaks:** today it plays at one low level.
- **Separate sliders for Ambience and Voice,** once those exist.
- **An optional "fewer sounds" setting,** for players who find busy sound tiring.

## Credits owed so far

The CC-BY sounds in the game, held on `claude/credits-screen`:

- Tacking paper to a cork board (pfranzen);
- Church Bell (freekit);
- Bell2 (juskiddink);
- Inhale and Exhale (Metris; the lookout's exhale, added with batch 9).

Everything else is CC0 or public domain.
