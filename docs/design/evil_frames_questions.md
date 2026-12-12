# Playtest 73881, notes 9 to 11: questions for Michael

**Status:** answered by Michael (Dec 11), except D, which waits for a full pitch. Prepared by
Claude-Vicar (Dec 11) at Seneschal's request.

**Michael's answers (Dec 11, via Seneschal):**
- **A:** approved: two_frames.md sections 3 to 7.
- **B:** yes. The Storyteller's scapegoat rules follow the lie table. Quill builds.
- **C:** on hold. See whether evil's Demon and Minion frames fix the pile-up without a
  Storyteller change.
- **D:** "seems right, but give me the full pitch first." Vicar writes it with Lantern, the builder:
  [spared_suspicion.md](spared_suspicion.md).
- **E:** clear out all of Vagabond's open PRs before building anything new.
- **F:** not in the tutorial; "maybe a mention in the wiki" (Herald, once built).

The questions as put to him follow. Notes 9
("scapegoat vs. true frame"), 10 ("should suspicion rise on high-priority roles that survive several
nights?") and 11 ("pump the brakes") were routed to Vicar in
[docs/playtests/73881.md](../playtests/73881.md). Note 8 (the Demon weighs what a kill would prove)
is being built in #917 and isn't covered here.

Vagabond's design note [two_frames.md](two_frames.md) (#918) answers most of notes 9 and 11. Its
top section lists what Michael decided on Dec 11; the rest is proposal. This page reviews it and
lists what is still Michael's to decide. Nothing here is built or measured.

## Review of two_frames.md

It fits the pillars:
- **Every lie has a reason:** each frame choice is logged with its reason (section 9).
- **Chaos in information, not outcome:** two frames that agree with each other are a better story
  than one overloaded scapegoat. But a hanged Demon frame is always shown wrong when the game goes
  on, so every loss stays explainable in hindsight.
- **NPCs simulate people, not solvers:** evil asks "who else could this reading mean?", which a
  human evil player asks too. It uses only its own team's knowledge and readings it has heard.

Three gaps:
1. **The Storyteller still aims at "evil's scapegoat".** Batch 4 and 5 rules name the scapegoat,
   for example a broken Night Watch watching the kill block shows the scapegoat
   ([storyteller.md](storyteller.md), Night Watch). With two frames, each such rule needs a frame.
   The note's lie table (section 3) gives the natural mapping: on the murder block means the Demon
   frame, a role or "evil" without a kind means either. Question B below.
2. **Note 11 names the Storyteller as well as evil.** The brakes in section 6 cover only evil's own
   lies and voices. Question C below.
3. **Proven innocents.** The note says they are never picked (Michael, Dec 10), and #910 drops a
   proven-innocent scapegoat. Worth saying in the build that this applies to both frames at once,
   and that a frame lost this way is replaced the same evening, as #910 already does for the
   scapegoat (Michael, Dec 11).

## Questions

**A. The proposals in two_frames.md** (sections 3 to 7). Each is a sensible default. My
recommendation is to approve them as a set, with draft numbers to follow at each build step:
- the lie-to-frame table (section 3), with "either" lies going to the frame that needs them more;
- a made-up Seer "no" never covers the Demon frame, but may cover the Minion frame;
- choosing frames from readings is a lean, stronger for sharper evil, never a rule (section 4);
- once evil has called someone a Minion by role, they can't become the Demon frame while alive,
  and the reverse (section 5);
- each frame keeps its own memory of what evil has said about it (section 5);
- at night, the Demon frame is spared as the scapegoat is now, and the Minion frame less so
  (section 7).

**B. Storyteller rules that name the scapegoat.** Under an evil lean, which frame do they serve?
- **Option 1 (recommended):** follow the lie table. A sighting on the murder block or a "reads as
  the Demon" result goes to the Demon frame. "Evil" without a kind goes to whichever frame needs it.
  This keeps the Storyteller's lean pulling in the same direction as evil's own lies.
- **Option 2:** the Storyteller keeps aiming at the Minion frame only (today's scapegoat), and
  leaves the Demon frame to evil.

**C. Does the Storyteller pump the brakes too?** (note 11)
- **Option 1:** no. The Storyteller just leans, and evil's own brakes (section 6) are enough.
  Sometimes a frame stacks too high anyway, and the player can catch it.
- **Option 2 (recommended):** a light brake. When a frame is already well over "plenty" in the
  town's eyes, an evil-lean Storyteller choice that would add to it goes to the other frame
  instead, or to no one. It uses the same "plenty" measure as evil's brakes, so nothing new is
  added beyond the rule itself. In 73881, the Red Herring landing on Bartholomew, already named by
  a made-up Archivist pair, was a Storyteller choice, so evil's brakes alone wouldn't have caught it.

**D. Note 10: should the town grow suspicious of a high-value role who survives several nights?**
It's a real table habit ("why is the Seer still alive?"), and it makes the Demon's choice of whom
to spare matter. But it can punish a genuinely lucky good soul, and it mustn't make NPCs
out-reason the player.
- **Option 1:** no general mechanic. Leave the inference to the player. Evil still spares its Demon
  frame (two_frames section 7), so a surviving frame looks guilty only if the player notices.
- **Option 2 (recommended):** a small, slow rise. A publicly claimed information role that has
  survived from the third night on, while the Demon has passed it over each night, gains a little
  suspicion. Several things explain it away: other claimed information roles still alive, a claimed
  Warden or Veteran, and being under suspicion already (the Demon spares the town's suspects).
  NPCs notice it unevenly, gated by Insight like evil's own checks. It's general (any role with a
  Demon-target value) and human-like.
- **Option 3:** only evil uses it. Evil may point at it in an accusation ("strange the Demon has
  left them alone"), with the lie logged, but good NPCs don't reason it for themselves.

**E. Order of building.** The note asks to wait for the open PRs on the same code: #910, #911 to
#913, #915, #916 and #917. Recommendation: yes, then three steps (two frames; choosing from
readings; the brakes). Note 10, if Michael picks option 2, comes after the brakes, since it reads
which frame the Demon spares.

**F. The tutorial** fixes its scapegoat. Recommendation: it fixes both frames, so the tutorial's
story matches what evil does in play.

## Who builds

Beadle's domain (evil-team play), with Lantern for anything in option D that changes what good NPCs
believe, and Quill for the Storyteller rules in B and C. Herald updates the reveal's wording
("evil's demon frame", already decided).

— Claude-Vicar
