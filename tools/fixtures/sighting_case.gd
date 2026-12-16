## Shared by the self-sighting and pairings suites (test RFC F8).
## Resolve only the prerequisite nights and commit to the first qualifying
## setup. No delivery, contested judgement or trial result enters the search.
extends RefCounted

const C = preload("res://sim/content.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const Seeds = preload("res://tools/fixture_seeds.gd")
const Social = preload("res://sim/social.gd")
const Mind = preload("res://sim/mind.gd")


static func build(kind: String, check: Callable) -> Dictionary:
	var relay := kind != "street"
	var face := kind == "relay_face"
	var script_for_case := func():
		var sc = ScriptDef.default_script()
		sc.forced_bluffs = ["medium"] if relay else ["lamplighter", "warden"]
		if relay:
			# Isolate relayer accountability. No honest broken Medium route on this script.
			sc.minions.erase("poisoner")
			sc.secrets.erase("delusional")
			if not face:
				sc.minions.erase("changeling")
		return sc
	var problems: Array = script_for_case.call().check(7).errors
	if not problems.is_empty():
		check.call(false, "%s illegal script: %s" % [kind, problems])
		return {}
	var found := Seeds.search_deal(func(g): return _prepare(g.w, relay), 7, Seeds.SEEDS_FROM, 12, script_for_case)
	if found.is_empty():
		check.call(false, "%s setup exhausted 12 deals from %d" % [kind, Seeds.SEEDS_FROM])
		return {}
	var w = found.g.w
	var teller = found.teller
	var listener = found.listener
	var label := "%s seed %d (%d deals), %s to %s" % [kind, found.seed, found.seed - Seeds.SEEDS_FROM + 1, teller.id, listener.id]
	print(label)
	var expected_id := ""
	if relay:
		check.call(w.evil_plan.bluffs.get(teller.id) == "medium", label + " planned bluff")
		check.call(("changeling" in w.case_script.minions) == face, label + " script")
		# Skip the conversation roll, but deliver the plan's own reading as Social.converse
		# does so the listener hears the claim and the lie at the actual hearing weight.
		var e: Dictionary = found.entry
		expected_id = Mind.WorkshopLedger.reading(teller.id, e, teller.id).id
		Social._deliver(w, teller, listener, {"kind": "reading", "entry": e, "about": "",
			"from": teller.id, "key": "reading:%d:%s" % [e.day, e.role], "lie": true})
		check.call(listener.known_claims.get(teller.id, {}).get("role") == "medium", label + " heard Medium claim")
	else:
		# Skip the meeting agenda, but publish the bluff to the town and the listener's ledger.
		var bluff: String = w.evil_plan.bluffs.get(teller.id, "")
		load("res://sim/mind_meeting.gd")._go_public(w, teller, [], [], false)
		check.call(w.public_claims.any(func(pc): return pc.who == teller.id and pc.role == bluff),
			label + " claim reached the town")
		check.call(listener.ledger.has(Mind.claim_eid(teller.id, bluff)), label + " listener heard the claim")
		if bluff == "" or not Seeds.Evil.street_story_fits(teller, found.entry):
			check.call(false, label + " illegal street story for " + bluff)
			return {}
		# Cite the planned sighting through the meeting's accusation path.
		# The reason is supplied, but the meeting must find and emit the fact.
		var facts := []
		var reason := "I saw %s at %s" % [listener.name, C.block_name(found.entry.block)]
		load("res://sim/mind_meeting.gd")._append_accusation_sighting(w, teller, listener, reason, [], facts)
		if facts.size() != 1:
			check.call(false, label + " expected a single accusation sighting")
			return {}
		Social.deliver_public_sighting(w, teller, facts[0])
	var listener_id: String = listener.id
	var teller_id: String = teller.id
	var match_card := func(c):
		return c.kind == "sighting" and (not relay or c.id == expected_id) and str(c.get("relay_source" if relay else "source", "")) == teller_id \
			and listener_id in c.get("subjects", [c.get("subject", "")]) and Seeds._night_of(c) == 1
	found["match_card"] = match_card
	found["label"] = label
	return found


static func _prepare(w, relay: bool) -> Dictionary:
	for i in range(2 if relay else 1):
		w.resolve_night()
		if w.game_over:
			return {}
		w.start_new_day()
	if not relay:
		var sight: Dictionary = w.evil_plan.get("planter_sighting", {})
		if sight.get("how") == "street" and sight.day == 1:
			return _home_case(w, w.by_id[w.evil_plan.daily_planter], sight, sight)
	else:
		for n in w.evil_team():
			for e in n.info_log:
				if e.role == "medium" and e.get("fake", false) and e.day == 2:
					var item: Dictionary = e.data.item
					if item.type == "sighting" and item.night == 1:
						return _home_case(w, n, item, e)
	return {}


static func _home_case(w, teller, sight: Dictionary, entry: Dictionary) -> Dictionary:
	var listener = w.by_id[sight.who]
	if not teller.is_evil() or not teller.alive or not listener.alive or listener.is_evil() or listener.home_block == sight.block:
		return {}
	if not str(listener.history.get(w.time_key(1, C.NIGHT), "")).begins_with("home:") or Seeds.was_out(w, listener, 1):
		return {}
	return {"teller": teller, "listener": listener, "entry": entry}


## The bystander hears the subject's own "I was home" for the framed night, so the sighter
## contest has the subject's account to weigh the sighting against (Lantern, Nov 20). Handed
## to them rather than searched for: gossip rarely brings it to a bystander of a frame.
static func hear_home_alibi(g, by_id: String, sub_id: String, night: int) -> void:
	var w = g.w
	var by = w.by_id[by_id]
	var sub = w.by_id[sub_id]
	if not Seeds.held_cards(by, func(c):
		var ct: Dictionary = c.get("content", {}) if c.get("content") is Dictionary else {}
		var at = c.get("observed_at", ct.get("observed_at", {}))
		return str(c.get("kind", "")) == "alibi" and str(c.get("source", ct.get("source", ""))) == sub_id and bool(c.get("home", ct.get("home", false))) and at is Dictionary and int(at.get("day", -1)) == night).is_empty():
		return
	var card: Dictionary = {"kind": "alibi", "source": sub_id, "via": sub_id, "subject": [sub_id], "home": true, "block": sub.home_block, "day": night, "phase": C.NIGHT,
		"learned": [{"day": w.day, "phase": w.phase, "via": sub_id}], "text": "test home alibi"}
	var receipt: Dictionary = Mind.WorkshopLedger.Evidence.normalize_card(card)
	Mind.ledger_hear(w, by, "heard:" + receipt.id, [], 1.0, [sub_id, night, "alibi"],
		{"kind": "tell", "workshop_card": receipt, "workshop_teller": sub_id, "workshop_origin": sub_id, "workshop_public": false})


# Same public town as test_sighter_contest. A lives on the Hill, C claims
# to have seen A on the Square on the night G died. B knows only its own
# whereabouts. The night-zero account is the different-night control.
static func bystander_view() -> Dictionary:
	var people := []
	for id in ["a", "b", "c", "d", "e", "f", "g"]:
		people.append({"id": id, "name": id, "home": {"a": "hill", "g": "square"}.get(id, "market")})
	var cards := []
	for night in [0, 1]:
		var id := "home" if night == 1 else "earlier"
		cards.append({"id": id, "fact_id": id, "kind": "alibi", "source": "a", "subject": "a", "subjects": ["a"],
			"night": night, "block": "hill", "home": true, "data": {}, "role": "", "observed_at": {"day": night, "phase": "night"}})
	cards.append({"id": "seen", "fact_id": "seen", "kind": "sighting", "source": "c", "subject": "a", "subjects": ["a"],
		"night": 1, "block": "square", "data": {}, "role": "", "hearing_weight": 1.0, "observed_at": {"day": 1, "phase": "night"}})
	return {"people": people, "cards": cards, "evil_count": 2, "alignment_epoch": "Original alignment", "live_activity": true,
		"timeline": preload("res://workshop/live_history.gd").from_events([{"kind": "demon_death", "subjects": ["g"], "at": {"day": 1}}]),
		"world_options": {"roles": true, "identities": true, "modifiers": []}}
