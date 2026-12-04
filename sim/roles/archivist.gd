## Archivist role definition and simulation hooks.
##
## Shape: ROLE_IN_GROUP ({pair, role}) — starts knowing that one of two people is a
## particular minion. Marked may register as a minion for this reading.
extends "res://sim/role_def.gd"


func _init() -> void:
	id = "archivist"
	display_name = "Archivist"
	align = "good"
	kind = "info"
	tags = ["first_night_info", "evil_id"]
	first_night = true
	desc = "Starts knowing that one of two people is a particular minion."
	shape = "ROLE_IN_GROUP"
	role_group_key = "pair"
	role_target_pool = "minion"
	marked_registers = true


func short_text(d: Dictionary, _src: String, nm: Callable) -> String:
	return "%s = %s?" % [content().role_name(d.get("role", "poisoner")), _names(d.get("pair", []), nm)]


func generate_reading(w, n, _ctx: Dictionary, _mind) -> Dictionary:
	var broken: bool = n.gift_broken()
	var C = content()
	var mid: String = ""
	var mrole: String = ""
	var other = null
	var pair: Array = []
	var ok: bool = true
	var why: String = ""

	if broken:
		var goods: Array = w.npcs.filter(func(m): return m != n and not m.is_evil())
		pair = w.shuffled(goods).slice(0, 2).map(func(m): return m.id)
		mrole = w.pick(w.case_script.minions)
		ok = false
	else:
		var marked_npc = null
		for m in w.npcs:
			if m != n and not m.is_evil() and m.secret_mod == "marked":
				marked_npc = m
				break
		var pool: Array = w.minion_ids.duplicate()
		if marked_npc != null and w.registers_evil(marked_npc):
			pool.append(marked_npc.id)
		mid = w.pick(pool) if not pool.is_empty() else ""
		other = w.pick(w.npcs.filter(func(m): return m != n and m.id != mid))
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


func generate_bluff_reading(w, _n, _plan: Dictionary, s: String, _mate, _asked: Array) -> Dictionary:
	if w.day != 0:
		return {}
	var C = content()
	var other = w.pick(w.living_good().filter(func(x): return x.id != s))
	var pair: Array = w.shuffled([s, other.id])
	var mr: String = w.by_id[w.pick(w.minion_ids)].role
	var why = "named %s, evil's scapegoat, as a possible %s" % [s, content().role_name(mr)]
	var entry: Dictionary = {
		"data": {"pair": pair, "role": mr},
		"text": "I learned that one of %s is the %s" % [w._names(pair), C.role_name(mr)],
	}
	return {"entry": entry, "why": why}


func fake_medium_reading(w, _n, dd, s: String, _sg, _d, _goods: Array, other: Callable, e: Dictionary, _demon_implicated: bool) -> Dictionary:
	var o4 = other.call([s])
	if o4 == null:
		return {}
	var C = content()
	var pair2: Array = w.shuffled([s, o4.id])
	var mr: String = w.pick(w.case_script.minions.filter(func(x): return x != "breathstealer" or w.living_with_role("breathstealer") != null))
	e["data"] = {"pair": pair2, "role": mr}
	e["text"] = "I learned that one of %s is the %s" % [w._names(pair2), C.role_name(mr)]
	return {"entry": e, "why": "made up a reading from the late Archivist %s naming %s, evil's scapegoat, as a Minion" % [dd.id, s], "frames": true}


## The same role on a pair with a bystander in one place (FabricationCheck: a better lie).
func bluff_alternatives(w, n, _plan: Dictionary, _s: String, _mate, entry: Dictionary) -> Array:
	var d: Dictionary = entry.get("data", {})
	var pair: Array = d.get("pair", [])
	var role: String = str(d.get("role", ""))
	var out: Array = []
	for i in range(pair.size()):
		for b in bluff_bystanders(w, n):
			if b in pair:
				continue
			var p2: Array = pair.duplicate()
			p2[i] = b
			out.append({"entry": {"data": {"pair": p2, "role": role}, "text": "I learned that one of %s is the %s" % [w._names(p2), content().role_name(role)]}, "why": "names %s instead" % str(p2)})
	return cap_alternatives(w, out)
