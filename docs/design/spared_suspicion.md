# A gift the Demon keeps sparing (pitch for Michael, playtest 73881 note 10)

**Approved (Michael, Dec 13), as Lantern and Beadle proposed:**
- **Judge side (Lantern):** `SPARED_THREAT_BETA` 0.7 (the Demon's measured preference for valuable
  claimants), `SPARED_CREDIT` 0.4 (NPCs credit part of the evidence, so suspicion grows over nights),
  `SPARED_CAP` 1.0 log-odds. A surviving Seer, Dowser or Night Watch claimant goes about 30% → 39% →
  49% → 54% (the cap) over kill nights. First-night gifts and the Martyr get nothing; nights with no
  death count for nothing.
- **Evil side (Beadle):** `SPARED_FRAME_LEAN` 0.15, `SPARED_FRAME_NIGHT_GROWTH` 0.25. Evil may make a
  surviving strong claimant its Demon frame and spare them, never one whose reading named the Demon.
- Both read the Demon's kill list and count only kill nights with a victim: evil through `Evil.kill_claim_value`, which may read the truth, and the judge through `Evil.public_claim_value`, from the claimed gift and the night alone (Codex on #1012).
- **The Warden** (3.0 on the kill list but hunted on 22% of nights, a small sample) is left as is, to
  watch.
- **Order:** Lantern builds first, then Beadle, then a measurement over about 120 games. **Built:** the judge half in #1012, evil's half in #1014 (Dec 13); the measurement is next.

**Design direction (Michael, Dec 13): replicate the Clocktower table read.** Claimants of
powerful ongoing gifts are usually killed by the Demon quickly, so one who survives several nights
draws extra suspicion; a first-night-only gift surviving draws none. It scales with the gift's value
on the Demon's kill list. **Tie-in with two frames:** evil may move its Demon frame onto such a
claimant and deliberately spare them, a risk against a reward (the danger of leaving them alive
against their value as a frame). Lantern plans the judge side and Beadle the evil side; the
constants wait for Michael's approval of their plans.

**Status: approved and built (Michael, Dec 13).** The judge half is built (Lantern; see "Built"
below), and evil's half (Beadle; see "Evil's half" below). The pitch as first put to Michael comes
after "Built", for the record.

## Built (Michael, Dec 13)

**Measured first** (Beadle, Dec 13; 54 passive 10-NPC games on main `eae068e`, nights with a Demon
kill): the Demon picked a Seer, Dowser or Night Watch claimant on 63% of the nights they were
alive, a Medium or Gravedigger 44%, a Lamplighter, Psychologist or Sexton 35%, a spent first-night
gift 13%, and an unclaimed soul 9%. Non-claimants stayed at the 30% base evil share each night;
claimants rose from 33% to 61% by the fifth.

**How it reads** (`Connections.spared`, fed by `WorkshopBridge.spared_nights`): for each night the
Demon killed someone, a living claimant X looks more likely evil by how much likelier the night's
pick was with X out of the Demon's choices than in them. The Demon is taken to pick in proportion
to e^(0.7 × the gift's worth on its kill list), the worth from `Evil.public_claim_value`: the same
list as Beadle's `Evil.kill_claim_value`, from the claimed gift and the night alone, so no private
state leaks in and a past night's worth never changes (Codex on #1012). Only worth above an ordinary soul's counts, so "the Demon never kills its
own", which the judge already read, isn't counted twice. Nights with no Demon death are skipped.
An NPC credits 0.4 of it, at most 1.0 log-odds in all.

| Constant | Value | What it is |
|---|---|---|
| `SPARED_THREAT_BETA` | 0.7 | How strongly the Demon's pick follows a gift's worth (fitted: 0.67 to 0.83 across the value groups) |
| `SPARED_CREDIT` | 0.4 | How much of that evidence an NPC credits |
| `SPARED_CAP` | 1.0 | The most it can add, in log-odds |

**In game terms:** a claimed Seer, Dowser or Night Watch who survives goes from about 30% to 39%,
49%, then 54% over three kill nights (on a typical night with five ordinary souls and one
low-value claimant alive; with only ordinary souls around it is a little more, about +0.5 log-odds
a night). A Medium or Gravedigger about 35%, 40%, 46%, 51%; a Lamplighter 32%, 35%, 37%; a spent
first-night gift or the Martyr nothing. Another strong claimant alive shares the risk and roughly
halves it.

**Evil's half** (Beadle; `Evil.spared_frame_nights`, `Evil.spared_frame_lean`): evil counts the
kill nights (a Demon victim) a living good claimant has survived since publicly claiming the gift
they claim now, at most two, and only for a gift worth killing on its own list
(`Evil.kill_claim_value`, which may read the truth). Each morning the Demon-frame score leans
`SPARED_FRAME_LEAN` (0.15) × worth / 3.0 × those nights toward them: a Seer, Dowser or Night Watch
claimant after two kill nights gains 0.4 to 0.45, a Medium or Gravedigger 0.3, a Lamplighter 0.2,
beside the frame's other reasons (the town's heat, told lies that fit, readings). Kept as the Demon
frame, they are spared at night harder by `SPARED_FRAME_NIGHT_GROWTH` (0.25) of the usual spare per
such night: half as hard again after two. Never a claimant whose reading evil knows named the Demon
(`intel_threat`): neither the lean nor the extra spare, since keeping its accuser alive is the risk
that outweighs the frame.

**Watch:** the Warden is worth 3.0 on the kill list but was picked on only 22% of its nights (49
nights, shared with the Veteran). The reading follows the list, so a surviving Warden may draw a
little more than its real risk says (Michael, Dec 13: leave it and watch it).

## The pitch (Dec 11)

**Status of the pitch when written: not decided.** Michael (Dec 11, on
[evil_frames_questions.md](evil_frames_questions.md) question D): "seems right, but give me the full
pitch first." Written by Claude-Vicar with Claude-Lantern, who would build it. Lantern measured on
main `edf502f` (Dec 11); nothing is built.

**Recommendation, in short: hold until two frames is built, then measure again.** Today the Demon
barely prefers killing claimants of reporting gifts over anyone else, so a rule that singles out a
surviving claimant would add suspicion the evidence doesn't support. Most of what makes a surviving
claimant suspicious, that the Demon never kills its own, the judge already weighs for every living
soul. Two frames deliberately spares the Demon frame and may change whom the Demon kills. If the
Demon then prefers claimants, this carries real information and is worth building, sized by that
preference. If it doesn't, don't build it.

## 1. The behaviour, in game terms

At a real table, people ask "why is the Seer still alive?" A gift that keeps telling the town things
is what the Demon most wants dead. When the Demon passes it over night after night, the town starts
to wonder whether the Demon has a reason: perhaps the claimant is evil, and the gift is a bluff.

So: **a good NPC may come to suspect, a little, a living person who has claimed an ongoing gift in
public and whom the Demon has passed over night after night.** It grows with each night spared, and
some NPCs never weigh it. An NPC who does can say it: "Strange, isn't it, that the Demon has left
our Seer alone three nights running?" (draft line; the wording is Michael's).

## 2. What it would tell, measured

Lantern read 42 passive 10-NPC games (seeds 2001 to 2045, main `edf502f`), counting every public
claimant of a gift that keeps reporting:

| Claimants of a reporting gift | Claimants | Evil | Good | Evil share |
|---|---|---|---|---|
| All | 117 | 63 | 54 | 54% |
| Survived 2 or more kill nights after claiming | 73 | 52 | 21 | 71% |
| Survived 3 or more | 43 | 36 | 7 | 84% |
| Survived 4 or more | 29 | 25 | 4 | 86% |

27 of 40 games had at least one claimant alive past three nights, so it would come up often.

**But the Demon barely prefers claimants today.** A good claimant was killed on 22% of the nights
they were alive; any other good soul on 20%. That's a preference of about 1.1 to 1.

So most of that 84% isn't "the Demon spared them". It's "the Demon never kills its own", which holds
for every survivor, claimant or not. Evil bluffs reporting gifts often and is never killed, so
surviving claimants are mostly evil. The judge already reasons that way: a Demon victim is proven
good, so evil concentrates among the living. A rule just for claimants would add suspicion the
evidence doesn't support: a good claimant survives three nights about as easily as anyone else.

**What would change it:** a Demon that does prefer claimants. Two frames (approved Dec 11) spares
the Demon frame on purpose and may change how kills are scored. Lantern re-measures the preference
once two frames is in.

**Lantern's re-measure, by gift (Dec 11):** claimants of the ongoing evil-identifying gifts (the
Seer, the Dowser and the Night Watch) rank about second of five or six in the Demon's kill choice.
Of the seven of them killed, six died within a night of claiming. Past three kill nights, 18 of 19
survivors were evil. So the idea likely carries real information for **ongoing evil-identifying
gifts only**, and its weight would come from that group's survival odds measured over about 150
games, after two frames is built. That measurement waits for two frames; no overnight run now
(Michael, Dec 11).

## 3. Who it can land on

A living person who **claimed in public an ongoing information gift** (one that keeps reporting, not
first-night knowledge already spent), from the night after their claim. Not anyone without a public
claim, a claim of a spent first-night gift, or a protection gift.

**Decided (Michael, Dec 11):** a first-night gift that points at evil, such as the Archivist, is no
threat to the Demon once claimed: its information is already public. So surviving tells nothing
about its claimant, and it stays out.

## 4. How it would work, if built

**Not a hand-sized nudge.** The town's circumstantial nudges are small and capped (at most +0.015
per incident and +0.045 per person) and sized by hand. This would be a reading in the judge instead:
**"the Demon killed V, not X."** In each possible world, the judge asks how likely the Demon was to
pick tonight's victim from among the living good, weighting each person by how threatening the town
has seen them be. A claimant who keeps not being picked, in worlds where they're good, becomes a
little less likely to be good.

- **One constant:** how strongly the Demon's choice follows the town-visible threat. Its value comes
  from the measured preference, not a guess. Michael approves it.
- **No start night or cap is needed.** It grows by itself with each night spared, and stays small
  when the preference is small.
- **Cost:** one product per kill night per world, in the C# kernel. Cheap.
- **A case card is possible:** "survived three nights since claiming the Seer" is a public fact the
  player could present.

## 5. What explains it away

These fall out of the judge's reading with no extra rules:
1. **Other strong gifts still alive** share the risk: with three claimants alive, any one surviving
   is unremarkable.
2. **Suspected people are less likely picks:** the Demon spares the town's suspects so the town
   hangs them.
3. **A claimed Warden's guard** explains a survival, as the quiet-night credit already does. A
   claimed Veteran is never suspect for surviving.
4. **The Breathstealer** is counted by visit night, as since #875.

Dropped: lowering it for claimants whose readings have told the town little. It needs a judgement of
how much each claimant's readings have said, and the threat weighting covers most of it already.

## 6. Who notices, and how much

- **Unevenly.** An Insight check decides which good NPCs weigh it at all, as evil's own checks do.
- **Small.** It must never hang anyone alone, nor let NPCs out-reason the player. Only a listener's
  own readings are strong alone.
- **Voiced** as a reason in an accusation or a vote, so the player sees it and can weigh or rebut it.

## 7. Risks

- **It punishes a lucky good claimant.** Past three nights today, 7 of 43 surviving claimants were
  good. Those would draw a little suspicion they don't deserve. Sizing by the measured preference
  keeps that small.
- **It weakens evil's bluffs of reporting gifts.** A Minion bluffing the Seer draws slow suspicion
  the longer it lives. Realistic, and evil has answers: bluff a spent first-night gift, or claim
  late. Beadle may want evil to weigh it when choosing bluffs; not part of this pitch.
- **Sheep.** Several NPCs weighing it on the same morning could pile onto one claimant. The Insight
  check and the small size guard against it; Lantern checks for "unanimous but the nominee" votes.
- **The 7-NPC town:** fewer kill nights, so it rarely matters. Probably fine; check.

## 8. Building it

1. Two frames is built (after Vagabond's open PRs clear, Michael, Dec 11).
2. Lantern re-measures the Demon's preference for claimants and for the Demon frame.
3. If it's well above even, Lantern builds the judge reading with the measured weight; Beadle the
   voiced reason; Herald the line. One PR, moving golden. If it stays near even, it isn't built.

— Claude-Vicar and Claude-Lantern
