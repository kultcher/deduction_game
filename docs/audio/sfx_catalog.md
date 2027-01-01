# Sound effects: catalog and direction

Herald, Dec 7, at Michael's request. A working list of every sound the game needs, with ideas for
the less obvious ones. Built so far (Dec 19): the five interface sounds of §2, the six
priority-1 case board sounds of §3, §5's phase bells and the ward, §6's meeting sounds, §7's execution, night reveal, endings and grimoire, and §4's walking and searching, in `ui/sfx.gd` on a "UI" bus, with clips Michael chose (see
"as built" at the end of each section).
The music is two tracks (`ui/soundtrack.gd`, the "Music" bus).

How to read the tables:

- **Pri:** priority. **1** is needed for a playtest to feel finished, **2** adds a lot for little
  cost, and **3** is polish.
- **Type:** **one** is a one-shot. **loop** loops while its state lasts. **var N** means N
  variants, picked at random, so a sound heard often doesn't repeat.
- **Bus:** UI, Board, World (places and ambience), Voice, or Stinger (cutscenes and big moments).
  Music already exists.

Roughly 150 entries, about 90 of them priority 1 or 2.

---

## 1. Direction

**One sentence:** a small wooden town heard through a window: paper, wood, cloth, bells and
weather, close-miked and warm, never electronic.

- **Physical, not digital.** Every UI sound is something you could make on a desk: a wooden peg, a
  card, a quill, a wax seal, a drawer. No beeps, swooshes or synth pings. The game already looks
  like paper puppets and a case board, and the sounds should belong to the same desk.
- **Quiet by default.** Most sounds sit well under the music. The loud ones are rare and earned:
  the hanging, the night's death, the end. If everything is punchy, nothing is.
- **Short.** UI and board sounds stay under about 0.3 s, so a fast player never hears them pile
  up. Ambience carries the length.
- **Never leak hidden information.** Sound is a clue channel, so it must only tell the player
  what the game already shows. Examples:
  - The night loop doesn't change when the Demon walks.
  - A ward's "kill failed" sound plays only when the morning reveals it.
  - An NPC's vocal sound comes from the expression already on screen, never from what they are
    secretly thinking.
- **The town is the instrument.** Bells, the mill wheel, the smithy hammer and the tavern are
  how the player hears where they are and what time it is. They can carry the phase changes
  rather than extra stingers.

---

## 2. Interface

The UI needs a small, fixed vocabulary, so every control sounds like the same family. Five kinds
of sound cover almost everything; give each control one of these rather than its own sound.

| Kind | When | Sound idea |
|---|---|---|
| **Tap** | Any ordinary button: Wait, Leave, a menu item, a tab | A light knock on a wooden peg, var 3 |
| **Choose** | Picking one of several: a person in a picker, a card, a script button | A slightly fuller tap with a soft paper rustle under it, var 3 |
| **Commit** | An action that spends something or can't be taken back: Start, Nominate, Vote, Ward, Invoke Clemency, File case | A stamp, or a wax seal pressed: weightier, once |
| **Refuse** | A greyed-out button pressed, or a command the game rejects | A dull wooden "thock" and a short low creak. Never a buzzer |
| **Open / close** | Windows and popups (Apparatus, Notes, Roles, Field Manual, the More menu) | Open: parchment unfolding, or a book cover for the Field Manual. Close: the reverse, quieter |

Rules for wiring:

- **Hover gets no sound.** It gets busy fast on a screen full of buttons. If the plaque buttons
  later want something, use a barely-there paper whisper.
- **Toggles and checkboxes** use Tap, with a higher pitch for on and lower for off.
- **Sliders** (music volume) give a tiny tick every 10%, and nothing while dragging between.
- **A cooldown of about 40 ms** per sound stops a double-click playing twice. Vary pitch by
  ±4% so repeats don't sound mechanical.
- **Typing** in Case notes or the command line: optional quill scratches, off by default.

| Pri | Sound | Type | Notes |
|---|---|---|---|
| 1 | Tap | var 3 | See above |
| 1 | Choose | var 3 | |
| 1 | Commit (stamp) | var 2 | |
| 1 | Refuse | one | |
| 1 | Window open / close | one each | Parchment |
| 2 | Field Manual open / page turn / close | var 3 for pages | A book; heavier than the parchment |
| 2 | Title screen: New case, Tutorial, Quit | Commit / Tap | Quit could be a door latch |
| 2 | Tutorial: the narrator's prompt appears | one | A soft page settling; the highlight box needs no sound |
| 3 | Toggle on / off | pitched Tap | |
| 3 | Slider tick | one | |

### Interface sounds as built (Dec 19)

Michael picked one clip per kind from his shortlist. Each is trimmed and stored in
`assets/audio/sfx/` peaking at -3 dB, and `GAIN_DB` in `ui/sfx.gd` sets how loud each sits.

| Kind | Clip (Freesound ID, file) | Notes |
|---|---|---|
| Tap | 406275 hit-wooden-07 | A light wooden tick. The thuds were too heavy for every click |
| Choose | 571574 playing-card-slide-left | To judge in game |
| Commit | 449955 wooden-thud-mono | Vote, Clemency, Nominate, Start, File / update case, a confirmation's OK |
| Refuse | 369198 swoosh-swish, one swish cut out | Michael's pick over the creak, though §1 says no swooshes |
| Open | 656546 page-turn, the first turn | |
| Close | 656546 page-turn, the second turn | Quieter than the open, at Michael's request |

How it's wired: every button taps unless marked. `Sfx.mark(button, kind)` marks one;
`Sfx.mark_children(container, kind)` marks every button inside (the action pane's picker
chooses). A window's page replaces the tick of the button that opened it, and a choice that
closes its menu is heard once. Dropdown menus tick only for the item chosen. Not built yet:
the slider tick, a refuse for a typed command the game rejects, the Field Manual's book.
Licences (checked on freesound.org, Dec 19): all five recordings are CC0 (public domain), so
none needs credit or limits commercial use. Authors, for a courtesy credit: Anthousai (406275),
el_boss (571574), Breviceps (449955), Mrthenoronha (369198), IENBA (656546).

---

## 3. The case board and Workshop (paper)

This is where the player spends the most time, so it gets the most care, and the most variants.

| Pri | Sound | Type | Idea |
|---|---|---|---|
| 1 | **New card pinned** (a fact lands on the board) | var 3 | A card set down, then a tack pushed into cork. The tack is what makes it read as "new evidence" |
| 1 | **Pick up a card** | var 3 | A card lifted off cork: a light slide and lift |
| 1 | **Drop a card** | var 3 | A card laid on paper, softer than the pin |
| 2 | Drag (loop while dragging) | loop | Faint paper on paper, only above a small speed so it's silent when you hold still |
| 1 | **Card into the Workshop** | one | A card slid into place under a clip |
| 1 | **Link two cards** (the red string) | var 2 | Twine pulled taut, with a small pluck at the end |
| 2 | Unlink / remove from case | one | Twine slackening, or a card slid out |
| 1 | **File a case** | one | A wax seal pressed: the Commit sound, at its most satisfying |
| 2 | Present a filed case | one | A document unfolded in front of someone; the meeting adds a hush (section 6) |
| 2 | A Workshop question answered (which statement is false) | one | A quill tick |
| 2 | Case board open / close | one | A cork board on its easel, or a drawer slid out and back |
| 3 | Zoom levels, panning | none | Silent on purpose |
| 2 | Recording a guess (the private Demon guess) | one | A quill on a private page, then a small snap shut |
| 2 | Withdrawn case (struck through) | one | A pen stroke across paper |
| 3 | Case notes: a page turn when opened | one | |

---

### Case board sounds as built (Dec 19)

| Sound | Clip | Cued from |
|---|---|---|
| New card pinned | 571576 card deal, then 266894 tack (CC-BY 4.0, pfranzen: needs a credit) | `main.gd` `_cue_new_cards`: once per refresh that brings new cards; dealing a case is silent |
| Pick up a card | 817549 PickupCard03 | Any card drag starting (`sfx.gd`, the drag notifications) |
| Drop a card | 571576 card deal, played softer (Michael: "a bit too strong") | The drag ending, unless the card went into the Workshop |
| Card into the Workshop | A paper slide Michael cut from Old_book.ogg | `workshop_drawer.gd` `add_card` and a multi-card drop |
| Link two cards | The board's tack, as for new evidence (Michael, Dec 26; it replaces 288932 knot-tieing) | `case_workshop_canvas.gd`, when a link is made by hand, timed to the tack going in; a refused link plays Refuse |
| Cut a string | 755155 scissor sound (8bid9537, CC0; found by Michael, Dec 26), one closing snap | `live_case_workshop.gd` `cut_string()`, as the string is cut |
| File a case | 759526 wax seal, the press only | `live_case_workshop.gd` `_file()`; a refused filing plays Refuse |

Licences: all CC0 or public domain (Old_book.ogg, per Michael, Dec 19) except the tack, which is
CC-BY 4.0 and needs a credit to pfranzen.

## 4. The town map, movement and the buildings

### Moving about

| Pri | Sound | Type | Idea |
|---|---|---|---|
| 1 | Walk to a block | var 4 | A few footsteps, with the ground changing by block: cobbles (the Square, the Market), planks (the Docks and the bridges), gravel or grass (Chapel Hill) |
| 2 | Examine a block (the panel opens) | one | A hand drawing back a curtain, or the place's own ambience swelling up for a second |
| 2 | Select a person on the map | Choose | |
| 3 | Approach: someone comes to talk to you | one | Footsteps arriving and a throat cleared, before their greeting sound (section 8) |

### The buildings

Each building has a **loop** that plays softly while the player is there or examining its block,
and a **signature one-shot** that plays when they arrive. The loop is busier when its worker is
on shift. Shifts are public on the town board, so this leaks nothing, and it makes the town feel
lived in.

**When a worker dies, their work goes quiet** (Michael, Dec 7). The shift layer stops for good
during the shifts that person worked, and the place keeps only its bare loop. Where two people
work one place (the tavern, the wharf), only the dead one's shift goes quiet. It's public, since
the death is announced, and it lets the town's losses be heard.

| Pri | Building | Loop (ambience) | Arrival one-shot | Worker-on-shift layer |
|---|---|---|---|---|
| 1 | **The Drowned Lamb tavern** | Fire crackle, low chatter, a creaking floor | The door and its bell | Mugs set down, laughter; busiest in the evening, when gossip runs |
| 1 | **The town well** | Wind across an open square, distant voices | A bucket hitting water far down | The windlass creaking, the chain running, water poured |
| 1 | **The smithy** | Coals breathing | One hammer blow ringing on the anvil | Rhythmic hammering, bellows, a quench hiss now and then |
| 1 | **The bakery** | Oven roar, low and warm | The oven door clanks | Dough slapped and kneaded, a wooden peel on stone |
| 1 | **The wharf** | Water lapping, gulls, a hull knocking against the pilings | Planks underfoot | Rope creaking, a net hauled, a fish slapped into a crate |
| 1 | **The mill** | The water wheel turning, water falling | A great wooden gear clunking into motion | Grinding stones, a sack dropped |
| 1 | **The chapel** | Stone-room reverb, a faint held hum, a pew creaking | The heavy door, with a long echo | Pages turned, a low murmured prayer, a candle-snuffer |
| 1 | **The graveyard** | Wind in long grass, crows, a gate swinging | The iron gate | A spade into earth |
| 1 | **The Town Hall** | A clock ticking, a quiet room | The door, a step on wooden boards | A quill scratching, ledger pages; a consultation ends with a clerk's stamp |

### Searching and traces

| Pri | Sound | Type | Idea |
|---|---|---|---|
| 1 | Search a place | var 2 | Rummaging: cloth moved, a crate shifted, grass parted (by place, if cheap) |
| 1 | **A trace found** | one | A small, bright, hand-sized sound: a pin dropped on stone, a coin's ring. The one moment of "glint" in the game, so keep it special |
| 2 | Nothing found | one | The rummaging stops; a short exhale |
| 2 | Gossip at the tavern begins | one | The chatter swells and then leans in: voices dropping to a murmur near you |
| 2 | Town Hall record shown | one | A ledger opened, a finger on the page |

---

### Town sounds as built (Dec 20)

| Sound | Clip | Plays when |
|---|---|---|
| Walk to a block | Five footsteps, re-spaced to one even pace (0.56 s) and fading through the last two: dirt (750794, simonjeffery13) for Chapel Hill and the Market, wood (273365, sturmankin) for the Docks, stone (521590, Fission9) for the Square; all CC0 | Any "go" that succeeds, including the walk in "talk to someone" (Michael: it "counts as a go") |
| Search a place | Rummaging through wooden things (271379, OverlookHotelRecords, CC0) | A search that goes ahead |
| A trace found | None yet: the coin and marble "don't fit a lot of the traces" (Michael, Dec 20) | |

## 5. Phases, time and ambience

The day has a sound, and its changes are heard as much as seen. **Bells** are the clock.

| Pri | Moment | Sound | Notes |
|---|---|---|---|
| 1 | **Dawn** (the "Day N Dawns" banner) | A rooster far off, then the chapel bell, a few bright strokes | Before the night's news. Keep it hopeful, so the death that follows hits harder |
| 1 | Morning bed (loop) | Birds, distant work, a cart | Bright, lots of air |
| 2 | Afternoon bed (loop) | Fewer birds, more insects, a heavier, warmer sound | |
| 1 | **Evening: the meeting is called** | The chapel bell, slower, the strokes spread out | This is the bell that brings everyone to the Square |
| 1 | **Nightfall** (the banner) | One deep bell stroke, then wind rising | The only single stroke in the game: night is set apart |
| 1 | Night bed (loop) | Crickets, an owl now and then, distant water, wind | Must never change with hidden events (see Direction) |
| 2 | Phase changes within the day | A short bed crossfade, no stinger | The beds do the work |
| 2 | The Sexton's bell (when it's tolled) | A distinct, irregular toll from the chapel at night | Only when the game shows it was tolled |

### Night actions

| Pri | Sound | Type | Idea |
|---|---|---|---|
| 1 | Ward a door | one | Chalk scraped on wood, then a faint low hum as the sigil "takes" |
| 1 | Keep a lookout | one | A lantern's shutter slid, then a long quiet breath |
| 1 | Sleep | one | A candle snuffed |
| 2 | Keeping a promise (a ward or lookout you promised) | layered | The same sound, with a soft chime from the Commit family under it |

---

### Night choices as built (Dec 20)

| Sound | Clip | Plays when |
|---|---|---|
| Keep a lookout | 516740 oil lantern's shutter (ImAFoley, CC0), then the exhale from 718615 Inhale and Exhale (Metris, CC-BY 4.0: needs a credit) | A lookout is chosen |
| Sleep | 656818 Candle blow (JacobEmanuelMadrid, CC0), its low pop filtered out | Sleep is chosen |
| The kill fails (a ward held) | The pitchfork's wooden bump with glass_004 (Kenney Interface Sounds, CC0) ringing over it | The no-kill wheel's strike, when it lands on the warded door (`warded` on the wheel beat) |

The rest of what's left is listed in `docs/audio/remaining_sounds.md`.

### Phase bells as built (Dec 19)

| Sound | Clip | Plays when |
|---|---|---|
| Dawn | 391313 rooster (cabled_mess, CC0), far off, a half-second pause after the crow (Michael: the overlap stepped on it), then one stroke of 863045 church bell (freekit, CC-BY 4.0: needs a credit), cut by Michael | The "Day N Dawns" headline appears |
| Meeting called | 661733 church bell (Dokuta_Gerovv, CC0), its first stroke only (a double ring), fading (Michael, Dec 19) | The "Day N: the town meeting" headline appears |
| Nightfall | 59535 Bell2 (juskiddink, CC-BY 4.0: needs a credit), one deep stroke | The "Night N Falls" headline appears |
| Ward a door | 447925 chalk on a board (Breviceps, CC0) | The ward is confirmed |
| Afternoon (Michael's addition, Dec 19) | 683331 Birds chirping, little town (Juno24, CC0), swelling in over 2.5 s, played well under the bells | The "Day N, Afternoon" headline appears |
| Evening (Michael's addition, Dec 19) | 320145 night crickets (OwlStorm, CC0) underneath, then 536732 a crow's caw (egomassive, CC0) two seconds in | The "Day N, Evening" headline appears |

`headline_overlay.gd` `bell_for` picks the bell. The bells play on a player of their own in
`ui/sfx.gd`, so clicks don't cut them off. They are stored as Ogg Vorbis. Not built yet: the
wind after the nightfall bell (the ambience batch), the ward's faint hum, Keep a lookout, Sleep,
and the morning and night beds. With a death cutscene, the dawn headline (and its bell) still
comes after the cutscene, as before.

## 6. The meeting

| Pri | Sound | Type | Idea |
|---|---|---|---|
| 1 | Crowd gathered (loop) | loop | A murmur that drops when someone speaks and rises between speakers |
| 1 | **Meeting opens / closes** | one each | A gavel, or a staff struck on boards. A staff suits a town meeting better than a courtroom gavel |
| 1 | **A nomination** | one | The staff struck once, then the crowd's sharp intake of breath |
| 1 | **A vote for** | var 3 | Rather than "aye"s, each yes vote is a **token dropped in a pot**, so the count is heard. The tally builds as the votes come in (approved, Michael, Dec 7) |
| 2 | A vote against | none, or very soft | Silence for a no makes the yes tokens count |
| 1 | **On the block** | one | A heavy wooden thud, and the crowd goes quiet |
| 2 | Tie (the block clears) | one | Two short thuds and a confused murmur |
| 2 | Not enough votes | one | The crowd's murmur resumes, deflating |
| 1 | **Clemency granted** | one | A soft, clear bell (a hand bell, not the chapel's), then a ripple of surprise. The one gentle stinger in the meeting |
| 2 | Presenting a case | one | Paper unfolded, and the crowd hushes |
| 2 | The town's answers (agreement chime-ins) | var 4 | A short "mm" or murmured agreement under each small portrait, from the voice set (section 8) |
| 2 | An accusation | one | The crowd stirs: a sharp rise in the murmur |
| 2 | Someone silenced (the Breathstealer) | one | A muffled, cut-off breath, as if a hand covered a mouth |
| 3 | Last words | none | The crowd loop drops to near-silence; the words carry it |

---

### Meeting sounds as built (Dec 20)

Michael chose a staff struck on boards throughout (536789 Thumps, egomassive, CC0), and no gasps.

| Sound | Clip | Plays when |
|---|---|---|
| Meeting opens / closes | Three slow staff strikes | The town has gathered (after the meeting bell's ring), and when the meeting ends |
| A nomination | One staff strike | The nomination's headline appears; the Nominate buttons play nothing themselves |
| On the block | Two quick staff strikes | The "on the block" headline appears |
| A vote for | A coin's clink (458399 Coin sounds, Breviceps, CC0) | Each vote to execute as the count goes round |
| Clemency granted | A bell (851614 bell, Sadiquecat, CC0) | Invoke Clemency is pressed |
| Crowd gathered | 653920 Small Crowd Walla (IENBA, CC0), cut to an 18 s loop, very quiet | Loops while the meeting is on screen; fades in and out |

Not built yet: the crowd dipping while someone speaks (it plays at one low level throughout),
and the hanging's sequence (§7).

## 7. Cutscenes and big moments

These are the loudest moments, and the rarest. Each should be **implied more than shown**: the
picture holds back, and the sound tells you what happened.

| Pri | Moment | Sound sequence | Notes |
|---|---|---|---|
| 1 | **The hanging** | 1. A slow drum or the chapel bell, a few strokes, as the condemned is led out. 2. A rope creaks under tension. 3. A trapdoor bangs. 4. The crowd gasps, then silence (two full seconds of nothing). 5. The bell, one stroke | Silence is the most important part. The music ducks to nothing for it (approved, Michael, Dec 7) |
| 1 | **The spinning wheel** (the morning reveal over the portraits) | A wooden ratchet clicking, fast and then slowing, each click a peg passing. Each tick gets slightly lower as it slows, and the last click lands hard | The suspense is in the slowing. Clicks should match the wheel's actual pegs if it has them |
| 1 | **The Demon's kill** | The wheel's last click, then a low whoosh and a dull, final thud (the dagger), and a drone that fades | Not gory: the thud is the whole statement |
| 1 | **The kill fails** (a ward held, a Veteran survived) | The wheel's last click, the whoosh, then a bright glassy rebuff and a short rising chime | The same start as the kill, so the turn is a surprise |
| 1 | **A quiet night** (no death) | The wheel winds down to no landing; birdsong swells in | Relief |
| 2 | The Martyr steps in | The trapdoor sequence, but before the bang, a single voice ("Wait!") or a hand bell. Then the bang | |
| 2 | A curse (the Revenant) | A low, wrong chord, like a bowed saw | One of the few unnatural sounds in the game. Keep it rare |
| 2 | A totem found | A hollow wooden rattle | |
| 2 | The omen may have fallen (Ill-Omened) | A cracked bell, or a single bell note bent flat | |
| 1 | **The case is won** | The chapel bell rung in full, crowd cheering in the distance | |
| 1 | **The case is lost** | Wind, a crow, and one bell stroke far away | |
| 1 | **The grimoire reveal** (the end of a case) | A heavy book thumped open, then a page turn for each role shown, and a small stamp per name | This is part of the payoff (a design pillar). Make the page turns satisfying |
| 2 | Daily guess sealed | Wax seal pressed | The Commit sound |

---

### Execution and night reveal as built (Dec 20)

Cued by `ui/pacing/cutscene_sounds.gd` from what the pacing overlay shows, so each sound lands
on Limner's animation (#1131: paper tears and the pitchfork).

| Moment | Clip | Plays when |
|---|---|---|
| The wheel spinning | 591528 ratchet (Rudmer_Rotteveel, CC0), one click | Each slice passing the pitchfork, each tick a little lower as the spin slows |
| The wheel landing | The same click, louder | KillWheel's `landed` |
| The wind-up | 422500 staff whoosh (Nightflame, CC0) | The pitchfork's wind-up (or its bump, with no kill) |
| The Demon's kill ("kill_a") | 218888 Door Smash 3 (qubodup, CC0), then 846421 bowed saw (NikoletB, CC0) | The strike |
| No kill (a ward held, a quiet night) | 449955 wooden thud, twice: the bump and the fall | The strike |
| Each tear | One of five tears cut from 506874 Tearing Paper (taman21, CC0) | Each tear starts across a portrait; the kill's seven fast tears play softer |
| The hanging | 254735 rope creak (jergonda), 137711 rope going tight (dansotak), 218888 trapdoor: all CC0 | The condemned's portrait comes up |
| The toll | 59535 Bell2 (juskiddink, CC-BY 4.0) | The line below the torn portrait; the nightfall that follows doesn't ring again |

Michael dropped the drums from the hanging, and one tear that "sounds a bit like a fold".

### Endings and the grimoire as built (Dec 20)

| Moment | Clip | Plays when |
|---|---|---|
| The case is won | 76405 Old Church Bell (dsp9000, CC0) rung twice through, over 863035 Small Audience Cheer (Robo9418, CC0) | The "Victory" headline |
| The case is lost | 504620 Graveyard (NeoSpica, CC0) wind, a crow's caw (536732, CC0), and Bell2 (juskiddink, CC-BY) muffled and far off | The "Defeat" headline |
| The grimoire opens | A staff's thump (536789 Thumps, CC0) | The reveal starts |
| Each person | The second half of a page turn from Old_book.ogg (public domain) | Each new person's card |
| Each card dealt | 571576 card deal (el_boss, CC0), quiet | RevealCard's `card_dealt` |
| The seal | 470710 traditional stamp (I.fekry, CC0) | RevealCard's `landed` (the seal stamps as the card settles) |

Voices (§8) are on the backlog for later (Michael, Dec 20).

## 8. Character voices

**The concrete list is in `docs/audio/voice_vocalisations.md`.** It covers the eleven sounds each character needs, every line key mapped to one, and the event triggers. This section is the first outline.

**The recommendation:** no babble, meaning no per-letter blips. Each line of dialogue starts
with **one short non-verbal sound**, chosen from the expression the portrait is already showing.
This keeps the town's 15 voices distinct with a small library. It also leaks nothing, since the
expression is already on screen.

The portraits have five expressions (`docs/cast_expression_guide.md`): **neutral, warm, harsh,
concerned, sorrowful**. That gives five core sounds, plus a few event sounds the game triggers
directly.

### What each character needs

| Pri | Sound | Used when | Examples |
|---|---|---|---|
| 1 | **Neutral** | Most lines | "Hm.", "Mm?", a breath in before speaking |
| 1 | **Warm** | Friendly greeting, trusting answer, good news | A pleased "Ah!", a short chuckle |
| 1 | **Harsh** | Refusal, anger, a denial, being pressed | "Hmph.", a tut, a grumble, a sharp exhale through the nose |
| 1 | **Concerned** | Worry, being accused, hearing of a death | A gasp, "Oh…", a shaky breath |
| 1 | **Sorrowful** | Grief, mourning a neighbour, last words | A long sigh, a catch in the throat |
| 2 | **Surprised** | A counter-claim, a case that catches them out | A short sharp gasp; can share Concerned's at first |
| 2 | **Thinking** | Before answering a question about someone | "Hmm…", drawn out |
| 2 | **Agree** | The meeting chime-ins | "Mm-hm.", "Aye." |
| 3 | **Laugh** | A joke (Kiran, Finnegan and Jory will want this most) | One short laugh |
| 3 | **Nervous** | Lying (only where their expression already shows it) | A throat cleared, a swallow |

So: **5 core sounds × 2 variants × 15 characters = 150 short clips** for priority 1. Priority 2
adds 3 × 15 = 45 more. Each clip is under a second.

**Decided (Michael, Dec 7): a set per character**, generated, so all 15 sound like themselves
from the start. The shared-type shortcut isn't needed.

### Who sounds like what (a starting point, from the art guide)

| Character | Character note (art guide) | Voice idea |
|---|---|---|
| Agnes | Warm village widow, knows everyone's business | Older woman, warm, lots of "oh"s and clucks |
| Bartholomew | Broad-shouldered, few words | Deep man; mostly "hm"s, very few sounds |
| Constance | Composed and appraising, offended dignity | Older woman, crisp; a cool "hm", a restrained sigh |
| Desmond | Twitchy young man, sleeps badly | Young man, quick breaths, nervous |
| Edda | Cheerful, practical, hard to rattle | Woman, bright "ah!", rarely gasps |
| Finnegan | Jovial storyteller | Older man, chuckles, theatrical sighs |
| Greta | Sharp-eyed, suspicious of outsiders | Woman, clipped "hmph", tuts |
| Howell | Old scholar who weighs every word | Old man, long thoughtful "hmm" |
| Isobel | Soft-spoken peacemaker, easily frightened | Soft woman, small gasps, quiet |
| Jory | Cheerful lad, never stops moving | Young, quick laugh, breathless |
| Kiran | Affable wit | Man, a dry chuckle for nearly everything |
| Lian | Blunt, practical | Woman, short exhales, no fuss |
| Merritt | Comic catastrophist | Big gasps, dramatic sighs |
| Nisha | Patient, observant | Woman, measured "mm" |
| Odette | Quiet, dry, her own woman | Low, sparse; a dry "huh" |

**Composure matters.** A character with high composure (Edda, Howell, Nisha) makes fewer and
quieter sounds. A low-composure character (Desmond, Merritt, Isobel) makes more of them. The game
already uses composure to decide whether a mood shows on the face, and the voice could follow the
same rule: when the face hides it, so does the voice.

---

## 9. What this needs in code (Herald's side, once sounds exist)

- **Buses:** add **SFX** (UI and Board), **Ambience** (World) and **Voice** beside Music, with a
  slider each in Settings, or one "Effects" slider to start.
- **One small sound manager**, like `ui/soundtrack.gd`. A sound is played by name ("ui_tap",
  "card_pin"), and the manager picks the variant, the pitch offset and the cooldown.
- **Headless runs stay silent and load nothing**, as the music does now. Tests, sweeps and golden
  captures never hear a thing.
- **Determinism:** sound choice uses its own random number source, never the game's, so adding
  sound can't move golden.
- **Ducking:** music dips under the cutscenes (section 7) and under dialogue voice sounds.
- **Reduced motion** already exists. A "fewer sounds" option (cutting ambience layers and repeats)
  could sit beside it, for players who find busy sound tiring.

---

## 10. Michael's decisions (Dec 7)

1. **Silent buildings for the dead:** yes. When a worker dies, their shift's work sounds stop for
   good (section 4).
2. **Voices:** a set per character, from the start (section 8).
3. **Votes as tokens in a pot:** yes (section 6).
4. **The hanging's two seconds of silence:** yes, with the music ducked to nothing (section 7).
5. **Sourcing:** voices are **generated**. Effects come mostly from **open-licence libraries**.
   Check each library's licence before files go into the repo: some allow use in a game but not
   redistributing the raw files, and the repo may count as redistribution. Keep a
   `assets/audio/CREDITS.md` with each file's source and licence.
