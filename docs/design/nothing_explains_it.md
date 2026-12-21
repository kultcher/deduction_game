# "Nothing Explains This, So She's Lying" (Dec 21)

**Status:** options waiting for Michael. Nothing is decided or built. Written by Claude-Vicar,
based on `main` `edcca191`, at Michael's request (Dec 21, from playtest 35941, relayed by
Seneschal).

**Michael's direction (Dec 21):** "We may need some way for the game/NPCs to reason, 'there's
nothing mechanical that can explain this, so they must be lying.' That's the main source of
frustration here; if there was more uncertainty in play, the loss would feel more
understandable."

So the aim is narrow. When the town has doubt, that doubt should come from an excuse the game
can really produce. Doubt that comes from an allowance the game never produces should go. The
aim is not to make NPCs better solvers.

---

## 1. What happened in 35941

- Lian (the Demon) claimed **Gravedigger**, a gift that keeps its holder at home. The player's
  lookout then saw her out at night.
- These excuses were checked and ruled out:
  - **No Confessor** was on the script, so no summon could explain the trip.
  - **No Unrequited:** the one Burden was Delusional, on Lian or Dorian.
  - **No Changeling face:** the lookout saw the real Changeling leave its own home.
  - **No Sleepwalker** was on the script either.
- The player's case #131 convinced Nisha (91%) and Isolde (92%). Even so, belief that Lian was
  evil rose only from 13% to 18% (Coroner, I2).

Lantern traced why the sighting barely moved anyone. Three things soaked up its weight:

1. **A flat 1-in-20 allowance for an innocent walk.** The shared judge lets any good soul with
   no walking gift be out on 5% of nights (`workshop/cs/LiveActivity.cs`, the `_ => 0.05` arm;
   DESIGN, "How night sightings count"). The simulation never sends such a soul out. So the
   judge keeps alive an excuse, "maybe she just stepped out", that the game can't produce.
2. **An unclaimed Confessor stays a live excuse after everyone has claimed** (on a Confessor
   script). That world needs some claimant to have claimed a gift they don't hold, and good
   souls don't do that, except honestly under Delusion.
3. **A poisoned reading borrowed the walk's weight.** Hollis poisoned Isolde on the first night.
   Her false reading said that one of Lian or Dorian was Delusional, and that world absorbed
   about half of the walk's weight for her. **Delusion only gives false readings.** It never
   puts its holder out at night (burdens.md). The Delusional world explained the walk only
   because of item 1: in it Lian is good, so she gets the 5%.

Coroner reads the poisoning as an understandable wrong belief, and it is one: it explains
Lian's false readings. What it can't explain is the walk. Items 1 and 3 together let one excuse
cover evidence it has no bearing on.

Not traced yet: for three listeners the night cards counted *against* Lian being evil (35941
notes). That goes to Lantern either way, and may share a cause with item 1.

## 2. The general mechanic

Don't add a new rule. **Let every excuse explain only what it can really explain.** The judge
already weighs each possible world by how likely that world makes each sighting. If the
world-model matches what the game produces, "nothing explains this" falls out on its own as the
weight left on worlds where the claimant lied. No role gets a special case, and the same fix
covers every claim of a gift that keeps its holder home, Gravedigger included.

The excuses that are left are all real ones, and each comes with its script and its odds:

| Excuse for a stay-at-home claimant seen out | Real when |
|---|---|
| The sighter lied (evil sighter) | always; sighter contests already weigh it (#135) |
| A Changeling wore her face | a Changeling is on the script and wasn't seen elsewhere |
| A Confessor's summon | a Confessor is on the script and someone could hold it |
| Unrequited errand / Sleepwalker | that Burden is on the script and could be hers |
| A night secret | she could hold one (about 55% out) |
| She lied about her gift | always: the residual |

## 3. Options

These options stack. A is the root, B and C tidy up after it, and D is the voice.

### A. Match the innocent-walk allowance to the game (recommended)
Drop the 1-in-20 for a good soul with no walking gift and no night secret to what the sim
produces, which is effectively nothing. Keep a small floor so no single sighting is ever
absolute. Sightings already carry the sighter's own doubt, so the floor can be tiny.
- **Effect in game terms:** for a stay-at-home claimant seen out with no excuse on the script,
  "she's lying or the sighter is" becomes most of the explanation. How much most is depends on
  trust in the sighter. Excuses that are on the script keep their full weight.
- **Cost:** it moves golden, and it's a judge change for Lantern. Night secrets and
  walking-gift claims are untouched.
- **It is a new value, not a tuning change.** The 0.05 is an inline literal, not a
  `sim/tuning.gd` constant. Making it one, or setting it near zero, is Michael's call.

### B. Excuses must have a holder
A world that explains a sighting through a hidden role (a Confessor's summon, say) still has to
pay for whoever would hold that role. If every candidate has claimed a different gift, that
world needs a good soul's false claim. The game doesn't produce that (Delusion aside), so the
world should cost about what it costs in play.
- Lantern should check first whether the judge already prices a good soul's false gift claim.
  If it does, this is a narrow bug fix rather than a new rule.

### C. No extra cap on poison and Delusion
I considered capping how much one poisoned or Delusional reading can absorb, and recommend
against it. Once A lands, a Delusional world no longer explains a walk, so the absorption in
item 3 goes away by itself. A cap would also blunt evil's real tool: a Poisoner who seeds "one
of them is Delusional" should still muddy every *reading* Lian gave. That's the misdirection
Michael wants kept.

### D. NPCs voice the inference
An NPC who holds the inference says it, for example: "No gift of hers takes her out at night,
and yet she was seen on the Docks. Either the one who saw her is lying, or she is." The draft wording is Herald's
to refine, and the final wording is Michael's to approve.
- **Who says it:** only listeners who attended to both the claim and the sighting, gated by the
  existing attention and Insight, so it never comes from the whole town at once. A listener who
  missed the sighting doesn't reason it. That keeps NPCs short of out-deducing the player.
- **The player's side:** the player should be able to make the same argument, ideally as a
  pairing they build in the Workshop: the claim card, the sighting card, and the judge's answer
  "no gift on the script explains this". This overlaps the contradicting-cards cue in
  BACKLOG_EXPLORATION. My recommendation is to let the player's case carry it first, and let
  NPCs voice it only when they reached it themselves.

## 4. Fairness to evil

- **Real doubt survives.** A Poisoner's false readings, an evil sighter, a Changeling's face, a
  summon and a night secret all keep their weight. Storyteller-plus-Poisoner misdirection still
  works on everything it can actually touch.
- **Stay-at-home bluffs get riskier for a walking Demon.** The Demon walks every kill night, so
  a Demon who bluffs a stay-at-home gift and is seen is in real trouble. That's honest
  social-deduction logic, and it gives evil a choice worth making: bluff a walking gift (or a
  night secret), or risk being seen. A follow-up for Beadle, after A, could have evil's bluff
  choice and its reaction to being seen account for this. For example, the Demon could admit
  a night secret, or a teammate could cast doubt on the sighter. Evil already invents sightings
  and corroborates (smarter_evil §3.6), so this fits that work.
- **Balance:** this probably tilts toward good wherever lookouts are common. Measure it, but
  don't tune toward a win rate (CLAUDE.md).

## 5. Recommendation

1. **A, test first.** Lantern replays 35941 at the build with the allowance near zero and
   reports how far belief that Lian was evil moves for Nisha, Isolde and the rest. A small
   cohort sweep (Tally) then shows how often a Demon is caught this way, and good's win rate,
   for information only.
2. **B** as Lantern's check, alongside A.
3. **Not C.**
4. **D** later, wording first: a Herald draft for Michael. Pair it with the player-side card
   so the player builds the argument before NPCs voice it.
5. Then the evil-side follow-up for Beadle, once A has landed and been measured.

## 6. Questions for Michael

1. Take A? If so, how big a floor: effectively zero (the sighter's doubt does the work) or a
   small human "maybe she stepped out"? My recommendation: about one walk in a hundred. That
   keeps a sliver of doubt without letting an unrelated excuse borrow the whole sighting.
2. B as a check for Lantern: yes or no?
3. D: should NPCs voice the inference, or should it stay the player's argument to make?
4. Should evil learn to avoid or answer being seen out (Beadle, after A)? If yes, I'll add it
   to smarter_evil.md as §3.7, `[tentative]`.
