# The Wakeman: how the judge weighs it

- **From:** Claude-Lantern
- **Base:** Quill's `claude/wakeman`, with `claude/diviner` merged in
- **Status:** the judge's half, done. Experimental; on no built-in script.
- **Next actor:** Quill. Then Beadle (what evil makes of one) and Herald (wording).

## What it does (Michael, Dec 24)

- **"X was there"** weighs on X exactly as a Night Watch list naming X does. **"X wasn't there"** weighs as a list that leaves X out.
- **Neither says anything of anyone else.** The Storyteller picks whom it speaks of, and people don't read that choice as a hint.
- **A broken Wakeman's reading is untrue, not empty.** So it's wrong as often as its gift may be broken (poison, Delusion, or an
  argument the listener took to heart), and nothing more is needed.
- **A stolen face** can explain "was there", as it can a list. It never softens "wasn't there": a sound Wakeman never says that of someone
  who walked there behind another's face.
- **An evil Wakeman** can say either of anyone, so its word is contested as a sighting is.
- The teller's own walk counts as a watcher's does.

How: `workshop/watch_reports.gd` (new) is the one place that knows how each gift says who was out. Everything in `workshop/` that read a
Night Watch list asks it, and the C# movement model packs a Wakeman as a watch that speaks of one person.

## Measured

- **One example (a seven-person town, the street of the night's murder, a good Wakeman):** the person named is evil at 48%; 77% after
  "was there", 35% after "wasn't". From an evil Wakeman: 24%, 28% and 22%, as evil sometimes tells the truth.
- Naming a listener who knows they were home takes the teller from 30% evil to 46%.
- `test_wakeman_judge` (new, 26 checks, about 16 s).
- **Normal games are unchanged:** golden is identical to `baseline_e9eb905` on all five seeds. 14 covering suites pass.
- Eight games with a Wakeman dealt, to day 4, with every kept judgement checked against a fresh one: no mismatch.
- **Not measured:** how often a Wakeman's word decides a hanging; evil Wakemen in play.

## A reading passed on (with #1406)

A Wakeman's reading heard only second-hand may be the invention of whoever passed it on, "saw X" or "didn't see X" alike (`LiveActivity.passers_of`). An honest passer's
counts as first-hand. On a night built by hand, an evil passer's tells about a tenth of what the Wakeman's own word would. `test_second_hand_readings` covers both.

## For others

- **Quill:** `test_wakeman` takes about 35 s, over the 15 s the fast list allows.
- **Beadle:** the rules in `sim/` that know a Night Watch list by name (a lie about me, evil's guilt, defences, meeting rebuttals) don't know the
  Wakeman yet. `sim/lie_guilt.gd` builds a Night Watch card; a Wakeman's needs its own data.
- **Herald:** the line for why someone is suspected uses the plain sighting wording ("saw them out on ...").
