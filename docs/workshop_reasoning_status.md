# Case Workshop and NPC reasoning: current status

This is the running answer to “did we change this already?” for the Workshop and NPC
reasoning systems that are easy to lose track of: premises, attention and memory, card
answers, what the solver assumes, and interlinked premises.

It records **current behaviour**, not proposals. Design intent and history live in
`docs/belief_model.md`, `docs/premises_plan.md`, `DESIGN.md`, and `BACKLOG.md`; where those
disagree with this file, check the code anchors named here and fix whichever is stale.

**Last verified:** 8 December 2026, against `main` at `fab62b4a`. Good people's false claims (section 4): 1 January 2027, against `e1640979`. A case's own push (section 2): 1 January 2027, against `12c42501`. Whom a badge lifts a clue for (section 2): 1 January 2027, against `5e64252a`. A silent Sexton (section 4): 1 January 2027, against `55f82854`. Readings heard only
second-hand (section 2): 24 December 2026, against `168bf0e7`. One premise to a tab (section 5):
24 December 2026, against `main` with #1378 and #1383. Where cards ask their questions (section 3):
24 December 2026, against `dc47cc2d`. The premise menu and "holds a Burden"
(section 1): 24 December 2026, against `f00928eb`. A night's account asks nothing
(section 3): 22 December 2026, against `37c293fd`. What a Warden's
save is worth (section 4): 22 December 2026, against `a8bf2917`. A lying Lamplighter's spare
counts (section 4): 22 December 2026, against `main` with #1262. What a Revenant's curse
proves to the town, as evil reckons it (section 4): 22 December 2026, against `11fc9388`. Burdens the deal
never gives (section 4): 22 December 2026, against `11fc9388`. A lie call on a speaker's own
clashing statements (section 3): 21 December 2026, against `9fc7b243`. A listener's own burden
(section 4): 20 December 2026, against `638c9cde`. Reading confirmations (section 2,
“Memory that persists”) and the Confessor's summons (section 4): 10 December 2026, against `main`
at `4810f503`. The stolen face (section 4): 10 December 2026, against `4810f503`. Evil's frame
memory: 12 December 2026, against `5676c2d3` (two frames). Lies caught about someone else, with
the vouch (section 2): 12 December 2026, against `17bfb47` with #993 at `d90e3e2`. A Warden's saves (section 2): 1 January
2027, against `7e56a3f2`. A Warden's losses (section 2): 1 January 2027, against `0aca9adf`. Town Hall records evil has heard, and whom it can turn the town on (section 2): 2 January 2027, against `3828c5e3`. The one a Sexton confides in (section 2): 1 January 2027, against `396e32cb`. Credibility's claim-time beliefs (section 2): 12 December 2026, against `6b330bb4`.
The Psychologist pair (section 3): 12 December 2026, against `c3da8175`. The Changeling's walk rate
(section 4): 12 December 2026, against `4ad12dba`. A witness's vouch contested (section 4): 12 December
2026, against `d7bb53f`. A made-up alibi for the Demon (section 2): 13 December 2026, against `main` after #992. Spared suspicion (section 2): 13 December 2026, against `1d3e1a3c`. Common-knowledge homes and work (section 2): 16 December 2026, against `fb20b592`. The acting layer (section 2, attention, the squash and the lift): 16 December 2026, against `505ddbb8` with `claude/agency-acting-layer` at `e12cf0a`. The player's answers to NPC questions (section 2, memory): 16 December 2026, against `29b4c628`. A reading drawn out by an answer, told out of order (section 2, memory): 18 December 2026, against `main` at `a11110ad` with #1077 at `fc81f72`. Night answers already given and pair-reading rebuttals (section 2, memory): 20 December 2026, against `main` at `d5e73c3` with #1168. Evil's memory of its own Poisoner and its team (section 2): 20 December 2026, against `main` at `d509d7e` with #1180. Evil's plan to keep a strong gift poisoned (section 2): 20 December 2026, against `main` at `32ae343` with #1187. A count against its teller's own sighting (section 4): 21 December 2026, against `main` at `1e4d2ee1`. Evil's memory of a failed kill (section 2): 21 December 2026, against `main` after #1191 with #1199. Evil reading an unclaimed walker (section 2): 21 December 2026, against `main` at `787543d5` with 3.5. The incremental daily core (section 2, the core): 21 December 2026, against `main` at `065873ac` with #1186. A dead soul's reading, swapped (section 2, memory): 21 December 2026, against `main` at `787543d5` with 3.3. No night secret in the movement model (section 4): 21 December 2026, against `main` at `edcca191` with `claude/lantern-night-secret-purge`. A relayed dead reading, contested (section 2, memory): 21 December 2026, against `main` at `9e3a865f` after #1209. Reading confirmations, an echo of the hanging and the smaller trust (section 2, memory): 21 December 2026, against `main` after #1229 with `claude/lantern-echo-trust`. Doubt allowances: the watch reports, "I was home" and the summons (section 4): 22 December 2026, against `main` at `6d1a2f22`. What evil has said at this meeting (section 2): 27 December 2026, against `main` at `d0b8815f` with #1536. The nights evil knows it was caught out (section 2): 27 December 2026, against `main` after #1536. A “suspicious” case about the listener (section 1): 23 December 2026, against `main` at `59d402bb` with #1296. Evil's inference over an Archivist (section 2): 23 December 2026, against `main` after #1291. Evil's memory of a hinted family (section 2): 23 December 2026, against `main` after #1300. A Warden's saves told to the town (section 2): 23 December 2026, against `main` at `e007299e`. Blaming a stolen face (section 4): 23 December 2026, against `main` at `72715095` with #1316. A Confessor's reading read with its night (section 2): 23 December 2026, against `main` at `40f6acb9`. A Confessor's own summons (section 4): 23 December 2026, against `main` at `14df25fc`. One's own stolen face, and a known dead Changeling (section 4): 23 December 2026, against `main` at `14df25fc`. A witness's own window alibi (section 4): 23 December 2026, against `main` at `97d666b7`. A revised case's badge (section 2, the lift): 27 December 2026, against `main` at `61a762e2` with #1560. A reading pressed on a nominee
at the podium (card answers): 24 December 2026, against `c4da6c94`. Card picks scored against the truth (section 3; section 2, memory): 26 December 2026, against `main` at `4c20d43e`. A Medium who learned nothing new (section 3): 27 December 2026, against `main` at `257ab4aa`. What a lie call says (section 3): 27 December 2026, against `main` at `351ba4b3`. What evil has been told in private, and who it takes for
the Augur (section 2): 24 December 2026, against `936b23b7`. The Dowser (sections 3 and 4): 24 December 2026, against
`92f47a5a` with #1401. Knowing the Changeling was dead (section 4): 24 December
2026, against `1a3bdd82` with #1413. Which roles are possible (section 4): 26 December 2026, against `71eb17c4`. The Maniac's traces (section 3): 25 December 2026, against `a31a61ef`. A neighbour who noticed
you stay in (section 2): 25 December 2026, against `6b3a5ca2`. Sightings told before the town (section 2): 27 December 2026, against `ba5594d9`. Which sightings a nominee can answer (section 2, memory): 28 December 2026, against `63966769`.
Owning up to a night out (section 4): 27 December 2026, against `ba5594d9`. A reading evil said it was
holding back (section 2, memory): 28 December 2026, against `2862f255` with #1596. Burdens told before the town (section 2): 28 December 2026, against `d4dc27da7`. A Lying call on a Coroner's early choice (section 3): 28 December 2026, against `6501972f8`. The living Demon (section 4): 29 December 2026, against `5035e3dcb`. A claim kept beside a reading, and how a Medium declares the gift (sections 2 and 4): 1 January 2027, against `c14b78b01`. How far the player's cases moved evil's good self (section 2, memory): 2 January 2027, against `243d85fcf`.

## Keeping this current

Any PR that changes one of the systems below updates this file in the same PR:

- change the relevant status text, not just the change log;
- add one dated line to the change log at the end, with the PR number and the old → new
  behaviour in game terms;
- update “Last verified” to the base the change was checked against;
- if a slated change lands, move it out of “Slated / not built” and say what it does now.

This applies to behaviour changes and to tuning changes that alter the answer a reader
would give. A pure refactor with identical behaviour needs no entry.

## Quick answers

1. **Premises matter unevenly.** Alignment premises centre a case on their subject.
   “Suspicious” also halves the stored case's joint weight and adds pressure. “Holds a
   Burden” adds the player's word that X holds it, as strong as the case's own new evidence
   plus a small push. “Readings don't fit
   together” creates a group reading challenge. “Was turned” mainly changes the scoped
   question the listener answers.
2. **Attention now reaches belief, but never removes a card.** Every held card still counts,
   but a deduction from others' cards counts by how fresh it is in the listener's mind (half
   at the least), and what an NPC acts on is the judge's value pulled back toward its prior,
   except what a graded case lifts (the acting layer, Michael, Dec 15 and 16). Insight,
   salience and recency still bound what the scoped pass explains or judges.
3. **Card answers are mostly the player's theory.** They affect theory fit and whether a
   reply is conditional. They do not add evidence or condition standing suspicion. An outing
   explained by an Unrequited love, or by a gift not claimed in public, is the exception: it
   brings that claim into the case.
4. **Public role claims are assumed only for a presented case.** The latest public claim
   per person is background for the Test juror and a case put to an NPC. It is not a known
   role, earns the case no evidence credit, and does not change an NPC's own refresh.
5. **Interlinked premises are not conditional logic.** Their cards enter the root case,
   and the link can affect grouping, attention, and the scoped claim assessment. It does
   not discount the root case by how well the supporting premise itself is established.

## 1. Premises: which ones matter?

The player-facing premise menu is `LIVE_TYPES` less `OFF_MENU` in `ui/live_case_workshop.gd`: evil,
suspicious, good, Demon, turned, and holds a Burden, plus supporting evidence with no
claim. “Is not the Demon” and “readings don't fit together” came off the menu on Dec 23 (Michael), and
“holds a Burden” replaced “is Marked” and “carries a hidden burden”; a premise that already holds one keeps it, and old cases still evaluate as below. Other conclusion types still exist
internally for direct claims, challenges, and saved cases; they are not all Workshop
premises.

A premise does not condition the solver's worlds on the conclusion being true. The cards
are weighed, then the premise names the question, the person the case is centred on (where
applicable), and the claim recorded against the player's track record.

| Premise | Standing-belief effect | Other effect |
| --- | --- | --- |
| **Is evil** | Centres brought cards and the stored case's joint value on the subject: full weight there, one third on everyone else. | Evil-leaning track-record claim; scoped agreement can earn or cost rapport. |
| **Is suspicious** | Centres like “evil”, but the stored case's joint value counts at half weight. Individual brought cards still count. A good soul told this about itself knows it's false and denies it, as it does “evil”; evil's answer is the same. | Adds pressure to explain, scaled by how far the cards lift the subject and by venue; evil-leaning track-record claim. |
| **Is good** | Centres on the subject. | Good track-record claim. If agreement is at least 0.5, it can steer protection preference toward the subject. |
| **Is the Demon** | Centres on the subject, like “evil”. | Asks the narrower Demon question in the scoped assessment; evil-leaning track-record claim. It does not make the same cards weigh more than under “evil”. |
| **Is not the Demon** (off the menu) | Centres on the subject. | Asks the narrower clearing question. No protection preference and no alignment track-record entry. |
| **Holds a Burden** | No centring. Names X and one of the script's burdens (`workshop/burden_case.gd`). When the case is heard, two joint judgements say how far its new cards move that listener's chance that X is the holder. The word then counts by itself for only a small push from the player's credibility (about 3% to 5% at the usual credibility), and at the case's full strength as context beside readings, nights and claims that name X or anyone else who has claimed a burden. A group that holds or reads one of the case's new cards gets the push alone, so nothing counts twice. If the case's own cards argue against X, there is no word at all. | Backing one claimant tells against the others. Secret track-record claim. Answered as “is Marked” was, except the Delusional, answered as “carries a hidden burden” was. |
| **Is Marked** (off the menu) | No centring. Adds a “player's word” secret claim at the player's credibility, and that claim sits as context beside readings naming the subject. | Secret track-record claim. If the subject already claimed Marked, the player's word is scaled by 0.70 so endorsement is not an independent witness. |
| **Carries a hidden burden** (off the menu) | Same player-word mechanism as Marked. | Secret track-record claim; no centring. |
| **Readings don't fit together** (off the menu) | No centring. Compiles into a group reading challenge over the subject's linked readings. | The chosen cause routes blame: lying toward the reader, impairment toward Poisoner candidates, Delusional toward clearing the reader. A challenge the evidence rejects can cost rapport. |
| **Was turned** | No centring, player-word card, protection preference, or track-record entry. | Changes the scoped historical question, reply, and presentation rapport check. |
| **Supporting evidence** | No claim and no centring target of its own. Its linked cards enter the root case. | Organisation only. |

Anchors: `Tuning.Workshop.PREMISE_ALIGNMENT_TYPES`,
`Tuning.Workshop.PREMISE_BYSTANDER_SHARE`, and `Tuning.Workshop.SUSPICIOUS_HEARING` in
`sim/tuning.gd`; `SharedLedger.premise_targets` and `SharedLedger._add_player_words` in
`workshop/shared_ledger.gd`; `LiveAssessment.prepare` for the inconsistent-readings
challenge; `Credibility.record` and `Credibility.record_case_secrets` in
`game/credibility.gd`.

### Redundancy, plainly

- **Marked is not redundant with good.** “Good” centres the case and can protect the
  subject. “Marked” tells the listener how to read evil-registering evidence about them.
  A player can need either statement without the other.
- **Demon is mostly a narrower question, not a stronger case.** Against the same cards,
  its standing-belief mechanics match “evil” apart from the scoped assessment and wording.
- **Not Demon is narrower than good**, and lacks good's protection and track-record
  effects.
- **Turned is the thinnest premise.** It is currently a scoped claim, not a separate belief
  mechanism.
- **A Marked or hidden-burden case can undo centring.** A brought card stays centred only
  while every presented case owning it argues an alignment premise. Adding a secret-premise
  case over the same cards can therefore make them count in full on bystanders again. This
  is current behaviour, recorded here because it is surprising; it is not a recommendation
  to keep it.

Presentation rapport is separate from credibility. A non-repeated case with fresh facts
and judged agreement at least 0.6 earns +0.02 rapport; agreement at or below −0.25 costs
0.02. Credibility is the dawn track-record check in `game/credibility.gd`.

## 2. NPC attention, memory, and salience

### Belief: the connections model

Standing suspicion comes from `workshop/connections.gd`:

- Every held card counts at its single-card value, scaled by **attention** (below). Nothing
  expires from the held set.
- Built-in pairings are weighed together: a night's movement cards (a Confessor's reading of that night
  among them), an Augur day (with that evening's sightings for a reading of the evening), a
  Psychologist reading with its statements, a trace with profile context, one teller's
  readings of one gift, and a double claim.
- Each NPC has a **core**: its firsthand readings and sightings, plus items worth enough
  more beside that seed than apart from it. Insight sets the joining bar, from 0.8
  log-odds for the dullest NPC to 0.1 for the sharpest.
- **The core is rebuilt in full only when its seed changes** (Dec 21, #1186, a speed change that
  leaves every judgement the same). That means a new firsthand card, or a card joining the seed's
  items. On any other new day, only the items that could have moved are re-tested against the
  seed:
  - current members;
  - items holding a card new since the last full rebuild, in their own cards or their context;
  - items holding a card the listener now weighs differently (its hearing, reading doubt or
    reliability, as when a teller voices self-doubt);
  - items touching someone whose status changed: a death, a hanging, a curse, a claim, a
    confessed burden, a clear or a proof. A reading that names no one touches its block's
    residents.

  Everything else keeps yesterday's verdict. Core memory keeps what the last full rebuild saw:
  `rebuild_known`, each card's judge-input fingerprint; `rebuild_status`, each person's status;
  and `seed_cards`. Checked against full rebuilds with `Connections.core_verify`.
- A presented case is stored as a connection. Its joint value is scaled by trust in the
  presenter, or the player's credibility for the player's cases. It fades by 0.5 to 0.9
  per day depending on buy-in, and stops counting below 0.05. Presenting it again restores
  its day. Cards the case brought remain held after the joint value fades.
- A presenter's reused cards do not stack. A later case citing every card of an earlier
  one replaces it; otherwise the shared part adds nothing new.
- Role claims, confessed secrets, and profile cards are **context**. They explain other
  cards without joining sets together, and their own standalone lean is subtracted.
- One normalising shift keeps the judge's total evil probability in line with the script's
  evil count. A person settled by the public record or the listener's own knowledge stays
  settled. The judge's value is returned as `judge_posterior`; what the NPC acts on is the
  acting value below, which no longer sums to the evil count.
- Source doubt, hearing route, relay weight, and trust in a teller change a card's value
  before connections combine it. Those are evidence weights, not attention.
- **Spared suspicion** (Michael, Dec 13): a living soul with a public claim the Demon wants dead,
  passed over on a night it killed someone else, leans a little toward evil for every listener
  (`Connections.spared`). The size follows the gift's worth on the Demon's own kill list
  (`Evil.public_claim_value`, from the claimed gift and the night alone: Seer 4.0, Night Watch 4.5, ongoing info 3.0, Lamplighter 2.0, a spent
  first-night gift or the Martyr 0), shrinks while other strong claimants are alive, skips nights
  with no Demon death, and is credited at 0.4 and capped at 1.0 log-odds. In a typical 10-NPC
  night a surviving Seer goes from about 30% to 39%, 49%, then 54%.

#### The acting layer (Michael, Dec 15: acting layer and attention; Dec 16: lift by badge)

What an NPC acts on (suspicion, nominations, votes, what it says) is no longer the judge's
exact deduction. Three parts, all in `Connections.refresh` (constants in `sim/tuning.gd`,
`CONNECTIONS_ACT_SQUASH`, `CONNECTIONS_ATTENTION_*`, `CONNECTIONS_LIFT_*`):

- **Attention.** An item made of others' cards counts at floor + (1 − floor) × e^(−days ×
  decay): floor 0.5, decay 0.7 a day at Insight 0 down to 0.2 at Insight 1, days since its
  newest card was learned or brought up again (presented, or cited as a nomination's or
  accusation's reasons; Recency's `card_refresh`). A case freshens only what tells against its target
  (Michael, Dec 29): an item that speaks for someone accused over it counts on them as faded as
  it was before that case (`Connections.spoken_for`, `Recency.refresh_against` and `brought_against`). A day-old card counts about three quarters
  for a dull NPC and nine tenths for a sharp one; an old one, half. Items holding the
  listener's own readings count in full, and so does the core. Without a game's recency (a
  fixture listener) everything counts in full.
- **The squash.** The acting value is the prior plus 0.7 of the judge's move in log-odds. Proved
  and settled people keep the judge's value.
- **The lift.** A stored case's cards count at their badge's share instead of 0.7: weak 0.8,
  moderate 0.9, strong or damning 1.0; no badge or contradicts, no lift. For whoever the case accuses,
  only what tells against them is lifted (Michael, Jan 1): what speaks for them gets only the lift another case
  gives it (`Connections.lift_spared`). Everyone else gets the whole of a night's evidence lifted. A revised case's badge is
  the one it would have in a town that never heard the version it replaces, while it's being edited and once
  it's filed (`WorkshopCanvas.revising`, `ProfileJudge`); the "old news" figure (`case_news.gd`) still counts that version. The case's own joint
  push counts in full, as before, but never against the person it accuses (Michael, Jan 1; `Connections.cases`): clues that one thing explains say
  less together than apart, and that isn't taken off them. The lift fades by the case fade (0.5) a day since it was
  stored. The badge is the Test juror's category on the case, graded on the acting value, so it says
  how hard the case will land rather than the bare deduction (Michael, Dec 16; about 1 case in 4
  shows one badge weaker than the judge alone would give, none stronger): the one the player saw for a
  presentation, and for an NPC nomination the juror's grade of the nominator's claim from every card it
  cited, whether or not the player holds it (`game/case_lift.gd`; Michael, Dec 31). A citation with no graded case behind it
  (a meeting accusation, a relay) only refreshes attention and gets no lift (Michael, Dec 16).
- Stated reasons are measured on the judge's scale: the leave-one-out behind them
  (`drop_card_posterior`) compares the judge's value with and without a card (attention applied
  to both), and a suspect gets reasons when the judge's move from the same baseline reaches the
  bar, as well as the acting move. Under the squash alone a Seer's own reading had lost its stated
  reason. An incident's circumstantial push is measured on the acting value; its bar is 0.007.
  A murder-scene trace that fits a suspect is measured the same way, and isn't given as a reason when it did
  nothing to the listener or spoke for the suspect.
- `Connections.acting_layer` (on) turns it off for tests that check a judgement's arithmetic.

The Demon-type declaration changes movement grouping: Walker reads nights and traces
together; Hexer reads nights separately and day evidence together; no declaration reads
each night separately with the mixed Demon model.

### Attention: what gets explained or judged in the scoped pass

`workshop/reasoner.gd` bounds the scoped reasoning pass by Insight:

| Profile | Insight | Cards | Lines | Support budget | Rival budget |
| --- | ---: | ---: | ---: | ---: | ---: |
| Low | under 0.34 | 4 | 2 | 12 | 3 |
| Medium | 0.34 to under 0.67 | 8 | 3 | 24 | 9 |
| High | 0.67 and over | 12 | 4 | 48 | 27 |

Presented cards are read. In a focused presentation pass, the listener's own gift readings
are pinned outside the card budget. Cards linked as challenge grounds, disputed alibis, or
outing explanations are kept with the card they bear on.

Remaining cards compete by salience (`Reasoner._salience`):

- base 1.0;
- +2.0 for a gift reading;
- +4.0 if it names the premise target, otherwise +2.0 if it names someone in the presented
  cards;
- +1.0 for a counted-group reading that leaves the target out;
- +0.1 × trust in the source;
- plus recency, below.

### Recency

Recency is attention-only (`sim/recency.gd`):

- A card loses salience by age since it was learned or last brought up: 0.5 per day at
  Insight 0, falling to 0.1 per day at Insight 1, capped at 3.0.
- Presenting or citing a card refreshes its age for that listener. Whom that case accuses is kept beside
  the day (`refresh_against`), which only the belief model's attention reads.
- The town topic adds salience to cards naming or coming from that person. Nomination adds
  1.0, accusation or argument 0.6, defence 0.3; the total caps at 1 and halves each
  following day. The salience bonus is 1.5 × topic weight.
- Recency can change what an NPC cites, explains, or says in the scoped reply. Card age
  also sets the item's **attention** in standing belief (the acting layer, above), on its
  own curve; the salience terms here don't reach belief.

### What someone can give as a reason

- **Reasons from as many cards as they attend to, and no more** (attention limits what someone can explain, not what they believe; Michael, October). Since Dec 29 they can draw on the clues about each suspect that weighed most against
  them, as well as on what they attend to (`ReasonAttribution._citable`, `_within`; Michael, Dec 28; playtest 69657).
- **It only changes what they cite.** What they attend to, and what they believe, are left as they were. Whatever a nominator cites comes back to everyone's mind, so beliefs can shift afterwards.
- **A reason has to have moved them** (Michael, Dec 29). Each is worth how much less they'd suspect the person without the clue it rests on most, and they lead with the one that did most. One worth less than about five points of
  suspicion isn't given (`_that_moved_them`; the bar traces already had, `REASON_MIN_ITEM_CONTRIB`), unless it did at least half of a fainter suspicion (`_did_most`). Someone claiming the listener's own gift counts for everything they've said under it, taken together.
- **Nobody goes quiet for want of one.** When none of their reasons did enough, they say the reports considered together point toward the suspect, and can say so before the town. Where one clue really did it, the words name it
  (`SpokenReason`), even one of the kinds below.
- **Can't be picked as a reason:** a Burden somebody claimed, an account of who stayed in, or a sighting the suspect told themselves, except where one of them clashes with another clue. The words can still name an account or a sighting that
  really did it ("they said they were keeping watch, but Jory saw them go in"), but not a claimed Burden. Nor can they pick a clue that points at the suspect only by clearing someone else.

### Memory that persists

- Held cards persist.
- **A claimed gift is remembered beside any reading of it** (`MindLedger.hear_claim`; playtest 54238), whichever they heard first and however each was told. Told only the reading, they know
  the gift by that.
- **A night sighting told before the town is remembered by everyone there,** whichever way it came to be said: in testimony, called on, as a reason to
  nominate, in a defence, for or against a nominee, as last words, or in a Martyr's declaration (`GameMeeting._town_told`; Michael, Dec 27; playtest
  54667). The same telling heard twice at one meeting counts once (`Social._heard_today`).
- **A Burden told before the town is remembered by everyone there,** honest or a bluff: in the speaking round, as an Ill-Omened nominee's warning, or in
  giving up a love (`Burdens.town_keeps`; Michael, Dec 27; playtest 76676). It's then weighed like any Burden claim (section 4). Said again, it's the same claim
  and not a second one, unless it names another love or another night (`Burdens.holds_told`). Giving up a love is news even to those who knew of it.
- Every mind holds the town's home and work cards from setup (common knowledge;
  `WorkshopBridge._town_profile`), so a reading or trace about a block or workplace pairs with
  who lives or works there without a case bringing the card. They are built from each person's
  current home and workplace, and they sit outside a bounded listener's card budget (background,
  not evidence competing for attention; `Reasoner.common_knowledge`). Bonds and haunts are not
  included. The player's own view still gets profile receipts only as it unlocks them.
- The player's answers to an NPC's questions persist on that NPC (`player_answers`), and each
  answer that names someone leaves a push on the asker's acting suspicion of them (`player_words`,
  the latest per person), at its credibility in the player and fading by `CASE_FADE` a day. It
  touches the acting value only, after the squash (`Connections.words_push`), never the judge, and
  not a proved or settled person. An evil asker's cover mind shares both (`MindShadow._shadow_sync`).
  Each answer is also a statement-weight claim on the credibility record. Stage 1 of
  `docs/design/npc_questions.md`. Stage 3 (`sim/player_words.gd`) passes a top suspect, a sure-good
  or a verdict on a hanging on as gossip: the hearer gets the same push, weighed as any passed-on
  opinion (`Social.HEARSAY_TRUST_SCALE` x trust in the teller, capped at `HEARSAY_WEIGHT_CAP`), kept
  with `via` so a word the player said to it directly is never replaced by hearsay.
  Taking stock (stage 2a) adds "Did we get that right?" about someone hanged: its answer pushes the
  asker's acting view of the dead the same way (`TakingStock.WORD_STOCK`). It doesn't reach the
  living: the acting value isn't what the judge counts the evil from.
- What a case earned by its picks (section 3) persists the same way, apart from the player's words, since nobody knows of it to cite it: `case_merit`, the latest case per
  person. It goes when the case is taken back, or once the town has answered a revision of it.
- What an NPC has told the player of its own readings persists as a told prefix (`told_readings`)
  plus any reading told out of order (`dialogue_memory["told_player_readings"]`). Since #1077 an
  answer that names someone can draw out one later reading ahead of earlier ones
  (`sim/answer_disclosure.gd`). Every check of "already told the player" reads both, through
  `MindAnswers.told_privately`: `reading_disclosed` ("ask night", the gift answer's list),
  `volunteer_until`, the news an NPC offers on approaching (`social_approaches.gd`), and which of
  its readings a nomination may cite as known to the player (`MindNomination._visibility_maps`). A
  made-up reading evil was keeping quiet goes the way any told one does when drawn out
  (`MindAnswers._quiet_lies_told`: marked heard, put on the reveal, back on the cover mind).
- Stored-case joint weight fades; brought cards and the premise-centring lens persist
  until the listener holds the card another way.
- Core membership is remembered within the day, rebuilt at dawn or when firsthand cards
  change; newly held cards are tested when they arrive.
- Card-refresh days and the town topic persist as attention memory.
- Alignment and secret claims made by the player persist in the credibility record until
  retired or revised. Each alignment claim also keeps what the listener believed of its
  subject when the player made it: its connections chance that they're evil, from before a
  presented case was taken in (`p_then`, `Credibility._snapshot`). A restated claim keeps the
  first one. At dawn the claim's verdict is scaled by how far the listener disagreed then
  (`Credibility.disagreement_factor`, from `CRED_AGREED_FLOOR` for full agreement to 1 for full
  disagreement). An evil NPC's shadow keeps the snapshot its good self took, never its real
  mind's (`MindShadow._shadow_sync`). A scorched sigil is recorded for every listener as a claim
  proven right with no snapshot, so it counts in full (`Credibility.record_sigil`).
- Each reading heard from someone else is judged once, for whether it confirms what the
  listener knows or strongly believes, and how well it did is remembered. A confirmation
  raises trust in its teller. When a Martyr's save later proves the reading before the town (a
  Clerk's pair naming the Martyr, or a Registrar's “yes” on them), it is judged once more and
  earns only the trust still missing. Nothing else reopens it
  (`Social.reading_confirm_trust`, `ReadingConfirm.proved_in_public`). A reading naming as evil
  someone already hanged, or someone the listener voted to hang, confirms only through its
  content, never by matching the listener's belief (`ReadingConfirm._echoed`; Michael, Dec 21).
  A confirmation's trust is small 0.04, moderate 0.08, known 0.15 (`Tuning.Trust.READING_TRUST_*`).
- Rapport, credibility, trust in tellers, source doubt, and believed roles are separate
  memories; none is a substitute for held evidence.
- **A Warden's saves** (`warden_saves`): after a quiet night, a good Warden remembers a save at
  the door it guarded, with a belief discounted by other explanations it knows of, and trusts
  the protectee more for it (`World._warden_credit`). On a night the player's ward stopped the
  Demon at that same door, the save is the ward's and the Warden remembers none, whether or not
  it hears of the ward (Player Ward > Warden > Veteran; Michael, Dec 12).
  It remembers which saves it has told the town (`saves_told_town`; Michael, Dec 22): the ones so far
  when it comes out, then each new one at the next meeting. An evil Warden bluff does the same with its
  made-up ones. Listeners weigh each as any claimed save (section 4).
  Behind an evil Warden bluff, a save it decides to keep quiet about is settled the first time it comes to it
  and kept for the game (`saves_kept_quiet`, by night; Michael, Dec 31): it won't tell that one later, even if evil
  has changed its frame since. So the person it would have named never turns up as a save. Only the bluffer knows.

- **Lies caught about someone else** (`lied_about_other`; Michael, Dec 12): an NPC that saw Y
  somewhere on a night and heard Y placed elsewhere that night remembers the teller, Y, the night,
  both blocks and the day, with how sure it was per teller, Y and night (`caught_other:*`,
  firsthand or hearsay) and its face-aside decision (`face_aside_other:*`). Built, but nothing is
  caught until Lantern's `SourceDoubt.sighting_false_share` is on main (`Social._other_share`
  returns {} without it).
  **The vouch** (Michael, Dec 12): a supporter's window alibi at a defence ("Y went in and never
  came out") against the listener's own glimpse of Y out that night is caught the same way
  (`Social.vouch_lie_guilt`, the judge's alibi entry from Lantern's #993; a glimpse on Y's own
  block may only have been Y leaving home), remembered in `lied_about_other` with `vouch: true`,
  under the same `caught_other:*` and `face_aside_other:*` keys, and answered on the spot
  (`MindSupport._vouch_caught`, `rebut_seen_out`).

- **Evil's memory of its own Poisoner and its team** (`evil_plan.poisoned`, `evil_plan.team_then`;
  Michael, Dec 20; smarter evil 3.1): evil remembers whom its Poisoner poisoned each night, and, when
  a Seer, Dowser, Archivist or Magistrate reading is taken, who among its subjects was on evil's team,
  who was the Demon and their gifts (`World._note_team_then`). It judges a good soul's shared readings
  by that (`FabricationCheck.believed_true`, as taken). A false one that nothing explains (its own
  poison that night, a claimed Ill-Omened hanging, a good soul's claimed Mark leaning it toward evil,
  a Seer's red herring for a false "yes", an Archivist's reading while Marked is on the script, or a good soul's claim of the one burden in play) makes evil
  take the reader for Delusional and spare it at the kill (`Evil.inferred_delusional`,
  `KILL_INFERRED_DELUSIONAL`). Evil's choices only: no good mind's beliefs change.
- **Evil reading an unclaimed walker** (the walker note's `seen` flag; Michael, Dec 20; smarter evil
  3.5): evil's night notes record whether it saw a soul out with its own eyes (not through its
  Changeling's borrowed face, not by hearsay). An unclaimed good soul it saw is weighed at the kill
  as the average worth of the walking gifts it could hold (`Evil.walker_gift_value`). A soul who has
  claimed the Unrequited has its walks explained. Evil's choices only: no good mind's beliefs change.
- **A Warden's losses** (`Warden.losses`, from `warden_log` and the public deaths; Michael, Dec 31): a Warden remembers that someone it
  guarded was killed. It tells one friend in all (`loss_confided`), from the day after next. It tells the town once nominated, on the block or
  pressed hard, each once (`losses_told_town`). Listeners hear the guard as its own report and keep it like any other told to them; a Warden's report on
  someone who died is weighed as before. Evil bluffing the gift decides 1 time in 30 that the victim was its charge, once per person killed, and
  remembers the answer (`lost_doors_weighed`).
- **The one a Sexton told of its bell** (`toll_confided`; Michael, Dec 31): on the day after ringing, with a hanging likely and a Scion or Revenant possible, a
  Sexton tells one person in all, a trusted friend or the player. The friend holds it as any reading told to them, and doesn't pass it on until the
  bell has worn off (`Sexton.may_pass_on`). An evil friend makes evil believe the bell rang. Evil's fake does the same by the same test.
- **Evil's memory of a failed kill** (`evil_plan.failed`, `warden_suspects`, `vet_suspects`; Michael,
  Dec 21; playtest 73956): evil remembers whom it failed to kill and who was seen at the door. The
  failure keeps that soul off its list only while a protector could save them again: a living soul
  glimpsed at the door, a living claimed Warden, or room for a Warden nobody has claimed
  (`Evil.failed_kill_explained`). Once that protector is dead and none can be left, the penalty
  lifts. Another soul's Veteran claim rules the target out as the Veteran (`believed_veteran`); a
  claimed Veteran whose escape is spent carries no penalty. Evil's choices only.
- **Evil's own answer to a case** (`dialogue_memory.case_answers`; Beadle, Dec 24): evil remembers the answer it chose to each
  case and what its good self thought then. Put to it again, it stands by that answer unless its good self has come to think
  something else. A half-agreement forced by what it has said aloud lasts for that meeting and isn't remembered. It used to
  half-agree every time. Its answers only: no good mind's beliefs change.
- **How far the player's cases moved evil's good self** (`dialogue_memory.player_cases_on_mates`; Michael, Jan 1; #1802): for each case evil hears, it remembers how much its good self came to suspect each living teammate. Once the case has been put to the
  town, `Evil.case_talk` counts it as talk against them when evil weighs saving them (`Evil.worth_saving`): by its vote, by what it says it will do, and by its answer to a case. Only what it says beyond the talk since counts, so the accusations it
  sets off aren't added to it, and the same case put again adds nothing. It fades a day at a time as talk does (`HEAT_FADE`). Told to one person alone it doesn't count, but what it moved them then is kept for when the town hears it. Taken back, or
  replaced by a revision, it's forgotten (`GamePresentation._workshop_retract`). It changes what evil does, and nobody's beliefs.
- **The Town Hall records evil has heard** (`sim/heard_records.gd`; Michael, Jan 1): one told to it, told to the town, or in a player's case it heard. A record the player keeps private counts for nobody. When one says only one of two gifts is in town and somebody claims the other,
  evil may change a bluff it hasn't told anyone, and its made-up readings never name the gift ruled out. What evil does only: no good mind reads a record this way from here, and nobody's beliefs change.
- **Who the town could still be turned on** (`EvilFrames.believable`, `World.spoken_for`; Michael, Jan 1): letting up on its main target, evil turns only on somebody nobody has spoken up for and no reading has cleared. That includes a reading passed on for the dead
  (`World.relayed_readings`). Nobody's beliefs change.
- **What evil has been told in private** (`Evil.known_role`, `known_hostility`, `kill_threat`; Michael, Dec 23): for the
  Demon's kill and the Poisoner's choice, a gift told to evil, or a reading in it, counts as a public claim of that gift,
  by whatever the team has pooled. The Demon counts a suspicion of evil told in private as a public accusation; the
  Poisoner counts neither. A hint or a vague unease gives nothing. Evil's choices only: no good mind's beliefs change.
- **Evil's memory of who can be the Augur** (`evil_plan.augur_target`, `augur_crowd`; Michael, Dec 23): when a Hot on the
  Demon leaves only one person who could be the Augur, evil remembers them as its first target (`Evil.augur_target`).
  Someone in that building known to claim the Augur is taken for it. If someone who wasn't there is known to claim it,
  nobody is. The usual reasons to spare someone still hold. Evil's choices only.
- **Evil's plan to keep a strong gift poisoned** (`evil_plan.poison_keep`; Michael, Dec 20; smarter
  evil 3.2): for each good claimant of a gift that keeps reporting, evil remembers whether it drew to
  keep them poisoned rather than kill them, why (a wrong reading from a poisoned night, or only true
  clears), and whether and why it broke off. A refusal is remembered too, so it never draws again.
  While a commitment stands and a Poisoner lives, the Poisoner leans to them (not on a night the gift
  is idle) and the Demon spares them. It ends when a reading from a poisoned night still came out true
  against evil, the gift is spent for good, or evil takes them for Delusional. A Night Watch and a Confessor
  count too (Michael, Dec 23): evil judges a Night Watch's report by where its own people were that night, and a Confessor's
  reading by whom it names, or by whether any of evil's use the place when it can't remember
  (`FabricationCheck.keep_true`, from `evil_plan.team_then`). Neither makes evil take them for Delusional. Evil's
  choices only: no good mind's beliefs change.
- **A faked quiet night** (`evil_plan.fake_quiet`; Michael, Dec 22; smarter evil 3.4): evil remembers
  the night the Demon walked to a dead soul's home instead of killing, for whose bluff, and whom it
  spared. It happens once a game. A Warden bluffer's door that night and a Veteran bluffer's made-up
  attack follow from it. The judge has no explanation of its own for a faked night yet: it reads one
  as any quiet night.
- **An attack a Warden turned away** (`evil_plan.stopped_attack`; Michael, Dec 31): evil remembers the last such night its
  Veteran bluffer looked at, and whether it claimed the attack. Listeners weigh the claim as any Veteran's reading.
- **What evil has said at this meeting** (`Evil.said_side`; Michael, Dec 22; playtest 32927): evil
  remembers the side it last took aloud about each person, for or against, by speaking up, answering a
  case or accusing. It lasts for that meeting. Speaking up, answering a case, nominating and voting look
  at it before contradicting it. Evil's choices only: no belief changes. An answer to a case that says how it
  will vote takes the side of that vote: "I'd hang them anyway" is against them, though it turns the case down.
  Having said it will vote to hang them, it does (`Evil.said_yes`), until it says anything else of them at that
  meeting; its Demon is the exception. It settles its own vote before it answers, and leaves out how it will vote
  where its good self would vote the other way (`MindVote.evil_means_to_hang`; Michael, Dec 27; playtest 70821).
- **Which sightings a nominee can answer** (`MindDefence._sighting_known_to_defender`; Michael, Dec 27): up for hanging, someone good or evil answers their
  accuser's night sighting of them only if they know of it. It has been told to the town, or to them in private, or the player has put it to them, by itself or in a
  case, naming who saw (`sightings_shown`). It's matched by night and place, so an accuser who has told one sighting hasn't told them all.
- **The nights evil knows it was caught out** (`CaughtOut.nights`; Michael, Dec 27; playtest 70821): it remembers being shown
  that it was out (a sighting, a watch's report or a case, one put to the town included), besides nights it has owned and sightings the town has been told of.
  Only nights it really was out. If it has claimed nothing and bluffs a gift that stays home, it weighs a spare walking gift
  when asked about its gift in private, and before it claims to the town. Evil's choices only: no belief changes. "I was home",
  said to the town, stays on its record when repeated in private, or when it owns the night there.
- **A reading evil said it was holding back** (`held_readings`; Michael, Dec 28): asked about someone, evil whose bluff gives
  readings may say "I have my reasons, but I'm not ready to say". If it has an untold made-up reading against them, it remembers that
  one as its story (`Evil._lie_committed`): told later, it's that reading, never reworked to point at somebody else. With none ready,
  it remembers nothing. Evil's choices only: no belief changes.
- **A relayed dead reading, contested** (`RelayContest`; Michael, Dec 21): when a living soul answers
  a late relay with a different version of the dead's reading, each listener keeps only one version,
  never both (two from the same dead soul, night and gift would read as the dead contradicting
  themselves). A listener the dead told that night's reading itself keeps its own and takes the
  version that matches. One already holding a version, heard second-hand before, keeps it (first
  impressions stick). Anyone else takes the version of the teller it trusts more, and neither on a
  tie (common: many have no view of one teller or the other). Third parties lose no trust in either
  teller; the teller and the answerer, each told otherwise by the dead, doubt each other through the
  swap rule. Lantern reviewed the weighing (Dec 21).
- **A reading heard only second-hand** (`SharedLedger.passers`; Michael, Dec 23): each hearing records
  whether it came from the reader or who passed it on. A listener who never heard it from the reader
  allows that everyone who passed it on is evil and made it up; then it says nothing of its reader. One
  honest passer is enough to make it real. Night Watch reports, Lamplighter counts, Monitor reports and
  Confessor summonses are doubted the same way in the movement model, as their passer's word.
- **A dead soul's reading, swapped** (`Social.dead_reading_swap`; Michael, Dec 20; smarter evil 3.3):
  a dead soul's reading passed on, by gossip or at the meeting's late relay, is checked against the
  one that soul told this listener itself (its firsthand hearsay, same night and gift). If they
  differ, the listener keeps its own, takes nothing from the relay, and trusts the teller less, by
  the caught-lying amounts. Once per teller and reading. It applies to every relay, so an honest
  teller passing on a version that clashes is doubted too. Evil uses it: an evil soul that talked
  with a dead good soul who never claimed publicly may invent a reading for it (`Evil.dead_invention`): in a gift that fits,
  or in the very gift the dead had told evil of in private, for a night evil hasn't heard of. Only a listener
  the dead told otherwise can catch it.
- **A neighbour who noticed you stay in** (`dialogue_memory.said_out`, `sim/stayed_in.gd`; Michael, Dec 24): each person keeps the
  nights they've told the town they were out, and whether a neighbour has answered it. A neighbour with a real `stayed_in` belief
  for that night answers once, and the town hears it as a window alibi. The judge weighs it as it did before: only how often
  it's said has changed. The made-up alibi below is never used for it.
  Evil can also make it up of someone good (`evil_plan.stayed_in_frame`, a `stayed_in` belief marked `fake` and `frame`; Michael, Dec 24),
  once a game; listeners weigh it as any other.
- **A made-up alibi for the Demon** (`Evil.alibi_lies`; Michael, Dec 12): a Minion home on its
  Demon's block, on a night the Demon went out, may hold a `stayed_in` belief about the Demon that
  never happened (`fake: true`, a window glimpse), on a roll of its Insight times the pressure on the
  Demon. Only where its bluffed or claimed gift leaves it home and at its window, and not when it
  glimpsed the Demon out itself. Its cover mind syncs beliefs from nights it was home, so the shadow
  holds the made-up alibi as its own and tells it as a firsthand window alibi (a defence, an answer
  about the night). Logged as a lie (`alibi_lie`).
- **A made-up sighting that backs the Demon's walking claim** (`Evil.back_walking_claim`; Michael, Dec
  21-22): once the Demon has told the town where it walked (its Night Watch report, or a watch or guard
  told of at the meeting), a Minion home that night on that block may hold a window `saw` belief of it
  there (`fake: true`, `backs: true`), on the alibi lie's roll. It's the Minion's one sighting for the
  night. Its cover mind holds it as its own and tells the town as any sighting; listeners and the judge
  weigh it as they do any other. Someone who saw the Demon elsewhere that night catches it, unless they
  put the clash down to a Changeling. Logged as a lie (`walk_backing`).
- **Readings caught about others** (`lied_about_other`, `kind: "reading"`; Michael, Dec 12): a
  reading heard firsthand that names only others is weighed only where the listener's own readings
  (its info_log without made-up entries; evil's cover mind's) speak to someone it names
  (`SourceDoubt.reading_clash_people`, Lantern #985), then by the judge with the "lied about me"
  proof gates (`LIE_PROVEN_MIN`, `LIE_PROVEN_LIFT`). Caught, it remembers the teller, the people
  both speak to, the night and the gift, once per teller and reading (`caught:*:reading_other:*`).
  Trust only: no meeting rebuttal. Hearsay is never caught (`Social._caught_reading_about_others`).

- **Night answers already given** (`dialogue_memory`): an NPC remembers which nights it has
  confessed its secret for (`secret_confessed_nights`), and its account of each night
  (`night_accounts`).
  - Once it has owned a routine walk, that explains every night it could have walked (Michael, Dec 22): a claimed
    gift that walks nightly, or an Unrequited love (`BorrowedFace.routine_covers`). It calls no sighting or Night
    Watch list of such a night false, good or evil. A gift that walks only on some nights (the Sexton's,
    `RoleDef.walks_some_nights`) explains only the night it owned. A denial names its night where its own
    account of that night is "home".
  - The same secret confessed for another night is said as a repeat ("Again, I …";
    `MindAnswers.private_secret_line`).
  - A home alibi after a home account of the night before is prefixed "The same as the night
    before" (`same_home_as_before`).
  - Pressed at the podium about a night it already answered for at home, it stands by that account
    rather than replaying it (`MindPodium.press_night`). A first home account pressed with a
    sighting acknowledges the sighting first.

  Words only: no belief, vote or trust changes (#1168; playtest 58715).
- **A reading that calls the nominee evil, pressed at the podium** (Michael, Dec 23;
  `Confront.town_reading`): always offered, even when they've told the town everything. Someone Marked
  owns it before the town, and that's heard as any confessed Mark is; evil may bluff it. Anyone else says
  the reader is lying, the reader's gift is turned (or, to a Seer who has found them twice, that they're the
  Red Herring), or that the reading is wrong. For a reading over a pair or a group they may also say "it
  isn't me, look at the other", as in a defence: good only if it suspects the other at least as much as the
  reader, evil never at a teammate. The answers are drawn evenly for good and evil. Those are words only:
  the town's beliefs don't move. A reader called a liar trusts the speaker less, as anyone accused before
  the town does. A dead reader is only denied, unnamed. With a gift or readings still to tell, the answer
  comes first and the gift press follows. A reading their defence has just answered is greyed out.
  Pressed in private, the pair and group answer is offered too.
- **Pair-reading rebuttals** (`rebutted_pair:<accuser>:<partner>:<proof>`): an accused person
  answers a two-person reading once its partner died to the Demon or was proven innocent, and
  remembers it once per accuser, partner and proof, not once per reading. So a reader repeating
  the same pair draws one answer (`MindMeeting._queue_pair_rebuttals`; #1168).

- **A liar's frame memory** (`bluff_frame`): who its made-up readings have pointed at, kept per
  frame (evil's scapegoat, its Minion frame, and its Demon frame; two frames, Dec 12), so a new
  one doesn't clear them. A frame's memory drops when that frame changes (the other keeps its
  own), and
  ignores anyone since proven innocent (saved by a Martyr, or killed by the Demon). If a liar
  changes a reading nobody has heard (`Evil.recheck_lies`), people only the old version pointed at
  are forgotten, and its good self's evidence is replaced to match.

## 3. Card answers and selected options

Most on-card answers are the player's theory, not evidence:

- who registers in a pair or group, or who in a Dowser's crowd was the Minion. A Dowser's "yes" takes
  anyone there who could have been one that day, or "because Marked"; its "no" asks nothing. Any number
  of the crowd can be picked, even more than the town has Minions, and the strength is the same however many are.
  The Dowser's card asks on the faces it read; a Night Watch's asks why the person was out only when it saw them out;
- on a Trace Chain with the Maniac on the script (experimental), which traces of a night one killer left (two for the Maniac, one for
  the Demon), and which hanged person was the Maniac. The judge doesn't read either choice: it weighs who hunted for itself (section 4);
- which blocks or residents a counting reading names;
- who registered as Marked;
- a Seer registration cause;
- which Town Hall role the player believes is in play;
- assumed alignments or Marked identity in `positions`.

**Being right about them counts, since Dec 25** (Michael; `game/card_picks.gd`, [card_choices.md](design/card_choices.md)). When a case is put to the town,
its picks are scored against the truth, and a good score pushes every listener's acting suspicion of its subject the way the case argues, by up to 0.5 in log-odds. A poor score takes back some of what the case did, and a blank answer does nothing.
How obvious a pick was is judged from every card on the player's board that can be weighed; one that can't, such as a rumour that someone unnamed holds a gift, is left out.
A Medium's account that says nothing ("I learned nothing they hadn't already told us") counts for nothing, and doesn't stop the rest being weighed.
Several cases about one person add up, each pick once: the bonuses are capped at that 0.5 first, and then the costs come off, by as much at most, so a wrong pick always costs something.
A pick taken out of the case takes what it earned or cost with it (Dec 26). Wrong picks undo only what the case still does to each listener: ground lost to a revision
that argues the other way, to one shown in private, or by taking the case back no longer counts. Ground won in private does, so showing someone a case there first doesn't spare it. Who was a Minion goes by the time the reading tells of, so a Scion counts until it rises. It lands after the replies, isn't evidence, and touches neither the judge nor the badge. Lying, Mistaken and Delusional calls are scored too. Why someone was out,
a Lamplighter's walkers and a Psychologist's false statement aren't.
A Coroner's early "I chose X" is judged like a reading: true from the one who really chose them, so calling it Lying is a wrong pick (Dec 28).

Otherwise these affect `CaseEval._theory_fit`, validation, the case signature, and whether the
scoped reply says the conclusion follows only if the player's choices are granted. They do
not change the evidence posterior or standing suspicion. In particular, the Town Hall
`in_play_role` answer does not condition the shared belief refresh.

Every question is asked on the card itself: there is no separate answer window (Michael, Dec 23). The one
exception is an Augur's Hot reading, whose card has no room for the town's faces. Its right-click menu asks
"Who was there with them?".

A night's account asks for no answer ("out on the lamp route", "keeping watch over the Square": a
report with `duty_only`, no result). It says where the teller was and why, so its card shows only its
own words, with nobody to pick. How it's weighed is unchanged: it places the teller out that night.

Exceptions, because they compile into another mechanism:

- A Psychologist `false_slot` plus `false_reason` answer becomes a reading challenge or
  test factor in `CaseGraph.compile_case`, but nothing that grades or hears a case today reads it:
  on three real deals every pick left the badge and each listener's suspicion exactly as they were
  (measured Dec 24). It's a note, like the picks above.
- Without any answer, a Psychologist pair is weighed per world by every listener, NPCs included
  (F25; Michael, Dec 12; `case_eval_classes.gd _psych_factors`, kernel kind 3). Where the
  Psychologist reads soundly, the pair's chance is 1 − tA × tB: a good speaker's statement holds
  but for the usual error, an evil one's only `PSYCH_UNTRUSTED_TRUE` (0.35) of the time. So
  suspicion goes to whichever of the two likelier told it, and a pair naming two souls known good
  doubts the Psychologist instead. A good speaker's gift reading can also be false at the deal's
  broken-gift chance (poisoned or Delusional; option (b), Michael, Dec 12), so a pair of two
  readings blames its speakers less than a pair of sightings. Speakers' alignment is read per
  world; their broken gift by that deal-wide chance, not per world. The old rule, which ruled out every sound-Psychologist
  world once both statements were cited, is gone.
- An outing reason and citation (“out on their gift”, “for love”, “evil errand”) are not
  mere answers. A valid citation can pull the cited claim into the case and change how the
  movement model reads the outing.
  In practice only an Unrequited love, or a walking gift not yet claimed in public, changes a
  grade: a public claim is weighed whether or not it's cited, and "evil errand" adds nothing. The
  menu offers only claims that can explain that night's walk (Dec 24).
- **The gold outline's rule** (Michael, Dec 23; `game/case_choices.gd`): it shows wherever an unmade
  choice can matter, whether or not it would change this case. Today that is a choice the case can't be
  filed without, and why someone seen out was out, where a claim on the board could explain that night.
  Who a reading means, a Town Hall role and which Psychologist statement was false change no case yet,
  so they aren't outlined.
- A reading-challenge modifier is separate from an answer. It acts inside its stored case:
  mistaken or impaired readings are discounted there, a lying challenge can put a floor
  under the teller, and the player's failed-gift call also counts as honest-doubt testimony.
  When a lie call's grounds are the teller's own statements, the clash stands without the
  "which side is wrong" trust contest (one speaker can't outweigh itself), and a lie call with no
  grounds takes the teller's other statements in the case as its grounds (Michael, Dec 21). A
  Lamplighter count clashes with them when they rule out its honest branch (the movement model's
  own test).
  **A lie call also says the reading is false** (Michael, Dec 27). Each listener who hears the case takes the
  player's word that the teller is evil and what they said isn't so, for a small push from the player's
  credibility, the same as "holds a Burden" (`SharedLedger._add_lie_word`, `Solver.lie_table`). There's one word
  per teller, however many of their readings are called lies. Some gifts' readings could be false in any world
  (a Clerk's "one of them is the Medium", a count of walkers, a sighting), and there the word says only that the
  teller is evil. The reading itself still counts in full. Only a reading weighed by its teller is read beside the word; one weighed with
  its night (a Night Watch or Lamplighter) isn't, so there it works through the case alone. The word is never grounds for its own call, and the
  teller isn't told it. A case that accuses someone adds no word for its lie calls on that same person: "X is evil, because I say X lied" is only the
  player's opinion of X (Michael, Dec 27). Beside the grade, `WorkshopCanvas.if_believed` gives the grade the case would have if the
  town took its lie calls as settled, except in a case about the person it calls a liar.
  On the canvas, a reading and its challenge go into a case together: a reading strung to its challenge is
  filed challenged whichever of the two is linked on, and a challenge brings the reading printed on it. A
  challenge with no strings at all isn't in the case (playtest 54667).

Answers are carried across case revisions for the player's convenience. That carry-over is
not NPC memory of the answer as a fact.

## 4. What the solver assumes, and what must be explicit

### Assumed or background

- The script and setup: town size, evil count, possible gifts and burdens, alignment
  epochs, and whether role or identity worlds are needed for the judgement. A ready role counts as possible on any script, and an experimental one only where the script lists it
  (`WorkshopBridge.possible_roles`). Since Dec 26 that takes in the Confessor and the Augur, so neither is weighed on The Usual Sinners.
- The public record: deaths, executions, silencings, Martyr substitutions, Demon victims,
  announced ward attacks, and other public events in the timeline.
- **The Demon is alive while the case goes on** (Michael, Dec 29; `Solver.not_demon`, `Solver.as_dealt`): hanging it would have ended the case, or a Scion rose. So nobody dead is the Demon in
  anyone's reckoning, the player's board included, though the dead may still have been its Minion. Suspicion is measured from the chances as dealt, so each death counts as news and the
  living are suspected a little more for it. It stops once good has won.
- The listener's own alignment, gift, readings, outings, and proven knowledge. A Martyr
  substitution also gives a public known role.
- **The listener's own burden**, unless it's hidden from its holder (the Delusional): a holder
  rules out every other burden, and anyone else holding its own. An evil soul's good self (the
  cover mind it reasons with) knows the burden its real self holds. Before Dec 20 that cover read
  as holding none, so a Marked soul the curse turned would weigh someone else being Marked
  (playtest 58715, note 8). Anchor: `WorkshopBridge.own_burden`.
- **Latest public role claims, only when a case is put to a juror.** They are background on
  both sides of the case, read by the role check and movement model. Citing the same claim
  does not double-count it. An older superseded claim is not background. A public claim is
  never treated as a known role. An NPC's own refresh does not read this background layer;
  NPCs already receive public claims through their ledgers.
- Held claims, confessed secrets, and profile cards as context for the pairings above.
- A report's source may be evil, bluffing, impaired, Delusional, or otherwise wrong. The
  solver weighs those explanations; the player does not have to premise them one by one.
- **A witness's word on someone else's night may be a lie.** A sighting ("I saw Y out") and,
  since #993, a vouch ("Y was home", "I saw Y go in and never come out") are each weighed against
  their teller in the sighter contest: where the teller is evil, the card says nothing about Y.
  Before, a vouch held as hard fact whoever told it, so a vouch the listener's own glimpse
  contradicted could only mean the glimpse was wrong. A liar couldn't know the listener had been
  watching, so that glimpse stays out of how often a liar would tell the story: a disproved vouch
  now costs its teller, unless a Changeling's stolen face explains the glimpse just as well, or the
  teller is past the two weighed as possible liars about one person: then their word is still believed
  outright. A Night Watch's own report counts as its own glimpse
  (`_disproved_vouches`; Michael, Dec 22). A person's own word about its own night is
  still priced by its alignment (`_sighting_contests` in `workshop/live_activity_factors.gd`).
- **"I never saw them come out", against someone who has told of a walk that night** (Michael, Dec 24: "Suspecting both seems ideal";
  `_answered_walks`): an evil witness may have heard the walk claimed and picked this lie because of it, so what the walker had said
  stays out of how often a liar would tell it. The two share the suspicion. It applies only where the walk was told first, or at the same
  meeting: the night's own account of a walking gift, or an outing they owned to. A claimed gift alone isn't enough, and a Medium's word
  from the dead is priced as before. An honest witness is still taken to be right that they stayed in all night.
- **A witness weighs its own window alibi.** Someone who saw a neighbour go in and never come out
  holds that as a card of its own, told or not: the same card its spoken words make, so telling it
  adds nothing twice. Before, only those it told weighed it (playtest 38229; Michael, Dec 22). The
  alibi evil makes up for its Demon is left out: its cover mind can tell it, but doesn't weigh it
  (`_listener` in `game/workshop_bridge.gd`).
- **A Warden's claimed save counts as far as nothing else explains the quiet night** (Michael, Dec 22;
  before, a flat 70%). The rivals are a living Veteran claimant (an equal explanation), or with none
  the chance of an unclaimed Veteran, fading as others claim, and the chance the Demon is a Hexer. It
  counts for nothing on a night the Demon is known to have gone to a door, the player's ward's
  included. What's left speaks for the person guarded and for the Demon's route, never against the
  Warden, who gets one credit apart: up to 1.5 times as likely to be real, once, from their best save.
  A quiet first night earns no more, on purpose (`LiveActivity.quiet_rivals`, `mark_guards`;
  `CaseEval._save_factors`). The Warden's own belief in its save is separate (section 2).
- **Every count from an evil Lamplighter says nothing.** The judge weighs up to two
  counts as sound or broken, the latest nights first. A teller's counts past those two are weighed together: in
  full where the teller is good, as nothing where it's evil (`_spare_counts` in
  `workshop/live_activity_factors.gd`; Michael, Dec 21). An honest teller's extra counts carry no chance
  of poison or Delusion. A count a Medium passes on from a dead Lamplighter says nothing where the Medium
  is evil, as well as where the dead soul was (Michael, Dec 28).
- **A Lamplighter's own count that can't be true** (Michael, Dec 24; `OwnGiftDoubt.own_count_impossible`): when its own sightings that
  night, or traces, rule the count out, the Lamplighter is sure its gift was turned. No other gift doubts a reading the judge can't check.
- **A Lamplighter's count against its teller's own word.** A count is mixed as sound or broken
  (poisoned, Delusional) in a good teller's world, and says nothing in an evil one. The sound
  branch is ruled out when no route fits the count and the certain evidence: the count itself,
  the listener's own nights and sightings, physical traces, and, since Dec 21, the teller's own
  sightings that night. A good teller's own sighting is as honest as its count, so "nobody else
  out" beside "I saw Merrin out on my duty" leaves only a broken count or a lie, and tells
  against the teller. Before, that pair registered nowhere (playtest 73956, Bartholomew).
  With a Changeling on the script, a glimpse may be a stolen face, but a count of nobody is
  still ruled out by the teller's or the listener's own glimpse of anyone else, since someone
  wore the face. Anyone else's sighting still can't rule a count out, since it may be the lie.
  Anchors: `certain_for_count` and `own_glimpse_of_other` in `workshop/live_activity_factors.gd`.
- The current Demon-type declaration, or the mixed model before one is made.
- **The Confessor's summons**, on a script that can deal one. From the first night, any living
  person but the Confessor may have been called to their workplace or a haunt, the Demon and its
  Minions included. Someone staying in is taken there and sincerely believes they were home;
  someone with a walk of their own goes there first, then on, and remembers only their own walk.
  So a sighting on a third block doesn't by itself rule someone out as the killer. Nobody has to
  premise the summons (`AddSummons` in `workshop/cs/LiveActivity.cs`).
  The excuse fades as the town accounts for itself (Michael, Dec 21): while anyone alive that night
  has claimed or reported as the Confessor, it counts at the script's full chance; otherwise by how
  many of that night's living haven't claimed another gift, down to none. That takes good people's
  claims as true: "we may need to revisit this when we add good NPCs that can lie"
  (`mark_confessor_open` and `summon_share` in `workshop/live_activity_base.gd`).
  A Confessor holds no sighting of the person it called that night, since it met them, and none of anybody on a
  night it forgets who came (Michael, Jan 1; playtest 79944). Once it has told of
  calling someone, a sighting of them that night from the same Confessor is that summons, never a lie about
  them (`SourceDoubt.innocent_share_of_claim`, and `LieGuilt.told_summons` for trust, which needs the claim
  public and the reading shared; playtest 84166).
- **A claimed Sexton who never tells of a toll is doubted,** from day 4, by the chance a real one would have rung and told by now
  (`RoleConstraints.sexton_silence_factors`, from `Sexton.rung_by`). That goes by the living, the dead, the hangings and the script: with a Scion,
  Revenant or Poisoner possible, a Sexton that thinks may be waiting for a night that matters. It's never surer than 9 in 10.
- **A good person out who says "I was home"** (or refuses to say) is a 1-in-5 lie for a claimed
  walker, who hides a gift, and for someone with no claim. With a claimed gift that stays home it's
  1 in 50, since nothing in the game takes them out and has them hide it (Michael, Dec 21). The older
  rates stay for the Unrequited, claimed or in the worlds where they hold it; for a lie they've
  since excused; and for a Sexton on the night they tolled (`_own_home_out_rate` in
  `workshop/live_activity_pack.gd`).
  An excused lie is softer still: about 1 in 3 when it's excused by an answer given when confronted, and a little over 1 in 4 when
  they own up unasked, by claiming a gift that walks with a report for that very night, told no earlier than the "home" (Michael,
  Dec 26 and 27; playtest 70821). Both ways, it counts once, as the first. What order things were said in is the order the listener heard them. A Medium who tells of a visit has said they were out that night. Evil's bluff counts the same (`LiveAssessment._mark_excuses`).
- **What a fallen curse proves, to evil's estimate of the town too.** A Revenant's curse, beside the vote
  and the hanging it fell on, proves the hanged soul was evil and that someone who voted for it has
  turned. Townsfolk's own views read that from the public record, and so does the view evil uses to guess
  what the town thinks (`ReasonAttribution.public_view_from_world`, read by `FabricationCheck`,
  `EvilFrames` and `LieGuilt`). Both take the vote through `PublicEvidence.vote_record`.
- **A burden the deal never puts on a gift is impossible for whoever told a reading of that gift, too,**
  not only for whoever claimed it by name: a Rumormonger never holds a burden alone, and the Unrequited
  never has a night-walking gift (`ScriptDef.PLACEMENT_RULES`). The judge weighs worlds in groups, and
  every world in a group is now possible or impossible alike (`test_grouped_worlds`).
- **With the Vindictus on the script, a night after a hanging may have been one the Demon couldn't be seen on** (experimental;
  Michael, Dec 24, and Dec 29: only the Demon; `workshop/dark_nights.gd`, `LiveActivity._dark_mix`, `LiveActivityKernel.FlagDemonHidden`). In worlds where
  the hanged soul was a Minion, whoever is the Demon shows to a glimpse, a watch or the player's lookout as somebody at home would. So not seeing them
  says nothing of whether they're it, and a good soul who saw someone out all but clears them, or by less where a Changeling could have worn their
  face. What's said of anyone but the Demon reads as on any night, and an evil soul's lie is as common. A Marked soul brings it at the usual 65%.
  Where a Scion could have risen, it's even odds that the hanged soul was the Demon and the night an ordinary one. Nobody is told of such a night.
  Counts, the Confessor's call, the Monitor's nights, traces and "I saw them go in and stay in" are read as ever. A watch that missed someone doesn't
  clash with a gift that took them there if they could be the hidden Demon, one person at a time. With two Demons on the script, which it is counts as
  one fact for the whole game.
- **With the Maniac on the script, a Minion may have done the killing** (experimental; Michael, Dec 24; `workshop/maniac.gd`,
  `LiveActivityKernel.ManiacScore`, `docs/design/maniac_judge.md`). Each possible evil team is weighed as having no Maniac, or with each of its Minions
  as the Maniac, each as likely as any Minion kind on the script. That Minion went out for every kill until they were hanged, and the Demon kept
  home, except on a night a good Sexton rang the bell.
  - One trace at a scene is never the Maniac's, two are likelier theirs than the Demon's, and three take a Maniac. People go by how many traces
    they've been told of. The judge weighs every way of pairing them, whatever the player lit.
  - A Veteran's attacker may have been a Minion who lives on that block.
  - A Gravedigger or Monitor who names the Maniac, or another Minion, says who did the killing or who didn't.
  - A told bell, a Veteran's attacker and a Minion a Gravedigger found are read beside the walks and the Hexer's days, and count once themselves.
  - "The Demon spared them" counts as much as the Demon may have been the one choosing.
  - Beside a Breathstealer each killing shows whose it was: a victim who woke silenced was the Demon's, and one who didn't was the Maniac's. Killings
    that change hands when someone hangs point at them, and another of the Maniac's clears them of it. That's public, so it counts once
    (`Maniac.hanged_odds`). A believed bell gives its night back to the Demon, which can clear them or restore the case. Nobody is credited with a quiet
    night that only the change of hands made.
  - Beside a Vindictus, the Demon can't be seen on the night the Maniac hangs, and the killing changes hands on it, so not having seen them fits. The Maniac, a Minion, is seen as ever.
  - Beside a Hexer nothing marks whose a killing was. On the Maniac's nights somebody walked to the door and the day says nothing. On the others nobody
    walked, and where people spent the day is what tells. Its nights are read together, as a walker's are, with the days counted once beside them.
    A guard explains a quiet night a little better than beside a lone Hexer, since a Maniac always comes (`Maniac.hunting_odds`).
  - It goes with any Demons (`READY_DEMONS`). With two kinds on the script, which it is stays one hidden fact, each weighed with its own Maniac.
- **Someone waking silenced settles that the Demon is the Breathstealer,** with or without a Maniac (`Content.demons_left`). Beside a Maniac, the earlier killings with no
  silence were then the Maniac's. Nobody works out that a Breathstealer who has silenced no one must have a Maniac hunting for it.
- **A Night Watch's report** (Michael, Dec 24 and 28; `workshop/watch_reports.gd`) speaks of one person on one block. "I saw them out"
  counts against them as a sighting does, "I didn't see them out" speaks for them there that night, and neither says anything of others. "Didn't see" is
  never told of a stolen face, so a Changeling doesn't soften it. An evil one's word is contested as any sighting is.
  A broken one is wrong three times in four, so people doubt it by that share of the chance its gift was broken (`SourceDoubt.unmixed_error`).
- **A Gainsayer's reading** (experimental; Michael, Dec 24; `SolverKernel.ContentGainsayer`) holds in a town only if the person
  it names isn't that town's Demon and the town's burden isn't the one it names. The person may still be a Minion. The Minion
  fact cuts no town, since towns don't hold which Minion roles were dealt, but no reading that finds that Minion can be true beside it
  (`RoleConstraints.FlagExcludesRole`), nor can a good soul have met the Changeling in their own face (`KindOwnFace`). Its reading is weighed beside
  any such word, and beside a claim to the burden it says nobody holds (`denied`, `Connections.items`), so each tells against the other. It's about the start of the case: where someone evil has been hanged since, today's Demon may be a
  Scion that rose. A reading thought broken says nothing, as a whole;
  there's no per-fact "wrong three times in four" allowance yet. A burden fact it kept back and told later is a second reading
  from the same night, checked on its own.
- **A Night Watch's or Monitor's report** is doubted only as far as its watcher may have been
  poisoned or Delusional (Michael, Dec 21). The flat 8% error on top is gone
  (`SourceDoubt.unmixed_error`). From a watcher taken for evil, a
  report says next to nothing, whether it saw someone or didn't
  (`_sighting_contests`; playtest 35941). A Confessor's word on whom it met,
  and where, is doubted only for an evil Confessor: a broken one gets the soul wrong, never the meeting.
- **What the player saw is heard at 0.80 + 0.20 × credibility** (82% to 98%, 90% at the usual 0.5;
  Michael, Dec 21), not the 0.35 + 0.65 × trust anyone else's sighting gets. A case's own weight still
  follows credibility too. Who a vigil shows staying in, and a night when nobody stirred, are heard the same way:
  at the usual standing that's a little weaker than before (about 1 in 9 that the lookout missed
  someone, was 1 in 20). Against a claimed walker it's stronger than before from a credibility of about
  0.62, and against anyone else from 0.8.
  Passed on by an NPC, neither is heard above the player's own word; heard from both, the player's own
  word counts.
- **Three 5% allowances are 1%** (Michael, Dec 21): a vigil missing someone, an honest claimed walker
  staying home, and a good person out with no reason to be. A Demon's victim stays 95% good.
- **With a Changeling on the script, any glimpse may be its stolen face, and it wears one a
  night.** When someone publicly proven innocent was glimpsed that night, the others glimpsed
  that night are more likely to have really been there, unless the listener believes the innocent was
  out anyway (their own word, or a summons). The player doesn't have to premise it,
  but the glimpse of the innocent has to be in the case or known to the listener.
  The Changeling never walks as itself, so a glimpse that may be a stolen face sees a Minion out
  in its own face only at the script's other walking Minions' rate (`minion_walk_rate_as_itself`);
  Vigils, traces and toll nights still see every walk (Michael, Dec 12, option (a)). A claim of a gift
  that keeps its holder home is already weighed by the movement model: an honest holder is out
  1 night in 100, against about 1 in 6 for someone with no claim. A good soul is out only on a
  walking gift, a burden that walks (the Unrequited) or a summons; the judge keeps no "night secret"
  (Michael, Dec 21: night secrets abandoned for strictly mechanical solutions).
  How far a walking gift explains a night out goes by how far its claim was believed. A Medium declares theirs by claiming it, and to someone who never heard the claim, by passing on
  the dead's word (`LiveActivityKernel.RoleHearing`; playtest 54238).
- **Someone seen out may blame a stolen face themselves** (Michael, Dec 22), before the town as in private.
  It's a guess: no card, and it moves no belief beyond their "I was home". They remember the answer they gave
  for that night and keep to it, and they don't go on to call the witness a liar for it. They don't say it once they really know the
  Changeling was dead by then: their own Gravedigger's or Executor's reading, or one heard from someone publicly
  proven good, from that person's own mouth: one passed on doesn't count, even said before the town (`Confront.town_blames_face`, `Confront.knows_changeling_dead`).

- **"I saw my own face"** (Michael, Dec 22). A witness who met the Changeling wearing their face is
  certain of it; anyone they tell believes it as far as they trust them, and someone who doesn't trust them
  at all, not at all (Michael, Dec 23; most other words are half believed from anyone). To that extent a
  Changeling is in play and that night's one face was the witness's: the others seen that night were
  likelier really there, and other nights' sightings of other people tell a little less. A sighting of the
  teller that night tells less against them, but their face is at most three times as likely as usual to be
  the one worn (`OWN_FACE_EXCUSE_MAX`; Michael, Dec 23), so it still counts; what was seen of them on other
  nights counts as it did. It earns the teller no trust, and it excuses only what clashes with their own account: seen where
  they say they were anyway, the sighting still speaks for them (`says_there`). (`own_faces` in `workshop/live_activity_base.gd`.)
  Seen from the window, it's told at the next meeting; on a watch, once that night's list is told; met out of
  doors, once they've owned the walk. On trial or answering a case before the town, at once when that's where they own it. In private, they tell the player when asked about that night. Reported seen
  out that night, they answer with it every time. Evil that was out on work it can't explain may say it too, on 1 in 4 of those nights
  and once a game at most, with no Changeling of its own alive (`sim/own_face.gd`).
- **Once the Changeling is really known to be dead, later nights have hardly any stolen faces** (Michael, Dec 22 and 23):
  by the listener's own Gravedigger or Executor reading, or one from someone publicly proven innocent.
  Anyone else's word leaves the faces as they were. (`mark_faces_end` in `workshop/live_activity_profiles.gd`.)
  A stolen face is then only as likely as that reading is to be wrong: its gift may have been poisoned or Delusional, and
  where only the Demon's visit speaks for the reader, there's the usual 5% that they're evil. Someone a Martyr died for has no
  such 5%.

Anchors: `face_used` in `workshop/live_activity_profiles.gd`, `workshop/public_evidence.gd`, `WorkshopBridge.capture` in
`game/workshop_bridge.gd`, `LiveAssessment.prepare`, and `CaseEval.evaluate`.

- **A Dowser's reading (Michael, Dec 24; the Diviner's until Dec 31).** A "yes" fits a town where someone in the crowd was a Minion, or
  Marked and registering as one (65%, the judge's usual rate). The Demon never counts, so a "no" leaves everyone there as
  likely to be the Demon as before. Someone the Revenant turned doesn't count. A Scion counts until it rises: when
  someone evil was hanged after the reading, the judge accepts it if it fits either today's Demon or the hanged soul having been the
  Demon that day, without weighing how likely the rise was. Anchors: `SolverKernel.CrowdHeldMinion`, `Solver._crowd_minion_holds`.

- **"That isn't what you told me"** (`sim/two_gifts.gd`; "Good townsfolk may lie" on; Michael, Jan 1). Whoever was told one gift in private and hears another claimed says so at the meeting, unless they trust the claimant and it looks like hiding. Others who side with them hold the private claim second-hand, dated when it was made, and suspect the claimant by as much of what the one who was told does as they heard it (`WithdrawnClaims.as_heard`): from 33%, to about 34% where it looks like hiding and about 42% otherwise (waiting for Michael). The player showing the same card in a case adds no more than that. Evil hears the real gift too.
- **A claim someone took back asserts nothing to whoever heard them** (`workshop/withdrawn_claims.gd`; Michael, Dec 24). Its cards stay, quoted, readings
  passed on by a Medium included. The person looks worse for the lie: more so if a reading told under it pointed at or cleared someone, or if the new gift
  explains a night they'd been seen out. The same gift claimed again later counts afresh. The town's half is
  `sim/take_back.gd`: evil does it at a meeting when it's caught and can claim a gift that fits (a spare, else a guess, else a rare double claim); only with "Good townsfolk may lie" on, off by default.
  A lie that hurt or cleared someone counts for more, unless all its reading told this listener was what they already believed: it points at nobody, and they'd
  held everyone it clears at a 15% chance of evil or less, by their own judgement (`TakeBack.already_held`, `HOLDS_GOOD_BELOW`; Michael, Dec 29). The player's board and the Test always count it in full.

- **A good person may have claimed a gift to stay safe** (`workshop/good_liars.gd`; Michael, Dec 24 and Jan 1), only with "Good townsfolk may lie" on. Where a claim of the Martyr, Sexton or Veteran
  can't be true, a town in which its claimant is good is still allowed for, at a quarter of evil's weight, and what they said as its holder then says nothing. Not once they've stood by it through a later meeting
  after a rival claim. Such a claim is no word on where they spend their nights. The Clerk, Rumormonger and Surveyor are treated alike once `SafetyLie.with_readings` is on, but at a tenth of evil's weight, and their
  readings then carry a small honest doubt, like a poisoned gift's. What a Medium says a dead person was is never taken for that person's lie. Still assumed: a Confessor hiding behind another gift isn't
  counted among who might have called someone out.

### Must be explicit

- Private claims, readings, sightings, and profile facts: the listener must hold them, and
  the case must cite them to make them part of its joint argument.
- A superseded public claim, if the older statement itself matters.
- A Town Hall record. Its either/or is evidence only when cited; the player's chosen role
  remains an answer, as above.
- An outing explanation citation. Public-claim background helps the movement model, but an
  explicit “out on their gift” citation still needs the included walking-role or applicable
  secret claim card.
- Reading challenges and their grounds.
- Card answers and assumed positions, if the player wants the conditional theory stated.
- The Demon-type declaration. It is the player's call, not inferred from the cards.
- Circumstantial-evidence hubs and interlinked premises, if the player wants that grouping
  or label. Neither creates conditional logic by itself.

Tavern gossip remains unattributed and cannot be used in the Workshop. A relay keeps its
original source and transmission route; presenting a copy does not replace trust in the
teller.

## 5. Interlinked premises

**A player can't make these any more (Michael, Dec 23).** Each Workshop tab holds one case with exactly one premise
(`CanvasModel.one_premise`, on in the live editor), so there's no second premise to link. They remain in:

- **Cases filed before tabs.** A filed case keeps its nested form, and is still judged as below.
- **Drafts from before tabs.** They open as one tab a premise (`split` in `workshop/canvas_tabs.gd`). A supporting
  premise's cards are linked straight into the main one, and it also gets its own tab. A filed case opened
  without its saved canvas is flattened the same way (`rebuild`).

The two link shapes that got called interlinking:

- **Supporting premise → root premise.** The supporting branch's cards are endorsed and
  enter the root case. The supporting conclusion is assessed as a scoped claim, and the
  branch forms a reasoning line for attention. The root case is not weighted by the
  supporting premise's agreement, and only the root alignment premise supplies centring
  targets.
- **Premise → card (“given <premise>”).** The premise's evidence and the card both enter
  the root case, and the canvas labels the link. The card is not judged conditionally on
  the premise, and the Test juror does not report “strong if the premise holds; the premise
  is moderate” as separate quantities.

So interlinking is not wholly inert: it changes which cards are in the case, how they are
grouped for bounded attention, and which scoped claims are assessed. As conditional
reasoning, it is cosmetic.

Anchors: `CanvasModel.compile` and `CanvasModel.connect_cards` in
`workshop/canvas_model.gd`; `Consequences._arguments` in `workshop/consequences.gd`;
`Reasoner._prepare` for line budgets.

## Adjacent distinctions worth keeping straight

- **Voiced stance is not scoped stance.** Voiced stance measures how far suspicion moved
  during presentation. Scoped stance judges agreement with the case's contents and supplies
  spoken reasons. A case everyone already believed can therefore voice “reject” while its
  scoped stance accepts.
- **Rapport is not credibility.** Rapport is how the NPC feels about the player.
  Credibility is the player's track record and scales the player's word and stored cases.
- **A stored case is not the cards.** The joint connection fades and can be replaced; the
  cards it brought remain held at their single-card values.
- **Context is not evidence for the case.** Public claims and held claim/profile context can
  change how cited evidence reads without earning the case evidence credit.

## Slated / not built

- **Helper text for interlinked premises:** no longer needed. Players can't link premises since Workshop tabs
  (section 5).
- **Full conditional Test-juror reporting** for a premise → card link remains later work in
  `BACKLOG.md`. It would need new juror machinery, and a way to make such a link, which tabs took away.

## Change log

- **2027-01-02 (saying so at the meeting: "that isn't what you told me"; "Good townsfolk may lie", off by default; Michael, Jan 1):** Whoever had been told one gift in private, and heard another claimed before the town, kept it to themselves. Now they say so at the meeting, once, unless they trust the claimant and it looks like hiding. Everybody else sides with whichever of the two they trust more, or neither. Siding with whoever was told, they hold the private claim second-hand, dated when it was made, and suspect the claimant a little more, less than the one who was told does. `sim/two_gifts.gd`, `WithdrawnClaims.as_heard`. Checked against `37810da9c`.
- **2027-01-02 (one gift in private, another before the town; "Good townsfolk may lie", off by default; Michael, Jan 1):** Whoever had been told one gift in private, and then heard the same person claim another before
  the town, took it for hiding and thought no worse of them. → They still go by what they were told, but suspect the speaker more: as much as owning up to a modest lie costs where it looks like hiding, a gift the Demon wants
  behind a modest one (33% to 38%), and otherwise as much as any false claim (to 67%). It goes again if the public claim is taken back for the gift they were told of. Nothing changes with the switch off; evil won't do it then (Beadle).
  `Withdrawn.confide`, `test_confided_gift`.
- **2027-01-01 (good liars, in the judge; "Good townsfolk may lie", off by default; Michael, Dec 24 and Jan 1):** A modest claim that couldn't be true made its claimant all but certainly
  evil. → They may be good and lying, which people take evil to do 4 times as often, or 10 for the Clerk, Rumormonger and Surveyor (`GOOD_LIAR_ODDS`, `GOOD_LIAR_READING_ODDS`; Michael, Jan 1). Not once they've stood by it through a later
  meeting after someone else claimed the same gift. A claimed Martyr, Sexton or Veteran is no longer taken to stay home at night. The Clerk, Rumormonger and Surveyor get the same once good
  people may claim them (`SafetyLie.with_readings`, still off), and then a reading told as one of them carries a small extra doubt (`GOOD_LIAR_READING_DOUBT`, 5 in 100; Michael, Jan 1), also where a
  Psychologist names it. Nothing changes with the switch off; golden doesn't move. `workshop/good_liars.gd`, `test_good_liars`.
- **2027-01-02 (shown a Lookout that saw nobody go out; Michael, Jan 1):** They only said they'd bear it in mind. → If somebody living on that block publicly claims a gift that goes out every night, they say that person should
  have been out; if everything claimed there fits, they say so (`NpcQuestions._none_seen_reply`). With no gift claimed there, the answer is as before. Wording only: what the card does to beliefs hasn't changed. Golden
  doesn't move. `test_present_card`.
- **2027-01-01 (shown a Lookout where everyone seen claims a night gift; Michael, Jan 1):** The answer named only one of them. → With two or more seen, and a claimed gift that explains every one, one line answers for
  the lot (`NpcQuestions.seen_reply`, `question_seen_fits_all`). Wording only: what the card does to beliefs hasn't changed. Golden doesn't move. `test_present_card`.
- **2027-01-01 (shown a Lookout on its own; Michael, Jan 1; playtest 54238):** The answer was a line about "your case", though you'd made none. → They say whether someone you saw out fits the gift
  they've claimed, clashes with it, or has claimed nothing (`NpcQuestions.seen_reply`), from public claims only. Wording only: what the card does to beliefs hasn't changed. Golden doesn't move.
  `test_present_card`.
- **2027-01-01 (an evil Warden's choice of save; Michael, Dec 31; #1773):** An evil Warden claimed to have saved whoever lived at the door it had been seen near, evil's own frame included. → It never claims a frame, claims a suspected
  teammate 1 time in 4, and otherwise the good person the town has talked against least. With nobody like that there, it says nothing and remembers that it did (`saves_kept_quiet`, section 2). A real Warden leans to
  gifts with more to learn. How listeners weigh a claimed save hasn't changed. Golden doesn't move. `test_warden_door_choice`, `test_fake_quiet`.
- **2027-01-01 (what someone can name as their reason; Michael, Jan 1; playtest 54238):** A Town Hall record couldn't be named, so Odette gave her own reading as what turned her on
  Greta. A Lookout was named by whom it saw, even when what counted was who stayed in. → A record and a Lookout that saw nobody can be named (`ReplyReason.NAMED_KINDS`), and a
  Lookout is named by its place ("your lookout on the Docks last night"). Wording only: no judgement is run or changed. Golden doesn't move.
- **2026-12-30 (two clues that clash; Michael, Dec 30; playtest 57096):** A listener moved by two cards contradicting each other said "I might have doubted one, but not the two
  together". → The reason says when the pair makes one of its tellers look worse (`ReplyReason._clash`, Lantern's test), and each voice has a line for it. Wording only: no
  judgement is run or changed. Golden doesn't move.
- **2026-12-30 (a Lamplighter's answer, who couldn't have been out; Michael, Dec 30; playtest 80217):** A role with no work that night was missing from the
  choices without a word, so the Medium looked forgotten. → It's shown greyed, with the rule that keeps it in on hover: "The Medium only goes out once the Demon has
  killed." (`LampAnswer.with_resting`). It can't be chosen, and no judgement changes. The reason is never a fact about a real holder. Golden doesn't move.
- **2026-12-30 (a Lamplighter's answer, "Called to confess" from the start; Michael, Dec 30):** Whoever a Confessor summoned could be chosen only once a Confessor had told of
  that night. → It's offered, unnamed, whenever a Confessor could have been out, and by name once they've said who. The two stay separate choices. No judgement changes.
- **2026-12-29 (taking back a harmless reading; Michael, Dec 29: "increased scrutiny on that person, but not damn them"):** Taking back a made-up reading cost the same whether it had cleared a suspect or only said what everyone thought.
  → For a listener it told nothing new, it costs what a modest lie does (39% to 42% in the test's town, against 62%). A modest lie costs less than it did: from 33% suspected it brings someone to 38%, not 50%
  (`WITHDRAWN_CLAIM_ODDS` 2.0 to 1.25; Michael, Dec 29). One that did harm costs the same as before (`WITHDRAWN_HARM_ODDS` 2.0 to 3.2). `test_withdrawn_claims`, `test_take_back`.
- **2026-12-29 (the Demon must be alive; Michael, Dec 27 and 29; playtest 54667):** People went on weighing whether a dead person was the Demon still at large, right up to the last day. → Nobody does.
  What suspicion was spent on the dead goes to the living. As dealt, anyone could have been the Demon, and suspicion is measured from there, so a death that leaves fewer candidates counts as
  news (`Solver.not_demon`, `Solver.as_dealt`, `Connections.begin`; `test_demon_lives`).
- **2026-12-29 (a Veteran's report is never poisoned; Michael, Dec 29; playtest 90566):** Others gave a surviving Veteran's report the same chance of having been poisoned as any reading, and late in a game that chance could be
  near certain, so the report counted for almost nothing. → Nobody takes it for poisoned, its teller included, since a poisoned Veteran dies of its first attack. They can still think the Veteran is lying. A Medium's passing
  one on can still have been poisoned. The player can call the Veteran's report only Lying: Mistaken and "Delusional all along" are greyed out, since any broken Veteran dies of the attack (Michael, Dec 29: "Go ahead with greying out the
  mistaken thing"; `SourceDoubt.survived_by_gift`, `ReadingChallenges.poison_reaches`, `delusional_allowed`; `test_veteran_not_poisoned`, `test_tooltips`).
- **2026-12-29 (a lying Medium's account; Michael, Dec 28: "Fix the Medium"):** Someone weighing whether a Medium was evil still took the dead person's reading the Medium passed on as evidence about the town.
  Now, wherever the Medium is evil, that account says nothing, as with any other reading a liar tells or passes on (#1407). That covers what the reading says, the dead person's claim to the gift, and a dead Monitor's
  night. An unlikely account now tells against the Medium who gives it, as an unlikely reading does against its own reader. Whom a dead Night Watch or Confessor named is still weighed one person at a time, as when an evil reader tells their own
  (`RoleConstraints.relay_masks`, `inventors`; `test_second_hand_readings`). Asking whether that reading was broken forgot this and counted the dead person's claim again; since #1666 it doesn't (`test_connections_cache`).
- **2026-12-28 (the Night Watch tells of one person; Michael, Dec 28: "Make the switch"):** A Night Watch told a whole list, weighed as sound or broken as a whole, up to two at a time. → It learns of one person, seen out on its block or not,
  under the rules built for the Wakeman, on every script. A listener told they were out on a night they know they were home now weighs that against the watcher. `test_nightwatch_judge`, `test_nightwatch_false_word`.
  The report can instead be only "I saw my own face out there": it says the watcher was on that block, and the stolen face is weighed as its own card, told with it. `test_own_face`.
  Evil no longer drops a Lamplighter bluff beside a real Night Watch, since one name can't show its count wrong (Michael, Dec 28), so it no longer remembers which family a gift was hinted from.
- **2026-12-28 (an Unrequited claim after being seen out; Michael, Dec 28):** Told only after a sighting, with no reading against the claimant first, the claim was held against them so heavily that a case from the two cards often read Strong while the town
  suspected them less. → It's held against them less, so it leaves them about where the sighting did. A reading held first still gives the mild weight, as before. `docs/design/unrequited_claim.md`, `test_burden_unrequited_walk`.
- **2026-12-28 (Burdens the town forgot; Michael, Dec 27; playtest 76676):** A Burden claimed in the meeting's speaking round, warned of by an Ill-Omened nominee, or told in giving up a
  love went on the player's board, but nobody else kept it. → Everyone at the meeting keeps it, honest or a bluff, and weighs it as they do any Burden claim. A repeat of the same
  claim adds nothing. `test_burden_heard`.
- **2026-12-28 (a Coroner's early word is theirs; Steward, Dec 28, A9; #1606):** Calling an honest Coroner's early "I chose X" Lying was no pick at all, because the word isn't kept among
  their readings, and "Why you lost" took it for a lie. → It counts as true, so Lying is a wrong pick and lowers the case's score like any other. `test_coroner`.
- **2026-12-28 (a defence answers only a sighting it knows of; Michael, Dec 27; found on #1570):** Once an accuser had told one sighting of someone, that person's defence could answer any
  other sighting the accuser had of them, even one it had kept to itself. → Each is matched by its night and place, and must have been told to the town or to them, or put to them by the
  player. `test_told_sightings`.
- **2026-12-28 (evil may say it has its reasons; Michael, Dec 28; #1596):** Asked about someone, only good people ever said "I have my reasons, but I'm not ready to
  say", so the line proved them good. → Evil says it too when its bluffed gift gives readings, by the meeting's rule and odds, and keeps to a made-up reading it held
  back that way. `test_held_reasons`.
- **2026-12-27 (sightings the town forgot; Michael, Dec 27; playtest 54667):** A night sighting told as a reason to nominate, when called on, in a defence, by a supporter or as last words went on the
  player's board, but nobody else kept it. Only testimony and the podium's press were heard. → Everyone at the meeting keeps it, however it was told, and weighs it as they do any
  sighting told before the town. `test_town_hears_sightings`.
- **2026-12-27 (a Lamplighter's answer, someone called to confess; Michael, Dec 27):** The roles a player could choose left out anyone a Confessor had called from their bed, though
  a Lamplighter counts them. → Whoever a Confessor says they heard that night is a choice, "Called to confess (Finnegan)", and names that person as out. One the Confessor
  can't name is a plain "Called to confess": one more person out, and nobody named. `test_lamp_answer`.
- **2026-12-27 (owning up to a night out; Michael, Dec 26 and 27; playtest 70821):** Someone who said "I was home", then claimed a gift that walks with a report for that very
  night, was held to the lie in full unless they'd admitted it when confronted. → Owning up that way softens it, though less than an admission does. It goes by what was said, so evil's
  bluff gets it too. In 70821 the first vote on Agnes, a Wakeman, falls from 6 to 3 of the 6 needed. `test_caught_lie_softening`.
- **2026-12-27 (Lying means it isn't so; Michael, Dec 27; playtest 54667):** Calling a reading a lie said only that its teller was evil, and only
  where the case's other cards already clashed with it: marking Isobel's reading Lying in case #174 changed nothing. → It says the teller is evil and the
  reading false, on the player's word, for the Burden premise's small push (section 3), and the grade says beside itself what the case would be worth if the
  town believed it. A lie called on the very person the case accuses adds nothing (Michael, Dec 27). This replaces his Dec 21 rule for lie calls
  only in part: the reading still counts in full. `test_lie_word`.
- **2026-12-27 (whom a Lamplighter counted, by role; Michael, Dec 27; playtest 54667):** The answer asked for faces, though a player explains a count by roles. → The model
  can take roles instead (`workshop/lamp_answer.gd`): the Demon, the script's walking Minions and gifts, and an Unrequited, each named by whoever has claimed it. Choosing more
  than were counted is allowed. The Workshop still shows faces until Herald's picker is approved. It's still a theory, scored for nothing and moving no beliefs. `test_lamp_answer`.
  → On the card since 2026-12-28 (`_lamp_picker` in `ui/workshop_card_layout.gd`): a chip for each choice, what's left of the count, and a line in red when more are chosen than it allows.
- **2026-12-27 (evil remembers being caught out; Michael, Dec 27):** Shown a sighting of its own night out, evil went on to hint at a gift that stays home, and then claimed it. → It remembers the night, and before it
  names or claims a gift it may take a spare that explains it. If not, it keeps quiet in private, and before the town it blunders. `test_caught_out_bluff`.
- **2026-12-27 (a revised case's badge):** While the player edited a case the town had heard, the badge was judged with the heard version still standing beside the edit. Once the
  edit was filed, only the listener after the case had let the old version go, so whatever was taken out told against the new one. 11 of 16 one-card edits of two of Michael's cases
  showed the wrong badge. → For the badge, the version replaced is out of both listeners (section 2). A revised case put to the town now lifts its cards by its true badge.
  `test_grade_revising`. Golden doesn't move.
- **2026-12-27 (what a Gainsayer rules out; Michael, Dec 27; playtest 76676):** The Workshop let only a sighting (or a person's own night-walking gift) contradict a card,
  and only a home alibi. Desmond's "there's no Changeling" couldn't be set against Greta's "that was a Changeling". → A Gainsayer's reading also contradicts a
  Changeling excuse, and a claim to the burden it rules out; either side can be the one doubted. What the judge makes of the pair is unchanged here.
  `test_gainsayer_contradicts`.
- **2026-12-27 (a challenge left out of its case; playtest 54667):** With a challenge's string to the
  premise cut and the reading linked there instead, the board still showed the reading strung to its
  challenge, and the case filed it as plain support. → The two go into a case together (section 3). How a
  challenge is weighed is unchanged. Verified with `test_challenge_strings`. Golden doesn't move.
- **2026-12-27 (evil keeps the vote it announces; Michael, Dec 27; #1536):** An evil listener who turned a case down remembered it as speaking up for the accused, even when it had said "I'd hang them anyway", which was
  its good self's vote and not its own. It then voted no. → It says how it will vote only where it means to, remembers a yes it announced, and casts it. `test_evil_keeps_word`.
- **2026-12-27 (a Medium who learned nothing new):** Once someone had been told "I learned nothing they hadn't already told us", a case that also cited that card was refused whole, and so was the
  player's whole board when card picks were scored. → The card stays context, worth nothing, and the rest is weighed as it is without it. `test_card_picks`.
- **2026-12-26 (a friend backs up a Coroner, experimental; Michael, Dec 26):** A friend's word that the Coroner had told them whom they'd chosen only had to fit the list. → It
  makes the Coroner less likely evil, in towns where the friend is good (`VOUCHED_LIST_ODDS`, a third; Michael, Dec 26). Having heard it from the Coroner beforehand counts the same.
  `test_coroner_judge`.
- **2026-12-25 (a listed gift backs its claimant, experimental; Michael, Dec 25):** A gift on a Coroner's list barely helped whoever claimed it. → People take evil to
  be a third as likely to claim a gift that's really in play, so a sound list speaks for a lone claimant. Where two claim it, it doesn't say which. `test_coroner_judge`.
- **2026-12-25 (a Coroner's list, experimental; Michael, Dec 25):** The Executor's one role for its dead charge is gone. → The Coroner's reading gives the
  dead person's side, weighed as a Gravedigger's is, and the roles whose working abilities chose them. A role on it is in play. One missing from a whole
  list tells against whoever says they read that person, and against the Coroner: one is lying, or a gift was broken. The Poisoner on it raises the doubt
  on the dead person's own readings, and missing from it lowers that, as far as the listener trusts the Coroner and whoever passed the list on. On a Maniac script it says who came for
  someone killed at night (not someone hanged, nor a Martyr who died in another's place). Townsfolk read
  the list beside those readings and claims. `test_coroner_judge`, `test_maniac_judge`.
- **2026-12-26 (good people's safety lies; "Good townsfolk may lie", off by default; Michael, Dec 24 and 26):** A good person's claim was always true. → With the switch on,
  someone good may claim a modest gift under pressure, and take it back for the truth later. Asked in private, they repeat the lie to a Demonologist they don't trust and tell
  the truth to one they do. A friend they told keeps the secret while they live. What a listener makes of the claim is unchanged from the entry on a friend who knew.
  `test_safety_lie`.
- **2026-12-25 (a friend who knew; Michael's "Good townsfolk may lie" switch, Dec 24):** Told "I'm the Seer" in private, then hearing the same person claim the Martyr
  before the town, a listener held two gifts from one person, which a case reads as a certain lie. → With the switch on they take the public claim for hiding, and the
  private one stands. When it's later taken back for the gift they knew of, they think no worse of the teller. The Demonologist's own view is unchanged.
  `test_confided_gift`.
- **2026-12-26 (a rumour that names nobody; #1511):** With "someone privately claims to be the Medium" on the player's board, nothing on it could be judged, so card picks earned and cost nothing.
  The Workshop also offered that card, and a case citing it was refused whole. → The card is left out and the rest judged, and the Workshop marks it as one it can't weigh. `test_card_picks`.
- **2026-12-26 (the Confessor and Augur are experimental; Michael, Dec 26; #1506):** The judge kept both possible in every game. → Only where the script lists them, as for any
  experimental role. Neither could be dealt or bluffed off the script before, so golden doesn't move.
- **2026-12-26 (a wrong card pick always costs something; Michael, Dec 26):** Cases about one person were added up and then capped, so two that had earned the full bonus hid a third's
  wrong pick. → The bonuses are capped first and the costs come off after. `test_card_picks_kept`.
- **2026-12-26 (several cases about one person, and private showings; Michael, Dec 26, and the stand-in review of #1493):** A new case that repeated one pick took over all an
  earlier case had earned or cost, and a good one that shared none replaced its bonus. → It takes over only the picks it repeats, and adds its own, up to one full push in all.
  A wrong pick undoes what its own case did to a listener, now in private too, so showing someone a case first doesn't spare it. `test_card_picks_kept`.
- **2026-12-26 (what a wrong card pick can undo; #1493, the stand-in review of #1489):** A wrong pick could undo more than its case still did to a listener, after a revision
  that argued the other way or was shown in private, or once the case was taken back. → Each of those now counts, in one running total for each listener. `test_card_picks_kept`.
- **2026-12-26 (a removed card pick loses its bonus; Astra's review of #1477):** A case revised with no new evidence kept its whole score, so a card taken out left its
  bonus or its penalty behind. → Each pick stays worth what it was when first judged, for as long as it's in the case with that answer. A Dowser's Minion is one as the gift
  means it, so a risen Scion no longer counts, and a Marked answer is judged as Marked. `test_card_picks_kept`.
- **2026-12-26 (the Maniac beside two Demons, experimental; Michael, Dec 24):** The judge weighed a Maniac beside one Demon only. → A script may have several, and each kind is weighed
  with its own Maniac. On any script, someone waking silenced now settles that it's the Breathstealer. `test_maniac_judge`, `test_breathstealer_demon`.
- **2026-12-26 (the Maniac beside the Hexer, experimental; Michael, Dec 24):** No script could pair them. → Each death may have been the Maniac's walk or the hex, and the
  day's evidence counts only for the nights no Maniac hunted. On every Maniac script, what people are told of who hunted is now read beside the walks. `test_maniac_judge`.
- **2026-12-27 (the Archivist, the Chronicler and a risen Scion):** An Archivist who had truly found the Scion looked like a liar once the Scion was the Demon, as an
  honest Registrar did until Dec 25, and so did a Chronicler whose three had held it. → Where someone evil has been hanged since, today's Demon may be the Scion
  they read. An Archivist's reading passed on without its source is still read by today's Demon. `test_risen_scion`.
- **2026-12-27 (a Registrar who checks a risen Scion; Michael, Dec 27; Codex on #1571):** A risen Scion is still the Scion on a Registrar's register, so asked about them after they
  rose, a sound Registrar hears "yes". The judge took that for false, as if the Demon could be on no register. → It's true, asked before the rise or after. `test_registrar_scion`.
- **2026-12-28 (a Town Hall record in the player's case; Michael, Dec 28):** A listener read a record only beside claims of its own two gifts, so it said nothing of whoever was left once the other gifts were spoken for. →
  Presented in the player's case, it's read beside every claim the listener holds. By themselves people still read one as before, and a nomination that cites one changes nothing. `Connections.records_presented`, `test_connections_pairings`.
- **2026-12-28 (a Veteran after a Scion rises; Michael, Dec 28; maintenance A1):** The block a Veteran's attacker came from was checked against where today's Demon lives, so an honest Veteran cleared a Scion who
  rose later. → It's read by whoever was the Demon that night, on the same past as everyone's other readings. Where a Maniac may have come instead, the risen Scion wasn't it. `test_every_past`.
- **2026-12-28 (a love given up; Michael, Dec 28):** Someone who gave up an Unrequited love before the town, after a reading named them or they were seen out, was weighed as making a convenient excuse. Evil never
  gives one up. → It always counts as unprompted, and so does an earlier telling of the same love. Other claims are weighed as before. `test_burden_unrequited_walk`.
- **2026-12-28 (a Registrar's "no" and the Town Hall; Michael, Dec 27):** The Town Hall says the Martyr is in play, everyone but one soul has claimed another gift, and a Registrar
  was told that soul holds nothing on a register with the Martyr on it. The two were never weighed together. → A sound "no" keeps its subject from holding a gift the Town Hall
  has in play. A poisoned, Delusional or evil Registrar's "no" rules nothing out, as before. `test_registrar_scion`, `test_every_past`.
- **2026-12-27 (one past for all the readings; Bailiff, from playtest 84166's board):** Once a Scion could have risen, each reading of the case's beginning was
  checked against its own past. Kiran the Archivist's needed Nisha to have been the first Demon, and Edda the Chronicler's needed Nisha to have been a Minion, yet a
  town where Agnes had risen passed both. → The role check weighs a town once for each
  past it could have had: today's Demon all along, or the Scion until one of those hanged was. An Archivist's, a Chronicler's, a Gravedigger's, a Seer's and a
  Registrar's readings are all held to the same one. Rising after a given soul starts out less likely (one chance for each Minion kind on the script), and
  a past that people's parts rule out counts for nothing either way. A Dowser's reading, and the block a Veteran names, still go by their own. An Archivist misled by a Marked soul is judged once every other reading is in. `test_every_past`, `test_risen_scion`,
  `test_why_lost`.
- **2026-12-27 (what a Gainsayer or a Registrar rules out):** The same gap, between readings. A Gainsayer's "no Poisoner" and someone's reading that finds the
  Poisoner were never weighed together in people's own minds, nor "nobody is Ill-Omened" and a Rumormonger who places it, nor a Registrar's answer on someone
  and the gift that person claims. → They are, so one of the two looks likelier to be lying, and a Registrar who bears a claim out helps it. `test_gainsayer_judge`.
- **2026-12-27 (a Gainsayer against an excuse; Michael, Dec 27; playtest 76676):** "There's no Changeling" and someone's "that was a Changeling in my face" were
  never weighed together, nor "nobody is Ill-Omened" and a claim to be. → Each tells against the other: one of the two is lying, or the Gainsayer's gift was
  broken. How far depends on whom the listener trusts. `test_gainsayer_judge`.
- **2026-12-26 (the Maniac beside the Vindictus, experimental; Michael, Dec 24):** No script could pair them. → The two are weighed together: a night was dark if whoever hanged
  that day was a Minion, whichever Minion had been hunting. No new reasoning was needed. `test_maniac_judge`.
- **2026-12-25 (card picks count when they're right; Michael, Dec 23 to 25):** What the player picked on a card changed nothing anyone believed. → When a
  case is put to the town, right picks that weren't obvious push its listeners a little further the way it argues, up to as much as telling them your top
  suspect. Wrong ones push the other way, but only as far as undoing what the case did, and a blank answer does nothing. Nothing shows the player which were right. `test_card_picks`.
- **2026-12-25 (the Maniac beside the Breathstealer, experimental; Michael, Dec 24):** The judge couldn't weigh the two together, so no script could hold both. → A
  victim who woke silenced was the Demon's and one who didn't was the Maniac's, so killings that change hands when someone hangs point at them. That's a public fact,
  counted once. Still one Demon to a script. `test_maniac_judge`.
- **2026-12-25 (taking a claim back, the judge's half; Michael, Dec 24):** Someone who changed gifts could only be read as a certain liar. → For whoever
  heard them take the old claim back, that claim and every reading told under it stop asserting anything, and the person looks worse for having lied, not
  guilty. Nobody in the town can do it yet (Beadle's half, behind "Good townsfolk may lie"), so play is unchanged. `test_withdrawn_claims`.
- **2026-12-25 (who a Gainsayer's reading is about, experimental):** The person it says isn't the Demon wasn't counted as someone the
  reading mentions, so people weighing a case about them could pass it over. → They're counted, like the person any other reading names, for
  the townsfolk and the jury. No other gift is affected. `test_gainsayer_voiced`. (#1460)
- **2026-12-25 (the Maniac beside the ordinary Demon, experimental; Michael, Dec 24):** The judge took every kill for the Demon's, so with a Maniac in
  play it cleared the Demon, who had stayed home, and called a Veteran attacked by the Maniac a liar. → A Minion may have done the killing until they
  were hanged. Scripts without one are weighed as before. `test_maniac_judge`.
- **2026-12-25 (the Maniac's traces, experimental; Michael, Dec 24):** A Trace Chain took one trace a night, as one killer's. → With the
  Maniac on the script it can take two, as the Maniac's, and mark a hanged person as having been the Maniac. The
  player's theory only: no listener weighs it. Other scripts are unchanged. `test_maniac_traces`. (#1448)
- **2026-12-25 (evil makes up "You never left your house"; Michael, Dec 24):** The line was always true, so it proved the claimant hadn't been
  out. → From day 3, evil may say it falsely of someone good. How it's weighed is unchanged (see #1442). `test_stayed_in_frame`. (#1465)
- **2026-12-25 (the Registrar and a risen Scion; Michael, Dec 25):** A true "yes" about someone on the register read as false once they were the Demon, so an
  honest Registrar who had found the Scion looked wrong after it rose. → With the Scion on the register, and someone evil hanged since the reading, today's
  Demon may be the Scion it read. `test_registrar_scion`.
- **2026-12-24 (the Gainsayer, experimental; Michael, Dec 24):** New: a first-night gift that names a Minion and a burden
  that aren't in play and a person who isn't the Demon. A good teller's reading rules out the towns where that person is the
  Demon, or the burden named is the one in play; the Minion named rules out none, but clashes with a reading that finds it. On experimental scripts only.
  `test_gainsayer_judge`.
- **2026-12-24 ("You never left your house"; Michael, Dec 24):** A neighbour who had noticed someone stay in never brought it up when
  that person claimed to have been out. → They say so, before the town or to the player in private, as ordinary testimony. How it's
  weighed is unchanged. `test_stayed_in`. (#1437)
- **2026-12-24 ("I never saw them come out", against a walker; Michael, Dec 24):** One neighbour's word against someone who had told of a
  walk that night all but convicted the walker, and made the neighbour look better, since the judge thought hardly anyone would make it
  up. → An evil witness may have picked the lie because it heard the claim, so the two share the suspicion. `test_never_left`,
  `test_contest_batch_parity`.
- **2026-12-24 (a Lamplighter's own impossible count; Michael, Dec 24):** A good Lamplighter whose count couldn't be true, given
  who it saw out itself, never doubted its gift. → It's now sure its gift was turned that night, and tells the town so with the line
  every gift already has. Other people's word never causes it. `test_own_gift_doubt`.
- **2026-12-24 (a reading invented in a gift evil was told of; Michael, Dec 23):** Evil invented nothing for a dead soul who had told it
  of their gift. → Now and then it does, in that gift, for a night it hasn't heard of. Evil's choices only; how people weigh a
  passed-on reading is unchanged. `test_dead_invention`.
- **2026-12-24 (when an Augur learns its day; Michael, Dec 23):** The judge blamed the night before's poison for a broken Augur
  reading, took a reading of the day its reader was hanged as real, and read no evening. → It's that night's poison and that
  evening's omen; one hanged that evening learned nothing; an evening reading is weighed with that evening's sightings. Someone
  likely to have stayed in that morning is likelier out in the evening. `test_augur_judge`, `test_day_presence`. (#1404)
- **2026-12-24 (knowing the Changeling was dead):** A Gravedigger's or Executor's reading passed on before the whole town counted
  as heard from its reader, so people stopped blaming a stolen face on someone else's word. → It counts only once they hear it
  from the reader. `test_blame_changeling`. (#1413)
- **2026-12-24 (a lying Veteran or Sexton; Michael, Dec 24):** A Veteran's block was read as word of where the Demon lives even in
  towns where the Veteran is evil, and two Sextons' clashing nights counted against every town. → What someone evil told says
  nothing there. `test_second_hand_readings`. (#1407)
- **2026-12-24 (nights nobody can be seen on, experimental; Michael, Dec 24):** With the new Vindictus on the script, an empty watch
  or lookout counted in full after a Minion's hanging, though nobody could be seen. → Each night after a hanging is weighed
  both ways, by whether the hanged soul was a Minion. Other scripts are unchanged. `test_vindictus_judge`.
- **2026-12-24 (a broken Wakeman can be right, experimental; Michael, Dec 24):** The judge took a broken Wakeman as always wrong. → Wrong
  three times in four, as the gift now is: for others, for the Wakeman itself, and for someone persuaded the gift was turned. On
  experimental scripts only. `test_wakeman_judge`.
- **2026-12-24 (the Wakeman, experimental; Michael, Dec 24):** New: a gift that says of one person whether they were out on a
  block that night. It weighs on that person as a Night Watch list would, and says nothing of anyone else: which person it
  names isn't read as a hint. A broken one is untrue rather than empty, so it is wrong as often as its gift may be broken. On
  experimental scripts only. `test_wakeman_judge`.
- **2026-12-24 (an invented Night Watch list; Michael, Dec 23):** A Night Watch list heard only second-hand
  still counted in full through who was out that night. → It can be the invention of whoever passed it on,
  over what it says of them too. The same for a Confessor's summons, a Lamplighter's
  count and a Monitor's report. Each unnamed teller also keeps their own times.
  `test_second_hand_readings`, `test_contest_batch_parity`. (#1406)
- **2026-12-24 (the Diviner, experimental; Michael, Dec 24):** New: a gift that says only whether a crowd held a Minion. A yes
  fits a Minion or a Marked soul there; the Demon never counts, so a no clears nobody of being the Demon; a Scion counts until
  it rises. On experimental scripts only. `test_diviner_judge`. (#1401)
- **2026-12-24 (a dead Changeling, softer; Michael, Dec 23):** Once a trusted reading named a dead soul as the Changeling, later
  nights had no stolen faces at all. → They have as many as that reading may be wrong. `test_own_face_judge`. (#1405)
- **2026-12-24 (a reading heard only second-hand; Michael, Dec 23; seed 3003):** A reading someone passed
  on was taken as its reader's own words, so evil's invention for the dead was blamed on the dead. →
  Where everyone who passed it on is evil, it says nothing of its reader. `test_second_hand_readings`. (#1376)
- **2026-12-24 (one premise to a tab; Michael, Dec 23):** A Workshop could hold several premises, linked to each
  other or to cards. → Each tab holds one case with one premise, so premises can't be linked. Old drafts are split,
  a tab each, and cases already filed are judged as they were. Weighing is unchanged. `test_workshop_tabs`,
  `test_canvas_tabs`. (#1378, #1383)
- **2026-12-24 (what evil hears in private counts as in public; Michael, Dec 23):** Evil kept a separate list, worth up to 3
  points, for what it was told in private, and a Hot on the Demon only added a little to whoever was near it. → A gift told in
  private weighs as a claimed one, a suspicion as an accusation (for the Demon only), and nothing else told in private
  counts. An Augur evil can work out is its first target. `test_poisoner_choice`, `test_augur_demon`. (#1380)
- **2026-12-24 (a nominee answers a reading that calls them evil; Michael, Dec 23):** A nominee who had
  told the town everything couldn't be pressed with a reading that called them evil, and one with more to
  tell went straight to their gift. → They answer the reading: owning the Mark (which counts), or denying it
  in words only, where calling the reader a liar costs them that reader's trust. For a pair or a
  group, "it isn't me, look at the other" joins the answers, there and in private. `test_podium_reading`.
  (#1362)
- **2026-12-22 (a night's account isn't a reading; playtest 32927):** A Lamplighter's or Night Watch's
  account of a night was drawn as that night's reading: "0 others out that night" or "Nobody seen", and
  the card asked who else was out, or why. → It shows only what they said, and asks nothing. Weighing
  is unchanged. `test_duty_account_card`. (#1278)
- **2026-12-22 (what a Warden's save is worth; Michael, Dec 22):** A claimed save counted at a flat 70%
  toward the guarded person being good, whatever else could explain the quiet night and even when the
  player's ward had stopped the Demon at another door. → It counts as far as nothing else explains the
  quiet, and gives the Warden one credit of at most 1.5 times (section 4). Verified with
  `test_warden_save_worth` and `test_warden_quiet_route`.
- **2026-12-22 (a Minion backs its Demon's walking claim; Michael, Dec 21-22, smarter evil 3.6):** Evil
  never told the town a sighting of a teammate. → A Minion may now make one up that puts the Demon where
  the Demon said it walked. No new kind of evidence: it's an ordinary window sighting.
  `test_back_walking_claim`.
- **2026-12-21 (an evil soul's good self follows a rewritten report; playtest 35941, B2):** When the
  daily planter rewrote an untold made-up Night Watch report, the evil soul's good self (the mind it
  argues from) kept the first version. → It now holds the rewritten one, as the other rework route
  already did, so a nomination no longer rests on a report its speaker never told. Verified with
  `test_frame_planter_fixes`.
- **2026-12-21 (#1186, incremental daily core):** The core was rebuilt from scratch every day. →
  With an unchanged seed, a day re-tests only the items that could have moved (see section 2,
  the core), and core memory keeps what the last full rebuild saw. Every judgement is the same:
  0 differences from a full rebuild in core_verify, and golden matches its previous values at
  `--tol 0` apart from the three memory keys. The 58715 day-4 dawn is about 18% faster.
- **2026-12-21 (the planter waits after a public denial; Michael, Dec 21, playtest 35941):** Evil kept
  planting sightings of a frame who had just denied the last one before the town. → Evil remembers the
  denial (`evil_plan.plant_denied`) and plants none on them the next day, and the planter leans to an
  evil soul who lives on the murder block. Evil's choices only. Verified with `test_planter_cooldown`.
- **2026-12-21 (the judge's own reading keeps a lie-called card):** The Test juror's case set aside
  every challenged reading, a lie call's too, so the judge's full-weight reading (the words around
  the badge, and `shape_reading` in tests) lost the clash that showed the lie: 73956's case read
  x1.42 there against x4.89 on the badge. → Only honest-failure calls (mistaken, impaired,
  unlikely, Delusional) set their reading aside. A lie call keeps it at full weight, as the
  listeners do. The badge itself (the listener reading) is unchanged. Verified with
  `test_self_clash_challenge`. Golden doesn't move.

- **2026-12-21 (evil reads an unclaimed walker; smarter evil 3.5):** Evil saw souls out at night
  but gave an unclaimed one no extra weight at the kill. → It weighs them at the average worth of the
  walking gifts they could hold. Verified with `test_walker_read`.
- **2026-12-21 (a lie call on a speaker's own clashing statements, playtest 73956):** Calling one of
  a speaker's two clashing statements a lie got no verdict: with no grounds cited it was "bare",
  and citing the speaker's other statement set the speaker's trust against itself, which cancelled
  to nothing ("not established"). A Lamplighter count's clash with a sighting was never seen at all
  by the challenge, since a count never rules a world out on its own. → The teller's own statements
  as grounds keep the clash (the trust contest is skipped; lie or honest failure is weighed as
  before); a grounds-free lie call takes the teller's other statements in the case as grounds; and
  a count clashes when they rule out its honest branch. On 73956's case "Bartholomew is
  suspicious" (count called a lie), the lie call goes from no verdict to "the town would press
  Bartholomew as the liar", and the accepted call's floor under him takes the case's badge from
  x4.89 to x5.66 (Strong either way, on the Test juror, which is what the player sees; Lantern's
  x16.7 above is the case's raw strength without the juror). Someone else's statement as grounds
  is weighed as before. Verified with
  `test_self_clash_challenge`. Golden doesn't move.
- **2026-12-23 (a cleared card answer; playtest 32927, case #92; Herald):** Picking a face on a card and
  clearing it again left an empty answer in the case, which counted as a choice. A listener could say the
  case holds "if I grant your extra choices", and the Test juror could blame "your chosen explanation". →
  An answer that chooses nothing is left out when the case is compiled, so the case is the same as if the
  card were never touched. Verified with `test_carried_answers`. Golden doesn't move.
- **2026-12-22 ("Unlikely" removed; Michael, Dec 22):** A Surveyor's count could be called unlikely, but
  no gift has given one since the Surveyor began saying whether a block's folk share an alignment. →
  The call is gone from the menus and the judge. A reading can be called Mistaken or a lie. Golden
  doesn't move.
- **2026-12-22 (moving a relay challenge to the Medium; Seneschal, Dec 22):** "Mistaken" on the dead
  person's reading became a lie call when the player moved the challenge to the Medium, and
  "Delusional all along" stayed on though that side doesn't offer it. → Both become Mistaken,
  except that plain Mistaken leaves nothing chosen where nothing on the script could have fooled the
  passing-on. "Unlikely" became a lie call too, and now leaves nothing chosen. A case with an
  unchosen call can't be filed. Verified with `test_relay_side_switch`. Golden doesn't move.
- **2026-12-22 (a faked quiet night; Michael, Dec 22; smarter evil 3.4):** The Demon killed every
  night it could, and an evil Veteran had no attack to tell of. → Once a game, behind an evil Warden
  or Veteran bluff, it may walk to a dead soul's home instead, and the bluffer claims the save or the
  attack. An evil Warden also drops a save at a door where it has heard the player's ward stood.
  Verified with `test_fake_quiet`.
- **2026-12-21 (a relayed dead reading, contested; Michael, Dec 21):** A late relay of a dead soul's
  reading went unanswered, even by someone the dead told otherwise. → That soul (or an evil soul
  answering a true relay against evil) answers before the town, and each listener keeps one version
  by the rules above. Verified with `test_relay_contest`.

- **2026-12-21 (evil's memory of a failed kill; playtest 73956, #1199):** A failed kill kept its −10
  penalty all game, after the Warden who explained it was dead. → It lifts once no protector could
  save the target again; another soul's Veteran claim rules the target out as the Veteran. Verified
  with `test_failed_kill_memory`; golden unchanged.

- **2026-12-21 (a count against its teller's own sighting, playtest 73956):** A Lamplighter's count
  of nobody out and the same teller's sighting of someone out that night were never weighed
  together: only the listener's own sightings could rule a count out, so the pair moved no one's
  beliefs. → The teller's own sighting now rules the count's sound branch out too, so the pair
  tells against the teller ("poisoned, or lying"). On a minimal board the teller's evil chance goes
  from 0.26 to 0.64, and a count that fits the sighting changes nothing. A count of nobody is ruled
  out this way even with a Changeling on the script (73956 had one). On 73956 itself, the player's
  case "Bartholomew is suspicious" from the two cards goes from Weak (x1.4) to Strong (x16.7).
  Verified with
  `test_lamplighter_count_mix` against `main` at `1e4d2ee1`. Golden doesn't move.

- **2026-12-20 (evil keeps a strong gift poisoned; smarter evil 3.2, #1187):** Evil poisoned and
  killed each night's best target afresh. → It can commit to keeping a strong claimant poisoned, and
  remembers that commitment (or its refusal) and any break-off. Verified with `test_poison_keep`.
- **2026-12-20 (a dead soul's reading, swapped; smarter evil 3.3):** Nothing compared a dead soul's
  relayed reading with what that soul had told the listener itself, so a relay always landed. → A
  listener the dead told a different reading for that night notices the swap, doesn't take it, and
  trusts the teller less. Built with evil's invented readings for the dead (Michael, Dec 20).
  Verified with `test_dead_invention`.
- **2026-12-20 (evil's memory of its Poisoner and its team; smarter evil 3.1, #1180):** Evil kept
  no record of whom its Poisoner had poisoned, and judged readings only by today's alignments. →
  It remembers both, judges a reading by its team as it stood then, and spares a reader it takes for
  Delusional. Verified with `test_spare_delusional`; golden unchanged.
- **2026-12-20 (own burden for a turned soul's good self, playtest 58715 note 8):** An evil soul's
  cover mind passed the judge an empty burden, so a Marked or Unrequited soul turned by the
  Revenant's curse "knew" it held none. That ruled it out as the holder and left the burden free
  for someone else; Dorian, turned, claimed the only Mark and then weighed Isolde being Marked. →
  The cover mind now carries its real self's known burden. Verified with
  `test_own_burden_knowledge` against `main` at `638c9cde`. Golden moves only on seed 54875, where
  the turned Unrequited Dorian's good self now reasons with his burden; the outcome is unchanged.

- **2026-12-18 (#1077, readings told out of order):** An NPC told the player its readings only
  from the front, so "told" meant everything before a count. → An answer that names someone can
  draw out one later reading first. That reading counts as told everywhere: it isn't held back on
  "ask night", offered again as news, or treated as private when choosing a reason to cite, and a
  quiet made-up one drawn out is marked heard and goes on the reveal. Verified against `main` at
  `a11110ad` with #1077 at `fc81f72`, with `test_answer_disclosure`; golden identical.
- **2026-12-13 (spared suspicion, Michael, Dec 13):** The judge read a Demon victim as proven
  good and nothing more. → It also reads "the Demon killed V, not X": a surviving claimant of a gift
  the Demon wants dead looks a little more likely evil each kill night, by the gift's kill-list
  worth (a Seer about +0.35 to +0.5 log-odds a night, capped at 1.0). Verified with
  `test_spared_suspicion` against `1d3e1a3c`.
- **2026-12-13 (#1004, evil's alibi lie):** Evil only left a teammate out of its own night account.
  → A Minion on its Demon's block may make up seeing the Demon go in and never come out, on nights
  the Demon was out; its cover mind holds it as a real window glimpse. Verified against `main` after
  #992 with `test_alibi_lie`.
- **2026-12-13 (readings about others):** A heard reading about others never cost its teller
  anything, however plainly the listener's own readings contradicted it. → Where its own readings
  speak to someone the reading names, the judge weighs it with the "lied about me" proof gates, and
  a reading proven false costs the teller trust. Verified against `main` `ac27148` with
  `test_reading_about_others` and `test_reading_clash_gate`.

- **2026-12-12 (#997, the vouch):** A supporter's "Y went in and never came out" was taken as
  given by anyone who had seen Y out that night. → It's a lie about someone else they can catch,
  judged through Lantern's alibi entry (#993, which weighs the vouch against its teller), remembered
  with `vouch: true` and answered on the spot. Verified against `main` `17bfb47` with #993 at
  `d90e3e2`, with `test_vouch_caught` and `test_sighting_false_share`.
- **2026-12-12 (#993, Codex on #993):** Another person's "Y was home" or "I saw Y go in" held as
  hard fact whoever said it, so an evil witness could vouch for a teammate at no risk, and a
  listener who saw Y out could only doubt its own eyes. → The vouch is weighed against its teller,
  as a witness sighting already was: a contradicted vouch now falls on the witness (seed 100001: the
  vouching teller from 1.2% honest to 0.3%), and with a Changeling on the script, part of what's
  left is the chance the listener's glimpse was its face.

- **2026-12-12 (Changeling walk rate, Muse #7):** On a Changeling script, a glimpse of someone
  counted the Changeling as a Minion who might be out walking as itself. → It counts only the
  script's other walking Minions; the Changeling's share stays in the stolen-face explanation.
  Being seen out while claiming a stay-home gift gets no extra weight, as the claim already
  had it.
- **2026-12-12 (F25, Psychologist pair):** A Psychologist's "one of these two was false" moved no
  one's belief unless the player answered which one, and with both statements cited it simply
  ruled the Psychologist out. → Every listener weighs it: suspicion goes to whichever named
  speaker likelier lied (an evil speaker's statement holds 35% of the time), bystanders are
  cleared a little, and a pair naming two souls known good casts doubt on the Psychologist.
- **2026-12-12 (#959):** A player's claim proven wrong cost every listener the same credibility,
  even one who had doubted it all along. → Each claim remembers what that listener believed when
  it was made; proven wrong, it costs about a third as much with those who believed the same,
  and proven right earns about a third as much with those who already did. A scorched sigil is
  now a claim proven right for every listener, in full; its trust goes to the warded one only.
- **2026-12-10 (#914):** On a script that can deal a Confessor, the solver lets anyone be summoned,
  not only a good person with nothing else to do that night. A Demon or Minion goes to the
  summons first and then acts, and so does a good person on a gift or an errand. Before, seeing
  the Demon at a summons away from the kill all but cleared it. Two sightings on two far blocks
  the same night no longer conflict there. Other scripts are unchanged.
- **2026-12-10 (#911):** With a Changeling on the script, a glimpse of someone proven
  innocent now makes it likelier that the others seen that night were really there. Before, each
  person's glimpse had the same separate chance of being the stolen face.
- **2026-12-08:** Created from a code check against `main` `fab62b4a`. No behaviour changed.
- **2026-12-10 (#908):** A reading was judged once and never again, so a Clerk's pair naming the
  Martyr earned its teller nothing when the Martyr's save later proved it. → It is judged again
  after the save and earns the trust still missing, once.
- **2026-12-11 (#916):** A liar's frame memory ignores anyone since proven innocent, and follows a
  reading it changed before telling it. Before, it kept its story straight about people the town
  already knew were innocent.
- **2026-12-12 (Night Watch same face):** A Night Watch list could name each face only once, so a
  Changeling wearing someone also out on the block looked like that one person, and a list naming a
  face twice was rejected outright. → The list names it twice, and the role check reads a repeated
  face as a living Changeling out there that night: with none possible (not on the script, or no
  living soul to hold it), a good watcher with a sound gift can't have told it.
- **2026-12-12 (#952):** On a night the player's ward stopped the Demon at the door a good Warden
  guarded, the Warden took the quiet night as its own save, trusted the protectee more and could
  tell them. → It remembers no save and earns nothing; the save is the ward's.
- **2026-12-12 (two frames, step 1):** A liar's frame memory was one list under the scapegoat of
  the time, dropped whenever the scapegoat changed. → It's kept per frame (Minion and Demon), and
  changing one frame drops only that frame's memory.
- **2026-12-12 (#981, caught lying about others):** An NPC caught a lie only about itself. → A
  sighting that puts someone it saw elsewhere that night out somewhere else is a lie it can catch,
  remembered (`lied_about_other`) and answered at the meeting, judged by Lantern's
  `sighting_false_share` (pending on main: until it lands nothing is caught). Verified against
  `main` `77d9930` with `test_lied_about_other`.
- **2026-12-16 (common knowledge, Michael, Dec 15):** A mind held a home or work card only once a
  case or tell brought it. → Every mind holds the town's home and work cards from setup, outside the
  attention budget. On golden's five seeds no suspicion, line, vote or hanging changes; only stored
  facts do. Verified against `main` `fb20b592` with `test_common_knowledge_homes`.
- **2026-12-16 (the acting layer, Michael, Dec 15 and 16):** NPCs acted on the judge's exact deduction,
  and every held card counted in full forever. → A deduction from others' cards counts by how fresh it
  is in the listener's mind (half at the least); what an NPC acts on is pulled 30% back toward its
  prior; a stored case's cards escape that by its Test-juror badge (weak, moderate, strong). A citation
  with no graded case only refreshes attention. Vote bars lowered to match (0.45 yes line, 0.57/0.32
  nomination bar). Golden moves on all five seeds (`baseline_e12cf0a`). Stated reasons are measured on the judge's scale. Verified against `main`
  `505ddbb8` with `claude/agency-acting-layer` at `e12cf0a`.
- **2026-12-16 (NPCs ask the player, stage 1; Claude-Vagabond):** the player's bare word never entered
  NPC belief. → In about 70% of conversations from day 2, the NPC asks one of five questions (top
  suspect, sure-good, a claim, a vote, last night's Lookout). An answer naming someone pushes the
  asker's acting suspicion of them a little (at most half a log-odds at full credibility, fading by
  half a day; the judge untouched) and goes on the credibility record as a statement. Golden unchanged:
  the passive player never talks. Verified against `main` `29b4c628` with `test_npc_questions`.
- **2026-12-17 (taking stock in private, stage 2a; Claude-Vagabond):** NPCs gave no opinion of the
  dead, and "This case" tallied the hangings from the raw posterior. → Asked about someone hanged,
  an NPC says what it thinks they were (from its acting suspicion: five readings) and how many of
  the deal's evil that leaves dead; "This case" tallies the same readings and adds the count. Evil
  speaks from its cover and blends with the town or disrupts (calls a hanged innocent evil, a hanged
  teammate innocent), logged as lies. Two new questions: "Did we get that right?" (a push on the
  asker's acting view of the dead) and "How many have we hanged?" (rapport only). Golden unchanged:
  the passive player never talks. Verified with `test_taking_stock` and `test_npc_questions` on
  `claude/vagabond-npc-questions` at `1432161e`.
- **2026-12-17 (the player's answers passed on, stage 3; Claude-Vagabond):** only the asker held what
  the player answered. → An NPC may pass on the player's top suspect, sure-good or verdict on a hanging
  to others (evil only when it's wrong); the hearer takes the push at hearsay weight, and the statement
  goes on its record at that weight. The asker may cite it at the meeting, which puts it on every
  listener's record. Telling an asker the opposite of before, or moving to hang someone the player
  called good to them, costs trust as a broken promise. Golden unchanged in principle: the passive
  player never answers. Verified with `test_player_words` on `claude/vagabond-npc-gossip`.
- 2026-12-20, #1168 (playtest 58715): a pair-reading rebuttal was remembered once per reading, so a
  reader naming the same pair three times drew three identical rebuttals; it is now remembered once
  per accuser, partner and proof. New memory `secret_confessed_nights`: a secret confessed again for
  another night, and a home alibi after a home night, are said as repeats. The podium stands by an
  earlier home account instead of replaying it. Words only.
- 2026-12-21, #1229 (Michael, Dec 21: night secrets abandoned for strictly mechanical solutions):
  the movement model's retired "secret errand" profile (a good soul out on an errand of its own,
  off since Nov 21 with its share kept home) and its switch are removed; `WALKER_CLAIM_SECRET`
  folds into `WALKER_CLAIM_HOME` (0.03 + 0.02 = 0.05). No behaviour change; golden moves only by
  float rounding.
- 2026-12-21, #1224 (playtest 35941; Michael, Dec 21): a reading naming as evil someone already
  hanged, or someone the listener voted to hang, earned confirmation trust from everyone who
  believed them evil, an impossible "Merrin was the Revenant" included; it now confirms only
  through its content. A confirmation's trust is cut by about a third (small 0.06 → 0.04,
  moderate 0.12 → 0.08, known 0.20 → 0.15).
- 2026-12-22, doubt allowances (Michael, Dec 21): a Night Watch list or Monitor report lost its flat
  8% error and is doubted only for its watcher's poison or Delusion; a stay-at-home claimant caught
  out after saying "I was home" is a 1-in-50 honest lie, not 1 in 5 (the Unrequited, an excused lie
  and a tolling Sexton excepted); and the Confessor's summons stops excusing people once the living
  have claimed other gifts. And a list from a watcher taken for evil no longer counts against whoever
  it leaves out (playtest 35941). (#1238)
- 2026-12-22, the player's sightings and three 1% allowances (Michael, Dec 21): what the player's
  lookout saw is heard at 82% to 98% by credibility, not 41% to 94%, and so is who it shows staying
  in, which was heard in full with a 5% miss;
  stray walks by the good, missed vigils and claimed walkers staying home go from 5% to 1%; and a
  Confessor's word on whom it met loses its 8% error. (#1249)
- 2026-12-22, a disproved vouch costs its liar (Michael, Dec 22): the listener's own glimpse no longer
  makes a false "they were home" look as unlikely from a liar as from an honest soul. (#1252)
- 2026-12-22, a liar's third Lamplighter count (Michael, Dec 21): counts past the two weighed as sound or
  broken no longer count against anyone in worlds where their teller is evil. (#1255)
- 2026-12-22, evil knows what a Revenant's curse proves (found by Beadle): evil's estimate of the town
  dropped the vote's record, so it threw the curse out and took the hanged Revenant for possibly innocent.
  → It accepts the curse, as the town does. Townsfolk's beliefs are unchanged. (#1261)
- 2026-12-22, no legal world stands for an impossible one (Astra, #1245): a world with a lone burden on a
  Rumormonger who told a reading could carry a small weight. → It carries none. Beliefs move by less than
  a point; nothing said or done changed in golden. (#1262)
- 2026-12-23, a "suspicious" case about the listener (playtest 38229): a good soul weighed it like a case about
  anyone else, while evil denied it. → Both deny it, as they do "evil", and its evidence no longer moves a good
  soul's trust either way. (#1296)
- 2026-12-23, how far "I saw my own face" excuses its teller (Michael, Dec 23): the claim took away 53% to 110%
  of what a report of its teller had added, a liar's as much as an honest witness's (eight games). → It's
  believed only as far as the teller is trusted, it leaves reports of the teller on other nights alone, and
  it makes their face at most three times as likely as usual to be the one worn. In those games it then took
  away 16% to 62%. Verified with `test_own_face_judge`.
- 2026-12-23, "I saw my own face" and a dead Changeling (Michael, Dec 22): nobody could tell of meeting their own
  stolen face, and a sighting allowed for one even after the Changeling was hanged. → The claim is weighed as far as
  its teller is believed, and a listener who really knows the Changeling is dead allows for no more faces.
- 2026-12-23, evil drops a Lamplighter bluff (Michael, Dec 22; #1308): evil kept the bluff whatever it heard, and
  forgot which family a hint named. → It drops the bluff once it learns a Night Watch is in play, and leaves
  hinted families for last if it has to guess at another gift.
- 2026-12-23, a Confessor's own summons (playtest 84166): a Confessor could hold a sighting of the person it called
  that night, and that person took it for a lie. → It holds none, and a sighting of them from a Confessor who has
  told of calling them isn't taken as a lie (`LieGuilt.told_summons`).
- 2026-12-23, admitting a night out (playtest 84166; Michael, Dec 22): someone could own a walk and then call a list
  showing it false. → A walk they've owned is never called false, and a routine one explains every night.
- 2026-12-23, Wardens tell the town their saves (Michael, Dec 22): a Warden told only the person it guarded, and the
  Demonologist when asked. → It tells the town its saves when it comes out, and each new one after. An evil Warden
  bluff does the same with its made-up ones.
- 2026-12-23, a witness's own window alibi (playtest 38229; Michael, Dec 22): someone who watched a neighbour go in
  for the night never weighed it, though everyone they told did. → They weigh it themselves, as much as a listener does.
- 2026-12-23, blaming a Changeling (Michael, Dec 22): only in private did someone seen out guess that something wore
  their face, chosen afresh each time, even after the Changeling was known dead. → They may say it before the town
  too, keep to the answer they gave for that night, and stop once they really know the Changeling was dead by then.
- 2026-12-23, a Confessor's reading joins its night (playtest 84166; Michael, Dec 22): weighed by itself, it set the
  soul it named's "I was home" against the Confessor once, and any sighting it explains did so again; a lookout
  showing that soul out never spoke for it. → It is read with that night's movements, like a Night Watch's list.
- 2026-12-23, two premises off the menu (Michael, Dec 23): the premise menu offered "is not the Demon" and "has
  readings that don't fit together". → It offers neither. A premise already holding one keeps it, and old cases
  are judged as before. No belief changes. Verified with `test_premise_migration`.
- 2026-12-24, which card choices count (Michael, Dec 23): nothing told the player which choices matter, "why were
  they out?" offered gifts that never walk (which left the case ungradable), and this file said a Psychologist's pick
  could change a presented case. → `game/case_choices.gd` finds the unmade choices that would move a case's grade,
  the menu offers only claims that fit the night, and section 3 says what was measured. No belief changes. Verified
  with `test_case_choices`.
- 2026-12-24, a simpler gold outline (Michael, Dec 23): every unmade choice was tried and graded to see whether it
  would change the case, which froze the Workshop for seconds. → It shows wherever a choice can matter, with no
  grading. No belief changes. Verified with `test_case_choices`.
- 2026-12-24, "X holds a Burden" (Michael, Dec 23): "is Marked" and "carries a hidden burden" counted only the
  player's credibility, however good or poor the case, and backing one claimant did nothing to a rival. → One premise
  for any burden on the script, as strong as the case's new evidence plus a small push from the player's word, and
  counted against anyone else who claims a burden. The two old premises are off the menu and still evaluate.
  Verified with `test_holds_burden`.
- 2026-12-25, taking a claim back, the town's half (#1468; Michael, Dec 24): with "Good townsfolk may lie" on, someone caught in a claim can take it back at a
  meeting and claim another, once a game. → Everyone there holds the "claim_withdrawn" card, trusts the teller less (more so if they'd acted on the lie),
  and no longer counts the old gift as claimed. With the switch off, as it is for players, nothing changes. Verified with `test_take_back`.
- **2026-12-29 (people say what moved them most, and nothing that didn't; Michael, Dec 28 and 29; playtest 69657):** The cards someone could give reasons from were picked without looking at what had moved them, so Finnegan nominated
  Greta without mentioning Lian's reading, the thing that had turned them, and about a quarter of the reasons given had hardly moved the speaker, or had moved them the other way. → They can also draw on the clues about that suspect that
  weighed most, each reason is worth what it did, the biggest leads, and one worth less than about five points of suspicion isn't given. With none left they say it's the reports taken together. The limit stays on what they say. Verified with
  `test_cite_what_moved`.
- **2026-12-29 (a trace as a reason; playtest 69657):** Any murder-scene trace that fitted a suspect counted the same fixed amount as a reason, whatever it had done to the listener. Finnegan nominated Greta on two
  that had done nothing, or spoken slightly for her. → A trace is a reason only as far as it raised the listener's suspicion, on the same scale as the rest. Only what people say and cite changes, not what they believe. Verified with `test_trace_reasons`.
- **2026-12-29 (the Vindictus hides only itself, experimental; Michael, Dec 29):** After a Minion's hanging the judge took nobody to have been visible, so a glimpse of anyone spoke against the hanged soul having been a Minion. → Only the
  Demon goes unseen. Missing someone doesn't clear them of being it, seeing them nearly does, and everyone else reads as on any night. Other scripts are unchanged. `test_vindictus_judge`.
- **2026-12-30 (one love, one confession; found by Lantern in seed 300009):** An Unrequited who told the town of their love, and gave it again in their defence when nominated, was remembered as confessing twice, because the defence left out whom they
  love. The second counted against them all over again. → The defence names the beloved, and a listener who already holds a confession, of any Burden, doesn't count it again. Verified with `test_burden_heard`.
- **2026-12-30 (a faint reason isn't given as the real one; Michael, Dec 30; playtest 80217, note 7):** Odette nominated Edda over a reading that had hardly moved them, because it was the only clue naming Edda. What had done it, three of Merritt's Dowser readings, never
  names Edda, so it couldn't be cited. → Where the best clue a person can name did less than a fifth of their suspicion (`REASON_FAINT_SHARE`), and one group of clues did more than everything they can name, they say it's the reports considered together
  first, and the clue after it. The same goes when all they could name is how someone carried themselves. A stated reason brings its clues back to the town, so others can weigh different ones. `test_outweighed_reason`.
- **2026-12-30 (a case freshens only what tells against its target, for the target alone; Michael, Dec 29 and 30):** Citing one old night clue against someone brought back everything weighed with it, their alibis included, so a case could leave its target less suspected. → What
  speaks for the accused stays as faded as it was, for them alone; for everyone else the clues are fresh, as before. A clue the case itself brings still counts, even in the target's favour. It covers the player's cases, and the reasons people give when they
  accuse or nominate. A case can still end a point or two lower where the freshened clues tell against others, or where its own clues say less together than apart. `test_case_freshens`.
- **2026-12-30 (how a sighting fits a claim is counted once; Michael, Dec 30):** Where the nights are weighed as one group, they're read beside the claims of whoever they name. A case citing a sighting and such a claim read the two together again and added
  the result a second time: in seed 300009 Finnegan's own Warden claim excused them being out twice. → A case adds nothing for that fit, whether it helps the person or hurts them. What those cards say beside the case's other cards still counts.
  `test_claim_fit_once`, `test_connections_cases`.
- **2026-12-31 (the Diviner is the Dowser; Michael, Dec 31):** Two gifts read the crowd by day, and the first Dowser's count could clear a whole crowd or find the whole team. → The Diviner has the Dowser's
  name and place, and the first Dowser is gone. Everything that took a Dowser's count, or its "none" as clearing someone, now takes "a Minion" or "no Minion", and a "no" leaves everyone there as likely to be the Demon.
  Nothing a player has saved holds a reading's count: the archive keeps finished text, and there is no saving mid-case. Only the tests' saved playtest towns did, and there a count of one or more became "a Minion". `test_dowser_judge`, `test_renamed_roles`.
- **2026-12-31 (a Medium learns what the dead person was; Michael, Dec 29 and 30):** A Medium can learn a dead person's real gift, or a Burden they never told. → The judge reads it as the Medium's own reading (`workshop/medium_told.gd`), not
  something passed on. From a good Medium whose gift worked it's true, and says the dead person was good, so someone living who claims that gift or Burden lied. An evil Medium's says nothing, and a broken gift could have it wrong. It's read
  beside the claims it bears on. Not read: whom an Unrequited person loved, as a reason they were seen out. `test_medium_told`.
- **2026-12-31 (joined cards count whichever way they're drawn; Michael, Dec 31; playtest 54238):** A string drawn out of the card tied to the premise left the other card out of the case without a word, and one drawn out of a
  challenge didn't count as its grounds. → Two joined cards are both in the case if either is, a card joined to a challenge is its grounds, and a walker's claim explains the outing, whichever way the string was drawn. Cases already filed keep
  their grade; an open one drawn backwards gains the card. And the player's Lookout can contradict a sighting of someone it didn't see leave home that night, with the sighting the doubted card. It changes no grade and no answer.
  `test_joined_cards`.
- **2027-01-01 (a Medium's claim is kept; playtest 54238, finding 6):** Told a Medium's reading in private, a listener stored it in place of the claim they'd heard. What a Medium passes on is the dead's word, so nothing was left to say how far they were believed, and their gift stopped
  explaining a night out: Isobel went from 32% to 54% on Nisha for an honest sighting. → A claim is held beside any reading of the same gift, whichever comes first. Passing on the dead's word also declares the Medium to someone who never heard the claim, as far as that word was believed
  (`LiveActivityKernel.RoleHearing`, `LiveActivity.role_hearing`). Someone who heard the claim goes by how far they believed that, however much is passed on later. On the same game the sighting now moves Isobel from 31% to 35%. `test_medium_claim_kept`.
- **2027-01-01 (a nomination is graded on what was cited; Michael, Dec 31: "what the player knows should never directly affect NPC-to-NPC interactions"):** How far an NPC's nomination sways the others was graded from the player's board, so anything they'd cited that the player had
  never heard was left out. → Every cited card counts, taken from the nominator's own memory. It's rare: in four bot games, 1 nomination in 13 cited one. `test_nomination_grade`.
- **2027-01-01 (a badge strengthens only what tells against the accused; Michael, Jan 1, replacing the Dec 24 ruling for the accused):** Citing one clue from a night lifted all of that night's evidence, what speaks for the accused too, so a good case could leave someone trusting its target more.
  In test town 100441 (#1751), day 5, a case against an evil soul took Lian from 22% to 7%. → What speaks for whoever a case accuses gets only the lift another case gives it (`Connections.lift_spared`). Nothing changes for anyone else. `test_case_freshens`.
- **2027-01-01 (a silent Sexton; Michael, Dec 31):** People expected a real Sexton to ring by the night's hangings and deaths alone, so one that saved the bell was soon taken for a liar. → The doubt uses the same odds as the Sexton's own new weighing
  (`Sexton.rung_by`), and never counts a toll as more than 9 in 10 likely by now. In a typical ten-person town, someone at 20% who claims the Sexton and never tells of a toll goes to 57% on day 5 (it was 75%) and stays at 71% from day 6 (it was 98%). `test_sexton_silence`.
- **2027-01-01 (a Warden whose charge is killed; Michael, Dec 31 and Jan 1; #1801):** A Warden whose guarded person was killed said so only when asked. → It keeps quiet the next day, then may tell one trusted friend, and tells the town once nominated or
  pressed hard. Evil's Warden says the victim was its charge 1 time in 30. How listeners weigh a guard on someone who died hasn't changed. Golden doesn't move. `test_warden_lost`.
- **2027-01-01 (a Sexton confides; Michael, Dec 31):** While the bell held, a Sexton told of it only when asked or pressed. → The day after ringing, it may tell one person it trusts, who keeps it quiet until the bell has worn off. It also counts a Gravedigger's
  reading after a hanging as one worth keeping clean (Beadle, Jan 1). Once it has worn off, neighbours hear of a bell rung with a broken gift as they do of a working one (Michael, Dec 7: it can't tell which it was), and asking about its gift gets
  the player the bell. Golden doesn't move. `test_sexton_confides`, `test_sexton_bell`.
- **2027-01-01 (a case's own push never counts against the person it accuses; Michael, Jan 1: "Sure, let's fix the overlap"):** Two clues that one thing explains, that they're evil, say less together than added up. Presenting them in a case made listeners notice, so a good case
  could ease their suspicion of its target. In test town 100441 (#1751), day 5, that took Lian from 22% to 11% on Constance even with the badge put right. → Against whoever a case accuses, its push is never less than nothing. What it says of anyone else is as before, and a new clue that clears
  them still counts in full. `test_case_freshens`.
- **2027-01-02 (evil weighs the player's cases when it thinks of saving a teammate; Michael, Jan 1; #1802):** Evil judged how sure a teammate was to hang by what people had said of them, so after a damning case it could still break cover, before anyone had accused them. → It also counts the
  player's cases before the town, by how far each moved its own good self. In seed 610002 a case that moved the Demon's good self 30 points against a Minion used to get a half-agreement that broke its cover. Now the Demon agrees. `test_worth_saving`.
- **2027-01-02 (evil minds what a Town Hall record rules out; Michael, Jan 1; playtest 79944):** Evil kept a bluff that a record it had heard ruled out, and, letting up on its main target, turned on a second one the town had already cleared. → It may change such a bluff if it
  hasn't told anyone, its made-up readings never name the gift, and it turns only on somebody the town could believe. Nobody's beliefs change. `test_heard_records`.
