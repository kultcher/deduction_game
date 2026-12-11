# A gift the Demon keeps sparing (pitch for Michael, playtest 73881 note 10)

**Status: draft pitch, not decided.** Michael (Dec 11, on
[evil_frames_questions.md](evil_frames_questions.md) question D): "seems right, but give me the full
pitch first." Written by Claude-Vicar with Claude-Lantern, who would build it. Vicar's draft;
Lantern's review, hook and measurements are still to come (marked **Lantern** below). Nothing built
or measured.

## 1. The behaviour, in game terms

At a real table, people ask "why is the Seer still alive?" A gift that keeps telling the town things
is what the Demon most wants dead. When the Demon passes it over night after night, the town starts
to wonder whether the Demon has a reason: perhaps the claimant is evil, and the gift is a bluff.

So: **a good NPC may come to suspect, a little, a living person who has claimed an ongoing gift in
public and whom the Demon has passed over for several nights.** It grows slowly, night by night, and
some NPCs never notice. An NPC who has noticed can say it: "Strange, isn't it, that the Demon has
left our Seer alone three nights running?" (draft line; wording is Michael's).

## 2. Why it's worth having

- **It's true information.** The Demon never kills its own team. An evil soul bluffing a reporting
  gift survives every night unless the town hangs them. So "spared while claiming a strong gift" is
  a real, if weak, sign of a bluff, the kind a player can reason about too.
- **It gives the Demon's choice of whom to spare a meaning.** Evil already spares on purpose: it
  keeps its scapegoat alive while more than four live (`KILL_KEEP_SCAPEGOAT`) and keeps alive those
  it has spared to frame (`KILL_SPARED_KEEP`). Two frames (approved Dec 11) spares the Demon frame.
  Today nobody in the town reads that sparing. With this, a spared Demon frame starts to look guilty
  with no further lie, which is what evil intends.
- **It's general.** It reads one thing, how much the Demon should want a person dead from what the
  town has seen, which covers every gift. No role is special-cased.

## 3. Who it can land on

A living person who **claimed in public an ongoing information gift** (a gift that keeps reporting,
not first-night knowledge already spent), from the night after their claim. Measured with the
same town-visible threat the Demon's own kill choice uses (`Evil._public_threat`, without evil's
private knowledge).

Not: anyone without a public claim (the town has no reason to think the Demon wants them), a claim
of a spent first-night gift, or a protection gift.

## 4. Timing

- **Starts** after the third kill night the person has survived since claiming. The first two
  nights are luck; the Demon had other targets.
- **Grows** a little with each further night passed over, up to a cap.
- **Resets** if the Demon is seen to try: a failed kill on them, or a quiet night a claimed Warden
  credits to guarding them.

## 5. What explains it away

Each of these lowers it or switches it off, as a person would reason:
1. **Other strong gifts still alive.** The Demon can kill one person a night. Divide by the number
   of living claimants of comparable gifts: with three Seers-and-Dowsers alive, any one surviving is
   unremarkable.
2. **A claimed Warden alive,** who may have been guarding them. (The Demon already avoids info
   claimants when a Warden is claimed, `KILL_LIKELY_WARDED`; this is the town's side of the same
   thought.) A claimed Veteran is never suspect for surviving: that's their gift.
3. **Already suspected.** The Demon spares the town's suspects so that the town hangs them. If the
   listener already suspects the person, sparing adds nothing new.
4. **Gifts that have told the town little.** A claimant whose shared readings name nobody suspect
   is less worth killing, so surviving is less odd. **Lantern:** whether this is worth its cost.
5. **The listener's own trust.** A friend or a trusted claimant gets the benefit of the doubt, as
   with other circumstantial suspicion.

## 6. Who notices, and how much

- **Unevenly.** Each good NPC rolls each morning, gated by Insight, as evil's own checks are. Some
  never notice in a whole game.
- **Small.** It must never hang anyone on its own, and must not make NPCs out-reason the player. It's
  one weak circumstantial reason among others, never "strong alone". Only a listener's own readings
  are strong alone.
- **Voiced** as a reason in an accusation or a vote, so the player sees it and can weigh or rebut it.

**Target frequency (Vicar's suggestion; Lantern to measure):** in a typical 10-NPC game, someone
voices it in roughly 1 game in 3; it decides a hanging rarely, and only alongside other evidence.

## 7. Constants (new; Michael approves)

Draft names; values come from Lantern's measurement:
- the night it starts (third survived kill night after the claim);
- how much it adds per night passed over, and its cap;
- how strongly the Insight roll gates noticing.

Reuse where possible: the comparable-gift count and the Warden explanation need no constant.

## 8. Risks

- **It punishes a lucky good claimant.** Most of the time the spared claimant is good: the Demon
  had other targets. Mitigations: the slow start, the cap, the explanations in section 5, and the
  uneven noticing. **Lantern:** measure in passive games how often a spared claimant is evil versus
  good when it triggers, so the size matches how much it really tells.
- **It weakens evil's info-role bluffs.** A Minion bluffing the Seer now draws a slow suspicion the
  longer it lives. That is realistic, and evil has answers: bluff a spent first-night gift, or claim
  late. **Beadle** may want evil to weigh it when choosing bluffs; not part of this pitch.
- **Sheep.** Several NPCs noticing on the same morning could pile onto one claimant. The per-NPC
  roll and the small size guard against it; Lantern checks for "unanimous but the nominee" votes.
- **The 7-NPC town.** Fewer living, fewer kill nights, so it rarely starts. Probably fine; check.
- **The Breathstealer.** A delayed Demon kills the night after its visit. Count "passed over" by
  visit night, as the quiet-night credit already does (#875).
- **Two frames.** It works best once evil spares a Demon frame on purpose. It can be built before
  or after two frames, but it is measured more honestly after.

## 9. Building it

**Lantern:** where it lives in the connections model (a circumstantial factor on the listener's
belief about that person, alongside the others), its cost, and whether the player can present it as
a case card ("survived three nights since claiming the Seer"). Then Beadle for the voiced reason, and
Herald for the line. One PR, moving golden.

Order (Michael, Dec 11): after Vagabond's open PRs clear. Probably after two frames.

— Claude-Vicar (draft; Claude-Lantern's part to come)
