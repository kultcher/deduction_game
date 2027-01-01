## The connections belief model, step 2 (workshop/connections.gd;
## docs/belief_model.md, "Phase 6 spec" section 3): the built-in pairings and how the
## demon-type declaration reads movement.
##
## - Cards that mean little alone are grouped with their partner: a night's movement cards,
##   an Augur reading with that day's sightings, a Psychologist reading with its statements,
##   a trace with the profile cards. Every held card sits in exactly one item.
## - No declaration: each night by itself. Walker: one always-on movement connection.
##   Hexer: each night by itself, plus the Hexer's day evidence as one always-on connection.
## - The two recent fixes work inside a night: a sighting against what the listener knows
##   of its own night counts against the sighter (#139), through the sighter contest (#135).
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const SightingCase = preload("res://tools/fixtures/sighting_case.gd")
const GameBoard = preload("res://game/game_board.gd")
const GameMeeting = preload("res://game/game_meeting.gd")
const GamePresentation = preload("res://game/game_presentation.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const Mind = preload("res://sim/mind.gd")
const MindLedger = preload("res://sim/mind_ledger.gd")
const C = preload("res://sim/content.gd")
const Connections = preload("res://workshop/connections.gd")
const LiveActivity = preload("res://workshop/live_activity.gd")
const Caches = preload("res://workshop/caches.gd")

var checks: int = 0
var fails: int = 0


func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1


func _init() -> void:
	# These checks are the judge's arithmetic: the acting layer (attention, the squash and the
	# lift; Michael, Dec 15 and 16) moves what an NPC acts on off these sums, and has its own checks.
	Connections.acting_layer = false
	var original_row := Connections.force_row
	var original_type := LiveActivity.declared_demon_type
	var original_contests := LiveActivity.sighter_contests_enabled
	Connections.force_row = ""
	LiveActivity.declared_demon_type = ""
	_grouping()
	_town_hall_pairing()
	_rows_in_game()
	_fixes_inside_a_night()
	Connections.force_row = original_row
	LiveActivity.declared_demon_type = original_type
	LiveActivity.sighter_contests_enabled = original_contests
	Caches.clear_all()
	LiveActivity.cache.clear()
	print("Connections pairings: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)


func _item(items: Array, key: String) -> Dictionary:
	for it in items:
		if it.key == key:
			return it
	return {}


func _once(items: Array, held: Array) -> bool:
	var seen: Array = []
	for it in items:
		if it.kind == "day":
			continue
		for id in it.ids:
			if id in seen:
				return false
			seen.append(id)
	seen.sort()
	var want: Array = held.duplicate()
	want.sort()
	return seen == want


## The grouping itself, on a hand-made set of cards.
func _partners(cards: Dictionary, people: Array, a: String, b: String, wrong: String) -> void:
	for held in [[a], [b], [a, b], [a, wrong]]:
		var items := Connections.items(cards, held, people, "none")
		var joined := items.any(func(it): return held[0] in it.ids and it.ids.size() == 2)
		check(_once(items, held) and joined == (held == [a, b]), "%s: only its partner joins it in %s" % [a, held])


func _grouping() -> void:
	var cards: Array = [
		{"id": "s1", "kind": "sighting", "source": "c", "subject": "a", "subjects": ["a"], "night": 1},
		{"id": "al1", "kind": "alibi", "source": "a", "subject": "a", "subjects": ["a"], "night": 1},
		{"id": "lamp1", "kind": "report", "role": "lamplighter", "source": "d", "night": 1, "data": {}},
		{"id": "guard1", "kind": "report", "role": "warden", "source": "g", "night": 1, "block": "hill", "data": {"target": "d", "saved": true}},
		{"id": "conf1", "kind": "report", "role": "confessor", "source": "c", "night": 1, "data": {"target": "a", "good": true, "loc": "chapel"}},
		{"id": "ev1", "kind": "evening", "source": "b", "subject": "a", "subjects": ["a"], "night": 1},
		{"id": "s2", "kind": "sighting", "source": "b", "subject": "e", "subjects": ["e"], "night": 2},
		{"id": "tr", "kind": "trace", "source": "evidence", "data": {}},
		{"id": "claim_a", "kind": "claim", "source": "a", "subject": "a", "role": "clerk"},
		{"id": "claim_f", "kind": "claim", "source": "f", "subject": "f", "role": "dowser"},
		{"id": "secret_e", "kind": "secret_claim", "source": "e", "subject": "e"},
		{"id": "home_a", "kind": "context", "context_kind": "home", "subject": "a", "data": {}},
		{"id": "aug", "kind": "report", "role": "augur", "source": "f", "observed_at": {"day": 2, "phase": "afternoon"}, "data": {}},
		{"id": "loc2", "kind": "location", "source": "b", "subject": "c", "day": 2},
		{"id": "loc3", "kind": "location", "source": "b", "subject": "c", "day": 3},
		{"id": "psy", "kind": "report", "role": "psychologist", "source": "g", "data": {"statements": [{"fact_id": "st1"}, {"fact_id": "s2"}, {"fact_id": "claim_f"}]}},
		{"id": "st1", "kind": "report", "role": "dowser", "source": "f", "data": {}},
		{"id": "read", "kind": "report", "role": "seer", "source": "b", "data": {}},
		{"id": "log", "kind": "watch_log", "source": "evidence", "data": {}},
	]
	var by_id: Dictionary = {}
	for c in cards:
		by_id[c.id] = c
	var held: Array = cards.map(func(c): return c.id)
	var people: Array = ["a", "b", "c", "d", "e", "f", "g"]

	_partners(by_id, people, "s1", "al1", "s2")
	_partners(by_id, people, "aug", "loc2", "loc3")
	_partners(by_id, people, "psy", "st1", "read")
	var none: Array = Connections.items(by_id, held, people, "none")
	check(_once(none, held), "no declaration: every held card is in exactly one item")
	var n1: Dictionary = _item(none, "night:1")
	# A Warden's guard too: on a quiet night it says the Demon came to that door, which means
	# something only beside who was seen near it (Quill, Nov 19: weighed alone it moved no one).
	# An evening card isn't night evidence since the quarter-trace purge (#725): it stays out
	# of the night's item and the movement connection, and joins the day connection under a Hexer.
	check(n1.get("kind", "") == "unit" and n1.get("ids", []) == ["s1", "al1", "lamp1", "guard1", "conf1"], "a night's sighting, alibi, Lamplighter count, Warden guard and Confessor reading are one item, without the evening card (%s)" % str(n1.get("ids", [])))
	check(n1.get("ctx", []) == ["claim_a"], "its context is the named people's claims, not everyone's (%s)" % str(n1.get("ctx", [])))
	var n2: Dictionary = _item(none, "night:2")
	check(n2.get("ids", []) == ["s2"] and n2.get("ctx", []) == ["secret_e"], "another night is its own item, with a named person's confessed secret as context")
	for context in [[], ["home_a"], ["claim_a"]]:
		var trace_items := Connections.items(by_id, ["tr"] + context, people, "none")
		var expected: Array = ["home_a"] if "home_a" in context else []
		check(_item(trace_items, "trace:tr").get("ctx", null) == expected, "trace uses only profiles from %s" % [context])
	var tr: Dictionary = _item(none, "trace:tr")
	check(tr.get("kind", "") == "unit" and tr.get("ctx", []) == ["home_a"], "a trace is read with the profile cards")
	var aug: Dictionary = _item(none, "augur:2")
	check(aug.get("ids", []) == ["aug", "loc2"], "an Augur reading takes that day's sightings, and no other day's (%s)" % str(aug.get("ids", [])))
	# Two readings of one day share its sightings, whatever the card order; work schedules are
	# context, and are enough on their own (Codex, #144).
	var by2: Dictionary = by_id.duplicate()
	by2["aug_b"] = {"id": "aug_b", "kind": "report", "role": "augur", "source": "g", "observed_at": {"day": 2, "phase": "afternoon"}, "data": {}}
	by2["aug4"] = {"id": "aug4", "kind": "report", "role": "augur", "source": "f", "observed_at": {"day": 4, "phase": "afternoon"}, "data": {}}
	by2["work_c"] = {"id": "work_c", "kind": "context", "context_kind": "work", "subject": "c", "data": {"work_phases": [1], "loc": ""}}
	for order in [held + ["aug_b", "aug4", "work_c"], ["aug_b", "aug4", "work_c"] + held]:
		var two: Array = Connections.items(by2, order, people, "none")
		var day2: Dictionary = _item(two, "augur:2")
		check(_once(two, order), "two Augur readings: every held card in exactly one item")
		check("aug" in day2.get("ids", []) and "aug_b" in day2.get("ids", []) and "loc2" in day2.get("ids", []), "both of day 2's Augur readings are read with its sightings (%s)" % str(day2.get("ids", [])))
		check("work_c" in day2.get("ctx", []), "known work schedules are the Augur item's context")
		check(_item(two, "augur:4").get("ids", []) == ["aug4"] and "work_c" in _item(two, "augur:4").get("ctx", []), "a day with work schedules but no sightings still makes an Augur item")
	var psy: Dictionary = _item(none, "psychologist:psy")
	check(psy.get("ids", []) == ["psy", "st1"], "a Psychologist reading takes its statements that aren't already in a night, and no claim (%s)" % str(psy.get("ids", [])))
	for id in ["read", "claim_a", "claim_f", "secret_e", "home_a", "loc3", "log"]:
		check(_item(none, id).get("kind", "") == "card", "%s counts alone" % id)
	check(none.all(func(it): return it.kind not in Connections.ALWAYS_ON), "no declaration: no always-on connection")

	var walker: Array = Connections.items(by_id, held, people, "walker")
	var mv: Dictionary = _item(walker, "movement")
	check(_once(walker, held), "walker: every held card is in exactly one item")
	check(mv.get("ids", []) == ["s1", "al1", "lamp1", "guard1", "conf1", "s2", "tr"], "walker: every night and the trace are one movement connection (%s)" % str(mv.get("ids", [])))
	check(not walker.any(func(it): return it.key.begins_with("night:") or it.key.begins_with("trace:")), "walker: no night or trace stands alone")
	check("home_a" in mv.get("ctx", []) and "claim_a" in mv.get("ctx", []) and "secret_e" in mv.get("ctx", []), "walker: profiles and the named people's claims and secrets are its context")

	var hexer: Array = Connections.items(by_id, held, people, "hexer")
	check(_once(hexer, held), "hexer: every held card is in exactly one item, the day connection aside")
	check(_item(hexer, "night:1").get("ids", []) == n1.get("ids", []) and _item(hexer, "movement").is_empty(), "hexer: each night by itself, as with no declaration")
	var day: Dictionary = _item(hexer, "day")
	check(day.get("kind", "") == "day" and day.get("ids", []) == ["ev1", "loc2", "loc3", "log"], "hexer: day logs, daytime sightings and evening cards are the day connection (%s)" % str(day.get("ids", [])))
	check(day.get("ctx", []) == ["home_a"], "hexer: the day connection is read with the profile cards")
	check(Connections.items(by_id, held.filter(func(id): return by_id[id].kind not in Connections.DAY_KINDS), people, "hexer").all(func(it): return it.kind != "day"), "hexer: no day cards, no day connection")


func _town_hall_pairing() -> void:
	var people: Array = ["a", "b", "c", "d"]
	var cards: Array = [
		{"id": "th1", "kind": "town_hall", "data": {"roles": ["medium", "psychologist"]}},
		{"id": "cl_a", "kind": "claim", "source": "a", "role": "medium"},
		{"id": "cl_b", "kind": "claim", "source": "b", "role": "psychologist"},
		{"id": "cl_c", "kind": "claim", "source": "c", "role": "seer"},
		{"id": "rd_d", "kind": "report", "role": "dowser", "source": "d", "data": {"group": ["a", "c"], "yes": false, "block": "market"}},
	]
	var by_id: Dictionary = {}
	var held: Array = []
	for c in cards:
		by_id[c.id] = c
		held.append(c.id)
	held.sort()
	_partners(by_id, people, "th1", "cl_a", "cl_c")
	var its: Array = Connections.items(by_id, held, people, "none")
	check(_once(its, held), "town_hall: every held card sits in exactly one item")
	var th_it: Dictionary = _item(its, "town_hall:th1")
	check(not th_it.is_empty() and th_it.get("kind", "") == "unit", "town_hall: forms a built-in unit item")
	check("th1" in th_it.get("ids", []) and "cl_a" in th_it.get("ids", []) and "cl_b" in th_it.get("ids", []), "town_hall: pairs the record with both matching claims (%s)" % str(th_it.get("ids", [])))
	check(not ("cl_c" in th_it.get("ids", [])), "town_hall: leaves unrelated claims out of the unit")
	check("rd_d" in th_it.get("ctx", []), "town_hall: includes other non-night readings naming a claimant as context")
	# Put to them in the player's case, the record is read beside every claim they hold (Michael, Dec 28), even with nobody claiming its two gifts.
	var told: Dictionary = _item(Connections.items(by_id, held, people, "none", false, ["th1"]), "town_hall:th1")
	check(told.get("ids", []) == th_it.get("ids", []) and "cl_c" in told.get("ctx", []) and "rd_d" in told.get("ctx", []), "town_hall: a presented record is read beside the other claims too, and nothing it was read with is lost (%s)" % str(told.get("ctx", [])))
	var others: Array = held.filter(func(id): return not id in ["cl_a", "cl_b"])
	check(_item(Connections.items(by_id, others, people, "none"), "town_hall:th1").is_empty(), "town_hall: with nobody claiming either gift, a record nobody presented is a card by itself")
	var alone: Dictionary = _item(Connections.items(by_id, others, people, "none", false, ["th1"]), "town_hall:th1")
	check(alone.get("ids", []) == ["th1"] and alone.get("ctx", []) == ["cl_c"], "town_hall: a presented one is read beside whatever's been claimed (%s)" % str(alone.get("ctx", [])))
	check(_once(Connections.items(by_id, held, people, "none", false, ["th1"]), held), "town_hall: and every held card still counts once")
	var cases: Array = [{"presenter": "player", "cards": ["th1", "cl_a"]}, {"presenter": "b", "cards": ["th1"]}]
	check(Connections.records_presented(by_id, cases) == ["th1"] and Connections.records_presented(by_id, cases.slice(1)).is_empty(), "town_hall: only the player's cases present a record that way, not a nomination's")
	# End-to-end: a listener holding both claims who receives only the Town Hall record
	# falsifies the surviving claimant when the other claimant is a Demon victim.
	# Both claims are legal. Give the victim the actual Medium gift and
	# the Demon an out-of-play Psychologist bluff (Michael, Dec 13).
	var sc = ScriptDef.default_script()
	sc.forced = ["warden", "medium"]
	sc.forced_bluffs = ["psychologist"]
	var pick := func(game) -> Dictionary:
		var listener = game.w.living_with_role("warden")
		var victim = game.w.living_with_role("medium")
		if listener == null or victim == null or not listener.info_log.is_empty():
			return {}
		return {"listener": listener, "victim": victim}
	if not sc.ok(10):
		check(false, str(sc.check(10).errors))
		return
	var deal := Seeds.search_deal(pick, 10, Seeds.SEEDS_FROM, 12, sc)
	if deal.is_empty():
		check(false, "no Warden and Medium on a Psychologist bluff script in 12 deals")
		return
	var g = deal.g
	var w = g.w
	var listener = deal.listener
	var victim = deal.victim
	var faker = w.demon()
	victim.alive = false
	victim.death_day = 1
	w.public_event("demon_death", [victim.id], "town")
	MindLedger.hear_claim(w, listener, victim.id, "medium", 1.0, "public")
	MindLedger.hear_claim(w, listener, faker.id, "psychologist", 1.0, "public")
	Mind.refresh_beliefs(w, listener, "baseline before town hall")
	var before_susp: float = float(listener.suspicion[faker.id])
	var c_th: int = GameBoard.add_card(g, {"kind": "town_hall", "subject": [], "roles": ["medium", "psychologist"], "source": "player", "day": 2, "phase": C.MORNING, "text": "Town Hall: one of Medium or Psychologist is in play."})
	var ded_n: int = GameBoard.file_deduction(g, {"type": "evil", "a": faker.id}, [c_th])
	GamePresentation._evaluate_deduction(g, listener, g.board[ded_n - 1], 1.0, false)
	var after_susp: float = float(listener.suspicion[faker.id])
	check(after_susp > before_susp + 0.35, "town_hall: presenting a Town Hall card against pre-held claims sharply raises standing suspicion of the falsified claimant (%.3f -> %.3f)" % [before_susp, after_susp])


## A belief refresh for one NPC, from scratch (the switches below are test statics, which
## the caches don't all key on).
func _proposal(g, n) -> Dictionary:
	g._workshop_evaluations.erase(n.id + ":good")
	Caches.clear_all()
	LiveActivity.cache.clear()
	var was_defer: bool = g.w.defer_beliefs
	g.w.defer_beliefs = false
	Mind.refresh_beliefs(g.w, n, " (test)")
	g.w.defer_beliefs = was_defer
	return g._workshop_evaluations.get(n.id + ":good", {}).get("proposal", {}).duplicate(true)


func _adds_up(c: Dictionary) -> bool:
	for id in c.posterior:
		var total: float = float(c.core.lean.get(id, 0.0))
		for it in c.items:
			total += float(it.lean.get(id, 0.0))
		# Stored cases (NPC nominations are among them).
		total += float(c.get("cases", {}).get("lean", {}).get(id, 0.0))
		# And the cost of a reading withheld when asked (Connections.withheld).
		total += float(c.get("withheld", {}).get("lean", {}).get(id, 0.0))
		# And a claimant the Demon passed over (Connections.spared; Michael, Dec 13).
		total += float(c.get("spared", {}).get("lean", {}).get(id, 0.0))
		var settled: bool = c.baseline[id] <= Connections.FIXED or c.baseline[id] >= 1.0 - Connections.FIXED
		var want: float = c.baseline[id] if settled else Connections.chance(Connections.logit(c.baseline[id]) + total + float(c.shift))
		if c.core.proved.has(id):
			want = float(c.core.proved[id])
		if absf(want - float(c.posterior[id])) > 1e-9:
			return false
	return true


## The three readings of movement on one real state: a script with both kinds of Demon.
## "Adds up" includes the stored cases' lean: NPC nominations are stored cases.
func _rows_in_game() -> void:
	var sc = ScriptDef.default_script()
	sc.demons = ["demon", "daykiller"]
	sc.forced = sc.forced.filter(func(r): return not r in sc.demons) + ["daykiller"]
	if not sc.ok(7):
		check(false, str(sc.check(7).errors))
		return
	var deal := Seeds.search(3, func(_g): return {"meeting": true}, 7, Seeds.SEEDS_FROM, 12, sc)
	if deal.is_empty():
		check(false, "no day-three meeting on the two-kind script within 12 deals")
		return
	var g = deal.g
	var listeners: Array = g.w.living().filter(func(n): return not n.is_evil())
	var nights := 0
	var movement := 0
	var day_items := 0
	for stage in ["none", "hexer", "walker"]:
		if stage == "hexer":
			GameMeeting._meeting_command(g, "declare", "hexer")
			check(g.w.declared_demon_type == "hexer", "the town declares a Hexer")
		elif stage == "walker":
			# The developer stand-in for a declaration (a real change waits a day).
			LiveActivity.declared_demon_type = "walker"
		for n in listeners:
			var p: Dictionary = _proposal(g, n)
			if not p.has("connections"):
				check(false, "%s: missing %s judgement" % [n.id, stage])
				continue
			var c: Dictionary = p.connections
			var tag: String = "%s, %s" % [stage, n.id]
			check(c.row == stage, "%s: movement is read as \"%s\"" % [tag, stage])
			var by_kind: Dictionary = {}
			var held: Array = []
			for it in c.items:
				by_kind[it.kind] = int(by_kind.get(it.kind, 0)) + 1
				if it.kind != "day":
					held.append_array(it.cards)
			var cards_by_id: Dictionary = {}
			for card in g._workshop_plans.get(n.id + ":good", {}).get("prepared", {}).get("view", {}).get("cards", []):
				cards_by_id[card.id] = card
			var night_units: int = c.items.filter(func(it): return it.key.begins_with("night:")).size()
			var has_night: bool = held.any(func(id): return cards_by_id.has(id) and (cards_by_id[id].kind in Connections.NIGHT_KINDS or (cards_by_id[id].kind == "report" and str(cards_by_id[id].get("role", "")) in Connections.NIGHT_ROLES)) and int(cards_by_id[id].get("night", -1)) >= 0)
			var has_day: bool = held.any(func(id): return cards_by_id.has(id) and cards_by_id[id].kind in Connections.DAY_KINDS)
			match stage:
				"none":
					check(int(by_kind.get("movement", 0)) + int(by_kind.get("day", 0)) == 0 and (night_units > 0) == has_night, "%s: each night by itself, and no always-on connection (%d nights)" % [tag, night_units])
					nights += night_units
				"hexer":
					check(int(by_kind.get("movement", 0)) == 0 and (night_units > 0) == has_night and (int(by_kind.get("day", 0)) == 1) == has_day, "%s: nights by themselves, and one day connection when day cards are held (%d nights, %d day)" % [tag, night_units, int(by_kind.get("day", 0))])
					day_items += int(by_kind.get("day", 0))
				"walker":
					check(night_units == 0 and int(by_kind.get("day", 0)) == 0 and (int(by_kind.get("movement", 0)) == 1) == has_night, "%s: one movement connection, and no night alone" % tag)
					movement += int(by_kind.get("movement", 0))
			check(_adds_up(c), "%s: each chance is the baseline plus every item's lean and the core's, plus the common shift" % tag)
	LiveActivity.declared_demon_type = ""
	check(LiveActivity.hex_factor_enabled, "the Hexer factor is left on after the model's judgements")
	check(nights > 0 and movement > 0 and day_items > 0, "the game exercises nights (%d) and the movement connection (%d); day connections: %d" % [nights, movement, day_items])


func _lift(effect: Dictionary, person: String) -> float:
	return float(effect.with[person]) - float(effect.without[person])


func _contest(fc: Dictionary, by, enabled: bool) -> Dictionary:
	LiveActivity.sighter_contests_enabled = enabled
	var sg: String = fc.teller.id
	var sub: String = fc.listener.id
	var result := {}
	for listener in [sub, by.id]:
		Caches.clear_all()
		LiveActivity.cache.clear()
		var eff := Seeds.cards_effect(fc.g, listener, [sg, sub], fc.match_card)
		if eff.get("dropped", 0) != 1 or not eff.item_with.has(sg):
			check(false, "%s: %s must weigh exactly one frame" % [fc.label, listener])
			return {}
		if eff.with[sg] < 0.0 or eff.without[sg] < 0.0:
			check(false, "%s: %s missing teller posterior" % [fc.label, listener])
			return {}
		result[listener] = eff
	return result


func _frame() -> void:
	var fc := SightingCase.build("street", check)
	if fc.is_empty():
		return
	var sg: String = fc.teller.id
	var sub: String = fc.listener.id
	var witnesses: Array = fc.g.w.living_good().filter(func(n): return n.id != sub)
	if witnesses.is_empty():
		check(false, "missing independent witness")
		return
	var by = witnesses[0]
	SightingCase.hear_home_alibi(fc.g, by.id, sub, 1)
	Connections.force_row = "none"
	var on := _contest(fc, by, true)
	var off := _contest(fc, by, false)
	LiveActivity.sighter_contests_enabled = true
	if on.is_empty() or off.is_empty():
		return
	# The core can regroup. Check direction within the night for #139, and
	# compare lifts across contest settings. The bystander directions follow below.
	var night := float(on[sub].item_with[sg]) - float(on[sub].item_without.get(sg, 0.0))
	check(night > 0.0, "#139: home subject weighs the false sighting against the teller (%+.4f)" % night)
	check(_lift(on[sub], sg) > _lift(off[sub], sg), "#139: contest raises subject's lift on teller")
	check(on[by.id].item_with.has(sub) and off[by.id].item_with.has(sub), "a real bystander weighs the delivered street frame in both modes")


# A bystander with unrelated knowledge can shift suspicion to a third person.
# Isolate #135 on the public facts from test_sighter_contest, through the full
# Connections refresh, including the common shift. No private role information.
func _bystander() -> void:
	var view := SightingCase.bystander_view()
	var listener := {"id": "b", "knowledge": {"self": "b", "good": ["b"], "own_reports": [], "own_outings": {"1": false}}}
	var question := {"id": "contest", "cards": [], "conclusion": {"type": "evil", "target": "c", "at": "Original alignment"},
		"positions": {}, "answers": {}, "temporal_positions": []}
	var lifts := []
	for enabled in [true, false]:
		LiveActivity.sighter_contests_enabled = enabled
		Caches.clear_all()
		LiveActivity.cache.clear()
		var alone := Connections.refresh(view, question, listener, ["home"])
		var both := Connections.refresh(view, question, listener, ["home", "seen"])
		if alone.impossible or both.impossible or both.items.size() != 1 or both.items[0].cards.size() != 2:
			check(false, "the bystander must weigh a possible pair in one night")
			return
		lifts.append({"teller": both.posterior.c - alone.posterior.c, "subject": both.posterior.a - alone.posterior.a})
		if enabled:
			var seen := Connections.refresh(view, question, listener, ["seen"])
			var mismatch := Connections.refresh(view, question, listener, ["seen", "earlier"])
			# Follow the report itself across regrouping. Item keys can change.
			var matched: Array = mismatch.items.filter(func(it): return "seen" in it.cards)
			if seen.impossible or mismatch.impossible or seen.items.size() != 1 or alone.items.size() != 1 or matched.size() != 1:
				check(false, "each isolated card and mismatched pair must be judged")
				return
			var single: Dictionary = seen.items[0].lean
			check(mismatch.items.size() == 2 and matched[0].cards == ["seen"] and matched[0].lean == single,
				"another night's account leaves the sighting's own lean unchanged")
			for id in ["a", "c"]:
				var joint := float(both.items[0].lean.get(id, 0.0))
				var separate := float(single.get(id, 0.0)) + float(alone.items[0].lean.get(id, 0.0))
				check(absf(joint - separate) > 0.000001, "%s: paired night lean differs from adding isolated leans (%+.5f)" % [id, joint - separate])
	check(lifts[0].teller > lifts[1].teller, "#135: bystander blames teller more with contest (%+.5f vs %+.5f)" % [lifts[0].teller, lifts[1].teller])
	check(lifts[0].subject < lifts[1].subject, "#135: bystander blames subject less with contest (%+.5f vs %+.5f)" % [lifts[0].subject, lifts[1].subject])


func _fixes_inside_a_night() -> void:
	_frame()
	Connections.force_row = "none"
	_bystander()
	LiveActivity.sighter_contests_enabled = true
	Caches.clear_all()
	LiveActivity.cache.clear()
	Connections.force_row = ""
	var fc := SightingCase.build("relay", check)
	if fc.is_empty():
		return
	Connections.force_row = "none"
	var sg: String = fc.teller.id
	var eff := Seeds.cards_effect(fc.g, fc.listener.id, [sg], fc.match_card, Seeds.recast_firsthand.bind(sg))
	if eff.get("dropped", 0) != 1 or not eff.item_with.has(sg) or not eff.item_recast.has(sg):
		check(false, "expected a weighed Medium relay and its firsthand control")
		return
	check(eff.item_with[sg] > eff.item_without.get(sg, 0.0), "invented relay raises the relayer's night lean")
	check(eff.without[sg] >= 0.0 and _lift(eff, sg) > 0.0, "invented relay raises overall suspicion")
	check(eff.item_with[sg] >= eff.item_recast[sg] - 0.000001, "relay carries at least the firsthand lean without an honest broken-gift route")
