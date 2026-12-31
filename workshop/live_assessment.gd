## Restricted live comparison. Pure inputs/outputs; no simulation objects or effects.
##
## Split across a chain (`live_assessment_validity` <- `live_assessment_cards` <- this file):
## this file keeps prepare, evaluate, the per-argument cases, the canvas and conclusion issues
## and the listener; every function, const and static var still resolves through this file.
extends "res://workshop/live_assessment_cards.gd"

const Withdrawn = preload("res://workshop/withdrawn_claims.gd")

static func prepare(snapshot: Dictionary) -> Dictionary:
	var result = {"ready": false, "issues": [], "view": {}, "case": {}, "listener": {},
		"scope": "Conditional report comparison with legal original alignment/modifier worlds and public event timing. Accepting a report assumes a good, correctly claimed, healthy source. Live movement and traces use experimental activity priors; quiet nights supply bounded circumstantial support. Medium relays retain separate original and transmission credibility. Alignment-transition histories remain unsupported. Venue is recorded; proposed effects use the unscaled Workshop response."}
	if snapshot.get("format") != "demonologist-live-evidence-1":
		result.issues.append("Unknown live evidence format.")
		return result
	if snapshot.listener.is_empty():
		result.issues.append("Select a listener with an available good or cover mind.")
	if snapshot.people.size() not in [7, 10]:
		result.issues.append("Only seven- and ten-person live setups are profiled.")
	for issue in snapshot.issues:
		if issue.code in ["missing_card", "cyclic_argument", "argument_depth", "unknown_listener", "cover_unavailable", "invalid_venue"]:
			result.issues.append(issue.code + ": " + issue.detail)
	var history = History.chronology(snapshot.public_events, snapshot.people, snapshot.now)
	result.issues.append_array(history.issues)
	var needed: Array = snapshot.selected.duplicate()
	for id in snapshot.private_evidence:
		if id not in needed:
			needed.append(id)
	var cards: Array = []
	for e in snapshot.evidence:
		if e.id not in needed:
			continue
		if e.content.get("tavern_gossip", false) or e.content.get("workshop_usable", true) == false:
			result.issues.append("Tavern rumours are unattributed and cannot be used in the Case Workshop.")
			continue
		if e.kind in ["opinion", "accusation"]:
			result.issues.append("An %s is not evidence. Cite the supporting observations or readings." % e.kind)
			continue
		if e.kind == "info" and e.content.get("anonymous", false):
			var testimony = testimony_card(e, snapshot)
			if testimony.is_empty():
				result.issues.append("The unnamed reading needs an identified teller and a structured account.")
			else:
				cards.append(testimony)
			continue
		if e.kind == "claim" and e.content.get("role") in C.GOOD_ROLES and e.source in snapshot.people.map(func(p): return p.id) and e.subjects == [e.source]:
			cards.append({"id": e.id, "fact_id": e.fact_id, "kind": "claim", "source": e.source,
				"subject": e.source, "role": e.content.role, "data": {}, "observed_at": e.observed_at, "text": e.text})
			continue
		if e.kind == Withdrawn.KIND and not Withdrawn.card(e, snapshot.people.map(func(p): return p.id)).is_empty():
			cards.append(Withdrawn.card(e, snapshot.people.map(func(p): return p.id)))
			continue
		if e.id not in snapshot.selected and e.kind == "sighting":
			continue # Own sightings enter only through a separately learned owner.
		if e.kind in ["sighting", "conversation"] and e.content.get("anonymous", false):
			var told: Dictionary = anonymous_sighting_card(e, snapshot)
			if told.is_empty():
				result.issues.append("The unnamed sighting needs an identified teller and a known place and time.")
			else:
				cards.append(told)
			continue
		if e.id not in snapshot.selected and e.kind == "info" and e.content.get("role", "") not in ROLES:
			continue # Independent unsupported readings keep their native baseline owner.
		if e.kind == "info" and e.content.get("role") == "medium":
			if e.content.get("data", {}).get("item", {}).get("type") == "suspicion":
				if e.id in snapshot.selected:
					result.issues.append("A relayed opinion is not evidence. Cite the deceased person's supporting observations or readings.")
				continue
			var relay = medium_card(e, snapshot)
			if relay.is_empty():
				relay = testimony_card(e, snapshot)
				if relay.is_empty():
					result.issues.append("Medium account needs a structured non-opinion item and an identified teller.")
				else:
					cards.append(relay)
			else:
				cards.append(relay)
			continue
		var activity = activity_card(e, snapshot)
		if not activity.is_empty():
			cards.append(activity)
			continue
		if e.kind != "info" or e.content.get("role", "") not in ROLES:
			if e.kind in ["home", "work", "haunt", "trait", "bond", "conversation", "sighting", "alibi", "own_face", "totem", "trace", "vigil", "quiet", "death", "execution", "martyr", "knell", "secret", "silenced", "refusal", "hint", "nomination"]:
				result.issues.append("Incomplete or invalid %s card (%s)." % [e.kind, e.id])
			else:
				result.issues.append("The %s card%s isn't supported yet (%s)." % [e.kind, " (" + str(e.content.get("role")) + ")" if e.content.has("role") else "", e.id])
			continue
		var data: Dictionary = e.content.data
		var ids: Array = snapshot.people.map(func(p): return p.id)
		var role: String = e.content.role
		var valid = reading_valid(e, ids, snapshot.rules.modifier_options)
		if not valid:
			result.issues.append("Incomplete or invalid reading payload: " + e.id)
			continue
		cards.append({"id": e.id, "fact_id": e.fact_id, "kind": "report", "source": e.source, "role": role,
			"data": data.duplicate(true), "night": e.observed_at.day if e.observed_at.phase == "night" or role in ["martyr", "sexton"] else -1,
			"observed_at": e.observed_at, "reported_at": e.reported_at, "learned_at": e.learned_at,
			"acquired_day": e.learned_at.day if e.learned_at != null else e.observed_at.day,
			"provenance": e.provenance, "text": e.text})
		if WatchReports.own_face(role, data):
			cards[-1]["duty_only"] = true  # it says only that its watcher was there; the "own_face" card beside it says the rest
	# A direct copy and a Medium relay share original health but have separate
	# hearing routes. Keep health keys apart from receipt ids before route weighting.
	var relayed_origins: Array = cards.filter(func(c): return c.has("relay_source")).map(func(c): return c.logical_origin)
	for card in cards:
		if card.kind == "report" and card.get("role") == "warden":
			card["block"] = snapshot.people.filter(func(p): return p.id == card.data.target)[0].home
			if warden_guards_night0(snapshot):
				card["gift_from"] = 0
		if card.has("relay_source"):
			card.accuracy_origin = "health:" + card.logical_origin
		elif card.kind == "report" and card.id in relayed_origins:
			card["logical_origin"] = card.id
			card["accuracy_origin"] = "health:" + card.id
			card["route_origin"] = card.id
	Withdrawn.apply(cards, snapshot.public_events)  # before anything reads the claims
	# A townsperson's own judgement only: the Demonologist decides for themselves what a second story means.
	if snapshot.rules.get("good_lies", false) and str(snapshot.get("listener", {}).get("id", "")) != "":
		Withdrawn.confide(cards, snapshot.get("public_claim_events", []))
	_mark_excuses(cards, int(snapshot.now.day), told_ticks(snapshot.evidence))
	if not cards.any(func(c): return c.id in snapshot.selected):
		result.issues.append("No supported reading is presented.")
	# Supported questions concern original alignment. Advancing the day must not
	# silently create a fresh theory and discard yesterday's commitment.
	var epoch: String = "Original alignment"
	if not history.value.is_empty():
		epoch = "Current alignment"
	var view = {"seed": 0, "day": snapshot.now.day, "people": snapshot.people.duplicate(true), "cards": cards,
		"evil_count": snapshot.rules.initial_evil_count, "alignment_epoch": epoch, "history": [],
		"world_options": {"modifiers": snapshot.rules.modifier_options.duplicate()}, "scope": result.scope,
		"script_town": snapshot.rules.get("town", []).duplicate(),
		"script_minions": snapshot.rules.get("minions", []).duplicate(),
		# The chance a Confessor is dealt (WorkshopBridge.confessor_share): its summons is a
		# reason for the good to be out at night (LiveActivity, the Confessor rework).
		"confessor_share": float(snapshot.rules.get("confessor_share", 0.0)),
		# The chance a Veteran is dealt: another reason for a quiet night (LiveActivity.quiet_rivals).
		"veteran_share": float(snapshot.rules.get("veteran_share", 0.0)),
		"script_demons": snapshot.rules.get("demons", ["demon"]).duplicate(),
		"declared_demon_type": str(snapshot.rules.get("declared_demon", "")),
		"timeline": History.from_events(snapshot.public_events),
		"watched": snapshot.get("watched", []).duplicate(true),
		# The haunts a regular knows (WorkshopBridge.known_haunts); the Demonologist's view has none.
		"regular_haunts": snapshot.get("regular_haunts", {}).duplicate(true),
		# The nights the listener knows it spent at home (WorkshopBridge.own_home), for the
		# movement model only (LiveActivity.own_home_cards); the Demonologist's view has none.
		"own_home": snapshot.get("own_home", {}).duplicate(true),
		# What a good listener knows of its own burden (WorkshopBridge.own_burden): its worlds
		# drop the burdens it knows it doesn't hold (CaseEval._own_burden_dead).
		"own_burden": snapshot.get("own_burden", {}).duplicate(true)}
	if not history.value.is_empty():
		view["chronology"] = history.value
	if snapshot.rules.get("demon_lives", false):
		view.world_options["demon_lives"] = true
		if not view.timeline.death_ticks.is_empty():
			view.world_options["identities"] = true  # the towns must say who the Demon is
	# Ill-Omened (burdens prototype): a claimed Ill-Omened hanged after restating it at the
	# nomination may have poisoned every good person from that night until the next night
	# starts. Each reading observed inside such a window carries the claimants whose hanging it
	# could have fallen under; the judge reads it as unhealthy in worlds where one of them truly
	# held the burden (Solver.valid_table, RoleConstraints).
	var omens: Array = snapshot.public_events.filter(func(e): return e.kind == "omen_hanged" and e.subjects.size() == 1)
	if not omens.is_empty():
		view["omen_windows"] = omens.map(func(e): return {"claimant": e.subjects[0], "from": int(e.at.day) * 4 + 3, "until": (int(e.at.day) + 1) * 4 + 3})
		for card in cards:
			if card.kind != "report" or card.get("quoted", false):
				continue
			var t: int = Chronology.tick(History.learned_at(card))
			var under: Array = view.omen_windows.filter(func(o): return t >= o.from and t < o.until).map(func(o): return o.claimant)
			if not under.is_empty():
				card["omen_claimants"] = under
	for card in cards:
		if card.kind == "attack":
			view.timeline.events.append({"kind": "demon_attack", "subjects": [card.data.target], "at": {"day": card.night, "phase": "night"}, "by": ""})
	# A warded soul's "the Demon came for me" places the Demon at its home that night, as a
	# scorched sigil does (Michael, Nov 29).
	view.timeline.events.append_array(preload("res://workshop/public_evidence.gd").ward_attacks(snapshot.public_events))
	# Public role claims (Michael, Dec 7): carried beside the timeline, and read into it only for
	# a case put to a juror (a presented snapshot here, or Jury.evaluate's PublicEvidence.presented).
	view["public_claim_events"] = Withdrawn.public_events(snapshot.get("public_claim_events", []).duplicate(true), cards)
	# Who could still be the Confessor, for its summons (Michael, Dec 21). The listener knows its own gift.
	var gifts: Dictionary = LiveActivity.claimed_gifts(view)
	var own_gift: String = str(snapshot.get("listener", {}).get("own_gift", ""))
	if own_gift != "":
		gifts[str(snapshot.listener.id)] = [own_gift]
	LiveActivity.mark_confessor_open(view, gifts)
	LiveActivity.mark_guards(view, cards, gifts)
	LiveActivity.mark_faces_end(view, str(snapshot.get("listener", {}).get("id", "")))
	LiveActivity.mark_unworn_faces(view)
	if bool(snapshot.get("presented", false)) and not view.public_claim_events.is_empty():
		view.timeline.events.append_array(view.public_claim_events)
		view.world_options["roles"] = true  # the claims are role evidence, cited or not (Codex on #814)
	if cards.any(func(c): return c.has("relay_source") or c.kind in ["sighting", "alibi", "own_face", "coverage", "evening", "trace", "quiet", "event", "secret_claim", "attack"] or c.get("role") in ["nightwatch", "warden", "veteran", "lamplighter", "medium", "sexton", "martyr"]) \
			or (LiveActivity.day_demon_share(view) > 0.0 and LiveActivity.has_day_evidence(cards)):
		view["live_activity"] = true
		view.world_options["roles"] = true
		view.world_options["identities"] = true
	if cards.any(func(c): return c.has("relay_source") or c.kind in ["claim", "totem", "town_hall"] or c.get("role", "") in ["gainsayer", "clerk", "archivist", "seer", "gravedigger", "nightwatch", "chronicler", "augur", "magistrate", "surveyor", "coroner", "registrar", "psychologist"]):
		view.world_options["roles"] = true
	if snapshot.arguments.any(func(a): return a.conclusion.get("type") in ["notrole", "misled", "unreliable"]):
		view.world_options["roles"] = true
	if cards.any(func(c): return c.kind == "totem" or c.get("role", "") in IDENTITY_GIFTS) or snapshot.arguments.any(func(a): return a.conclusion.get("type") in ["demon", "notdemon"] or a.get("workshop_case", {}).get("arguments", []).any(func(q): return q.case.conclusion.type in ["demon", "notdemon"])):
		view.world_options["identities"] = true
		view.world_options["roles"] = true
	var root: Dictionary = snapshot.arguments.filter(func(a): return a.board_number == snapshot.root)[0] if snapshot.arguments.any(func(a): return a.board_number == snapshot.root) else {}
	if root.is_empty():
		result.issues.append("Select a filed deduction as the comparison's headline claim.")
	else:
		for argument in snapshot.arguments:
			if not argument.has("workshop_case"):
				continue
			var scope = snapshot.duplicate(false)
			scope.selected = _argument_roots(snapshot, argument.board_number)
			result.issues.append_array(canvas_issues(argument.workshop_case, scope))
			for dispute in argument.workshop_case.get("disputes", []):
				if not Solver.Graph.valid_dispute(view, dispute):
					result.issues.append("Invalid or unsupported disputes: cite a home alibi and a sighting of that person on the same night, or a Gainsayer's reading and what it rules out.")
			for id in argument.workshop_case.get("reading_challenges", {}):
				var challenge = argument.workshop_case.reading_challenges[id]
				if not preload("res://workshop/reading_challenges.gd").valid(view, id, challenge) or id not in argument.workshop_case.cards or not challenge.get("supports", []).all(func(s): return s in argument.workshop_case.cards):
					result.issues.append(INVALID_CHALLENGE)
		var value = _case(snapshot, root, epoch, [], result.issues)
		value["arguments"] = []
		for argument in snapshot.arguments:
			var scoped = _case(snapshot, argument, epoch, [], result.issues)
			var inputs: Array = []
			var direct: Array = argument.supports.filter(func(number): return snapshot.board_map.has(str(number))).map(func(number): return snapshot.board_map[str(number)])
			if not direct.is_empty():
				inputs.append({"id": "direct:%d" % argument.board_number, "cards": direct})
			for child in snapshot.arguments.filter(func(a): return a.board_number in argument.supports):
				inputs.append({"id": "argument:%d" % child.board_number, "cards": _case(snapshot, child, epoch, [], result.issues).cards})
			value.arguments.append({"id": "argument:%d" % argument.board_number, "label": "Filed claim #%d" % argument.board_number,
				"case": scoped, "inputs": inputs, "parents": snapshot.arguments.filter(func(a): return argument.board_number in a.supports).map(func(a): return "argument:%d" % a.board_number)})
		for argument in snapshot.arguments:
			if argument.has("workshop_case") and argument.board_number != root.board_number:
				_append_canvas_arguments(value.arguments, argument)
		result.case = value
		if root.has("workshop_case"):
			result.case = root.workshop_case.duplicate(true)
			result.case.id = "live:" + snapshot.case_id
			result.view = view
			view.alignment_epoch = epoch
		var merged_ta: Array = []
		var seen_ta: Dictionary = {}
		for arg_item in [root] + snapshot.arguments:
			for ta_entry in arg_item.get("workshop_case", {}).get("trace_assessments", []):
				var ta_dig: String = str(ta_entry.get("digest", "")) if ta_entry is Dictionary else ""
				if ta_dig != "" and not seen_ta.has(ta_dig):
					seen_ta[ta_dig] = true
					merged_ta.append(ta_entry.duplicate(true))
		if not merged_ta.is_empty():
			view["trace_assessments"] = merged_ta
		for argument in snapshot.arguments:
			var conclusion = argument.conclusion
			if conclusion.get("type") not in CONCLUSIONS or _target(conclusion) not in snapshot.people.map(func(p): return p.id):
				result.issues.append("Unsupported claim: " + str(conclusion.get("type", "unknown")))
		for claim in [result.case] + result.case.get("arguments", []).map(func(a): return a.case):
			result.issues.append_array(conclusion_issues(view, claim))
			var c: Dictionary = claim.conclusion
			if c.type in ["lied", "truthful", "misled", "unreliable"]:
				var report = Solver.card_by_id(view, c.get("report", ""))
				if not report.is_empty():
					c["question_at"] = Solver.TimeModel.statement_time(report)
			if c.type == "inconsistent":
				# One challenge for the source's readings taken together (premises step 3).
				var group: Array = Solver.selected(view, claim).filter(func(card): return card.kind == "report" and card.source == c.target and Solver.tabled(card) and not card.has("relay_source") and not card.get("testimony_only", false) and not card.get("quoted", false)).map(func(card): return card.id)
				group.sort()
				c["reports"] = group
				if group.size() >= 2:
					var g_challenge = {"mode": INCONSISTENT_CAUSES.get(str(c.get("cause", "any")), "misled"), "supports": claim.cards.filter(func(root): return root not in group), "group": group}
					claim.reading_challenges[group[0]] = g_challenge
					result.case.reading_challenges[group[0]] = g_challenge
			if c.type in ["lied", "misled", "unreliable"] and c.get("report", "") in claim.cards:
				var id: String = c.report
				var challenge = {"mode": "lying" if c.type == "lied" else "misled", "supports": claim.cards.filter(func(root): return root != id)}
				claim.reading_challenges[id] = challenge
				result.case.reading_challenges[id] = challenge
		if not snapshot.listener.is_empty():
			result.listener = _listener(snapshot, cards)
			if not result.listener.knowledge.get("public_roles", {}).is_empty():
				view.world_options["roles"] = true
	result.view = view
	result.ready = result.issues.is_empty()
	return result

## Explicit capability gate: no graph feature may silently disappear in the live
## evaluator.
static func canvas_issues(value: Dictionary, snapshot: Dictionary) -> Array:
	var issues: Array = []
	if value.cards != snapshot.selected and not (value.cards.size() == snapshot.selected.size() and value.cards.all(func(id): return id in snapshot.selected)):
		issues.append("Canvas roots differ from the original evidence receipts.")
	for field in ["faults", "temporal_positions", "derived", "challenges"]:
		if not value.get(field, {}).is_empty():
			issues.append("Not yet handled by the live evaluator: " + field + ".")
	for key in value.get("reasons", {}):
		if not value.reasons[key] is String or value.reasons[key] not in ["unexplained", "gift", "evil", "secret"]:
			issues.append("Unsupported reasons: " + str(value.reasons[key]))
	for key in value.get("citations", {}):
		if not value.citations[key] is String:
			issues.append("Invalid activity citations: choose a supported claim.")
			continue
		var cited: Array = snapshot.evidence.filter(func(e): return e.id == value.citations[key] and e.kind in ["claim", "secret"])
		var valid: bool = not cited.is_empty() and value.citations[key] in value.cards
		if valid and cited[0].kind == "secret":
			var context = activity_card(cited[0], snapshot)
			var parts: PackedStringArray = str(key).split(":")
			# Only an Unrequited claim explains a night outing (the private errand retired).
			valid = not context.is_empty() and str(context.get("data", {}).get("secret_kind", "")) == "unrequited" and parts.size() == 2 and parts[0] == context.subject and parts[1].is_valid_int() and int(parts[1]) >= context.applies.from and int(parts[1]) <= context.applies.through
		elif valid:
			valid = C.ROLES.get(cited[0].content.get("role", ""), {}).get("night_walk", false) and str(key).begins_with(cited[0].source + ":")
		if not valid:
			issues.append("Activity citations need an included walking-role or applicable secret claim for that person.")
	var claims: Array = [value] + value.get("arguments", []).map(func(a): return a.case)
	if claims.size() > 7:
		issues.append("Canvas exceeds the initial six-claim budget.")
	var fields: Array = Solver.empty_case().keys() + ["arguments", "argument_root", "circumstantial", "trace_assessments", "revises"]
	for claim in claims:
		for field in claim:
			if field not in fields:
				issues.append("Unrecognized canvas feature needs a live adapter: " + str(field) + ".")
		for ta in claim.get("trace_assessments", []):
			if not ta is Dictionary or str(ta.get("digest", "")) == "" or not ta.get("scenes") is Array:
				issues.append("Invalid compiled trace chain assessment.")
		for hub in claim.get("circumstantial", []):
			if not hub is Dictionary or not hub.get("cards") is Array or hub.cards.is_empty():
				issues.append("Link at least one supporting card into the Circumstantial Evidence hub, or remove the empty hub.")
			elif str(hub.get("type", "")) not in ["evil", "demon", "suspicious"] or str(hub.get("target", "")) == "":
				issues.append("Circumstantial Evidence hubs support accusatory premises (evil, Demon, or suspicious).")
			elif not hub.cards.all(func(cid): return cid in value.cards):
				issues.append("Circumstantial Evidence hub references missing root cards.")
		var history = History.chronology(snapshot.public_events, snapshot.people, snapshot.now)
		var epochs: Array = history.value.get("epochs", {"Original alignment": 0}).keys()
		if claim.conclusion.get("type") not in CONCLUSIONS or claim.conclusion.get("target") not in snapshot.people.map(func(p): return p.id) or claim.conclusion.get("at") not in epochs:
			issues.append("Unsupported canvas claim or alignment time.")
		for line in claim.get("lines", []):
			if line.get("relation", "supports") not in ["supports", "quotes"] or line.has("test_factor"):
				issues.append("This reasoning-line relationship/factor has no live adapter.")
	for receipt in snapshot.evidence:
		if receipt.id in snapshot.selected and receipt.kind == "info" and receipt.content.get("role") in ROLES:
			if not Domain.gift_time({"role": receipt.content.role, "observed_at": receipt.observed_at, "gift_from": 0 if receipt.content.role == "warden" and warden_guards_night0(snapshot) else -1}):
				issues.append("Reading time is outside the live adapter's supported gift interval: " + receipt.content.role + ".")
	return issues

static func evaluate(snapshot: Dictionary) -> Dictionary:
	var started = Time.get_ticks_msec()
	var prepared = prepare(snapshot)
	var result = {"ready": prepared.ready, "issues": prepared.issues, "scope": prepared.scope,
		"format": "demonologist-live-comparison-1", "listener": snapshot.get("listener", {}).get("id", ""),
		"proposal": {}, "elapsed_ms": 0}
	if result.ready:
		result.proposal = Jury.evaluate(prepared.view, prepared.case, prepared.listener, {"venue": snapshot.venue})
		result["world_count"] = Domain.worlds(prepared.view).size()
	result.elapsed_ms = Time.get_ticks_msec() - started
	return result

## Original board receipts, independently of a stored canvas's claimed root list.
static func _argument_roots(snapshot: Dictionary, number: int, path: Array = []) -> Array:
	if number in path:
		return []
	if snapshot.board_map.has(str(number)):
		return [snapshot.board_map[str(number)]]
	var found: Array = snapshot.arguments.filter(func(a): return a.board_number == number)
	var result: Array = []
	if not found.is_empty():
		for support in found[0].supports:
			for id in _argument_roots(snapshot, support, path + [number]):
				if id not in result:
					result.append(id)
	return result

static func _canvas_argument_id(argument: Dictionary, id: String) -> String:
	return "argument:%d" % argument.board_number if id == argument.workshop_case.get("argument_root", "") else "canvas:%d:%s" % [argument.board_number, id]

static func _has_canvas(snapshot: Dictionary, number: int, path: Array = []) -> bool:
	if number in path:
		return false
	var found: Array = snapshot.arguments.filter(func(a): return a.board_number == number)
	return not found.is_empty() and (found[0].has("workshop_case") or found[0].supports.any(func(child): return _has_canvas(snapshot, child, path + [number])))

static func _append_canvas_arguments(into: Array, argument: Dictionary) -> void:
	for inner in argument.workshop_case.get("arguments", []):
		if inner.id == argument.workshop_case.get("argument_root", ""):
			continue # The enclosing filed question already represents this premise.
		var claim: Dictionary = inner.duplicate(true)
		claim.id = _canvas_argument_id(argument, inner.id)
		claim.parents = inner.parents.map(func(id): return _canvas_argument_id(argument, id))
		if inner.has("without"):
			claim.without = {}
			for parent in inner.without:
				claim.without[_canvas_argument_id(argument, parent)] = inner.without[parent].duplicate()
		into.append(claim)

static func _case(snapshot: Dictionary, argument: Dictionary, epoch: String, path: Array, issues: Array = []) -> Dictionary:
	if argument.has("workshop_case"):
		return argument.workshop_case.duplicate(true)
	var result = Solver.empty_case()
	result.id = "live:" + snapshot.case_id
	result.conclusion = {"type": argument.conclusion.get("type", "unsupported"), "target": _target(argument.conclusion), "at": epoch}
	for field in ["role", "mod", "night", "holds"]:
		if argument.conclusion.has(field):
			result.conclusion[field] = argument.conclusion[field]
	if argument.conclusion.has("card"):
		result.conclusion["report"] = snapshot.board_map.get(str(argument.conclusion.card), "")
	if argument.board_number in path:
		return result
	var direct: Array = []
	for number in argument.supports:
		if snapshot.board_map.has(str(number)):
			var id: String = snapshot.board_map[str(number)]
			if snapshot.evidence.any(func(e): return e.id == id):
				if id not in result.cards:
					result.cards.append(id)
				direct.append(id)
		else:
			var child: Array = snapshot.arguments.filter(func(a): return a.board_number == number)
			if child.is_empty():
				continue
			var sub = _case(snapshot, child[0], epoch, path + [argument.board_number], issues)
			result.cards.append_array(sub.cards.filter(func(id): return id not in result.cards))
			result.lines.append({"id": "argument:%d" % number, "label": "Supporting claim", "relation": "supports",
				"conclusion": sub.conclusion, "cards": sub.cards, "answers": sub.answers.duplicate(true), "positions": sub.positions.duplicate(true),
				"reasons": sub.reasons.duplicate(true), "citations": sub.citations.duplicate(true), "faults": sub.faults.duplicate(true)})
			if not _has_canvas(snapshot, number):
				continue # Preserve the existing shape of native-only argument trees.
			for line in sub.lines:
				var nested: Dictionary = line.duplicate(true)
				nested.id = "argument:%d/%s" % [number, line.id]
				result.lines.append(nested)
			for dispute in sub.disputes:
				if dispute not in result.disputes:
					result.disputes.append(dispute.duplicate(true))
			for id in sub.reading_challenges:
				if result.reading_challenges.has(id) and result.reading_challenges[id] != sub.reading_challenges[id]:
					issues.append("Supporting cases give incompatible challenges to " + id + ".")
				result.reading_challenges[id] = sub.reading_challenges[id].duplicate(true)
	if not direct.is_empty():
		# A quoted child may contain the same report as a direct endorsed path.
		# Preserve both routes so quoting cannot erase that independent endorsement.
		result.lines.append({"id": "direct:%d" % argument.board_number, "label": "Direct reports", "relation": "supports",
			"cards": direct, "answers": {}, "positions": {}, "reasons": {}})
	if result.conclusion.type in ["lied", "truthful", "misled", "unreliable"]:
		var reports: Array = snapshot.evidence.filter(func(e): return e.id in result.cards and e.kind == "info" and e.source == result.conclusion.target and (not result.conclusion.has("night") or e.observed_at.day == result.conclusion.night))
		if result.conclusion.get("report", "") == "" and reports.size() == 1:
			result.conclusion["report"] = reports[0].id
		var id: String = result.conclusion.get("report", "")
		if result.conclusion.type != "truthful" and id != "":
			result.reading_challenges[id] = {"mode": "lying" if result.conclusion.type == "lied" else "misled", "supports": result.cards.filter(func(root): return root != id)}
	return result

## A hanged person's Demon premises (Michael, Nov 19): the Workshop offers "was the Demon
## when hanged" only where a Scion is on the script, and never "is not the Demon". A saved
## case that already uses one is refused here, as any unsupported premise is.
const INVALID_CHALLENGE = "Invalid reading challenge or missing grounds."
const HANGED_NOT_DEMON_ISSUE = "Once the town has hanged someone, a case can't clear them of being the Demon."
const HANGED_NO_SCION_ISSUE = "With no Scion in this town, hanging the Demon would already have saved it."

static func conclusion_issues(view: Dictionary, value: Dictionary) -> Array:
	var c: Dictionary = value.conclusion
	if c.type in ["demon", "notdemon"] and not Solver.hanged_context(view, str(c.get("target", ""))).is_empty():
		if c.type == "notdemon":
			return [HANGED_NOT_DEMON_ISSUE]
		var minions: Array = view.get("script_minions", [])
		if not minions.is_empty() and "scion" not in minions:
			return [HANGED_NO_SCION_ISSUE]
	# "X holds a Burden" (Michael, Dec 23) argues any burden the script could deal.
	if c.type == "secret_mod" and bool(c.get("holds", false)):
		if str(c.get("mod", "")) not in view.get("world_options", {}).get("modifiers", []):
			return ["This town's script has no such burden."]
	elif c.type == "secret_mod" and c.get("mod", "") not in HIDDEN_BURDENS:
		return ["Only a hidden secret can be argued this way; a known one is argued through its claim."]
	# "X was turned by the curse" needs a public curse, and X among the souls it could turn.
	if c.type == "turned":
		var curse: Dictionary = view.get("chronology", {}).get("curse", {})
		if curse.is_empty():
			return ["No curse has fallen on the town, so no one has been turned."]
		if str(c.get("target", "")) not in curse.get("yes_voters", []) or str(c.get("target", "")) == str(curse.get("executed", "")):
			return ["Only those who voted to hang the Revenant, and lived, could have been turned."]
	if c.type == "notrole" and not Solver.selected(view, value).any(func(card): return card.kind in ["claim", "report"] and not card.get("testimony_only", false) and card.source == c.target and card.get("role", "") == c.get("role", "") and c.get("role", "") in C.GOOD_ROLES):
		return ["A role-declaration question needs that person's included claim or reading of the named good gift."]
	if c.type == "inconsistent":
		var own: Array = Solver.selected(view, value).filter(func(card): return card.kind == "report" and card.source == c.target and Solver.tabled(card) and not card.has("relay_source") and not card.get("testimony_only", false))
		if own.size() < 2:
			return ["Link at least two of that person's own readings to say they don't fit together."]
		if str(c.get("cause", "any")) not in INCONSISTENT_CAUSES:
			return ["Choose why their readings don't fit together."]
	if c.type in ["lied", "truthful", "misled", "unreliable"]:
		var card = Solver.card_by_id(view, c.get("report", ""))
		if card.get("kind") != "report" or card.source != c.target or card.id not in value.cards or card.has("relay_source") or card.get("testimony_only", false):
			return ["A reading question needs one identified original report by its target; select the report being questioned."]
	return []

static func _listener(snapshot: Dictionary, cards: Array) -> Dictionary:
	var src: Dictionary = snapshot.listener
	var reliability = {}
	var good: Array = [src.id]
	var public_roles = {}
	var timed_good: Array = []
	var cursed: bool = snapshot.public_events.any(func(e): return e.kind == "curse")
	for receipt in preload("res://workshop/public_evidence.gd").martyr_receipts(snapshot.public_events, snapshot.people.map(func(p): return p.id)):
		public_roles[receipt.content.martyr] = "martyr"
		for person in receipt.subjects:
			if cursed:
				timed_good.append({"person": person, "at": receipt.observed_at})
			elif person not in good:
				good.append(person)
	var s_doubt: Dictionary = src.get("source_doubt", src.get("discounted", {}))
	for card in cards:
		reliability[card.id] = 1.0 - maxf(float(s_doubt.get("%s:%d" % [card.source, card.observed_at.day], 0.0)), float(s_doubt.get(card.source + ":*", 0.0))) if card.kind == "report" else 1.0
		if card.has("route_origin"):
			reliability[card.accuracy_origin] = reliability[card.id]
			reliability[card.id] = 1.0
		if card.has("relay_source"):
			reliability[card.accuracy_origin] = reliability[card.id]
			reliability[card.id] = 1.0 - maxf(float(s_doubt.get("%s:%d" % [card.relay_source, card.relay_observed_at.day], 0.0)), float(s_doubt.get(card.relay_source + ":*", 0.0)))
		if card.id in src.get("disowned_reports", []):
			reliability[card.id] = 0.0
		elif card.get("testimony_only", false):
			# A relay told at the meeting counts at RELAY_WEIGHT; one passed on in private keeps
			# its hearsay weight in the ledger and counts in full here (Michael, Nov 28: hearsay
			# weight unchanged). Either way it's someone else's reading, so doubt about the
			# relayer's own gift doesn't touch it (Codex on #599).
			# (A teller discredited outright discredits its accounts: SharedLedger._doubt_adjusted,
			# once, on top of the route cap.)
			reliability[card.id] = 1.0 if card.get("private_relay", false) else C.RELAY_WEIGHT
	var result = {"id": src.id, "name": src.name, "trust": src.trust, "confidence": src.confidence,
		"insight": src.insight, "reasoning_mode": src.get("reasoning_mode", "full"),
		"confidence_mode": src.get("confidence_mode", "scale"), "theories": src.get("theories", {}).duplicate(true),
		"npc_trust": src.npc_trust.duplicate(true), "suspicion": src.suspicion.duplicate(true),
		"lean": src.get("lean", {}).duplicate(true),
		"committed_requested": src.get("committed_requested", {}).duplicate(true),
		"per_card_source_trust": bool(src.get("per_card_source_trust", false)),
		"reading_reliability": reliability, "knowledge": {"self": src.id, "good": good, "own_role": src.own_gift, "public_roles": public_roles,
			"own_reports": cards.filter(func(c): return c.id in snapshot.private_evidence).map(func(c): return c.id),
			"attention_reports": cards.filter(func(c): return c.id in snapshot.private_evidence and (c.source == src.id or c.get("relay_source") == src.id)).map(func(c): return c.id), "own_outings": src.get("own_outings", {}).duplicate(true)},
		"ledger": {}, "case_memory": {}, "recency": src.get("recency", {}).duplicate(true)}
	# The refusals to share a reading this listener saw (Connections.withheld).
	if src.has("withheld"):
		result["withheld"] = src.withheld.duplicate(true)
	# The Demon's kill nights with each soul's worth to it (Connections.spared).
	if src.has("spared"):
		result["spared"] = src.spared.duplicate(true)
	# How they weigh each kind of clue (Connections.styled_share).
	if src.has("reasoning_style"):
		result["reasoning_style"] = src.reasoning_style.duplicate(true)
	# The connections model's memory for this listener (workshop/connections.gd); only there
	# for a real listener's capture (the Test juror and ghost listeners have none).
	if src.has("connections"):
		result["connections"] = src.connections.duplicate(true)
	if public_roles.is_empty():
		result.knowledge.erase("public_roles")
	if cursed:
		result.knowledge["good_epoch"] = "Current alignment"
		result.knowledge["timed_good"] = timed_good
	return result

static func _target(conclusion: Dictionary) -> String:
	return conclusion.get("a", "") if conclusion.get("a", "") != "" else str(conclusion.get("group", [""])[0]) if not conclusion.get("group", []).is_empty() else ""
