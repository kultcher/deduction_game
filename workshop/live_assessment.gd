## Restricted live comparison. Pure inputs/outputs; no simulation objects or effects.
extends RefCounted
const Chronology = preload("res://workshop/chronology.gd")
const Tuning = preload("res://sim/tuning.gd")
## The burdens a confession can name (docs/design/burdens.md): those a script deals, plus the
## first slate's other known burdens, so a claimed Unrequited night visit can explain an outing
## once it is dealt. The Lovers, Sleepwalker 1.0 and the flavour secrets retired.
const CLAIMABLE_BURDENS = ["delusional", "marked", "unrequited", "ill_omened"]
## The burdens "holds a secret" can argue: only a hidden one, which its holder doesn't know of
## (ScriptDef.HIDDEN_SECRETS). A known burden (Marked) is argued through its claim.
const HIDDEN_BURDENS = ["delusional"]
const Solver = preload("res://workshop/solver.gd")
const Jury = preload("res://workshop/jury.gd")
const Domain = preload("res://workshop/world_domain.gd")
const C = preload("res://sim/content.gd")
const ROLES = ["surveyor", "rumormonger", "dowser", "clerk", "archivist", "seer", "nightwatch", "warden", "gravedigger", "veteran", "lamplighter", "medium", "martyr", "sexton", "psychologist", "chronicler", "augur", "magistrate", "executor", "registrar", "monitor", "confessor"]
const Evidence = preload("res://workshop/live_evidence.gd")
const History = preload("res://workshop/live_history.gd")
const LiveActivity = preload("res://workshop/live_activity.gd")
const CONCLUSIONS = ["evil", "good", "marked", "suspicious", "demon", "notdemon", "secret_mod", "notrole", "lied", "truthful", "misled", "unreliable", "inconsistent", "turned"]
## Premises step 3: "these readings from X don't fit together", with a named cause.
const INCONSISTENT_CAUSES = {"any": "misled", "lying": "lying", "impaired": "impaired", "delusional": "delusional"}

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
			if e.kind in ["home", "work", "haunt", "trait", "bond", "conversation", "sighting", "alibi", "totem", "trace", "vigil", "quiet", "death", "execution", "martyr", "knell", "secret", "silenced", "refusal", "hint", "nomination"]:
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
	_mark_excuses(cards, int(snapshot.now.day))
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
			var t: int = Chronology.tick(card.observed_at)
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
	view["public_claim_events"] = snapshot.get("public_claim_events", []).duplicate(true)
	if bool(snapshot.get("presented", false)) and not view.public_claim_events.is_empty():
		view.timeline.events.append_array(view.public_claim_events)
		view.world_options["roles"] = true  # the claims are role evidence, cited or not (Codex on #814)
	if cards.any(func(c): return c.has("relay_source") or c.kind in ["sighting", "alibi", "coverage", "evening", "trace", "quiet", "event", "secret_claim", "attack"] or c.get("role") in ["nightwatch", "warden", "veteran", "lamplighter", "medium", "sexton", "martyr"]) \
			or (LiveActivity.day_demon_share(view) > 0.0 and LiveActivity.has_day_evidence(cards)):
		view["live_activity"] = true
		view.world_options["roles"] = true
		view.world_options["identities"] = true
	if cards.any(func(c): return c.has("relay_source") or c.kind in ["claim", "totem", "town_hall"] or c.get("role", "") in ["clerk", "archivist", "seer", "gravedigger", "nightwatch", "chronicler", "augur", "magistrate", "surveyor", "executor", "registrar", "psychologist"]):
		view.world_options["roles"] = true
	if snapshot.arguments.any(func(a): return a.conclusion.get("type") in ["notrole", "misled", "unreliable"]):
		view.world_options["roles"] = true
	if cards.any(func(c): return c.kind == "totem" or c.get("role", "") in ["archivist", "seer", "gravedigger", "chronicler", "augur", "executor", "registrar"]) or snapshot.arguments.any(func(a): return a.conclusion.get("type") in ["demon", "notdemon"] or a.get("workshop_case", {}).get("arguments", []).any(func(q): return q.case.conclusion.type in ["demon", "notdemon"])):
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
					result.issues.append("Invalid or unsupported disputes: cite a home alibi and a sighting of that person on the same night.")
			for id in argument.workshop_case.get("reading_challenges", {}):
				var challenge = argument.workshop_case.reading_challenges[id]
				if not preload("res://workshop/reading_challenges.gd").valid(view, id, challenge) or id not in argument.workshop_case.cards or not challenge.get("supports", []).all(func(s): return s in argument.workshop_case.cards):
					result.issues.append("Invalid reading challenge or missing grounds.")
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

## Beadle's caught-out excuses (Michael, Nov 19, Quill's form): an excuse fact (`excuse`,
## `excuses_night`, its owner as source) for a night its owner had said "I was home". While it
## stands, that night's own "home" alibi carries `out_rate` EXCUSED_OWN_ALIBI_OUT (the judge
## reads a good person's caught "home" more softly); once contradicted, `excuse_contradicted`
## (SourceDoubt counts a second caught lie at CONTRADICTED_EXCUSE_WEIGHT of the first).
## "admit" and "not_wicked" name nothing checkable, so they always stand. A "duty" excuse
## (a claimed walking gift's account) is contradicted once the night is past and the view
## holds no report of that gift from its owner for that night, only the claimed duty.
static func _mark_excuses(cards: Array, today: int) -> void:
	var standing: Dictionary = {}
	for c in cards:
		if not c.has("excuse"):
			continue
		var owner: String = str(c.get("source", ""))
		var nd: int = int(c.get("excuses_night", -1))
		if owner == "" or nd < 0:
			continue
		var key: String = "%s:%d" % [owner, nd]
		var holds: bool = true
		if str(c.excuse) == "duty":
			var role: String = str(c.get("duty_role", c.get("role", "")))
			var reported: bool = cards.any(func(r): return str(r.get("kind", "")) == "report" and str(r.get("source", "")) == owner \
				and str(r.get("role", "")) == role and int(r.get("night", -1)) == nd and not r.get("duty_only", false))
			holds = reported or today <= nd
		standing[key] = bool(standing.get(key, false)) or holds
	if standing.is_empty():
		return
	for c in cards:
		if str(c.get("kind", "")) != "alibi" or c.get("quoted", false) or c.has("excuse"):
			continue
		var who: String = str(c.get("source", ""))
		var key: String = "%s:%d" % [who, int(c.get("night", -1))]
		if who == "" or who not in c.get("subjects", [c.get("subject", "")]) or not standing.has(key):
			continue
		if standing[key]:
			c["out_rate"] = Tuning.Workshop.EXCUSED_OWN_ALIBI_OUT
		else:
			c["excuse_contradicted"] = true

## Live activity receipts keep their exact original identity. Old trace cards without
## a structured scene cannot be reconstructed from prose or hidden scene records.
## A sighting or a daytime meeting passed on with its witness hidden (Michael, Nov 28): the teller's account,
## as for an unnamed reading (testimony_card). It's the sighting it reports, told by the teller,
## weighed at relay weight (testimony_only), and never says the teller was there.
static func anonymous_sighting_card(e: Dictionary, snapshot: Dictionary) -> Dictionary:
	var teller: String = str(e.content.get("teller", ""))
	if teller not in snapshot.people.map(func(p): return p.id):
		return {}
	var told: Dictionary = e.duplicate(true)
	told.source = teller
	var card: Dictionary = activity_card(told, snapshot)
	if card.is_empty():
		return {}
	card["testimony_only"] = true
	card["anonymous"] = true
	# Told at the meeting, it's heard at relay weight: the movement model reads hearing_weight
	# (live_activity_pack; Codex on #602), not the readings' reliability map. Passed on in
	# private, the ledger's private hearsay weight stands, with no second discount.
	if str(e.content.get("hearing", "")) == "private":
		card["private_relay"] = true
	else:
		card["hearing_weight"] = C.RELAY_WEIGHT
	return card

## Whether a Warden stands guard from night 0 on this case's script: with a Demon that visits by
## night and kills the night after (the experimental Breathstealer), as the sim's
## Warden.first_guard_night has it. Otherwise from night 1, as on every ordinary script.
static func warden_guards_night0(snapshot: Dictionary) -> bool:
	return snapshot.get("rules", {}).get("demons", []).any(func(d): return C.is_delayed_demon(str(d)))

static func activity_card(e: Dictionary, snapshot: Dictionary) -> Dictionary:
	var ids: Array = snapshot.people.map(func(p): return p.id)
	var block: String = e.content.get("block", "")
	var night: int = e.observed_at.day
	var card = {"id": e.id, "fact_id": e.fact_id, "source": e.source, "text": e.text,
		"subject": e.subjects[0] if not e.subjects.is_empty() else "", "subjects": e.subjects.duplicate(),
		"night": night, "observed_at": e.observed_at, "block": block, "role": "", "data": {}}
	if e.kind == "watch_log" and e.source == "player" and night >= 1 and e.content.get("watches") is Array:
		# The Demonologist's day log: the watch roster for one day (game_day_night._record_day_log).
		var watches: Array = []
		for wt in e.content.watches:
			if not wt is Dictionary or int(wt.get("day", -1)) != night or str(wt.get("block", "")) not in C.BLOCKS or str(wt.get("phase", "")) not in ["morning", "afternoon", "evening"] or not wt.get("at") is Dictionary:
				return {}
			for l in wt.at:
				if l not in C.LOCATIONS or not wt.at[l] is Array or not wt.at[l].all(func(pid): return pid in ids):
					return {}
			watches.append(wt.duplicate(true))
		card["kind"] = "watch_log"
		card["night"] = -1  # daytime whereabouts, not a night outing
		card["data"] = {"day": night, "watches": watches}
		return card
	if e.kind == "hint" and e.source in ids and e.subjects == [e.source] and night >= 0 and e.observed_at.phase != "unknown" and e.content.get("package", "") in C.HINT_PACKAGES:
		var roles: Array = C.HINT_PACKAGES[e.content.package].roles
		var stated = e.content.get("roles", roles)
		if not stated is Array or stated.size() != roles.size() or not stated.all(func(role): return role in roles) or not roles.all(func(role): return role in stated):
			return {}
		card["kind"] = "gift_hint"
		card["night"] = -1 # A family hint does not identify a role or prove activity.
		card["data"] = {"package": e.content.package, "roles": roles.duplicate()}
		return card
	if e.kind == "refusal" and e.source in ids and e.subjects == [e.source] and night >= 0 and e.observed_at.phase != "unknown":
		if not e.content.get("fear", false) is bool or not e.content.get("withheld", false) is bool or (e.content.get("role", "") != "" and e.content.role not in C.ROLES):
			return {}
		card["kind"] = "refusal"
		card["data"] = {"fear": e.content.get("fear", false), "withheld": e.content.get("withheld", false), "role": e.content.get("role", "")}
		# A refusal to say where one was on a night (observed at that night) is an answer about
		# it in the movement model (REFUSAL_ANSWER_WEIGHT, Michael, Nov 30): it keeps its night
		# and its weight. Refusing whereabouts is still not an admission of an outing (it shows
		# nothing for a night at home), and a gift refusal keeps no night.
		if e.observed_at.phase == "night" and not bool(card.data.withheld):
			card["subject"] = e.source
			card["subjects"] = [e.source]
			card["answer_weight"] = Tuning.Workshop.REFUSAL_ANSWER_WEIGHT * (Tuning.Workshop.CIRCUMSTANTIAL_REFUSAL_FEAR_DISCOUNT if bool(card.data.fear) else 1.0)
		else:
			card["night"] = -1
		return card
	if e.kind == "info" and e.content.get("role", "") == "psychologist" and e.content.get("data", {}).has("subject") and reading_valid(e, ids, snapshot.rules.modifier_options):
		card["kind"] = "context"
		card["context_kind"] = "psychologist"
		card["role"] = "psychologist"
		card["data"] = e.content.data.duplicate(true)
		return card # Legacy opinion Psychologist readings stay context.
	if e.kind == "secret" and e.source in ids and e.subjects.size() == 1 and e.subjects[0] in ids and e.content.get("owner", "") == e.subjects[0]:
		# A claimed burden (docs/design/burdens.md): the Lovers, Sleepwalker 1.0 and the flavour
		# secrets retired with the rework.
		if e.content.get("secret_kind", "") not in CLAIMABLE_BURDENS or e.observed_at.day < 0 or e.observed_at.phase == "unknown" or (block != "" and block not in C.BLOCKS):
			return {}
		card["kind"] = "secret_claim"
		card["night"] = -1 # Confessing an explanation does not prove an outing.
		card["applies"] = {"from": night if e.observed_at.phase == "night" else 0, "through": night if e.observed_at.phase == "night" else snapshot.now.day}
		card["data"] = {"secret_kind": e.content.secret_kind}
		if e.content.secret_kind == "unrequited" and str(e.content.get("beloved", "")) in ids:
			card.data["beloved"] = str(e.content.beloved)  # whom the holder visits (the movement model)
		if e.content.secret_kind == "unrequited" and bool(e.content.get("spell_broken", false)):
			# The holder gave the burden up at this meeting (Burdens.spell_breaks): no visits
			# from that night on (LiveActivityKernel.UnrequitedLikelihood; Codex, #547).
			card.data["spell_broken"] = true
		return card
	if e.kind in ["home", "work", "haunt", "trait"] and e.subjects.size() == 1 and e.subjects[0] in ids:
		if e.kind == "home" and (block not in C.BLOCKS or snapshot.people.filter(func(p): return p.id == e.subjects[0])[0].home != block):
			return {}
		if e.kind == "work" and (e.content.get("loc", "") not in C.LOCATIONS or block not in C.BLOCKS or C.loc_block(e.content.get("loc", "")) != block):
			return {}
		if e.kind == "haunt" and (not e.content.get("locs") is Array or e.content.locs.is_empty() or not e.content.locs.all(func(loc): return loc in C.LOCATIONS)):
			return {}
		if e.kind == "trait" and (e.content.get("trait", "") not in C.TRAITS or e.content.get("tier", "") not in ["low", "mid", "high"]):
			return {}
		card["kind"] = "context"
		card["context_kind"] = e.kind
		card["data"] = e.content.duplicate(true)
		return card # Profile receipts supply factual context for traces and cases, not solo guilt.
	if e.kind == "bond" and e.subjects.size() == 2 and e.subjects[0] != e.subjects[1] and e.subjects.all(func(s): return s in ids):
		if e.content.get("bond_kind", "") not in ["friend", "rival"]:
			return {}
		card["kind"] = "context"
		card["context_kind"] = "bond"
		card["data"] = e.content.duplicate(true)
		return card
	if e.kind == "town_hall" and e.source == "player" and e.observed_at.phase in ["morning", "afternoon"] and night >= 1:
		var th_roles = e.content.get("roles", [])
		if not (th_roles is Array) or th_roles.size() != 2 or th_roles[0] == th_roles[1] or not th_roles.all(func(r): return r in C.GOOD_ROLES):
			return {}
		card["kind"] = "town_hall"
		card["night"] = -1
		card["data"] = {"roles": th_roles.duplicate()}
		return card
	if night < 0:
		return {}
	if e.kind in ["curse", "curse_lifted"] and e.source == "player" and snapshot.public_events.any(func(event): return event.kind == e.kind and event.at.day == night):
		card["kind"] = "context"
		card["context_kind"] = e.kind
		return card # The public boundary is applied once to the domain, not as a report.
	# A nomination card (Michael, Dec 7): who nominated whom and every voter for and against by
	# name, matched against the public vote it records. Its subjects are the nominee, the
	# nominator and every voter. The player's own vote is carried, and counted in the tally
	# only. A nomination struck by Clemency had no vote: nothing to weigh.
	if e.kind == "nomination" and e.source == "player" and e.observed_at.phase == "evening" and night >= 1 and e.content.get("vote_outcome", "") == "struck":
		# Struck by Clemency before any vote (Codex on #818): the player's own act, with no
		# public tally to match and nothing to weigh. Neutral context, so a case citing it
		# isn't blocked.
		var sc: Dictionary = e.content
		if sc.get("nominee", "") not in ids or sc.get("nominator", "") not in ids or not sc.get("yes", []).is_empty() or not sc.get("no", []).is_empty() or sc.get("player_vote", "") != "none":
			return {}
		if not e.subjects.all(func(person): return person in [sc.nominee, sc.nominator]):
			return {}
		card["kind"] = "context"
		card["context_kind"] = "nomination_struck"
		card["data"] = {"nominee": sc.nominee, "nominator": sc.nominator}
		return card
	if e.kind == "nomination" and e.source == "player" and e.observed_at.phase == "evening" and night >= 1:
		var content: Dictionary = e.content
		if content.get("nominee", "") not in ids or content.get("nominator", "") not in ids + ["player"] or not content.get("yes") is Array or not content.get("no") is Array or content.get("player_vote", "") not in ["yes", "no"]:
			return {}
		var player_yes: bool = content.player_vote == "yes"
		var voters: Array = content.yes + content.no
		if voters.is_empty() or not _group_valid(voters, ids) or content.get("count") != content.yes.size() + (1 if player_yes else 0) or not _count_valid(content.get("threshold"), ids.size() + 1) or content.threshold < 1 or content.get("vote_outcome", "") not in ["fails", "on_block", "tie", "short_of_block"]:
			return {}
		var subjects: Array = [content.nominee]
		for person in ([content.nominator] if content.nominator != "player" else []) + content.yes + content.no:
			if person not in subjects:
				subjects.append(person)
		if not e.subjects.all(func(person): return person in subjects) or not subjects.all(func(person): return person in e.subjects):
			return {}
		if not snapshot.public_events.any(func(event): return event.kind == "vote" and event.at.day == night and event.get("data", {}).get("nominee") == content.nominee and event.get("data", {}).get("nominator") == content.nominator and event.get("data", {}).get("yes") == content.yes and event.get("data", {}).get("no") == content.no and event.get("data", {}).get("player_yes") == player_yes and event.get("data", {}).get("count") == content.count and event.get("data", {}).get("threshold") == content.threshold and event.get("data", {}).get("outcome") == content.vote_outcome):
			return {}
		card["kind"] = "context"
		card["context_kind"] = "vote"
		card["data"] = {"nominee": content.nominee, "nominator": content.nominator, "yes": content.yes.duplicate(), "no": content.no.duplicate(), "player_yes": player_yes, "count": content.count, "threshold": content.threshold, "outcome": content.vote_outcome}
		return card # Public procedure, not guilt by association or majority vote.
	# The receipt is told at dawn (the Breathstealer Demon's mark wakes silenced) or, the older
	# one, at the evening meeting; either matches the day's public silencing (Codex on #804).
	if e.kind == "silenced" and e.source == "player" and e.observed_at.phase in ["morning", "evening"] and night >= 1 and e.subjects.size() == 1 and e.subjects[0] in ids:
		if not snapshot.public_events.any(func(event): return event.kind == "silenced" and event.at.day == night and e.subjects[0] in event.subjects):
			return {}
		card["kind"] = "context"
		card["context_kind"] = "silenced"
		return card # The public event supplies its one finite factor, even uncited.
	if e.kind == "death" and e.source == "player" and e.observed_at.phase == "night" and night >= 1 and e.subjects.size() == 1 and e.subjects[0] in ids:
		if block != "" and block != snapshot.people.filter(func(p): return p.id == e.subjects[0])[0].home:
			return {}
		if not snapshot.public_events.any(func(event): return event.kind == "demon_death" and event.at == e.observed_at and e.subjects[0] in event.subjects):
			return {}
		# The public event already informs chronology and the listener's view.
		# Citing its card retains that receipt without awarding it a second time.
		card["kind"] = "context"
		card["context_kind"] = "death"
		return card
	if e.kind == "totem" and e.source == "evidence" and block in C.BLOCKS:
		card["kind"] = "totem"
		card["data"] = {"candidates": snapshot.people.filter(func(p): return p.home == block).map(func(p): return p.id)}
		return card if not card.data.candidates.is_empty() else {}
	if e.kind in ["sighting", "conversation"] and e.observed_at.phase in ["morning", "afternoon", "evening"] and not e.subjects.is_empty() and e.subjects.all(func(id): return id in ids) and block in C.BLOCKS:
		if e.kind == "conversation" and e.subjects.size() != 2:
			return {}
		if e.content.get("loc", "") in C.LOCATIONS and C.LOCATIONS[e.content.loc].block != block:
			return {}
		card["kind"] = "evening" if e.observed_at.phase == "evening" else "location"
		card["night"] = night if card.kind == "evening" else -1
		card["day"] = night
		card["orig_kind"] = e.kind
		if int(e.content.get("crowd_unseen", 0)) > 0:
			card["crowd_unseen"] = int(e.content.crowd_unseen)  # more there, unseen (triage 8.2)
		if e.content.get("loc", "") in C.LOCATIONS:
			card["loc"] = e.content.loc
		elif str(e.content.get("loc", "")).begins_with("home"):
			card["at_home"] = true  # seen in a house, not in public (DayPresence's HOME slot)
		return card
	if e.kind in ["sighting", "alibi"] and not e.subjects.is_empty() and e.subjects.all(func(id): return id in ids):
		if e.observed_at.phase == "night" or (e.kind == "sighting" and e.observed_at.phase == "evening" and block in C.BLOCKS):
			card["kind"] = "evening" if e.observed_at.phase == "evening" else e.kind
			if e.kind == "sighting" and e.source == "player" and e.content.get("vigil", false) and e.observed_at.phase == "night":
				card["complete"] = true
				card["excluded"] = []
				for event in snapshot.public_events:
					if event.kind == "demon_death" and event.at.day == night:
						card.excluded.append_array(event.subjects)
			if e.content.has("guard_claim"):
				# A Warden guards from night 0 where the script deals a delayed Demon (Codex on #804).
				var first_guard: int = 0 if warden_guards_night0(snapshot) else 1
				if e.content.guard_claim not in ids or e.content.guard_claim == e.source or e.subjects != [e.source] or night < first_guard or snapshot.people.filter(func(p): return p.id == e.content.guard_claim)[0].home != block:
					return {}
				card["guard_claim"] = e.content.guard_claim
				card["kind"] = "report"
				card["role"] = "warden"
				card["data"] = {"target": e.content.guard_claim}
				if first_guard == 0:
					card["gift_from"] = 0
				if e.content.get("save_claim", false):
					card.data["saved"] = true  # the Warden takes the quiet night as their save
			elif e.content.get("watch_claim", false):
				if e.subjects != [e.source] or block not in C.BLOCKS or night < 0:
					return {}
				card["watch_claim"] = true
				card["duty_only"] = true
				card["kind"] = "report"
				card["role"] = "nightwatch"
				card["data"] = {"block": block, "seen": []}
			elif e.content.get("duty_claim", false) and str(e.content.get("duty", "")) in ["medium", "lamplighter", "sexton"]:
				var duty_role: String = str(e.content.duty)
				if e.subjects != [e.source] or block not in C.BLOCKS or night < (1 if duty_role in ["medium", "sexton"] else 0):
					return {}
				card["duty_claim"] = true
				card["duty_only"] = true
				card["kind"] = "report"
				card["role"] = duty_role
				# A Sexton's duty account ("I tolled the church bell and walked every parish")
				# names its toll night, as its toll report does, so the movement model reads the
				# walk of every block that night from either (Codex on #562).
				card["data"] = {"night": night} if duty_role == "sexton" else {"block": block}
			elif e.kind == "alibi" and e.content.has("home") and not bool(e.content.home):
				# A person's own word that they WERE out ("Fine, I was out", or an account of an
				# outing): never a home claim (before Nov 19 it lost `home` here and read as one).
				# Their own sighting of themselves, on the block they name, if any.
				card["kind"] = "sighting"
				card["admitted"] = true
			for xf in ["excuse", "excuses_night", "duty_role"]:
				if e.content.has(xf):
					card[xf] = e.content[xf]
			return card
	# A scorched sigil: the Demon came to that door that night and the player's ward held.
	# Read like a murder for routes (the Demon went to the target's home); see the view's
	# timeline below. The spent-ward receipt itself is context.
	if e.kind == "scorched_sigil" and e.source == "evidence" and night >= 1 and e.subjects.size() == 1 and e.subjects[0] in ids:
		if block != "" and block != snapshot.people.filter(func(p): return p.id == e.subjects[0])[0].home:
			return {}
		card["kind"] = "attack"
		card["data"] = {"target": e.subjects[0]}
		return card
	if e.kind == "ward" and e.source == "player" and e.subjects.size() == 1 and e.subjects[0] in ids:
		card["kind"] = "context"
		card["context_kind"] = "ward"
		return card
	if e.kind == "quiet" and e.source == "player" and e.observed_at.phase == "night" and night >= 1:
		card["kind"] = "quiet"
		card["ward"] = e.content.get("ward", "")
		return card
	if e.kind in ["execution", "martyr", "knell"] and e.source == "player" and e.observed_at.phase == "evening" and night >= 1:
		if e.kind == "execution" and e.subjects.size() == 1 and e.subjects[0] in ids:
			card["kind"] = "execution"
			return card
		if e.kind == "martyr" and e.subjects.size() == 2 and e.subjects[0] != e.subjects[1] and e.subjects.all(func(person): return person in ids):
			if e.content.get("martyr") not in e.subjects or e.content.get("saved") not in e.subjects or e.content.martyr == e.content.saved or not snapshot.public_events.any(func(event): return event.kind == "martyr" and event.at.day == night and event.get("by") == e.content.martyr and e.content.saved in event.subjects):
				return {}
			card["kind"] = "event"
			card["event"] = "martyr"
			card["data"] = {"martyr": e.content.martyr, "saved": e.content.saved}
			return card
		if e.kind == "knell":
			card["kind"] = "event"
			card["event"] = "knell"
			return card
	if e.kind == "vigil" and e.observed_at.phase == "night" and block in C.BLOCKS and e.source == "player" and e.subjects.is_empty():
		card["kind"] = "coverage"
		card["excluded"] = []
		for event in snapshot.public_events:
			if event.kind == "demon_death" and event.at.day == night:
				card.excluded.append_array(event.subjects)
		return card
	# A trace is dated by the evening it speaks of (the card's night). For a delayed death that's
	# the visit, the night before the death (crime_night); otherwise the two are the same (#804).
	var crime_night: int = int(e.content.get("crime_night", -1)) if e.kind == "trace" else -1
	var trace_dated: bool = crime_night == night or (crime_night == night + 1 and warden_guards_night0(snapshot))
	if e.kind == "trace" and e.source == "evidence" and trace_dated and e.content.get("scene_block") in C.BLOCKS and e.content.get("victim") in ids and e.content.get("scene", "") != "":
		if snapshot.public_events.any(func(event): return event.kind == "demon_death" and event.at.day == crime_night and e.content.victim in event.subjects) and snapshot.people.filter(func(p): return p.id == e.content.victim)[0].home == e.content.scene_block:
			var fam: String = e.content.get("trace_family", "")
			if fam in ["locations", "connection"]:
				if fam == "locations":
					var tlocs = e.content.get("locs", [])
					if not (tlocs is Array) or tlocs.size() < 2 or tlocs.size() > 3 or not tlocs.all(func(l): return l in C.LOCATIONS):
						return {}
				elif fam == "connection":
					if e.content.get("victim_block", e.content.scene_block) not in C.BLOCKS:
						return {}
				card["kind"] = "trace"
				card["data"] = {
					"family": fam,
					"subtype": e.content.get("trace_subtype", ""),
					"slot": int(e.content.get("trace_slot", 0)),
					"scene_trace_count": maxi(1, int(e.content.get("scene_trace_count", 1))),
					"trace_key": e.content.get("trace_key", ""),
					"locs": e.content.get("locs", []).duplicate(),
					"victim": e.content.victim,
					"victim_block": e.content.get("victim_block", e.content.scene_block),
					"scene_block": e.content.scene_block,
					"scene": e.content.scene,
					"item_label": e.content.get("item_label", ""),
				}
				return card
	return {}

static func medium_card(e: Dictionary, snapshot: Dictionary) -> Dictionary:
	if e.kind != "info" or e.content.get("role") != "medium" or e.source not in snapshot.people.map(func(p): return p.id) or e.observed_at.phase != "night":
		return {}
	var data: Dictionary = e.content.data
	var dead: String = data.get("dead", "")
	if dead not in snapshot.people.map(func(p): return p.id) or History.alive_at_night({"timeline": History.from_events(snapshot.public_events)}, dead, e.observed_at.day):
		return {}
	var item: Dictionary = data.get("item", {})
	var raw: Dictionary = {"source": dead, "subject": [], "text": e.text}
	if item.get("type") == "reading" and item.get("entry") is Dictionary:
		var entry: Dictionary = item.entry
		if entry.get("role") not in ROLES or entry.role == "medium" or not entry.get("day") is int and not entry.get("day") is float:
			return {}
		raw.merge({"kind": "info", "role": entry.role, "day": int(entry.day), "phase": entry.get("phase", 3), "data": entry.get("data", {}), "text": entry.get("text", "")}, true)
	elif item.get("type") in ["sighting", "home", "guard"] and (item.get("night") is int or item.get("night") is float):
		raw.merge({"kind": "alibi" if item.type == "home" else "sighting", "day": int(item.night), "phase": 3}, true)
		if item.type == "sighting":
			raw.subject = [item.get("who", "")]
			raw["block"] = item.get("block", "")
		else:
			raw.subject = [dead]
			var resident: String = item.get("who", "") if item.type == "guard" else dead
			if resident not in snapshot.people.map(func(p): return p.id):
				return {}
			raw["block"] = snapshot.people.filter(func(p): return p.id == resident)[0].home
			if item.type == "guard":
				raw["guard_claim"] = resident
	else:
		return {}
	var original = Evidence.normalize_card(raw)
	if Solver.TimeModel.tick(original.observed_at) >= Solver.TimeModel.tick(e.observed_at):
		return {}
	if not History.observer_alive({"timeline": History.from_events(snapshot.public_events)}, dead, original.observed_at):
		return {}
	var card: Dictionary
	if raw.kind == "info":
		if not reading_valid(original, snapshot.people.map(func(p): return p.id), snapshot.rules.modifier_options) or not Domain.gift_time({"role": raw.role, "observed_at": original.observed_at, "gift_from": 0 if raw.role == "warden" and warden_guards_night0(snapshot) else -1}):
			return {}
		if raw.role == "psychologist" and raw.data.has("subject"):
			var context = activity_card(original, snapshot)
			context.merge({"id": e.id, "fact_id": e.fact_id, "source": e.source, "role": "", "text": e.text,
				"original_source": dead, "original_role": raw.role, "provenance": e.provenance.duplicate(true)}, true)
			return context # Relay fidelity supplies no alignment likelihood for a legacy opinion.
		card = {"kind": "report", "source": dead, "role": raw.role, "data": raw.data, "subject": "", "subjects": original.subjects,
			"night": original.observed_at.day if original.observed_at.phase == "night" or raw.role in ["martyr", "sexton"] else -1, "observed_at": original.observed_at, "reported_at": original.observed_at}
	else:
		card = activity_card(original, snapshot)
		if card.is_empty():
			return {}
	card.merge({"id": e.id, "fact_id": e.id, "logical_origin": original.id, "accuracy_origin": original.id,
		"relay_source": e.source, "relay_observed_at": e.observed_at, "relay_role": "medium", "text": e.text,
		"learned_at": e.learned_at if e.learned_at != null else e.observed_at, "acquired_day": e.observed_at.day}, true)
	return card

## Unidentified/uncorroborated originals are the teller's fallible account. No
## unknown gift holder is added to the domain and the teller does not claim that gift.
static func testimony_card(e: Dictionary, snapshot: Dictionary) -> Dictionary:
	var teller: String = e.content.get("teller", "") if e.content.get("anonymous", false) else e.source
	if teller not in snapshot.people.map(func(p): return p.id):
		return {}
	var role: String = e.content.get("role", "")
	var data: Dictionary = e.content.get("data", {})
	var observed: Dictionary = e.observed_at
	if role == "medium":
		var item: Dictionary = data.get("item", {})
		if item.get("type") == "suspicion":
			return {}
		if item.get("type") == "reading":
			var entry: Dictionary = item.get("entry", {})
			role = entry.get("role", "")
			data = entry.get("data", {})
			observed = {"day": int(entry.get("day", -1)), "phase": Evidence.stamp({"day": entry.get("day", -1), "phase": entry.get("phase", 3)}).phase}
		else:
			role = ""
	var context = {"id": e.id, "fact_id": e.fact_id, "source": teller, "kind": "context", "context_kind": "unattributed_report", "role": "", "data": {}, "observed_at": e.observed_at, "text": e.text,
		"testimony_only": true, "context_note": "Original evidence or observation time is unestablished; this account is context only."}
	if str(e.content.get("hearing", "")) == "private":
		context["private_relay"] = true
	if role == "psychologist" and data.has("subject"):
		context.context_note = "Relayed opinions are context, not alignment evidence."
		return context
	if role not in ROLES or role == "medium" or observed.day < 0 or observed.phase == "unknown":
		return context
	var receipt: Dictionary = e.duplicate(true)
	receipt.source = teller
	receipt.observed_at = observed
	receipt.content.role = role
	receipt.content.data = data
	if not reading_valid(receipt, snapshot.people.map(func(p): return p.id), snapshot.rules.modifier_options):
		return context
	if role in ["nightwatch", "warden", "lamplighter", "veteran", "martyr", "sexton"]:
		if role == "nightwatch" and not data.seen.is_empty():
			context.merge({"kind": "sighting", "subject": data.seen[0], "subjects": data.seen.duplicate(), "night": observed.day, "block": data.block,
				"hearing_weight": 1.0 if context.get("private_relay", false) else C.RELAY_WEIGHT}, true)
		return context # No identity/visit/protection proof from an unattributed original.
	context.merge({"kind": "report", "role": role, "data": data.duplicate(true), "night": -1, "observed_at": observed,
		"reported_at": Solver.TimeModel.statement_time(e), "provenance": e.provenance.duplicate(true)}, true)
	return context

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
	var fields: Array = Solver.empty_case().keys() + ["arguments", "argument_root", "circumstantial", "trace_assessments"]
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
	for field in ["role", "mod", "night"]:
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
	if c.type == "secret_mod" and c.get("mod", "") not in HIDDEN_BURDENS:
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
		elif card.get("role", "") == "warden" and card.get("data", {}).get("saved", false):
			# A save is the Warden's inference from a quiet night, not something they saw: an
			# unknown ward, an unclaimed Veteran, or their own failed gift could explain it.
			reliability[card.id] *= Tuning.Roles.WARDEN_SAVE_RELIABILITY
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

static func _count_valid(value, maximum: int) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and value >= 0 and value <= maximum and int(value) == value

static func reading_valid(receipt: Dictionary, ids: Array, modifiers: Array) -> bool:
	if receipt.kind != "info" or receipt.content.get("role") not in ROLES or receipt.source not in ids or receipt.observed_at.day < 0 or receipt.observed_at.phase == "unknown":
		return false
	var data: Dictionary = receipt.content.data
	var rdef = C.role_def(receipt.content.role)
	if rdef != null and rdef.shape == "ROLE_IN_GROUP":
		if rdef.role_group_key == "pair":
			if not _group_valid(data.get("pair"), ids) or data.pair.size() != 2 or receipt.source in data.pair:
				return false
		else:
			var target_id = data.get(rdef.role_group_key)
			if not (target_id in ids and target_id != receipt.source):
				return false
		match rdef.role_target_pool:
			"good":
				return data.get("role") in C.GOOD_ROLES
			"minion":
				return data.get("role") in C.MINION_ROLES
			_:
				return data.get("role") in C.ROLES
	elif rdef != null and rdef.shape == "ROLE_AT_SITE" and rdef.site_mode == "group_count":
		var grp = data.get(rdef.site_group_key)
		return _group_valid(grp, ids) and _count_valid(data.get("count"), grp.size())
	elif rdef != null and rdef.shape == "GROUP_COUNT":
		if rdef.count_mode == "blocks" and (data.has("block") or data.has("same")):
			return data.get("block") in C.BLOCKS and data.get("same") is bool
		return _count_valid(data.get("count"), 4 if rdef.count_mode == "blocks" else (ids.size() - 1))
	elif rdef != null and rdef.shape == "NIGHT_ROUTE":
		return data.get("block") in C.BLOCKS and data.get("seen") is Array and (data.seen.is_empty() or _seen_valid(data.seen, ids)) and receipt.source not in data.seen
	elif rdef != null and rdef.shape == "PING":
		if not _group_valid(data.get("pair"), ids) or data.pair.size() != 2 or receipt.source in data.pair:
			return false
		return data.get("yes") is bool
	elif rdef != null and rdef.shape == "SECRET_PAIR":
		return _group_valid(data.get("pair"), ids) and data.get("pair", []).size() == 2 and data.get("secret") in modifiers
	elif rdef != null and rdef.shape in ["SOCIAL_PAIR", "PSYCH_STATEMENTS"]:
		if data.has("subject"):
			return receipt.observed_at.phase == "night" and receipt.observed_at.day >= 1 and data.get("subject") in ids and data.subject != receipt.source and data.get("trusts") in ids and data.trusts != data.subject and data.get("suspects") in ids and data.suspects != data.subject
		if receipt.observed_at.phase != "night" or receipt.observed_at.day < 1:
			return false
		var p_mode: String = str(data.get("mode", ""))
		var dh: int = int(data.get("day_heard", -1))
		if dh != receipt.observed_at.day:
			return false
		if p_mode == "none_false":
			return true
		if p_mode == "pair" and data.get("statements") is Array and data.statements.size() == 2:
			var s0 = data.statements[0]
			var s1 = data.statements[1]
			if not (s0 is Dictionary and s1 is Dictionary):
				return false
			if str(s0.get("fact_id", "")) == "" or str(s1.get("fact_id", "")) == "" or str(s0.get("fact_id", "")) == str(s1.get("fact_id", "")):
				return false
			return [s0, s1].all(func(st): return str(st.get("kind", "")) in ["info", "sighting", "alibi"] and str(st.get("source", "")) in ids and str(st.get("source", "")) != receipt.source)
		return false
	match receipt.content.role:
		"warden":
			return data.get("target") in ids and data.target != receipt.source and receipt.observed_at.day >= 1 and receipt.observed_at.phase == "night"
		"veteran":
			return _count_valid(data.get("attacked"), receipt.observed_at.day) and data.attacked == receipt.observed_at.day and data.attacked >= 1 and data.get("block") in C.BLOCKS
		"martyr":
			return data.get("target") in ids and data.target != receipt.source and data.get("evil") == true
		"sexton":
			return _count_valid(data.get("night"), receipt.observed_at.day) and data.night == receipt.observed_at.day and data.night >= 1
		"chronicler":
			return _group_valid(data.get("trio"), ids) and data.trio.size() == 3 and receipt.source not in data.trio
		"augur":
			return str(data.get("level", "")) in ["hot", "warm", "cold"] and int(data.get("phase", -1)) in [0, 1] and str(data.get("loc", "")) in C.LOCATIONS \
				and receipt.observed_at.phase == "evening" and receipt.observed_at.day >= 1
		"magistrate":
			return data.get("nominator") in ids and data.get("nominee") in ids and data.nominator != data.nominee and data.nominator != receipt.source and data.get("same") is bool and receipt.observed_at.phase == "night" and receipt.observed_at.day >= 1
		"executor":
			if not (data.get("target") in ids and data.target != receipt.source):
				return false
			if data.get("assigned") == true:
				return not data.has("role") and receipt.observed_at.day == 0 and receipt.observed_at.phase == "night"
			return not data.get("assigned", false) and data.get("role") in C.ROLES and receipt.observed_at.day >= 1 and receipt.observed_at.phase == "morning"
		"monitor":
			if not (data.get("block") in C.BLOCKS and data.get("walked") is bool and receipt.observed_at.day >= 1 and receipt.observed_at.phase == "night"):
				return false
			if bool(data.get("walked", false)):
				return data.get("role") in C.ROLES
			return not data.has("role")
		"confessor":
			if receipt.observed_at.day < 1 or receipt.observed_at.phase != "night":
				return false
			# The place it heard the confession (the Confessor rework), when the reading names one.
			if data.has("loc") and not C.LOCATIONS.has(str(data.get("loc", ""))):
				return false
			if bool(data.get("forgot", false)):
				return not data.has("target") and not data.has("good")
			return data.get("target") in ids and data.target != receipt.source and data.get("good") == true
		"registrar":
			if not _registrar_roles_valid(data.get("roles")):
				return false
			if not data.has("target") and not data.has("yes"):
				return receipt.observed_at.day == 0 and receipt.observed_at.phase == "night"
			return data.get("target") in ids and data.target != receipt.source and data.get("yes") is bool and receipt.observed_at.day >= 1 and receipt.observed_at.phase == "night"
	return false

static func _registrar_roles_valid(value) -> bool:
	if not (value is Array) or value.size() != 3:
		return false
	var seen = {}
	var minion_cnt: int = 0
	for r in value:
		var rs: String = str(r)
		if seen.has(rs) or rs == "registrar" or C.is_demon(rs):
			return false
		if rs in C.MINION_ROLES:
			minion_cnt += 1
		elif rs not in C.GOOD_ROLES:
			return false
		seen[rs] = true
	return minion_cnt <= 1

## A Night Watch list: known people, each named at most twice. A face named twice says the
## Changeling wore it on that block that night (Michael, Dec 12: read it literally; the judge's
## reading is RoleConstraints' FlagSameFace).
static func _seen_valid(value: Array, ids: Array) -> bool:
	var counts: Dictionary = {}
	for id in value:
		if id not in ids:
			return false
		counts[id] = int(counts.get(id, 0)) + 1
		if int(counts[id]) > 2:
			return false
	return true

static func _group_valid(value, ids: Array) -> bool:
	if not value is Array or value.is_empty():
		return false
	var unique = {}
	for id in value:
		if id not in ids or unique.has(id):
			return false
		unique[id] = true
	return true
