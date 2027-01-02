## Archivist role definition and simulation hooks.
##
## Shape: ROLE_IN_GROUP ({pair, role}) — starts knowing that one of two people is a
## particular minion. Marked may register as a minion for this reading.
extends "res://sim/role_def.gd"

const Gifts = preload("res://sim/gifts.gd")


func _init() -> void:
	id = "archivist"
	display_name = "Archivist"
	align = "good"
	kind = "info"
	tags = ["first_night_info", "evil_id"]
	first_night = true
	desc = "Starts knowing that one of two people is a particular minion."
	shape = "ROLE_IN_GROUP"
	names_a_gift = true
	role_group_key = "pair"
	role_target_pool = "minion"
	marked_registers = true


func short_text(d: Dictionary, _src: String, nm: Callable) -> String:
	return "%s = %s?" % [content().role_name(d.get("role", "poisoner")), _names(d.get("pair", []), nm)]


func generate_reading(w, n, _ctx: Dictionary, _mind) -> Dictionary:
	var broken: bool = n.gift_broken()
	var spared: String = load("res://sim/burdens.gd").spared_first_reading(w, n)
	var C = content()
	var st = w.storyteller
	if st != null and st.is_active():
		return _storyteller_reading(w, n, broken, st)
	var mid: String = ""
	var mrole: String = ""
	var other = null
	var pair: Array = []
	var ok: bool = true
	var why: String = ""

	if broken:
		var goods: Array = w.npcs.filter(func(m): return m != n and m.id != spared and not m.is_evil())
		pair = w.shuffled(goods).slice(0, 2).map(func(m): return m.id)
		mrole = w.pick(w.case_script.minions)
		ok = false
	else:
		var marked_npc = null
		for m in w.npcs:
			if m != n and not m.is_evil() and m.secret_mod == "marked":
				marked_npc = m
				break
		var pool: Array = w.minion_ids.filter(func(id): return id != spared)
		if marked_npc != null and w.registers_evil(marked_npc):
			pool.append(marked_npc.id)
		mid = w.pick(pool) if not pool.is_empty() else ""
		other = w.pick(w.npcs.filter(func(m): return m != n and m.id != mid and m.id != spared))
		pair = w.shuffled([mid, other.id])
		if marked_npc != null and mid == marked_npc.id:
			if not w.minion_ids.is_empty() and w.chance(Tuning.Roles.ARCHIVIST.marked_real_role_chance):
				mrole = w.by_id[w.pick(w.minion_ids)].role
			else:
				mrole = w.pick(w.case_script.minions)
			ok = false
			why = "a Marked soul reads as a Minion"
		else:
			mrole = w.by_id[mid].role
	var out: Dictionary = {
		"data": {"pair": pair, "role": mrole},
		"true": ok,
		"text": "I learned that one of %s is the %s" % [w._names(pair), C.role_name(mrole)],
	}
	if why != "":
		out["why"] = why
	return out


func generate_bluff_reading(w, n, _plan: Dictionary, s: String, _mate, _asked: Array) -> Dictionary:
	if w.day != 0:
		return {}
	var C = content()
	var other = w.pick(w.living_good().filter(func(x): return x.id != s))
	var pair: Array = w.shuffled([s, other.id])
	var mr: String = bluff_minion(w, n.id, w.by_id[w.pick(w.minion_ids)].role)
	var why = "named %s, evil's scapegoat, as a possible %s" % [s, content().role_name(mr)]
	var entry: Dictionary = {
		"data": {"pair": pair, "role": mr},
		"text": "I learned that one of %s is the %s" % [w._names(pair), C.role_name(mr)],
	}
	return {"entry": entry, "why": why}


## The Minion a made-up reading names: about two times in three one on the script that isn't in play, and otherwise one that is (`dealt`, or another).
## Rarely the Revenant, which the town is afraid to hang whoever is named as it: with another Minion in play, about one time in ten, or an Archivist who
## names it could only be honest. Alone in play, it's named whenever the draw is to name one that is. `no_rv` rules it out altogether (Michael, Dec 27;
## docs/roles/archivist.md, Part 3). Drawn once for each teller.
static func bluff_minion(w, teller: String, dealt: String, no_rv: bool = false) -> String:
	var in_play: Array = w.minion_ids.map(func(id): return str(w.by_id[id].role))
	var named: Array = in_play.filter(func(x): return x != "revenant")
	var absent: Array = w.case_script.minions.filter(func(x): return x != "revenant" and x != "breathstealer" and not (x in in_play))
	var r := RandomNumberGenerator.new()
	r.seed = hash([w.seed_value, teller, "archivist_bluff_minion"])
	var draw: float = r.randf()
	if w.decision_draw_override.is_valid():
		draw = w.decision_draw_override.call(w.day, w.phase, teller, "archivist_bluff_minion", "", "", draw, 0)
	# A draw of its own, so the Minion named the other nine times is the one it would have been.
	if not no_rv and not named.is_empty() and "revenant" in w.case_script.minions + in_play:
		var rr := RandomNumberGenerator.new()
		rr.seed = hash([w.seed_value, teller, "archivist_bluff_revenant"])
		var rv_draw: float = rr.randf()
		if w.decision_draw_override.is_valid():
			rv_draw = w.decision_draw_override.call(w.day, w.phase, teller, "archivist_bluff_revenant", "", "", rv_draw, 0)
		if rv_draw < Tuning.Roles.ARCHIVIST.bluff_revenant_chance:
			return "revenant"
	if not absent.is_empty() and (draw < Tuning.Roles.ARCHIVIST.bluff_absent_role_chance or in_play.is_empty() or (named.is_empty() and no_rv)):
		return str(absent[r.randi_range(0, absent.size() - 1)])
	if dealt in named or named.is_empty():
		return dealt if dealt != "" else "poisoner"   # no Minion left (a risen Scion) and none else on the script
	return str(named[r.randi_range(0, named.size() - 1)])


func fake_medium_reading(w, _n, dd, s: String, _sg, _d, _goods: Array, other: Callable, e: Dictionary, _demon_implicated: bool) -> Dictionary:
	var o4 = other.call([s])
	if o4 == null:
		return {}
	var C = content()
	var pair2: Array = w.shuffled([s, o4.id])
	# Never the Revenant while evil pushes its own Revenant as the Minion frame: named, the town fears its
	# curse and won't hang it (Michael, Dec 18, Q1).
	var no_rv: bool = load("res://sim/evil_frames.gd").revenant_frame(w) != ""
	var mr: String = bluff_minion(w, dd.id, "" if w.minion_ids.is_empty() else w.by_id[w.pick(w.minion_ids)].role, no_rv)   # as a bluffer's own (Michael, Dec 27)
	e["data"] = {"pair": pair2, "role": mr}
	e["text"] = "I learned that one of %s is the %s" % [w._names(pair2), C.role_name(mr)]
	return {"entry": e, "why": "made up a reading from the late Archivist %s naming %s, evil's scapegoat, as a Minion" % [dd.id, s], "frames": true}


## Minions a Gainsayer has told the town aren't here, so a made-up reading naming one can be caught (Lantern, Dec 27). `n` is the liar: its own word doesn't count.
static func ruled_out(w, n) -> Array:
	var Evil = load("res://sim/evil.gd")
	var out: Array = []
	for src in w.npcs:
		if src == n:
			continue
		for e in src.info_log:
			var said: String = str(e.get("data", {}).get("minion", ""))
			if str(e.get("role", "")) == "gainsayer" and said != "" and not e.get("disowned", false) and not Gifts.withdrawn(e) \
					and Evil.told_town(w, src.id, int(e.get("day", -1)), "gainsayer", bool(e.get("late", false))):
				out.append(said)
	return out


## The same role on a pair with a bystander in one place (FabricationCheck: a better lie). If a Gainsayer has ruled that Minion out before the town,
## the same two people with another Minion instead.
func bluff_alternatives(w, n, _plan: Dictionary, _s: String, _mate, entry: Dictionary) -> Array:
	var d: Dictionary = entry.get("data", {})
	var pair: Array = d.get("pair", [])
	var role: String = str(d.get("role", ""))
	var out: Array = []
	var gone: Array = ruled_out(w, n)
	if role in gone:
		for r in w.case_script.minions:
			if r != role and r != "revenant" and r != "breathstealer" and not (r in gone):
				out.append({"entry": {"data": {"pair": pair.duplicate(), "role": r}, "text": "I learned that one of %s is the %s" % [w._names(pair), content().role_name(r)]}, "why": "a Gainsayer had ruled out the %s" % content().role_name(role)})
		return cap_alternatives(w, out)
	for i in range(pair.size()):
		for b in bluff_bystanders(w, n):
			if b in pair:
				continue
			var p2: Array = pair.duplicate()
			p2[i] = b
			out.append({"entry": {"data": {"pair": p2, "role": role}, "text": "I learned that one of %s is the %s" % [w._names(p2), content().role_name(role)]}, "why": "names %s instead" % str(p2)})
	return cap_alternatives(w, out)


## Whether `m` goes out at night: a walking gift or the Unrequited.
static func walks(m) -> bool:
	var rd = content().role_def(str(m.role))
	return m.secret_mod == "unrequited" or (rd != null and rd.night_walk)


## Whether a night-walking Minion was dealt.
static func walking_minion_dealt(w) -> bool:
	return w.npcs.any(func(m): return m.id in w.initial_minion_ids and content().role_def(str(m.role)) != null and content().role_def(str(m.role)).night_walk)


## How much naming good `m` in the pair helps evil: a night-walker when a night-walking Minion
## was dealt (sightings can't settle it), and a gift the Demon would want to know of.
static func decoy_value(w, m) -> float:
	if m.is_evil():
		return -1.0
	var v: float = 0.0
	if walking_minion_dealt(w) and walks(m):
		v += 2.0
	var rd = content().role_def(str(m.role))
	if rd != null and rd.kind == "info" and not rd.first_night:
		v += 1.0
	return v


## How often the Storyteller names a Minion role, relative to the others: the Revenant a quarter
## as often (Michael, Dec 7), since named it's rarely voted on and its curse never fires.
static func role_weight(r) -> float:
	return Tuning.Storyteller.ARCHIVIST_REVENANT_WEIGHT if str(r) == "revenant" else 1.0


## The Storyteller's Archivist reading (Phase 2). Leaning evil, the pair holds no evil at all
## where it can (a Marked soul registering as the Minion, or a mistaken reading), with a
## night-walking townsfolk when a night-walking Minion was dealt (Michael, Dec 6). Otherwise
## its choices are drawn evenly. A Marked soul registers as for every reader (marked_check).
## The Martyr is rare in either seat, whole or broken: proven good, it would leave the other as
## the Minion (Michael, Dec 10).
func _storyteller_reading(w, n, broken: bool, st) -> Dictionary:
	var C = content()
	var pair: Array = []
	var mrole: String = ""
	var ok: bool = true
	var why: String = ""
	var spared: String = load("res://sim/burdens.gd").spared_first_reading(w, n)
	var goods: Array = w.npcs.filter(func(m): return m != n and m.id != spared and not m.is_evil())
	var rare := func(m): return st.soul_proves_itself(m)
	var in_play: Array = w.npcs.filter(func(m): return m.id in w.initial_minion_ids).map(func(m): return str(m.role))
	if broken:
		ok = false
		var pick = st.choose_mistaken(w, "archivist_mistaken", [{"plausible": true}], [{"arbitrary": true}], {"for": n.id})
		var leaned: bool = st.last_favour == st.EVIL
		if pick.has("plausible") and not in_play.is_empty():
			mrole = str(st.choose(w, "archivist_mistaken_role", in_play, Callable(), {"for": n.id}, false, false, func(r): return role_weight(r)))
			# Poison and Delusion are evil's ability: never steered good's way (Codex on #799).
			var first = st.choose(w, "archivist_mistaken_named", st.hold_back(goods, rare), func(m): return decoy_value(w, m), {"for": n.id}, false, true)
			var second = st.choose(w, "archivist_mistaken_partner", st.hold_back(goods.filter(func(m): return m != first), rare), func(m): return decoy_value(w, m), {"for": n.id}, false, true)
			pair = [first.id, second.id]
		else:
			var first = st.choose(w, "archivist_mistaken_named", st.hold_back(goods, rare), Callable(), {"for": n.id})
			var second = st.choose(w, "archivist_mistaken_partner", st.hold_back(goods.filter(func(m): return m != first), rare), Callable(), {"for": n.id})
			pair = [first.id, second.id]
			mrole = str(st.choose(w, "archivist_mistaken_role", w.case_script.minions, Callable(), {"for": n.id}, false, false, func(r): return role_weight(r)))
		# Leaning evil, two good people. Otherwise one in three holds someone evil who isn't that Minion, so a reading known to be broken
		# doesn't prove both good (Michael, Dec 27).
		var others_evil: Array = w.npcs.filter(func(m): return m.is_evil() and m.id != spared and str(m.role) != mrole)
		if not leaned and not others_evil.is_empty() and st.rng.randf() < Tuning.Storyteller.ARCHIVIST_BROKEN_EVIL:
			pair[1] = st.choose(w, "archivist_mistaken_evil", others_evil, Callable(), {"for": n.id}).id
		st.note_reading(w, st.broken_cause(n), n, pair, mrole, "neither is that Minion")
	else:
		var marked_npc = null
		for m in w.npcs:
			if m != n and not m.is_evil() and m.secret_mod == "marked":
				marked_npc = m
				break
		var pool: Array = w.minion_ids.filter(func(id): return id != spared).map(func(id): return w.by_id[id])
		# Every reader's Marked check is the judge's rate under a neutral lean (Michael, Dec 6).
		if marked_npc != null and st.marked_check(w, n, marked_npc, "a Minion", Tuning.Setup.MARKED_EVIL_CHANCE):
			pool.append(marked_npc)
		if pool.is_empty():
			return {}
		var mid = st.choose(w, "archivist_named", st.hold_back(pool, rare), func(m): return 1.0 if m == marked_npc else 0.0, {"for": n.id}, true, false,
			func(m): return 1.0 if m == marked_npc else role_weight(m.role))
		var others: Array = w.npcs.filter(func(m): return m != n and m != mid and m.id != spared)
		var other = st.choose(w, "archivist_partner", st.hold_back(others, rare), func(m): return decoy_value(w, m), {"for": n.id}, true)
		pair = [mid.id, other.id]
		if mid == marked_npc:
			var real_roles: Array = w.minion_ids.map(func(id): return str(w.by_id[id].role))
			if not real_roles.is_empty() and w.chance(Tuning.Roles.ARCHIVIST.marked_real_role_chance):
				mrole = str(st.choose(w, "archivist_marked_role", real_roles, Callable(), {"for": n.id}, true, false, func(r): return role_weight(r)))
			else:
				mrole = str(st.choose(w, "archivist_marked_role", w.case_script.minions, Callable(), {"for": n.id}, true, false, func(r): return role_weight(r)))
			ok = false
			why = "a Marked soul reads as a Minion"
			st.note_reading(w, "marked", n, pair, mrole, str(mid.role))
		else:
			mrole = str(mid.role)
	if st.rng.randf() < 0.5:
		pair = [pair[1], pair[0]]
	var out: Dictionary = {
		"data": {"pair": pair, "role": mrole},
		"true": ok,
		"text": "I learned that one of %s is the %s" % [w._names(pair), C.role_name(mrole)],
	}
	if why != "":
		out["why"] = why
	return out
