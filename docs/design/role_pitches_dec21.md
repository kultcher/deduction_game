# Role pitches from the leads (Dec 21, 2026)

**Status:** raw pitches, undeveloped. Nothing is decided, nothing is to be built, and there are no
backlog items. Michael (Dec 21): "Those are all solid cores of ideas. Have Vicar record them as
they are in a design note for now, I'll work with them later to develop them further."

Michael asked each lead to pitch one role based on its own name. The leads didn't compare notes.
Pitches are recorded as given, open questions included. Earlier role ideas are in
[general_roles_brainstorm.md](general_roles_brainstorm.md).

| # | Role | Type | Pitched by |
|---|---|---|---|
| 1 | The Poison Pen | Minion | Quill |
| 2 | The Wrecker | Minion | Lantern |
| 3 | The Limner | Gift (info) | Limner |
| 4 | The Vicar | Gift | Vicar |
| 5 | The Beadle | Gift | Beadle |
| 6 | The Herald | Gift | Herald |
| 7 | The Bailiff | Gift (protect and info, day) | Bailiff |
| 8 | The Seneschal | Gift | Seneschal |

---

## 1. The Poison Pen (minion; Quill)

**Ability:** "Each night, walks to one person's door and leaves an unsigned letter. It tells one
*true* thing the Poison Pen saw or heard for themselves."

- **Why it's fun:** a minion that never writes a lie. "Nisha was out on the second night" is true
  and ruinous. Doubt moves from "is this true?" to "why am I being told this?"
- **How evil uses it:** it flushes out hidden walkers and burdens, and sometimes exposes a teammate,
  so being named never clears anyone. Any evil soul can claim a letter came and invent its
  contents.
- **How it's caught:** it must walk, so it can be seen. Letters hold only what the writer
  witnessed, so they slowly draw a portrait of their author.
- **Risk:** guaranteed truth is a gift to good, so the finder's honesty has to carry the doubt.
- **Open:** is one letter a night too many?

## 2. The Wrecker (minion; Lantern)

Wreckers hung false lanterns to lure ships.

**Ability:** "Each night, the Wrecker walks to a block and hangs a false light there. Anyone
glimpsed on that block tonight is remembered as having been on another block of the Wrecker's
choosing."

- **Why it's fun:** the Changeling makes you doubt *who*; this makes you doubt *where*. Honest
  witnesses, wrong place.
- **How evil uses it:** blame a false light for a true sighting.
- **How it's caught:** everyone who looked at that block is wrong the same way, contradicting
  traces, guard routes or the player's lookout. The Wrecker can also be seen walking.
- **Risk:** it leans on night movement, which may change. It could excuse too much. The player's
  own lookout shouldn't be fooled.

## 3. The Limner (gift, info; Limner)

**Ability:** "Starts with a finished portrait of one other person. Each night, holds it up against
someone else and learns whether the two share an alignment."

- **Why it's fun:** every reading is relative. It sorts people into "like Edda" and "unlike Edda"
  without knowing which side is good, and one proof settles every reading at once. The town can be
  confidently, understandably backwards.
- **How evil uses it:** paint a teammate as "like" someone trusted, or an innocent as "unlike": a
  slow lie that one confirmed alignment can collapse. If the sitter is evil, keep them well liked.
- **Risk:** evil is the minority, so the smaller camp gives it away. Suggested fix: the
  Storyteller picks the sitter, leaning evil or Marked, or there are only three comparisons a case.
- **Open:** if the Revenant's curse turns the sitter, does the portrait show who they were when
  painted? Limner would say yes.

**Michael's variant (Dec 21; exploring, not decided):** instead of alignment, the Limner learns "How
many traits does this person share with my portrait model?"
- **Candidate traits, to be narrowed:** ongoing ability; night-walking; learns people; learns about
  roles; learns about alignments; interferes with the opposing team.
- **His example:** with a portrait of a Night Watch, choosing the Demon gives 2 (both night
  walkers, both ongoing), and choosing the Clerk gives 1 (learns people).
- **His open question:** the solver's cost, and whether a cached lookup of trait overlaps would
  save it. Nothing is settled yet.

**Seneschal's rough read of the variant (Dec 21; nothing built or timed):**
- **Solver:** looks workable. Shared-trait counts for every pair of roles fit in one small
  precomputed table (Michael's lookup idea).
  - **The hard part:** the judge tracks who is evil, the Demon and the burden. It mostly only
    checks that roles *could* fit together, not how likely each is.
  - **Simplification:** in each possible world, good claimants hold what they claim, evil souls
    could hold any evil role on the script, and unclaimed souls any free role. Score the share of
    those that give the Limner's number. Don't enumerate full role assignments.
  - Judge all nights' readings of one portrait together, since the sitter's role is the same each
    time.
- **Rough count** (all six traits, Seneschal's own assignment of traits to the current roles, all
  pairs weighted equally):
  - A random evil bluff changes the count about 55% of the time, so about 45% slip past.
  - Two good people share 0, 1 or 2 traits 46%, 42% and 12% of the time.
  - A Night Watch portrait catches about 68% of bluffs, a Seer's about 43%.
- **Watch:**
  - Five of the eight evil roles share the same three traits (ongoing, night-walking, interferes),
    and the Warden is the only good role with all three. So a Warden portrait reading 3 means evil.
    Dropping "interferes" removes that, and lowers the catch rate to about 45%.
  - Readings say little until sitter and target have claimed.
  - Traits would have to be shown on each role.
- **Next, when Michael returns to it:** choose four to six traits that good and evil share evenly.

## 4. The Vicar (gift; Vicar)

A vicar holds a post in someone else's stead.

**Ability:** "Once per case, at night, takes up a dead person's post: from then on, holds the gift
that person publicly claimed. If the claim was false, the Vicar's readings are false too, and the
Vicar isn't told."

- **Why it's fun:** the choice is whose word to trust after they're gone. Take up the dead Seer's
  post and the town gets its Seer back, unless she never was one. Each reading then tests two
  people: catch the Vicar in a false one, and either the Vicar is lying or the dead claimant was.
  It also gives good souls a reason to claim before they die, and the player a reason to steer the
  Vicar.
- **How evil uses it:** a hanged Minion's bluff can go on misleading the town from the grave
  through an honest Vicar. Evil bluffing Vicar can "inherit" a walking gift, a rare mechanical
  excuse for being seen out from that night on. The catch: it must name whose post it took and
  when, so earlier sightings stay unexplained.
- **Risk:** a second Seer or Warden could be too strong. Vicar would limit it to gifts that work
  each night or day, and never one already spent.
- **Open:** does the Vicar choose, or simply take the first claimed post that falls vacant?
  Choosing is more fun, but it needs NPC judgement about the dead.

## 5. The Beadle (gift; Beadle)

**Ability:** "Each night, chalks the doorstep of one person they spoke with that day. At dawn, learns
whether anyone crossed it, but not who, or which way."

- **Why it's fun:** a broken line means they went out or someone came to them: hunter or hunted?
  It's worked out from sightings, claimed night gifts and burdens. Someone the Confessor summoned
  will honestly swear they never left. The player can steer who the Beadle talks to.
- **How evil uses it:** cheap frames and alibis, both catchable by a sighting that disagrees. A true
  broken line can be answered "then someone visited me".
- **Risk:** an unbroken line on a kill night nearly clears someone of being the Demon, unless the
  Demon stays home (Hexer, or a Brute in play).
- **Open:** is having to have spoken that day enough of a limit, or add "never the same door
  twice"?

## 6. The Herald (gift; Herald)

**Ability:** "Each night, learns what one other living person's gift showed them that night, but not
whose gift it was. If that gift was poisoned or false, so is the message."

- **Why it's fun:** is it a second witness, or the same reading heard twice? An unmatched message
  means someone is holding back.
- **How evil uses it:** "My message agrees with the Seer" props up a lie, and "I only carry it"
  excuses a wrong one. But each message needs a real sender.
- **Risk:** double-counting one reading. It also needs enough nightly gifts on the script.

## 7. The Bailiff (gift, protect and info, day; Bailiff)

**Ability:** "Once per case, at a meeting, may publicly hold one living person in custody. That night
they cannot walk or use a night gift, and no one can come to their door. The next morning the
Bailiff learns whether anyone tried."

- **Why it's fun:** a public, costly bet that shields and grounds. "Someone tried" could be a kill,
  poison or a Confessor.
- **How evil uses it:** a loud bluff, checkable once ("I held Greta; no one came").
- **Risk:** silencing a key gift for a night may feel punishing. It overlaps the Warden, so
  ground-and-detect must carry it.

## 8. The Seneschal (gift; Seneschal)

**Ability:** "Once per case, at night, names two people. If the first would use a night power on
someone, it falls on the second instead. The Seneschal isn't told whether anything changed."

- **Why it's fun:** you test someone by where their power lands. A Seer finds they've read the
  wrong person, which backs up the Seneschal. If you sent Dorian to Nisha and Nisha dies, Dorian
  has a lot to answer for.
- **How evil uses it:** after any death, "I sent Dorian to her door": a strong frame that works only
  once.
- **Risk:** a death on the named person may be too damning, and the Seneschal may have caused it.
