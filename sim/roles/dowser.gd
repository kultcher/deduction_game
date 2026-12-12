## Dowser role definition and simulation hooks.
##
## Shape: ROLE_AT_SITE (group_count mode: the first time each day the Dowser is out in a
## public area on a block with two or more others also out in public there, learns how
## many of them register as evil).
extends "res://sim/role_def.gd"


func _init() -> void:
	id = "dowser"
	display_name = "Dowser"
	align = "good"
	kind = "info"
	tags = ["ongoing_info", "evil_id"]
	day = true
	desc = "The first time each day the Dowser is out in public on a block with two or more others, learns how many of them are evil."
	shape = "ROLE_AT_SITE"
	site_mode = "group_count"
	site_group_key = "group"
	marked_registers = true
	min_gift_day = 1


func short_text(d: Dictionary, _src: String, nm: Callable) -> String:
	return "%d evil among %s" % [d.get("count", 0), ", ".join(PackedStringArray(group_of(d).map(nm)))]


func run_day_gift(w, dw, mind, _evil) -> void:
	if not dw.is_evil() and dw.dowsed_day != w.day:
		var dw_entry: Dictionary = generate_reading(w, dw, {"day_phase": true}, mind)
		if not dw_entry.is_empty():
			w._add_info(dw, dw_entry)
			mind.update_from_own_info(w)


func generate_reading(w, dw, ctx: Dictionary, _mind) -> Dictionary:
	if not ctx.get("day_phase", false) or dw.at_home():
		return {}
	var b: String = w.loc_block(dw.loc)
	if b == "":
		return {}
	var others: Array = w.living().filter(func(m): return m != dw and not m.at_home() and w.loc_block(m.loc) == b)
	if others.size() < 2:
		return {}
	dw.dowsed_day = w.day
	var ids: Array = others.map(func(m): return m.id)
	# Batch 3 (Michael, Dec 6): a Marked soul registers at the Storyteller's per-lean rate, and a
	# broken count is a mistaken reading (sim/storyteller.gd registers_evil, mistaken_count).
	var st = w.storyteller
	var count: int = others.filter(func(m): return st.registers_evil(w, dw, m) if st != null else w.registers_evil(m)).size()
	var truth: int = others.filter(func(m): return m.is_evil()).size()
	var dwhy: String = ""
	if dw.gift_broken():
		var size: int = others.size()
		# A1 (Michael, Dec 12): never a 0 that clears evil's Demon frame, at any group size.
		var demon_frame: String = load("res://sim/evil_frames.gd").frame(w, "demon")
		var floor_count: int = 1 if demon_frame != "" and demon_frame in ids else 0
		count = int(st.mistaken_count(w, "dowser_broken", dw, truth, size, w.evil_team().size(), func(): return w._other_than(truth, 0, size), floor_count)) if st != null else w._other_than(truth, 0, size)
		if st != null and count != truth:  # A1's fallback may be the true count
			st.note_reading(w, st.broken_cause(dw), dw, ids, count, truth)
	elif count != truth:
		dwhy = "a Marked soul reads as evil"
		if st != null:
			st.note_reading(w, "marked", dw, ids, count, truth)
	return {
		"data": {"group": ids, "count": count, "block": b},
		"true": count == truth,
		"why": dwhy,
		"text": "on %s I sensed %d evil among %s" % [content().block_name(b), count, w._names(ids)],
	}


## A bluff changes the count, while keeping the same public-area eligibility and complete
## local crowd as a real Dowser. Target requests cannot manufacture a remote crowd.
## The count stays near the truth, with the crowd's size setting the room (triage 6,
## Michael's guidelines of Nov 13), so covering an ally is no longer a too-clean 0:
##   2 people: 0 or 1 by need: frame the scapegoat, unless that would expose an ally the
##             town already suspects; otherwise 0;
##   3 people: a true 2 reads 1; otherwise 1 to frame the scapegoat, else 0;
##   4 or more: usually the truth + 1 (+ 1 or 2 when the truth is 0), sometimes the truth.
func generate_bluff_reading(w, n, _plan: Dictionary, s: String, _mate, _asked: Array) -> Dictionary:
	if w.day < min_gift_day or n.dowsed_day == w.day or n.at_home():
		return {}
	var blk: String = w.loc_block(n.loc)
	if blk == "":
		return {}
	var others: Array = w.living().filter(func(m): return m != n and not m.at_home() and w.loc_block(m.loc) == blk)
	if others.size() < 2:
		return {}
	var ids: Array = others.map(func(m): return m.id)
	var tune: Dictionary = Tuning.Roles.DOWSER
	var truth: int = others.filter(func(m): return m.is_evil()).size()
	var frame: bool = s in ids
	var Evil = load("res://sim/evil.gd")
	var ally_hot: bool = others.any(func(m): return m.is_evil() and Evil.public_heat(w, m) >= float(tune.ally_hot_heat))
	var count: int = 0
	if others.size() == 2:
		count = 1 if frame and not ally_hot else 0
	elif others.size() == 3:
		count = 1 if truth >= 2 or frame else 0
	elif w.chance(tune.bluff_pad_prob):
		count = truth + 1
		if truth == 0 and w.chance(tune.bluff_two_evil_prob):
			count = 2
	else:
		count = truth
	count = mini(count, others.size())
	n.dowsed_day = w.day
	return {
		"entry": {"data": {"group": ids, "count": count, "block": blk}, "text": "on %s I sensed %d evil among %s" % [content().block_name(blk), count, w._names(ids)]},
		"why": "made up a count of the crowd everyone saw on %s" % content().block_name(blk),
	}


func fake_medium_reading(w, _n, dd, s: String, sg, d, goods: Array, _other: Callable, e: Dictionary, demon_implicated: bool) -> Dictionary:
	var C = content()
	if d != null and d.alive and demon_implicated and w.chance(0.5):
		var near: Array = goods.filter(func(x): return x.home_block == d.home_block).slice(0, 2)
		var grp: Array = [d.id] + near.map(func(x): return x.id)
		if grp.size() >= 2:
			e["data"] = {"group": grp, "count": 0, "block": d.home_block}
			e["text"] = "on %s I sensed 0 evil among %s" % [C.block_name(d.home_block), w._names(grp)]
			return {"entry": e, "why": "made up a reading from the late Dowser %s that found no evil around %s, the Demon" % [dd.id, d.id], "frames": false}
	var near2: Array = goods.filter(func(x): return x != sg and x.home_block == sg.home_block).slice(0, 2)
	var grp2: Array = [s] + near2.map(func(x): return x.id)
	if grp2.size() < 2:
		return {}
	e["data"] = {"group": grp2, "count": 1, "block": sg.home_block}
	e["text"] = "on %s I sensed 1 evil among %s" % [C.block_name(sg.home_block), w._names(grp2)]
	return {"entry": e, "why": "made up a reading from the late Dowser %s that sensed evil around %s, evil's scapegoat" % [dd.id, s], "frames": true}


## Another count over the same crowd (FabricationCheck: a better lie).
func bluff_alternatives(w, _n, _plan: Dictionary, _s: String, _mate, entry: Dictionary) -> Array:
	var d: Dictionary = entry.get("data", {})
	var ids: Array = d.get("group", [])
	var blk: String = str(d.get("block", ""))
	var out: Array = []
	for c in range(0, ids.size() + 1):
		if c == int(d.get("count", -1)):
			continue
		out.append({"entry": {"data": {"group": ids.duplicate(), "count": c, "block": blk}, "text": "on %s I sensed %d evil among %s" % [content().block_name(blk), c, w._names(ids)]},
			"why": "says %d evil on %s instead" % [c, blk]})
	return cap_alternatives(w, out)
