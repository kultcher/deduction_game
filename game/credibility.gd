## Credibility (Oct 30, docs/social_trust_pass.md): how much an NPC takes the player's word,
## kept apart from rapport (n.trust, how they feel about you). It comes from the player's
## track record: the conclusions they argued to this NPC, checked each dawn against what
## the NPC now believes from their own evidence (without the player's presentations or
## what the player told them, so the check isn't circular). Proof, when it exists (a Demon
## victim, a Gravedigger reading, a caught lie), lands through those same beliefs.
extends RefCounted

const Tuning = preload("res://sim/tuning.gd")
const Shared = preload("res://workshop/shared_ledger.gd")
const Bridge = preload("res://game/workshop_bridge.gd")
const PublicEvidence = preload("res://workshop/public_evidence.gd")
const SourceDoubt = preload("res://workshop/source_doubt.gd")
const CaseEval = preload("res://workshop/case_eval.gd")
const Declaration = preload("res://game/demon_declaration.gd")
const OwnGiftDoubt = preload("res://workshop/own_gift_doubt.gd")
const ValueTally = preload("res://sim/value_tally.gd")  # the sweep's source tracker (log-only)

const EVIL_LEANING = ["evil", "demon", "suspicious"]
const GOOD_LEANING = ["good"]
## Ledger entries that carry the player's word rather than the NPC's own evidence.
const PLAYER_WORD = ["tell:", "for:", "arg:", "workshop:tell:"]

## Does this ledger entry carry the player's word (a told card, an argument, a private
## Workshop presentation's tell), rather than the NPC's own evidence?
static func players_word(eid: String) -> bool:
	return PLAYER_WORD.any(func(p): return eid.begins_with(p))

## The player argued `type` about `target` to `n` (a presented case, a nomination, an
## accusation). Only alignment conclusions count; the latest direction per target stands,
## while a casual statement in the same direction never downgrades an existing formal weight.
## `case_n` is the filed case that argued it (0 for a nomination, accusation or statement),
## so withdrawing or revising that case can retire the claim (retire_case).
## `snapshot` false records no belief then, so the verdict counts in full (a scorched sigil).
## `then`, from beliefs_now, is the listener's belief from before the claim's own evidence was
## taken in (a presentation refreshes first), so being persuaded doesn't count as agreeing.
## `src` names the kind of claim for the sweep's source tracker (sim/value_tally.gd); log-only.
static func record(n, type: String, target: String, day: int, weight: float = Tuning.Trust.CRED_WEIGHT_FORMAL, case_n: int = 0, snapshot: bool = true, then: Dictionary = {}, src: String = "") -> void:
	if target == "" or target == n.id:
		return
	var direction: String = "evil" if type in EVIL_LEANING else ("good" if type in GOOD_LEANING else "")
	if direction == "":
		return
	var eff_weight: float = clampf(weight, 0.05, 1.0)
	var prev: Dictionary = n.claim_record.get(target, {})
	if str(prev.get("type", "")) == direction:
		eff_weight = maxf(float(prev.get("weight", eff_weight)), eff_weight)
	var entry: Dictionary = {"type": direction, "day": day, "weight": eff_weight}
	if case_n > 0:
		entry["case"] = case_n
	if src != "":
		entry["src"] = src
	if str(prev.get("type", "")) == direction and prev.get("sigil", false):
		entry["sigil"] = true  # a restated vouch keeps the sigil's proof
	if snapshot:
		_snapshot(n, target, entry, then.get("real", null))
	n.claim_record[target] = entry
	if n.shadow != null:
		var shadow_entry: Dictionary = entry.duplicate(true)
		shadow_entry.erase("p_then")
		if snapshot:
			_snapshot(n.shadow, target, shadow_entry, then.get("shadow", null))
		n.shadow.claim_record[target] = shadow_entry

## A scorched sigil, shown or announced (Michael, Dec 12): the ward the player placed proved
## right, so each listener takes it as a claim proven right, "they were good and the Demon came
## for them", judged at dawn like any other (the announcement is a public Demon victim). In full,
## whatever the listener believed then. Recording it again changes nothing, so a listener shown
## the sigil and then hearing the announcement counts it once.
static func record_sigil(n, warded: String, day: int) -> void:
	record(n, "good", warded, day, Tuning.Trust.CRED_WEIGHT_FORMAL, 0, false, {}, "scorched sigil")
	# The sigil is its own proof: the dawn check counts it as proven right without needing the
	# listener's evidence to show it, as when it was only shown in private (Codex on #959).
	for mind in [n, n.shadow]:
		if mind != null and mind.claim_record.has(warded):
			mind.claim_record[warded]["sigil"] = true

## What `mind` believed of `target` when the player claimed it (Muse #6, playtest 73881;
## Michael, Dec 11, option b): its last connections refresh's chance that `target` is evil,
## the belief from its own evidence without the social pressure in suspicion. Kept on the
## claim as "p_then" so the dawn check can scale the claim's verdict by how far this listener
## disagreed with it then. A restated claim keeps its first snapshot. None without a refresh.
static func _snapshot(mind, target: String, entry: Dictionary, held = null) -> void:
	var prev: Dictionary = mind.claim_record.get(target, {})
	if str(prev.get("type", "")) == str(entry.type) and prev.has("p_then"):
		entry["p_then"] = float(prev.p_then)
		return
	var post: Dictionary = held if held is Dictionary else _posterior_of(mind)
	if post.has(target):
		entry["p_then"] = clampf(float(post[target]), 0.0, 1.0)

static func _posterior_of(mind) -> Dictionary:
	if mind == null or not mind.has_meta(OwnGiftDoubt.META):
		return {}
	return mind.get_meta(OwnGiftDoubt.META).get("posterior", {})

## The listener's beliefs now, for a claim recorded after its evidence is taken in (a Workshop
## presentation refreshes before it records; Codex on #959): {"real", "shadow"} copies.
static func beliefs_now(n) -> Dictionary:
	return {"real": _posterior_of(n).duplicate(), "shadow": _posterior_of(n.shadow).duplicate()}

## How much a claim's verdict counts with this listener (Muse #6): the player proven wrong
## costs less with someone who believed the same thing then, and proven right earns less with
## someone who already did. An accusation is disagreed with by 1 - p, a vouch by p; the factor
## runs from Tuning.Trust.CRED_AGREED_FLOOR (fully agreed) to 1 (fully disagreed). 1 for a
## claim with no snapshot. The claim's own weight (a yes vote's third) stays outside it.
static func disagreement_factor(claim: Dictionary) -> float:
	if not claim.has("p_then"):
		return 1.0
	var p: float = clampf(float(claim.p_then), 0.0, 1.0)
	var disagreement: float = 1.0 - p if str(claim.get("type", "")) == "evil" else p
	var floor_f: float = Tuning.Trust.CRED_AGREED_FLOOR
	return floor_f + (1.0 - floor_f) * disagreement

## The player withdrew or revised case `case_n` with `n` ("Believable public revisions",
## Michael, Nov 18, option c). Each claim that case still stands for is either cleared now
## (`clear_now`: a revision backed by new evidence) or marked withdrawn, to be judged once
## more at the next dawn and then cleared (a bare withdrawal, or a revision with nothing new).
## A claim another argument has since restated (a later case, a nomination) is untouched.
## `n` is the real NPC; its shadow's copy of the record follows.
static func retire_case(n, case_n: int, clear_now: bool) -> void:
	if case_n <= 0:
		return
	var minds: Array = [n]
	if n.shadow != null:
		minds.append(n.shadow)
	for mind in minds:
		for key in mind.claim_record.keys():
			var entry: Dictionary = mind.claim_record[key]
			if int(entry.get("case", 0)) != case_n:
				continue
			if clear_now:
				mind.claim_record.erase(key)
			else:
				entry["withdrawn"] = true

## Premises pass step 2: the player said `target` holds secret `mod` (a presented secret
## premise, the root or one inside the case). Kept beside the alignment claims under
## "secret:<target>"; the latest secret named for a person stands. Checked at dawn against
## how likely the NPC's own evidence makes it.
static func record_secret(n, target: String, mod: String, day: int, weight: float = Tuning.Trust.CRED_WEIGHT_FORMAL, case_n: int = 0) -> void:
	if target == "" or mod == "" or target == n.id:
		return
	var entry: Dictionary = {"type": "secret", "target": target, "mod": mod, "day": day, "weight": clampf(weight, 0.05, 1.0), "src": "secret named in a case"}
	if case_n > 0:
		entry["case"] = case_n  # so withdrawing the case retires it (Codex on #262)
	n.claim_record["secret:" + target] = entry
	if n.shadow != null:
		n.shadow.claim_record["secret:" + target] = entry.duplicate(true)

## Every secret claim a filed case makes (its root premise and the premises inside it).
static func record_case_secrets(n, ded: Dictionary, day: int) -> void:
	var conclusions: Array = [ded.get("conclusion", {})]
	for claim in ded.get("workshop_case", {}).get("arguments", []):
		conclusions.append(claim.get("case", {}).get("conclusion", {}))
	for c in conclusions:
		if str(c.get("type", "")) == "secret_mod" or str(c.get("type", "")) == "marked":
			var mod_c: String = "marked" if str(c.get("type", "")) == "marked" else str(c.get("mod", ""))
			record_secret(n, str(c.get("a", c.get("target", ""))), mod_c, day, Tuning.Trust.CRED_WEIGHT_FORMAL, int(ded.get("n", 0)))

## Every living NPC everyone heard it from: nominations and public accusations.
static func record_public(g, type: String, target: String, weight: float = Tuning.Trust.CRED_WEIGHT_FORMAL, src: String = "") -> void:
	for n in g.w.living():
		record(n, type, target, g.w.day, weight, 0, true, {}, src)

## Dawn: move each NPC's credibility toward their track-record target.
static func dawn(g) -> void:
	for n in g.w.living():
		if n.claim_record.is_empty():
			continue
		var mind = n.shadow if n.is_evil() and n.shadow != null else n
		# The sweep's source tracker (sim/value_tally.gd): each claim's share of the record, read
		# from this same check. Log-only, and only while the sweep has it on.
		var parts = {} if ValueTally.on else null
		var agreement = _agreement(g, mind, parts)
		if agreement == null:
			continue
		var target: float = 0.5 + Tuning.Trust.CRED_SPAN * float(agreement) - Declaration.dawn_offset(g.w)
		var value: float = clampf(mind.credibility + (target - mind.credibility) * Tuning.Trust.CRED_STEP, Tuning.Trust.CRED_MIN, Tuning.Trust.CRED_MAX)
		var old_cred: float = mind.credibility
		g.w.dlog.trace_event("value_change", n.id, "player", {"quantity": "credibility",
			"from": old_cred, "to": value, "agreement": agreement, "claims": mind.claim_record.size()},
			"Track record: the player's claims against my own evidence")
		if absf(value - old_cred) >= 0.005:
			g.w.dlog.add("credibility", n.id, "player", {
				"from": snappedf(old_cred, 0.01),
				"to": snappedf(value, 0.01),
				"agreement": snappedf(float(agreement), 0.01),
				"claims": mind.claim_record.size(),
			}, "Track record: the player's claims against my own evidence")
		if parts != null:
			_note_dawn(g, parts, old_cred, value)
		mind.credibility = value
		n.credibility = value
	# A withdrawn case's claims were judged this once; now they leave the record.
	for n in g.w.npcs:
		for mind in [n, n.shadow]:
			if mind == null:
				continue
			for key in mind.claim_record.keys():
				if mind.claim_record[key].get("withdrawn", false):
					mind.claim_record.erase(key)

## Mean agreement in [-1, 1] between the player's recorded claims and the NPC's own view,
## or null when the view can't be prepared.
## The dawn move split by source, for the sweep's tracker: value - old is STEP x (0.5 + SPAN x
## agreement - offset - old) before the clamp, and agreement is a weighted sum over claims, so
## each claim kind's share is exact; the pull toward the middle, the declaration offset and the
## clamp make up the rest.
static func _note_dawn(g, parts: Dictionary, old: float, value: float) -> void:
	var den: float = float(parts.get("_den", 0.0))
	var acc := 0.0
	if den > 0.0:
		for k in parts:
			if k == "_den":
				continue
			var d: float = Tuning.Trust.CRED_STEP * Tuning.Trust.CRED_SPAN * float(parts[k]) / den
			ValueTally.note("credibility", "track record: " + str(k), d)
			acc += d
	var mid: float = Tuning.Trust.CRED_STEP * (0.5 - old)
	var off: float = -Tuning.Trust.CRED_STEP * Declaration.dawn_offset(g.w)
	ValueTally.note("credibility", "pull toward the middle", mid)
	ValueTally.note("credibility", "demon-type declaration offset", off)
	ValueTally.note("credibility", "clamp", (value - old) - acc - mid - off)


static func _part(parts, claim: Dictionary, fallback: String, term: float) -> void:
	if parts == null:
		return
	var k: String = str(claim.get("src", fallback))
	parts[k] = float(parts.get(k, 0.0)) + term


## `parts`, when given (the sweep's tracker), gathers each claim kind's term of the sum.
static func _agreement(g, n, parts = null):
	var st: Dictionary = n.workshop_state
	var outside: Dictionary = st.get("outside", n.suspicion).duplicate(true)
	var input = Bridge.capture(g, [], n.id, "private", n)
	input.listener.suspicion = outside.duplicate(true)
	input.listener.source_doubt = {}
	# The player's answers to this mind's questions are the player's word too: like their ledger
	# entries below, they're left out, so an answer can't corroborate itself (Codex on #1072).
	if input.listener.has("connections"):
		input.listener.connections.erase("words")
	var ledger = {}
	for eid in n.ledger:
		if not players_word(str(eid)):
			ledger[eid] = n.ledger[eid]
	var plan = Shared.prepare(input, {}, ledger, st.get("withdrawn", {}), st.get("attention_focus", []))
	if not plan.ready:
		return null
	var doubt_bundle: Dictionary = SourceDoubt.derive(plan, ledger)
	var eval_res: Dictionary = Shared.evaluate(plan, outside, doubt_bundle.pre_eval, doubt_bundle.full, doubt_bundle.get("honest", {}), doubt_bundle.get("dishonest", null))
	var effects: Dictionary = eval_res.get("effects", {})
	var people: Array = effects.keys().filter(func(id): return id != n.id)
	if people.is_empty():
		return null
	var mean := 0.0
	for id in people:
		mean += float(effects[id].posterior)
	mean /= people.size()
	if mean <= 0.0 or mean >= 1.0:
		return null  # an impossible or degenerate view says nothing about the player
	var all_ids: Array = plan.input.people.map(func(p): return p.id)
	var public_good: Array = eval_res.get("public_good", [])
	var demon_victims: Array = PublicEvidence.demon_victims(plan.input.public_events, all_ids)
	var cursed_origins: Array = []
	for ev in plan.input.get("public_events", []):
		if ev.get("kind", "") == "curse":
			for subj in ev.get("subjects", []):
				if subj not in cursed_origins:
					cursed_origins.append(subj)
	var total := 0.0
	var weight_sum := 0.0
	for target in n.claim_record:
		if n.claim_record[target].get("sigil", false) and str(n.claim_record[target].type) == "good":
			# A scorched sigil: proven right, in full (record_sigil).
			var sigil_w: float = clampf(float(n.claim_record[target].get("weight", Tuning.Trust.CRED_WEIGHT_FORMAL)), 0.05, 1.0)
			total += sigil_w
			weight_sum += sigil_w
			_part(parts, n.claim_record[target], "scorched sigil", sigil_w)
			continue
		if not effects.has(target):
			continue
		var eff: Dictionary = effects[target]
		var p: float = float(eff.posterior)
		var p0: float = float(eff.get("prior", mean))
		var publicly_proven: bool = target in public_good or target in demon_victims or target in cursed_origins
		# Pending / Uninformed Gate: if this listener holds no public proof on `target`
		# and their strictly independent evidence has not moved `target` away from prior,
		# abstain rather than penalizing early detective work or self-validating player cases.
		if not publicly_proven and absf(p - p0) < Tuning.Trust.CRED_CORROBORATION_MIN:
			continue
		var a: float = (p - mean) / (1.0 - mean) if p >= mean else (p - mean) / maxf(mean, 1e-9)
		var signed_a: float = a if n.claim_record[target].type == "evil" else -a
		var claim_w: float = clampf(float(n.claim_record[target].get("weight", Tuning.Trust.CRED_WEIGHT_FORMAL)), 0.05, 1.0)
		# The listener's disagreement then scales the verdict, not the claim's share of the
		# record, so a claim it shared still counts toward the average (Muse #6).
		var term: float = claim_w * disagreement_factor(n.claim_record[target]) * signed_a
		total += term
		weight_sum += claim_w
		_part(parts, n.claim_record[target], "claim (untagged)", term)
	# Secret claims (premises step 2): how far the NPC's own evidence moved the chance that
	# the person holds the named secret. Abstain while it hasn't moved.
	for key in n.claim_record:
		var claim: Dictionary = n.claim_record[key]
		if str(claim.get("type", "")) != "secret" or not str(key).begins_with("secret:"):
			continue
		# The same attended, doubt-adjusted evidence as the alignment check above (Codex
		# review of PR #93), not the raw prepared plan.
		var ev: Dictionary = Shared.evaluate_question(plan, outside, doubt_bundle.pre_eval, doubt_bundle.full,
			{"type": "secret_mod", "target": str(claim.target), "mod": str(claim.mod), "at": plan.prepared.case.conclusion.get("at", "")}, doubt_bundle.get("honest", {}), doubt_bundle.get("dishonest", null))
		if ev.is_empty() or ev.get("impossible", false) or absf(float(ev.posterior) - float(ev.prior)) < Tuning.Trust.CRED_CORROBORATION_MIN:
			continue
		var w_s: float = clampf(float(claim.get("weight", Tuning.Trust.CRED_WEIGHT_FORMAL)), 0.05, 1.0)
		var s_term: float = w_s * CaseEval.shift(float(ev.prior), float(ev.posterior))
		total += s_term
		weight_sum += w_s
		_part(parts, claim, "secret named in a case", s_term)
	if parts != null:
		parts["_den"] = weight_sum + Tuning.Trust.CRED_PRIOR_WEIGHT
	return total / (weight_sum + Tuning.Trust.CRED_PRIOR_WEIGHT) if weight_sum > 0.0 else null
