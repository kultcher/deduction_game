## Passing on hides the source (Michael, Nov 28):
##   - NPC to NPC: a relayed reading reaches the listener as an unnamed account, kept without
##     the reader's id, weighed by trust in the teller (Tuning.Social.RELAY_PRIVATE_SCALE); the
##     listener learns nothing of who holds the gift. A dead reader's reading stays named;
##   - heard later by name, the unnamed hearing folds into the named reading (no double count);
##   - to the player: gossip passes readings, sightings and claims on with the source unnamed;
##   - "have you heard of a <gift>?" and "are you the <gift>?" answer by tiers of openness
##     (ROLE_WILLING_THRESHOLD, RELAY_TIER_SOURCE, RELAY_TIER_BOTH); a wrong "are you the
##     <gift>?" gets the plain deflection and tells nothing of it (Michael, Dec 12, option 2);
##   - an evil NPC passes such things on only now and then (EVIL_RELAY_SURFACE), never a
##     reading pointing at the Demon;
##   - asked about a living someone, an NPC keeps their private claim; about the dead, it tells.
##   godot --headless --path . --script res://tools/test_hidden_sources.gd
extends SceneTree

const Game = preload("res://game/game.gd")
const C = preload("res://sim/content.gd")
const Mind = preload("res://sim/mind.gd")
const Social = preload("res://sim/social.gd")
const Gifts = preload("res://sim/gifts.gd")
const Tuning = preload("res://sim/tuning.gd")
const GameBoard = preload("res://game/game_board.gd")
const Canvas = preload("res://game/workshop_canvas.gd")

var checks = 0
var fails = 0

func _check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1
		push_error(label)

func _world(sd: int, day: int = 2):
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(sd, 10)
	g.w.day = day
	return g.w

## A good reader with a reading, a good teller who heard it from them, a good listener.
func _trio(w) -> Array:
	var goods: Array = w.living_good()
	for src in goods:
		var es: Array = src.info_log.filter(func(e): return not e.get("shared", false) and str(e.get("role", "")) == src.role and not Gifts.implicated(e).is_empty())
		if es.is_empty():
			continue
		var e: Dictionary = es[0]
		# A listener that doesn't already hold the reading, or the reader's claim.
		var rest: Array = goods.filter(func(m): return m != src and not m.known_claims.has(src.id) and not m.ledger.has(Mind.info_eid(src.id, e)))
		if rest.size() < 2:
			continue
		return [src, rest[0], rest[1], e]
	return []

func _reading_item(src, e: Dictionary, relay: bool) -> Dictionary:
	var key: String = "reading:%d:%s" % [int(e["day"]), str(e["role"])]
	return {"kind": "reading", "entry": e, "about": "", "from": src.id, "key": ("relay:" + key) if relay else key, "relay": relay}

func _init() -> void:
	_npc_to_npc()
	_sightings()
	_attribution()
	_board()
	_to_player()
	_tiers()
	_evil()
	_people()
	print("Hidden sources: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

func _npc_to_npc() -> void:
	var cases := 0
	var hidden := true
	var weight_ok := true
	var dead_named := true
	var folded := true
	var one_receipt := true
	var named_after := 0
	var named_kept := true
	var two_tellers := 0
	for sd in range(9000, 9030):
		var w = _world(sd)
		var t: Array = _trio(w)
		if t.is_empty():
			continue
		cases += 1
		var src = t[0]
		var teller = t[1]
		var l = t[2]
		var e: Dictionary = t[3]
		Social._deliver(w, src, teller, _reading_item(src, e, false))
		l.npc_trust[teller.id] = 0.5
		Social._deliver(w, teller, l, _reading_item(src, e, true))
		var a_eid: String = Mind.anon_reading_eid(e)
		var named_eid: String = Mind.info_eid(src.id, e)
		hidden = hidden and not l.known_claims.has(src.id) and l.ledger.has(a_eid) and not l.ledger.has(named_eid) and not a_eid.contains(src.id) \
			and l.hearsay.any(func(h): return h.get("anon", false))
		weight_ok = weight_ok and absf(float(l.ledger[a_eid]["weight"]) - minf(Tuning.Social.HEARSAY_WEIGHT_CAP, Tuning.Social.RELAY_PRIVATE_SCALE * 0.5)) < 0.001
		# A second teller passes on the same reading: still one account, one receipt (Codex on #613).
		var others: Array = w.living_good().filter(func(m): return m not in [src, teller, l])
		if not others.is_empty():
			var t2b = others[0]
			Social._deliver(w, src, t2b, _reading_item(src, e, false))
			l.npc_trust[t2b.id] = 0.5
			Social._deliver(w, t2b, l, _reading_item(src, e, true))
			two_tellers += 1
			var recs: Dictionary = l.ledger.get(a_eid, {}).get("meta", {}).get("workshop_receipts", {})
			one_receipt = one_receipt and recs.size() == 1 and recs.values()[0].get("provenance_paths", []).size() >= 2
		# The reader tells them directly: one reading, now named.
		l.npc_trust[src.id] = 0.5
		Social._deliver(w, src, l, _reading_item(src, e, false))
		folded = folded and l.ledger.has(named_eid) and not l.ledger.has(a_eid)
		# Held by name, then passed on privately again: one named receipt, no unnamed copy (Codex on #613).
		var more: Array = w.living_good().filter(func(m): return m not in [src, teller, l] and not m.ledger.has(named_eid))
		if not more.is_empty():
			var t3 = more[-1]
			Social._deliver(w, src, t3, _reading_item(src, e, false))
			l.npc_trust[t3.id] = 0.5
			Social._deliver(w, t3, l, _reading_item(src, e, true))
			named_after += 1
			var nrec: Dictionary = l.ledger.get(named_eid, {}).get("meta", {}).get("workshop_receipts", {})
			named_kept = named_kept and not l.ledger.has(a_eid) and nrec.size() == 1 and not nrec.values()[0].get("anonymous", false)
		# A dead reader's reading, passed on, stays named.
		var w2 = _world(sd)
		var t2: Array = _trio(w2)
		var src2 = t2[0]
		var teller2 = t2[1]
		var l2 = t2[2]
		Social._deliver(w2, src2, teller2, _reading_item(src2, t2[3], false))
		src2.alive = false
		Social._deliver(w2, teller2, l2, _reading_item(src2, t2[3], true))
		dead_named = dead_named and l2.known_claims.has(src2.id) and l2.ledger.has(Mind.info_eid(src2.id, t2[3]))
	print("NPC-to-NPC relay cases: %d" % cases)
	_check(cases >= 10 and hidden, "a relayed reading reaches the listener unnamed: no claim recorded, kept without the reader's id")
	_check(weight_ok, "weighed by trust in the teller alone, RELAY_PRIVATE_SCALE x trust (about half a first-hand reading)")
	_check(two_tellers >= 5 and one_receipt, "the same reading passed on by two tellers stays one unnamed account: one receipt, both routes kept")
	_check(folded, "heard later from the reader by name, the unnamed hearing folds into one named reading")
	_check(named_after >= 5 and named_kept, "a reading held by name, passed on again in private, stays one named receipt")
	_check(dead_named, "a dead reader's reading, passed on, stays named")

## A sighting passed on, and the same one heard from the one who saw it, either way round:
## always one account in the listener's ledger (CI on #613).
func _sightings() -> void:
	var cases := 0
	var one_after := true
	var one_before := true
	var unnamed_ok := true
	var below_named := true
	var capped := true
	for sd in range(9050, 9070):
		var w = _world(sd)
		var goods: Array = w.living_good()
		if goods.size() < 4:
			continue
		var src = goods[0]
		var teller = goods[1]
		var l = goods[2]
		var about: String = w.living().filter(func(x): return x not in [src, teller, l])[0].id
		var sight = {"kind": "sighting", "about": about, "block": "square", "day": 1, "from": src.id, "key": "sighting:%s:1" % about}
		var relayed = sight.duplicate(true)
		relayed.relay = true
		relayed.key = "relay:" + sight.key
		for n in [teller, l]:
			n.ledger = {}
		cases += 1
		# Named first, then passed on: recognised.
		Social._deliver(w, src, l, sight)
		Social._deliver(w, src, teller, sight)
		Social._deliver(w, teller, l, relayed)
		one_after = one_after and l.ledger.keys().filter(func(k): return str(k).begins_with("heard:")).size() == 1
		# Unnamed, it counts for less than from its witness, however trusted the teller (Michael,
		# Dec 10: it was stored doubled, at full strength from ordinary trust).
		for trust in [0.5, 0.9]:
			l.ledger = {}
			l.npc_trust[teller.id] = trust
			l.npc_trust[src.id] = trust
			Social._deliver(w, teller, l, relayed)
			var unnamed: float = _heard_weight(l)
			Social._deliver(w, src, l, sight)
			below_named = below_named and unnamed > 0.0 and unnamed < _heard_weight(l)
			if trust == 0.5:
				unnamed_ok = unnamed_ok and absf(unnamed - minf(Tuning.Social.HEARSAY_WEIGHT_CAP, Tuning.Social.RELAY_PRIVATE_SCALE * trust)) < 0.001
			else:
				capped = capped and unnamed <= Tuning.Social.HEARSAY_WEIGHT_CAP + 0.001
		# Passed on first, then named: folded.
		var l2 = goods[3]
		l2.ledger = {}
		Social._deliver(w, teller, l2, relayed)
		var anon_first: bool = l2.ledger.keys().any(func(k): return str(k).begins_with("heard:anon:"))
		Social._deliver(w, src, l2, sight)
		var hk: Array = l2.ledger.keys().filter(func(k): return str(k).begins_with("heard:"))
		one_before = one_before and anon_first and hk.size() == 1 and not str(hk[0]).begins_with("heard:anon:")
	_check(cases >= 10 and one_after, "a sighting already heard from its witness, passed on again, is that same account")
	_check(one_before, "a sighting heard unnamed, then from its witness, folds into one named account")
	_check(unnamed_ok, "a sighting passed on unnamed is weighed by trust in the teller alone, RELAY_PRIVATE_SCALE x trust")
	_check(capped, "and never above HEARSAY_WEIGHT_CAP")
	_check(below_named, "it counts for less than the same sighting from its witness")

## The weight of the one sighting account `l` holds, or 0.
func _heard_weight(l) -> float:
	for k in l.ledger:
		if str(k).begins_with("heard:"):
			return float(l.ledger[k]["weight"])
	return 0.0

## Codex on #613: a falsehood passed on unnamed never turns the listener against the hidden
## source; and a reading heard unnamed, then from its reader, is told as the reader's.
func _attribution() -> void:
	var cases := 0
	var spared := true
	var control := true
	for sd in range(9060, 9080):
		var w = _world(sd)
		var goods: Array = w.living_good()
		if goods.size() < 4:
			continue
		var src = goods[0]
		var teller = goods[1]
		var l = goods[2]
		l.history[w.time_key(1, C.NIGHT)] = "home:" + str(l.home_block)
		var sight = {"kind": "sighting", "about": l.id, "block": "square", "day": 1, "from": src.id, "key": "sighting:%s:1" % l.id}
		var relayed = sight.duplicate(true)
		relayed.relay = true
		relayed.key = "relay:" + sight.key
		l.npc_trust[src.id] = 0.6
		var before: float = float(l.npc_trust[src.id])
		Social._deliver(w, src, teller, sight)
		Social._deliver(w, teller, l, relayed)
		cases += 1
		spared = spared and absf(float(l.npc_trust.get(src.id, 0.5)) - before) < 0.0001
		# Control: told to its face, the same falsehood costs the source.
		Social._deliver(w, src, l, sight)
		control = control and float(l.npc_trust.get(src.id, 0.5)) < before
	_check(cases >= 10 and spared, "a false sighting of the listener passed on unnamed costs the hidden source nothing")
	_check(control, "(control) the same falsehood told to its face does")
	var named_cases := 0
	var named_ok := true
	for sd in range(9200, 9220):
		var a = _asked(sd, {"discretion": 0.0, "trust": 1.0, "pressure": 0.3})
		if a == null:
			continue
		var w = a[0]
		var n = a[1]
		var src = a[2]
		var e: Dictionary = a[3]
		# Rebuild: heard unnamed first, then from the reader.
		n.hearsay = n.hearsay.filter(func(h): return str(h.get("kind", "")) != "reading")
		n.ledger.erase(Mind.info_eid(src.id, e))
		n.known_claims.erase(src.id)
		var others: Array = w.living_good().filter(func(m): return m not in [src, n])
		var t = others[0]
		Social._deliver(w, src, t, _reading_item(src, e, false))
		n.npc_trust[t.id] = 0.6
		Social._deliver(w, t, n, _reading_item(src, e, true))
		n.npc_trust[src.id] = 0.6
		Social._deliver(w, src, n, _reading_item(src, e, false))
		var r: Dictionary = Social.answer_about_role(w, n, src.role)
		named_cases += 1
		named_ok = named_ok and r.get("facts", []).any(func(f): return str(f.get("kind", "")) == "info" and not f.get("anonymous", false) and str(f.get("source", "")) == src.id)
	_check(named_cases >= 5 and named_ok, "a reading heard unnamed, then from its reader, is told at tier 3 as the reader's")

## Codex on #613: the player's board keeps one card per reading. Told unnamed, then named, the
## card is upgraded in place; told named, then unnamed, it's one card heard twice.
func _board() -> void:
	var cases := 0
	var upgraded := true
	var kept := true
	var ambiguous := true
	var two_anon := true
	var filed_ok := true
	for sd in range(9100, 9120):
		var g = Game.new()
		g.detailed_logging = false
		g.new_case(sd, 10)
		g.w.day = 2
		var t: Array = _trio(g.w)
		if t.is_empty():
			continue
		var src = t[0]
		var teller = t[1]
		var e: Dictionary = t[3]
		var anon: Dictionary = Social.anon_reading_fact(g.w, teller, src, e)
		var named: Dictionary = Mind.info_fact(g.w, src, e)
		named["via"] = teller.id
		named["text"] = "Via %s: " % teller.name + named["text"]
		var before: int = g.board.size()
		var n1: int = GameBoard.add_card(g, anon)
		var filed_id: String = str(Mind.WorkshopLedger.Evidence.normalize_card(g.board[n1 - 1]).id)
		var n2: int = GameBoard.add_card(g, named)
		# A case filed on the unnamed card still finds it, now named (Codex on #613).
		var sup: Dictionary = Canvas.supports(g, {"cards": [filed_id]})
		filed_ok = filed_ok and sup.issues.is_empty() and sup.numbers == [n1]
		cases += 1
		upgraded = upgraded and n1 == n2 and g.board.size() == before + 1 and str(g.board[n1 - 1].get("source", "")) == src.id \
			and not g.board[n1 - 1].get("anonymous", false)
		# The other way round: named first, then unnamed.
		var g2 = Game.new()
		g2.detailed_logging = false
		g2.new_case(sd, 10)
		var b2: int = g2.board.size()
		var m1: int = GameBoard.add_card(g2, named)
		var m2: int = GameBoard.add_card(g2, anon)
		kept = kept and m1 == m2 and g2.board.size() == b2 + 1 and str(g2.board[m1 - 1].get("source", "")) == src.id
		# Two tellers' unnamed copies: one card, and naming the reader upgrades it (Codex on #613).
		var g4 = Game.new()
		g4.detailed_logging = false
		g4.new_case(sd, 10)
		var b4: int = g4.board.size()
		var other_t = g4.w.living_good().filter(func(m): return m.id not in [src.id, teller.id])[0]
		var anon2: Dictionary = Social.anon_reading_fact(g4.w, other_t, g4.w.by_id[src.id], e)
		var a1: int = GameBoard.add_card(g4, anon)
		var a2: int = GameBoard.add_card(g4, anon2)
		var a3: int = GameBoard.add_card(g4, named)
		two_anon = two_anon and a1 == a2 and a2 == a3 and g4.board.size() == b4 + 1 and str(g4.board[a1 - 1].get("source", "")) == src.id
		# Two named readers who read alike: an unnamed copy joins neither (Herald on #613).
		var g3 = Game.new()
		g3.detailed_logging = false
		g3.new_case(sd, 10)
		var b3: int = g3.board.size()
		var twin: Dictionary = named.duplicate(true)
		twin["source"] = teller.id
		twin["text"] = "Twin: " + str(named["text"])
		var k1: int = GameBoard.add_card(g3, named)
		var k2: int = GameBoard.add_card(g3, twin)
		var k3: int = GameBoard.add_card(g3, anon)
		ambiguous = ambiguous and k1 != k2 and k3 != k1 and k3 != k2 and g3.board.size() == b3 + 3
	_check(cases >= 5 and upgraded, "on the player's board, a reading told unnamed and then named is one card, now named")
	_check(kept, "told named and then unnamed, it stays one named card")
	_check(filed_ok, "a Workshop case filed on the unnamed card still finds it once the card is upgraded")
	_check(ambiguous, "read alike by two named readers, an unnamed copy joins neither")
	_check(two_anon, "the same reading passed on unnamed by two tellers is one card, upgraded once its reader is named")

func _to_player() -> void:
	var r_cases := 0
	var r_ok := true
	for sd in range(9100, 9130):
		var w = _world(sd)
		var t: Array = _trio(w)
		if t.is_empty():
			continue
		var src = t[0]
		var teller = t[1]
		Social._deliver(w, src, teller, _reading_item(src, t[3], false))
		teller.known_secrets = {}
		var got: Dictionary = Social.gossip_item(w, teller)
		var f: Array = got.get("facts", []).filter(func(x): return str(x.get("kind", "")) == "info")
		if f.is_empty():
			continue
		r_cases += 1
		var said: String = " ".join(PackedStringArray(got["lines"].map(func(x): return str(x.get("statement", x.get("text", ""))) if x is Dictionary else str(x))))
		r_ok = r_ok and f[0].get("anonymous", false) and str(f[0].get("source", "x")) == "" and str(f[0].get("via", "")) == teller.id and not said.contains(src.name) and not str(f[0].get("text", "")).contains(src.name)
	print("gossip reading cases: %d" % r_cases)
	_check(r_cases >= 5 and r_ok, "gossip passes a reading on to the player with its reader unnamed: no name in the line, none on the card (its source blank), the teller kept")

## A listener who heard a reading from its reader, for asking the player's questions.
func _asked(sd: int, openness: Dictionary):
	var w = _world(sd)
	var t: Array = _trio(w)
	if t.is_empty():
		return null
	var src = t[0]
	var n = t[1]
	Social._deliver(w, src, n, _reading_item(src, t[3], false))
	for k in openness:
		if k == "trust":
			n.trust = openness[k]
		elif k == "pressure":
			n.pressure = openness[k]
		else:
			n.traits[k] = openness[k]
	return [w, n, src, t[3]]

func _said(r: Dictionary) -> String:
	return " ".join(PackedStringArray(r.get("lines", []).map(func(x): return str(x.get("statement", x.get("text", ""))) if x is Dictionary else str(x))))

func _tiers() -> void:
	var by_tier := {0: [], 1: [], 2: [], 3: []}
	var settings := {0: {"discretion": 1.0, "trust": 0.2, "pressure": 0.0}, 1: {"discretion": 0.4, "trust": 0.5, "pressure": 0.0},
		2: {"discretion": 0.2, "trust": 0.6, "pressure": 0.0}, 3: {"discretion": 0.0, "trust": 1.0, "pressure": 0.3}}
	for tier in settings:
		for sd in range(9200, 9220):
			var a = _asked(sd, settings[tier])
			if a == null:
				continue
			var w = a[0]
			var n = a[1]
			var src = a[2]
			var r: Dictionary = Social.answer_about_role(w, n, src.role)
			by_tier[tier].append([_said(r), r.get("facts", []), src])
	var ok0: bool = by_tier[0].size() >= 5 and by_tier[0].all(func(x): return x[0].contains("heard of them") and not x[0].contains(x[2].name) and x[1].is_empty())
	var ok1: bool = by_tier[1].size() >= 5 and by_tier[1].all(func(x): return not x[0].contains(x[2].name) and x[1].any(func(f): return f.get("anonymous", false) and str(f.get("kind", "")) == "info") \
		and not x[1].any(func(f): return str(f.get("source", "")) == x[2].id or str(f.get("text", "")).contains(x[2].name)))
	var ok2: bool = by_tier[2].size() >= 5 and by_tier[2].all(func(x): return x[0].contains(x[2].name) and not x[1].any(func(f): return str(f.get("kind", "")) == "info"))
	var ok3: bool = by_tier[3].size() >= 5 and by_tier[3].all(func(x): return x[0].contains(x[2].name) and x[1].any(func(f): return str(f.get("kind", "")) == "info" and not f.get("anonymous", false)))
	# Asked first at tier 0, then again once more open: the first answer used nothing up (Codex on #613).
	var later := 0
	var later_ok := true
	for sd in range(9200, 9220):
		var a = _asked(sd, settings[0])
		if a == null:
			continue
		var w = a[0]
		var n = a[1]
		var src = a[2]
		Social.answer_about_role(w, n, src.role)
		n.trust = 1.0
		n.pressure = 0.3
		n.traits.discretion = 0.0
		var r2: Dictionary = Social.answer_about_role(w, n, src.role)
		later += 1
		later_ok = later_ok and _said(r2).contains(src.name) and r2.get("facts", []).any(func(f): return str(f.get("kind", "")) == "info")
	_check(later >= 5 and later_ok, "asked at tier 0, then more openly: the fuller answer still comes")
	_check(ok0, "tier 0, having heard something: \"I've heard of them\", no name, no card")
	_check(ok1, "tier 1: the reading, its reader unnamed, on no card either")
	_check(ok2, "tier 2: who holds the gift, without the reading")
	_check(ok3, "tier 3: who, and what it showed")
	# "Are you the <gift>?" of someone who heard of it: the plain deflection, nothing of what it
	# heard (Michael, Dec 12, option 2); never "it isn't me" from the holder.
	var lead_ok := true
	var holder_ok := true
	var cases := 0
	for sd in range(9200, 9220):
		var a = _asked(sd, settings[1])
		if a == null:
			continue
		cases += 1
		var w = a[0]
		var n = a[1]
		var src = a[2]
		var r: Dictionary = Social.answer_is_role(w, n, src.role)
		var s: String = _said(r)
		lead_ok = lead_ok and not s.contains("not the") and not s.contains(src.name) and r.get("facts", []).is_empty()
		src.traits["privacy"] = 1.0
		src.trust = 0.0
		var r2: Dictionary = Social.answer_is_role(w, src, src.role)
		holder_ok = holder_ok and not _said(r2).contains("I'm not the")
	_check(cases >= 5 and lead_ok, "\"are you the <gift>?\" of someone who heard of it: the plain deflection, nothing of what it heard")
	_check(holder_ok, "the gift's holder, asked, never says it isn't")

func _evil() -> void:
	var told := 0
	var tries := 0
	var against_demon := false
	for sd in range(9300, 9400):
		var w = _world(sd)
		var t: Array = _trio(w)
		if t.is_empty():
			continue
		var src = t[0]
		var e: Dictionary = t[3]
		var ev = null
		for m in w.evil_team():
			if m.alive:
				ev = m
				break
		if ev == null:
			continue
		# Told to it the ordinary way: an evil listener keeps it in its intel, with who told it
		# (the access check, test_evil_access).
		ev.npc_trust[src.id] = 0.8
		Social._deliver(w, src, ev, {"kind": "reading", "entry": e, "about": "", "from": src.id, "key": "reading:%d:%s" % [int(e["day"]), str(e["role"])]})
		ev.traits.discretion = 0.0
		ev.trust = 1.0
		ev.pressure = 0.3
		var r: Dictionary = Social.answer_about_role(w, ev, src.role)
		var got: bool = r.get("facts", []).any(func(f): return str(f.get("kind", "")) == "info")
		tries += 1
		told += int(got)
		against_demon = against_demon or (got and str(w.demon_id) in Gifts.implicated(e))
	var p: float = float(told) / maxf(1, tries)
	print("evil NPCs asked, passing a heard reading on: %d of %d (%.2f; approved %.2f)" % [told, tries, p, Tuning.Social.EVIL_RELAY_SURFACE])
	_check(tries >= 30 and absf(p - Tuning.Social.EVIL_RELAY_SURFACE) < 0.15, "an evil NPC passes a heard reading on only now and then, at about EVIL_RELAY_SURFACE")
	_check(not against_demon, "and never one pointing at the Demon")

func _people() -> void:
	var cases := 0
	var living_kept := true
	var dead_told := true
	for sd in range(9400, 9440):
		var w = _world(sd)
		var goods: Array = w.living_good()
		var s = null
		var l = null
		for m in goods:
			if C.has_role_def(m.role):
				s = m
				break
		l = goods.filter(func(m): return m != s)[0]
		l.known_claims[s.id] = {"role": s.role, "readings": [], "via": s.id, "first_claimed_day": 1}
		l.traits.discretion = 0.0
		l.trust = 1.0
		l.pressure = 1.0
		cases += 1
		var op: Dictionary = Mind.answer_opinion(w, l, s)
		living_kept = living_kept and not op.get("facts", []).any(func(x): return str(x.get("kind", "")) == "claim" and s.id in x.get("subject", []))
		s.alive = false
		# The route the conversation takes for the dead (Codex on #613).
		var op_d: Dictionary = Mind.MindDialogue.answer_about_dead(w, l, s)
		dead_told = dead_told and op_d.get("facts", []).any(func(x): return str(x.get("kind", "")) == "claim" and s.id in x.get("subject", []))
	_check(cases >= 10 and living_kept, "asked about a living someone, an NPC keeps the private claim they made to it")
	_check(dead_told, "asked about the dead, it tells their claim, named")
