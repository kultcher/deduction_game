# Demonologist — Core Dialogue Design

**Status:** Agreed design direction and voice bible. All fifteen voice packs are live; the targets still open are listed in section 10.  
**Updated:** 2026-11-04

> **Core premise:** A character's voice is principally *how they process and present a thought*, not a vocabulary filter pasted over interchangeable text. The simulation decides what may be said; the dialogue system decides how that approved content sounds.

## 1. Purpose and authority

Dialogue should make fifteen recurring townsfolk feel like recognizable individuals through hundreds of short exchanges without sacrificing the integrity of a social-deduction game. Character identity should remain recognizable in mundane reports, refusals, questions, arguments, meeting speech, and moments of distress—not just elaborate showcase lines.

This is the **creative and behavioral specification** for dialogue. It does not supersede gameplay logic or the current implementation notes:

- `DESIGN.md` and the simulation remain authoritative on roles, secrets, schedules, knowledge, testimony, votes, social relationships, and mechanics.
- `sim/content.gd` remains authoritative on the current cast IDs, pronouns, baseline traits, and the fact that occupations/roles/alignment can change each case.
- `docs/archive/dialogue_prototype.md` records how the composer and dialogue laboratory were first built.
- `sim/dialogue.gd`, `sim/dialogue_voices.gd`, `sim/dialogue_decisions.gd` and `sim/dialogue_presentations.gd` are the implementation surfaces.
- `sim/dialogue_contract.gd` defines the shared presentation boundary and output metadata;
  `sim/dialogue_observations.gd` defines bounded direct-presence slots and scene identity.
  Simulation-facing conversation and meeting adapters live in `sim/mind_dialogue.gd`
  and `sim/mind_meeting.gd`; `sim/mind.gd` retains compatibility forwarding methods.

**Do not couple a character's voice to guilt, role, hidden knowledge, or an outcome the simulation has not approved.** A good and evil version of the same character should be able to say the same permitted words with the same voice.

**Who approves which wording (Michael, Nov 18).** Player-facing wording is Michael's: Herald drafts, recommends, and builds what he picks. Debug-only text needs no approval. That covers the Test juror readout and other developer-facing readouts, dev logs and probe output. It only has to get the idea across; Herald (or the lead who owns it) writes it and says so in the PR.

## 2. Non-negotiable design principles

1. **Simulation-owned meaning.** The game decides whether to disclose, refuse, lie, confess, accuse, retract, nominate, or express doubt. Dialogue does not make those decisions.
2. **No new evidence by embellishment.** A rendered line may not silently add a person, place, time, action, route, sensory observation, certainty, motive, alibi, relationship, or new claim. Atmospheric details must not imply actionable facts that the world does not track.
3. **Voice through structure.** Prefer clause order, sentence length, qualification style, conversational goals, and treatment of the listener over catchphrases, accents, constant stammering, or random adjectives.
4. **Tendencies, not obligations.** No character must perform their signature mannerism on every line. Most everyday replies should be quite short.
5. **Recognizable emotional range.** Distress sometimes *removes* someone's usual mannerisms instead of amplifying them. A serious mode is an expressive option, not a truth detector.
6. **Personality is not numerical ability.** The fixed voice describes habits of communication. Rolled privacy, confidence, insight, composure, and gossip affect decisions and circumstances through existing systems; they must not make a voice automatically accurate, dishonest, persuasive, or incompetent.
7. **Continuity needs an authorized cause.** Repetition, an immediately preceding accusation, a previously established friendship, or an already revised belief can shape delivery only when the caller supplies that context. The renderer does not invent memory from prose.
8. **Readable in a log.** The game presents large amounts of testimony. Distinctiveness must coexist with scanability; embellishment must not bury who, where, when, source, and certainty.
9. **Learned is fine; modern isn't (Michael, Nov 17; corrected Nov 18).** A scholarly or analytical register is welcome: Howell and Nisha can sound learned, and words like "eliminating", "implicated" or "testimony" belong in their mouths. What to avoid is language that sounds modern: data, variable, model, constraint and the like. In any new line, swap such words for what someone of the period would say. Nights are spoken as ordinals ("the second night"); cards and the board keep numbered nights ("Night 2"). Existing lines aren't being reworded for this now; it applies to new dialogue.
   - **It's the thinking that mustn't be modern, more than the manner (Michael, Dec 28, for the voice pass).** "Yo, Demonologist" is only a
     greeting, so Jory can say it, anachronistic as it is. Talk of "data" is a modern way of thinking, and Nisha has the bigger problem there.

### Three content layers

| Layer | Example | Permitted source / treatment |
| --- | --- | --- |
| **Fact / assertion** | “I saw Finnegan at the Square yesterday evening.” | Must come from an approved simulation statement (which can itself be a lie). Preserve its subject, place, time, provenance, and epistemic status. |
| **Character interpretation** | “I hope that doesn't put him in danger.” | May express an attitude, concern, or clearly marked speculation; must not turn into a new verified claim, clue, or NPC belief without simulation authorization. |
| **Atmosphere** | “Well, there's a cheerful thought.” | Can add flavor if it carries no new investigatively relevant event or world detail. |

*Anti-example:* Do not freely render “I saw Finnegan **stroll past the fountain on his way home**” from a fact that only supports a sighting on the Square. The walking action, fountain, and destination are extra information. Likewise, “surely she was on an honest errand” must remain unmistakably *Isobel's hope*, not an alibi.

**Permitted color vs. forbidden facts**: Idiomatic expressions of an already-approved state (saying “in my own bed” or “asleep like a stone” when the approved payload is a routine home alibi) and timeless character epithets (Finnegan noting Constance's stiff posture or Agnes's warm smile) are legal Atmosphere, provided they are bound to the speaker's voice or target's static identity and cannot be mistaken for a tracked night action, route, or witness corroboration.

## 3. Dialogue pipeline and data boundary

Recommended conceptual flow:

```text
Simulation event / question / argument / meeting action
    -> gameplay resolves action, disclosure, public reasons, and approved statements
    -> typed delivery descriptor (approved content + bounded context)
    -> voice composer (structure / optional reaction / phrasing)
    -> speech text + original semantic payload + stable IDs / metadata
    -> log, UI, evidence system (evidence still uses original payload)
```

The existing composer intentionally receives **approved sentences**, not the world or an NPC object. Preserve that separation during expansion. A future structured payload could permit more flexible sentence architecture, but should be introduced explicitly rather than by parsing, rewriting, or guessing at natural-language statements.

**Authoritative input categories:**

- **Intent / outcome:** report, refusal, challenged answer, opinion, reconsideration, argument response, nomination, etc.; a decided stance or refusal, not a question for the renderer to decide.
- **Payload:** approved statement(s), or future structured fields such as actor, predicate, target, location, time, source, uncertainty, and an explicit epistemic mode (observed / heard / inferred / alleged).
- **Discourse:** answering a question versus volunteering information; prior spoken action and named subject; first mention versus repeated; audience (private or town); relation between *already approved* statements.
- **Expression cues:** trust/pressure only insofar as already supplied, authorized grief/serious-event cues, intimacy, and appropriate social stance. These are never inferred from hidden alignment or actual truth.
- **Identity:** cast ID and a deterministic, non-gameplay variant counter / dialogue memory.

**Output contract:** the displayed text is presentation only. Keep the canonical statement(s), factual event identifiers, `repeated` metadata, audience, and evidence-source mapping available independently. Dialogue text must never be parsed back into belief weights, evidence cards, or game state.

The existing design stores audience-specific delivery memory and records limited immediate player-action context. Preserve the crucial distinctions: private ≠ public; a new account ≠ repeat; spoken ≠ silently evaluated; a repeated refusal ≠ a new decision. Variants must not consume world RNG or change case outcomes.

## 4. What makes a voice

For authoring purposes, each character has these axes:

- **Cognitive lens:** what they habitually notice or consider important.
- **Sentence architecture:** conclusion-first, caveat-first, recursive, fragmentary, conditional, anecdotal, etc.
- **Social maneuver:** what they try to accomplish with the listener—comfort, challenge, impress, persuade, evade, verify, reassure.
- **Defense mechanism:** what they do when uncomfortable, whether or not they are hiding anything.
- **Serious mode:** which habitual flourish drops away or changes when a *supported* emotionally consequential event occurs.
- **Restraint:** what would turn the character into a gimmick or introduce unauthorized meaning.

**Baseline principle**: Because the shared text renderer highlights names, places, and roles with color, bolding, and inline icons, voices do not need to be compressed to the length of a generic fallback line to remain scanable. While terse characters (Bartholomew, Jory, Lian) compress, expansive characters (Finnegan, Howell, Constance, Desmond, Merritt, Kiran, Nisha) should be allowed the clause length required to express their cognitive structure—provided the extra words are syntactic architecture rather than repetitive prefix filler.

## 5. Fifteen-character voice bible

These are **authoring directions**, not fixed semantic behavior or mechanical trait overrides. Sample lines are illustrations, not immutable templates.

### Agnes — The Village Auntie

- **Lens:** people, relationships, feelings, who is worried about whom. A widow who knows everyone's business and believes attention can be a kindness.
- **Architecture:** conversational and connective; draws the listener into the account; natural warmth, occasional gentle aside. She need not open with “Let me put it plainly.”
- **Social maneuver / defense:** seeks rapport and invites shared understanding; when questioned, tries to talk things through rather than harden immediately.
- **Serious mode:** less affectionate address, plainer language, and an unusually direct appraisal when someone she cares about is threatened.
- **Restraint:** not every line needs “dear,” “love,” or a relationship observation. Her interest in people does not grant knowledge of relationships or motives.
- **Illustrative refusal:** “I'm not ready to share that, love. Give me a little time.”

### Bartholomew (`bart`) — The Stone Wall

- **Lens:** what can be stated simply and stood behind. A stoic man of few words.
- **Architecture:** economical, weighty, declarative; often the minimum viable utterance. Silence and short answers are assets.
- **Social maneuver / defense:** closes rather than counterattacks; answers directly when willing, otherwise holds the line without performance.
- **Serious mode:** rare, unadorned vulnerability or an unusually complete sentence has more impact than shouting.
- **Restraint:** terse does not mean omniscient or always confident. Avoid turning every response into “Aye. Right. No.”
- **Illustrative refusal:** “That's mine to know.”

### Constance — The Moral Arbiter

- **Lens:** conduct, propriety, principle, obligation, and whether conclusions are warranted.
- **Architecture:** formal, deliberate, sometimes judicial; distinguishes account from interpretation. “Ought,” “proper,” and “irregular” fit when context warrants.
- **Social maneuver / defense:** insists on orderly discussion and the standards by which an action should be judged.
- **Serious mode:** conviction can sharpen into moral urgency; embarrassment or justified correction should be allowed, not overwritten by unchanging superiority.
- **Restraint:** do not convert a neutral sighting into proof that someone had no legitimate reason to be there.
- **Illustrative refusal:** “I shall not disclose my gift merely because you ask.”

### Desmond — The Apologetic Overthinker

- **Lens:** how his words might be misunderstood, or how an innocent action could appear suspicious.
- **Architecture:** recursive self-audit: statement → perceived problem → qualification, false starts, corrections. Some reports should remain simple.
- **Social maneuver / defense:** tries to pre-answer objections; apologizes for how he sounds and can accidentally sound more guilty while explaining.
- **Serious mode:** when overwhelmed, either rapidly overexplains or finally offers a blunt, exhausted sentence.
- **Restraint:** stammering should be sparse; anxiety is not evidence of lying, uncertainty about an observation, or incapacity to reason.
- **Illustrative alibi:** “I stayed home last night. That sounds convenient, doesn’t it? Sorry—I know how it sounds.”

### Edda — The Unflappable Earth Mother

- **Lens:** practical care, concrete needs, useful action. Cheerful, earthy, hard to rattle.
- **Architecture:** direct, accessible, matter-of-fact; occasional homespun understatement or everyday metaphor, never obligatory.
- **Social maneuver / defense:** reassures by grounding the conversation in what can actually be done.
- **Serious mode:** the humor thins; she becomes brisk, attentive, and unmistakably capable.
- **Restraint:** avoid decorative folk sayings in every line or inventing kettles, weather, tools, or actions as case facts.
- **Illustrative challenge:** “Well, I know what I saw. Worrying at it won't change it.”

### Finnegan — The Incorrigible Raconteur

- **Lens:** the story and its audience. A jovial storyteller who delights in delivering news.
- **Architecture:** scene-setting, delayed reveal, rhetorical question, well-timed aside; balances flourish with quick everyday reports.
- **Social maneuver / defense:** turns a confrontation into a performance; may feign wounded dignity when doubted.
- **Serious mode:** **drops the performance**. A spare factual line after tragedy can be more memorable than another tale.
- **Restraint:** no fabricated scenic movement, routes, objects, or overheard conversations. No joke or elaborate reveal in every turn.
- **Illustrative challenge:** “You wound me! Though I suppose you must ask. Still, that's what I saw.”

### Greta — The Suspicious Gatekeeper

- **Lens:** observable behavior, motives for asking, and whether the outsider is entitled to an answer.
- **Architecture:** pointed counter-question, clipped observation, dry challenge; addresses what happened rather than inventing why.
- **Social maneuver / defense:** counter-interrogates. Trust must be earned through reliability, not charm.
- **Serious mode:** protective loyalty can cut through suspicion, though she may still sound demanding.
- **Restraint:** unlike Bart, she's actively testing the questioner; unlike Lian, her concern is trust rather than efficient action. Do not make every refusal an accusation of evil.
- **Illustrative refusal:** “And why do you need to know my gift?”

### Howell — The Exacting Scholar

- **Lens:** definitions, scope, and the distinction between observation and inference. An old scholar who weighs words.
- **Architecture:** qualification, parentheses, precise self-correction; occasionally loses the conversational thread to a useful distinction.
- **Social maneuver / defense:** intellectually examines the objection; can unintentionally amuse through pedantry.
- **Serious mode:** the tangents vanish; an economical conclusion from Howell should feel decisive.
- **Register:** analytical without being modern or academic; see principle 9.
- **Restraint:** pedantry may clarify *known* time/place granularity, but cannot invent a finer position (“near the well”) or a different observation.
- **Illustrative challenge:** “An interesting objection. I don't see that it displaces my observation.”

### Isobel — The Frightened Peacemaker

- **Lens:** what the truth may do to people; fear of causing harm or inviting retaliation.
- **Architecture:** gently cushioned reports, soft requests, delicate transitions; often addresses the human consequence before or after the fact.
- **Social maneuver / defense:** conciliates, asks for mercy, and wants to avoid getting someone punished unjustly.
- **Serious mode:** politeness can give way to a brief, forceful statement, particularly to prevent harm.
- **Restraint:** being afraid of consequences is **not** the same as being uncertain of the fact. “I hope they meant no harm” is an attitude, not an invented explanation or exoneration.
- **Manner (Michael, Dec 28, from the voice pass; suggested by Astra):**
  - Slightly formal, almost devotional. It sets her apart from the more conversational voices.
  - The most outwardly religious of the fifteen: God, heaven, prayer and faith come naturally. Merritt's invocations are different, alarm rather than belief.
  - Conviction where she's certain or has been wronged. She expects decency and is let down when it's missing, but isn't a pushover: the
    politeness turns into formal curtness, and "please" and "sorry" are then a formality, not a sign of being cowed.
- **Illustrative challenge:** “Please, I'm not accusing anyone. I'm telling you what I saw.”

### Jory — The Restless Enthusiast

- **Lens:** the next useful thing, the next question, the next action. Eager to participate.
- **Architecture:** telegraphic fragments, dropped conjunctions, short bursts, quick afterthoughts; may answer the anticipated follow-up.
- **Social maneuver / defense:** moves faster and tries to be useful; when cornered, becomes flustered at being slowed down.
- **Serious mode:** sudden focus and sustained attention instead of scattering his energy.
- **Restraint:** fragmentary does not mean lacking knowledge or being incapable of forming full sentences.
- **Illustrative report:** “Saw {person}. Square. Yesterday evening. Anything else?”

### Kiran — The Smiling Deflector

- **Lens:** conversation as a social negotiation. An affable wit interested in others' affairs but protective of his own.
- **Architecture:** polished mirror-turns, teasing observations about the *question*, subtle redirection, carefully light phrasing.
- **Social maneuver / defense:** humor as a shield; makes the listener feel observed while revealing little himself.
- **Serious mode:** **the smile drops**. Plain, low-temperature directness can be startling.
- **Restraint:** he needn't trivialize murders or sound like a metagamer. Deflection does not itself mean his account is false.
- **Illustrative refusal:** “Straight to my gift, are we? You do know how to skip a pleasant introduction.”

### Lian — The No-Nonsense Problem Solver

- **Lens:** relevance, verification, and what action follows from what is known.
- **Architecture:** conclusion-first and operational; strips decorative words, sometimes closes with a *relevant* practical question.
- **Social maneuver / defense:** redirects from speculation toward checking facts or getting useful work done.
- **Serious mode:** becomes more purposeful, not louder; may offer quiet, practical generosity.
- **Restraint:** unlike Bart, brevity is triage; unlike Greta, questions demand utility, not personal submission. Never imply a witness statement automatically clears or condemns someone.
- **Illustrative refusal:** “Not sharing my gift yet. Ask what I can verify.”

### Merritt (`they/them`) — The Melodramatic Catastrophist

- **Lens:** dangers, omens, and the most emotionally spectacular interpretation of events; theatrical but fundamentally kind.
- **Architecture:** emotional crescendo, hyperbole, and a sudden pivot back to unexpectedly concrete detail.
- **Social maneuver / defense:** broadcasts dread and seeks companionship in it. Is often first to help when the danger becomes real.
- **Serious mode:** panic can crystallize into precise, practical determination rather than another prediction of doom.
- **Restraint:** no constant “we're doomed” refrain; omens are subjective flourishes, not magical evidence or new night activity.
- **Illustrative alibi:** “I stayed home last night. A sensible choice, considering the horrors abroad!”

### Nisha — The Patient Investigator

- **Lens:** hypotheses, missing links, independent observations, and testable alternatives.
- **Architecture:** disciplined conditional phrasing; breaks compound claims into distinct parts, sometimes with an “if/then” progression.
- **Social maneuver / defense:** isolates the precise contested premise instead of merely expressing indignation.
- **Serious mode:** compresses her reasoning into an unusually direct verdict or imperative when a decision is urgent.
- **Register:** analytical without being modern or academic; see principle 9.
- **Restraint:** doesn't generate conclusions the evaluator hasn't reached; mustn't claim a gift would expose someone to a specific demon response without a caller-approved belief or reason.
- **Illustrative challenge:** “Which part do you dispute: the person, the place, or the time?”

### Odette — The Dry-Witted Independent

- **Lens:** independence, consistency, promises, and the absurdity of other people's theatrics.
- **Architecture:** restrained literalism, sardonic understatement, short replies that can cut without raising their volume.
- **Social maneuver / defense:** withholds approval rather than performing anger; respects consistency more than social standing.
- **Serious mode:** drops the irony; unexpected sincere compassion or direct loyalty has weight.
- **Restraint:** not every line needs a punchline or an elaborate insult. She is not Greta with softer diction.
- **Illustrative alibi:** “At home all night. I appreciate that it's a terribly dull answer.”

## 6. Collision checks: keep similar voices distinguishable

| Collision group | Distinguishing response to the same material |
| --- | --- |
| **Constance / Howell / Nisha / Lian** | **Constance:** whether conduct and reasoning are proper. **Howell:** exactly what is and is not known. **Nisha:** which premise would test the hypothesis. **Lian:** what can usefully be checked or done. |
| **Bartholomew / Greta / Odette / Lian** | **Bart:** says least and stops. **Greta:** probes the questioner's motives. **Odette:** answers with dry, literal distance. **Lian:** redirects toward productive information. |
| **Desmond / Isobel / Merritt / Jory** | **Desmond:** worries about how *he sounds*. **Isobel:** worries about whom *the information harms*. **Merritt:** dramatizes *what could happen*. **Jory:** barrels toward *the next thing*. |
| **Agnes / Edda / Finnegan / Kiran** | **Agnes:** maintains social bonds. **Edda:** offers practical reassurance. **Finnegan:** enjoys telling the story. **Kiran:** uses conversation to protect and position himself. |

A blindfold test should identify a speaker by *what their sentence is trying to do*, not a repeated word.

## 7. Composing a line or turn

**Pronouns for other people (Michael, Nov 22):** NPC lines use "they" for anyone they speak
about, for now. A per-NPC he/she/they table may come later; it isn't on the backlog.

### 7.1 Optional components, never mandatory filler

A useful **authoring model** is:

1. **Hook / stance:** optional reaction to being asked, challenged, or approached.
2. **Payload:** required approved disclosure, refusal, stance, or reason. A future structured renderer may realize the payload in character-specific syntax; the current composer generally preserves the approved factual statement verbatim.
3. **Spin / implication:** optional *clearly subjective*, explicitly authorized or non-evidentiary reaction.
4. **Pressure valve:** optional change in delivery when a supplied serious-event / pressure cue warrants it.

This is **not** a four-line template. A bare payload is frequently the best answer. More than one optional piece should be uncommon for routine facts, especially when several facts are delivered together.

### 7.2 First classify the conversational act

An utterance **answering a direct question** may be short and immediate. A **volunteered report** may call for an introduction or reason for bringing it up. A **reply under challenge** may acknowledge the challenge, but must not imply confusion or disagreement that never happened. A **repeat** should acknowledge what actually repeated; a **changed account** should not be framed as repetition.

The current flow should not slap an Agnes-style “Let me put it plainly” on an unambiguous first answer, or issue a new greeting before every successive reading.

Suggested context dimensions, supplied or approved upstream as available:

- `speech_act`: answer / volunteer / respond_to_challenge / meeting / follow_up.
- `delivery`: first / repeated_same_content / changed_account / new_evidence / changed_assessment.
- `audience`: player/private vs town/public.
- `context`: trust/pressure, supported relationship, prior expressed player act, authorized serious-event flag.
- `relation`: independent / development / qualification / contrast / transition / correction; **default independent** unless caller authorizes otherwise.

These names are **conceptual**, not a claim about the exact current GDScript API.

### 7.3 Combining related statements

**Prefer combining statements over chaining generic connectives** when two approved facts share a meaningful, safely known structure.

For example, if the simulation has *two separate approved firsthand sightings* with the same observer, place, and time:

```text
Fact A: I saw Jory near the Square yesterday evening.
Fact B: I saw Finnegan near the Square yesterday evening.

Better spoken presentation: I saw Jory and Finnegan near the Square yesterday evening.
```

The two original facts/cards remain distinct. **Do not** infer they arrived together, traveled together, were conspiring, or were seen at precisely the same instant. A merge may be performed only if the approved semantic fields and provenance actually support the shared construction. If the needed structure is unavailable, prefer two plain statements over a guessed merge.

For qualified observations, make the relation explicit only if supplied: “I saw Jory at the Square. I couldn't make out who was beside him” is legal only if the uncertainty and second observation were themselves authorized. “But there's another side to it” must not appear merely because it is the next item in an array.

Implementation guidance:

- Keep discourse relations **typed and caller-approved**; do not infer them by searching rendered English.
- Merge only fields whose compatibility is established (speaker/source, mode, time, place, assertion scope), retaining separate event IDs.
- Use `development` for adding genuinely related detail; `contrast` for a real approved contrast; `correction` for an authorized correction; `transition` for a new topic. Otherwise use **no connector**.
- Do not quietly turn multiple sighting records into a new compound *fact* in the evidence system.
- Keep a turn's introduction and confidentiality request from repeating on every substatement.

### 7.4 Refusals and privacy

All fifteen should have recognizable versions of common refusals, especially gift disclosure and night whereabouts, but their reasons cannot be invented. Distinguish the **approved decision to withhold** from any **in-fiction explanation**. Greta may question the inquiry; Lian may prefer a different line of questioning; Kiran may tease; none automatically knows what a disclosure would let the demon do.

If a refusal or reaction contains a mechanical explanation (e.g., “Revealing my gift would expose the Warden”), it needs an independently approved rationale, not merely a voice template.

### 7.5 Argument replies, nominations, and public speech

The NPC's existing evaluator selects agreement/partial/rejection, cited support, reservations, and permitted alternatives. The voice renderer shapes their wording **without enhancing their logic**. Nisha can isolate an approved weak premise; Howell can distinguish an approved inference from a report; Constance can express the responsibility of making an accusation. But none may invent a counterexample or new suspicion.

For nominations, the decision is already made. Voice can affect ceremony and force (“I put forward X” vs “Put X to a vote”), not who is nominated or why. Silence and lack of speech must remain meaningful: do not create dialogue for a silenced NPC or fabricate speech from silent evaluation. The current prototype leaves voting silent pending separate meeting-flow work; do not present new vote dialogue as already integrated.

### 7.6 Board and card text (standing rule, Michael, Nov 18)

Card and board text uses the fewest words that carry the fact. Keep trimming as cards are touched.

- **Drop what the board already shows.** The column gives the time; the row gives who it's about; tabs show "private", "in confidence" and "context"; the gutter icons show the kind and the gift. So the normal-zoom card reads "Kiran accused Greta", not "Kiran publicly accused Greta on the second day".
- **Name, verb, object.** "Merritt: home, the Market"; "Edda killed, the Market"; "Isobel vouches for Merritt". There's no "says that" or "I learned that" on a card face.
- **Full text at the detail zoom.** The card's full sentence shows only when the player zooms in to read, and in the hover tooltip, so nothing is lost.
- **Cut text ends in "…"** rather than being clipped mid-word.

The short forms live in `CardModel.short_text` (`game/card_model.gd`) and in each role's `short_text` for gift readings.

## 8. Serious mode and verbal defenses

A defense mechanism is a habitual *style of handling discomfort*, not a guilt signal:

| Character | Under discomfort | Supported serious-mode contrast |
| --- | --- | --- |
| Agnes | Tries to talk it through | Warmth narrows into directness |
| Bartholomew | Closes conversation | Speaks more openly, without flourish |
| Constance | Appeals to standards | Moral urgency overtakes ceremony |
| Desmond | Self-audits and qualifies | Brief exhausted honesty or accelerated explanation |
| Edda | Makes it practical | No jokes; purposeful care |
| Finnegan | Makes it a story | Loses the story altogether |
| Greta | Pushes back on motives | Protects plainly, perhaps grudgingly |
| Howell | Investigates definitions | Stops digressing |
| Isobel | Cushions potential harm | Speaks forcefully to prevent harm |
| Jory | Races ahead | Becomes sharply focused |
| Kiran | Deflects with a smile | Drops humor entirely |
| Lian | Demands productive action | Doubles down on clear priorities |
| Merritt | Announces catastrophe | Becomes unexpectedly precise and helpful |
| Nisha | Dissects assumptions | Gives a concise imperative or conclusion |
| Odette | Retreats into dry wit | Offers sincere, unguarded words |

**Activation rule:** do not use hidden guilt, secret possession, poisoning truth, or narrator-only knowledge as triggers. Prefer explicit, already expressed events such as bereavement known to the speaker, a publicly consequential accusation, a close relationship threatened, or a validated high-pressure conversational state. High pressure is not universally the same as grief. Serious mode changes expression, not approved disclosure or the actual NPC decision.

Do not implement “truth voice” vs “lying voice.” That would undermine deduction even if inadvertent.

### 8.1 The daytime-whereabouts defence (wording settled by Michael, Nov 17)

For a defence against a case built on where someone was by day (BACKLOG, owner Beadle). The
voice lines are in `sim/voices/<character>.gd`. The generic fallbacks, passed by the caller:

| Key | Fallback |
| --- | --- |
| `defence_day_others` | "I was at {place} {when}, and so were {others}. Ask any of them what they saw." |
| `defence_day_alone` | "I was at {place} {when}. Being seen in the open is no crime." |
| `defence_day_others_pointed` | "I was at {place} {when}. So was {suspect}, if it's company you're weighing." |

- **Slots:** `{place}` a public place; `{when}` "this morning", "yesterday afternoon" or "the first evening"; `{others}` a joined list of two or three names ("Agnes and Howell"); `{suspect}` someone who was also there and is also under suspicion.
- **The caller also passes `{Place}` and `{When}`, capitalised.** Bartholomew and Jory start a sentence with one of them.
- **Stand-only lines:** Greta's and Odette's pointed lines assume a single nominee on the stand. Every voice has both `defence_day_others_pointed` (anywhere) and `defence_day_others_pointed_stand` (at a nomination). For 13 voices the two are the same line. For Greta and Odette the stand line is their meeting-only one and the plain key holds the generic line. At a nomination use `_stand`; in private use the plain key.
- **Every line keeps its facts** (the place, the time, who was there, who is pointed at). None adds a reason for being there or says what anyone did. Evil uses the same lines, so the choice of line is never a tell. Naming someone who wasn't there is a lie and is logged with its reason.

### 8.2 Lines that must follow what came before (playtest 23973; wording settled by Michael, Nov 17)

- **`present_clashes_moved` ("still, it moves me").** After a clash opener (`present_clashes_own`, "it doesn't square with what I know", or `present_conflict_weighing`, "those accounts clash"), a listener the case still moved says this line, not `present_accept_open`, which begins "Fits what I know" and so contradicts the opener. It says only that they were moved, since the opener has already said what doesn't fit. Slot `{target}`.
- **`defence_lying_alone` and `defence_lied`.** Every voice's `defence_lying` starts with "Then", so it only reads right after a line that says the reading is wrong. `defence_lying_alone` says the same thing without "Then"; `defence_lied` is its past tense, for an accuser who has died ("Kiran lied", not "Kiran is lying"). Both stand on their own. Slot `{source}`. Beadle's routing chooses between them.

### 8.3 Doubting one's own gift (`doubt_own_gift`; wording settled by Michael, Nov 17)

- **When:** a good NPC with real doubt about their own readings (they may have been poisoned, or be Delusional) says so, and evil says exactly the same line when cornered. Beadle's routing decides when; the line is the same for both, so its wording never tells them apart.
- **What it says:** only that the speaker doubts what their gift showed. It never names poison, Delusion or a night, because an honest holder can't know which, and a liar gains nothing from saying more.
- **One line per voice, no slots.** The shared fallback is "Something seems off about my readings. I fear something has turned my gift."

### 8.4 Who was wearing their face? (`sighting_borrowed_face`; wording settled by Michael, Dec 10)

- **When:** right after a witness tells you or the town of seeing someone out at night who has since been proven innocent (a Martyr's save, the Demon's victim, or "the Demon came for me"). Once per witness for each night. `sim/borrowed_face.gd` decides it.
- **Only when it fits:** a Changeling is on the script, the witness knows of no Sexton's toll that night, and of no walking burden (such as Unrequited), Confessor's summons or admission that explains the outing. The witness must also know the person's claimed gift, and that it stayed in that night: someone who never claimed may have a gift or burden that walks (Michael, Dec 10). The early idea of night secrets, a hidden reason for a good soul to be out, is abandoned in favour of strictly mechanical reasons such as burdens (Michael, Dec 21). A Medium, for one, stays in until the night after the first kill. Never once a Revenant's curse is about, and never for someone seen leaving their own house.
- **What it says:** the second half only, since the sighting line comes first. It must never suggest that an ordinary good soul might simply take a walk (Michael, Dec 10).
- **Evil says it on the same terms,** so the line never proves its speaker good. It carries no card and changes nobody's beliefs.
- **One line per voice, slot `{name}`.** The shared fallback is "But {name}'s proven good. So who was that, wearing their face?"

## 9. Calibration suite: same intent, fifteen voices

These are **style sketches** for a voice-comparison lab, not assertions about any specific live case. Each of the following has the same approved semantic payload: **“I stayed home last night.”** Decorative lines can be dropped if inappropriate to a given context.

| Speaker | Illustrative response |
| --- | --- |
| Agnes | “I was at home last night, dear. That's the whole of it.” |
| Bartholomew | “Home. All night.” |
| Constance | “I remained at home throughout the night.” |
| Desmond | “Home, all night. I know I can't prove that just by saying it, but I was.” |
| Edda | “Home all night. Nothing complicated about it.” |
| Finnegan | “My grand adventure last night? Staying at home, I'm afraid.” |
| Greta | “I was home all night. Why? Who says otherwise?” |
| Howell | “I remained at home last night. I can be quite definite on that point.” |
| Isobel | “I stayed home all night. Please believe me.” |
| Jory | “Home. All night. Next question?” |
| Kiran | “I stayed home all night. Disappointing story, isn't it?” |
| Lian | “Home all night. What else needs checking?” |
| Merritt | “I stayed home last night. A sensible choice, with all that's happening!” |
| Nisha | “I stayed home last night. That is my account.” |
| Odette | “At home all night. Dreadfully unexciting, I know.” |

**Second blindfold test:** ask all fifteen for a gift when disclosure has been refused. Check that each response is semantically the same *refusal*, doesn't identify the secret gift, and is distinguishable without an obligatory catchphrase. Also test repeated refusal, genuine accepted disclosure, friendly private question, same question under pressure, and public questioning.

**Third test:** have all fifteen accept, partially accept, and reject the **same supplied deduction** with identical evidence and an identical authorized reason. Voice must be apparent without altering the evaluator's stated confidence or logic.

## 10. Implementation strategy (proposed, not yet all built)

### Existing foundation to preserve

The dialogue feature branch now integrates `bounded-reasoning-fix` at `526d756`.
Its extracted conversation/meeting modules and role-definition hooks remain the
simulation authority. The semantic-join changes have been ported into those modules,
without restoring the former monolithic implementations in `mind.gd`.

All public composer paths (ordinary reports, bounded forms, unvoiced fallback and
resolved decisions) retain an independent, deeply copied `canonical` payload plus
`audience`, `speech_act` and `relation` metadata. Existing `statement`, `event_id`
and `repeated` fields remain available where supplied. The shared context boundary
accepts only recognized delivery fields; hidden alignment, truth flags and secrets
are not expression cues. This is an incremental extension of the existing composer,
not another dialogue pipeline.

Implemented discourse currently distinguishes `answer` / `volunteer`, optional
warmth, pressure/guarded delivery and audience-specific repetition. An unspecified
relation is `independent` (no connector); legacy `continuation` remains a silent
alias. Direct daytime presence reports may share wording only with matching explicit
source, venue/block identity, numeric day/phase, observation mode and predicate.
Canonical reports and case cards remain separate. Qualification, changed provenance
or unsupported forms retain their full approved statements. This does not imply
shared travel, a joint arrival or precise simultaneity.

**Where it stands (Nov 4).** All fifteen characters have a live voice pack in
`sim/voices/<character>.gd` (assembled by `sim/dialogue_voices.gd`), each with the same set of about 230 keys, and no `[PH]`
placeholders remain. The packs cover the composer intents, greetings (including
contextual openers after a murder, an execution or a friend's death), gift disclosure
and refusals, night alibis and pressed-night reconfirmations, opinions, approaches,
tavern gossip, meeting speech (claims, accusation tiers, relays, nomination cases,
defences, last words) and the Workshop case-presentation replies
(`sim/dialogue_presentations.gd`). Every voiced line keeps a canonical `statement`
beside its voiced `text`, so tests and the case judge never read the voice.

Still design targets: several meaning-equivalent realizations per approved form,
automatic safe consolidation across facts, serious-mode reactions tied to explicit
events, and relationship-aware interplay. The original calibration sketches are in
[archive/DIALOGUE_VOICE_SKETCHES.md](archive/DIALOGUE_VOICE_SKETCHES.md); the lab keeps
its **Voice calibration** section.

### Sensible implementation sequence

1. **Complete voice profiles on existing hooks.** *Done (Nov 3, dialogue batches 2–7).* Add the remaining twelve voices to authored packs and decision responses. Extend gift refusals and standard night alibis where the relevant decision has already been made. Keep existing fallback for unsupported cases.
2. **Expand the lab.** *Partly done: the lab's Voice calibration compares all fifteen on four situations.* Compare all fifteen on the same short report, refusal, night alibi, challenged claim, repeated question, argument response, and nomination. Include private/public and normal/pressured pairs.
3. **Improve sentence-level variation.** Use multiple *meaning-equivalent* short realizations of approved forms; favor syntax over prefix inflation. Only add bounded semantic slots when the existing raw sentence prevents safe rewriting.
4. **Add explicit discourse-aware joins.** First support high-confidence safe merges (identical observer/source and time/place for parallel sightings). Preserve original fact IDs and disable merging on ambiguous cases.
5. **Add serious-mode cues carefully.** Hook to explicit, authorized simulation events; add bespoke reactions for especially consequential scenes rather than trying to derive bereavement, betrayal, or grief from generic pressure.
6. **Eventually layer relationships.** Context-sensitive interplay (e.g., Greta addressing Finnegan differently from Nisha) is promising, but secondary to robust individual voices; it must use known, case-specific bonds and not fixed assumptions.

Avoid a second independent dialogue pipeline. Expand `sim/dialogue.gd`, voice data, and decision rendering incrementally where their separation from simulation remains intact. Keep this file as the intended behavior; the archived prototype document is the record of how the composer was first built.

## 11. Testing and acceptance criteria

Use the existing preview and tests as a starting point:

```sh
godot --headless --path . --script res://tools/dialogue_preview.gd
godot --headless --path . --script res://tools/test_dialogue.gd
godot --headless --path . --script res://tools/test_dialogue_decisions.gd
```

Add regression and editorial checks for the new behaviors:

**Mechanical invariants**

- [ ] Same seed/actions produce the same case outcomes, evidence, disclosure choices, votes, and social calculations with voices enabled or disabled. Dialogue variant selection does not consume gameplay RNG.
- [ ] The same approved statement under honest and fabricated circumstances receives the same possible voice delivery for the same character and public context.
- [ ] Unapproved roles, private secrets, hidden alignments, actual poison status, or knowledge from future nights never leak into a line.
- [ ] Every fact card maps to its canonical assertion and source even when several facts are presented as one spoken sentence.
- [ ] A renderer-generated emotional reaction is not treated as NPC knowledge, a new witness report, or an assertion for the case judge.
- [ ] Correct differentiation of repeated vs changed facts, private vs public, spoken vs silent, and valid vs invalid preceding exchange cues.
- [ ] Silenced NPCs do not acquire unintended speech; refusal and question costs continue to follow explicit metadata, not text parsing.

**Editorial invariants**

- [ ] All fifteen pass a short-line comparison test without recurring verbal crutches.
- [ ] “What is your gift?”, “Where were you last night?”, and “Why should I believe you?” do not collapse into a handful of generic voices.
- [ ] Ordinary responses typically fit in one clear sentence; longer lines are reserved for character-appropriate, meaningful moments.
- [ ] No automatic scene setting, location granularity, untracked behavior, claim of motive, or unsupported exoneration appears in sample outputs.
- [ ] A serious scene can alter every character's delivery, but does not mechanically distinguish guilt from innocence.
- [ ] All multi-reading combinations read as one coherent turn; no recurring “there is one more piece” connective chain or implied collaboration from coincidental sightings.
- [ ] All sample character voices work when that same character is good, evil, mistaken, misled, embarrassed, or sincerely afraid.

**Definition of done for the first expansion pass:** all fifteen characters have distinct short replies for the common Day 1 pain points (gift refusal and routine alibi), at least one evidence-report form, a challenge response, and a decision response; the lab exposes those comparisons; and semantic-preservation tests pass. Defer rich relationship scenes and full naturalistic dialogue until this foundation works.

## 12. Frequent failure modes

- **Prefix pile-up:** every report starts with a stylistic announcement before giving the useful fact.
- **Catchphrase fatigue:** a distinctive quirk appears in nearly every turn.
- **Clone-town fallback:** several NPCs have different blurbs but identical mundane refusals and alibis.
- **Accidental clue creation:** a dramatic embellishment inserts a new location, action, timeline, alibi, or belief.
- **Accidental lie detector:** nervousness, coldness, precision, or serious-mode transitions correlate with hidden alignment or the truth of the claim.
- **Unjustified discourse:** a connective implies contradiction, shared arrival, cause, or relationship that the approved statements do not establish.
- **Character-as-stat:** Nisha always reasons correctly, Desmond always reasons poorly, Merritt never notices details, or Isobel is never certain.
- **Uniform stress response:** everyone just becomes louder, more emotional, or more sarcastic with high pressure.
- **Gameplay by prose:** downstream systems inspect dialogue strings to decide fact content, repetition, persuasion, or player question costs.

**North star:** Players recognize the person before they recognize the template, and can still trust that the *game's evidence* means exactly what it meant before the character spoke.
