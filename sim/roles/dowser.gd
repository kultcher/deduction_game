## Dowser role definition and simulation hooks. It was the Diviner, a rework of the first Dowser (Michael, Dec 24), and took its name and place when that
## one was deleted (Michael, Dec 31).
##
## Shape: ROLE_AT_SITE (group_minion mode: the first time each day the Dowser is out in a public area on a block with
## two or more others also out in public there, learns only whether at least one of them is a Minion). The Demon
## doesn't count, nor does someone the Revenant turned; a Scion does until it becomes the Demon.
extends "res://sim/role_def.gd"


func _init() -> void:
	id = "dowser"
	display_name = "Dowser"
	align = "good"
	kind = "info"
	tags = ["ongoing_info", "evil_id"]
	day = true
	desc = "The first time each day the Dowser is out in public on a block with two or more others, learns whether at least one of them is a Minion."
	shape = "ROLE_AT_SITE"
	site_mode = "group_minion"
	site_group_key = "group"
	marked_registers = true
	min_gift_day = 1


func short_text(d: Dictionary, _src: String, nm: Callable) -> String:
	return "%s among %s" % ["a Minion" if d.get("yes", false) else "no Minion", ", ".join(PackedStringArray(group_of(d).map(nm)))]


## The crowd a Dowser reads: the living others out in public on its block, or [] when there's no reading today.
func _crowd(w, n) -> Array:
	if w.day < min_gift_day or n.dowsed_day == w.day or n.at_home():
		return []
	var b: String = w.loc_block(n.loc)
	if b == "":
		return []
	var others: Array = w.living().filter(func(m): return m != n and not m.at_home() and w.loc_block(m.loc) == b)
	return others if others.size() >= 2 else []


func _entry(w, block: String, ids: Array, yes: bool) -> Dictionary:
	return {"data": {"group": ids, "block": block, "yes": yes},
		"text": "on %s I sensed %s among %s" % [content().block_name(block), "a Minion" if yes else "no Minion", w._names(ids)]}


## A Minion now: not the Demon (a risen Scion included), and not a good soul the Revenant turned, whose gift is
## still its own.
static func is_minion_now(w, m) -> bool:
	return m.id != w.demon_id and content().is_minion(str(m.role))


func run_day_gift(w, n, mind, _evil) -> void:
	if not n.is_evil():
		var e: Dictionary = generate_reading(w, n, {"day_phase": true}, mind)
		if not e.is_empty():
			w._add_info(n, e)
			mind.update_from_own_info(w)


func generate_reading(w, n, ctx: Dictionary, _mind) -> Dictionary:
	var others: Array = _crowd(w, n) if ctx.get("day_phase", false) else []
	if others.is_empty():
		return {}
	n.dowsed_day = w.day
	var ids: Array = others.map(func(m): return m.id)
	var st = w.storyteller
	var truth: bool = others.any(func(m): return is_minion_now(w, m))
	var yes: bool = truth
	var why: String = ""
	if n.gift_broken():
		# Wrong three times in four, whichever way the Storyteller leans (Michael, Dec 24).
		yes = st.broken_yes_no(w, "dowser_broken", n, truth, null, ids) if st != null and st.is_active() \
			else (not truth if w.chance(Tuning.Storyteller.SEER_BROKEN_WRONG) else truth)
	elif not truth:
		# A Marked soul registers as a Minion at the usual rate.
		for m in others:
			if m.secret_mod == "marked" and not m.is_evil() \
					and (st.marked_check(w, n, m, "a Minion", Tuning.Setup.MARKED_EVIL_CHANCE) if st != null else w.registers_evil(m)):
				yes = true
				why = "a Marked soul reads as a Minion"
				if st != null:
					st.note_reading(w, "marked", n, ids, true, false)
	var out: Dictionary = _entry(w, w.loc_block(n.loc), ids, yes)
	out["true"] = yes == truth
	out["why"] = why
	return out


## Evil's made-up answer about the crowd everyone saw, meant to sound like a real one's (Michael, Dec 31; docs/roles/dowser.md):
##   2 or 3 people: "yes" when evil's Minion frame `s` is there, and 1 time in 4 when it isn't; never when that points at
##             a real Minion the town already suspects;
##   4 or more: "no" 1 time in 4, whoever is there, its frame included (Michael, Dec 31, second answer: it named its
##             frame every time, and said "yes" of 92% of big crowds against a real one's 70%). A crowd that size hides
##             an ally.
## The Demon in the crowd changes nothing: the gift doesn't read it.
func generate_bluff_reading(w, n, _plan: Dictionary, s: String, _mate, _asked: Array) -> Dictionary:
	var others: Array = _crowd(w, n)
	if others.is_empty():
		return {}
	var tune: Dictionary = Tuning.Roles.DOWSER
	var Evil = load("res://sim/evil.gd")
	var ids: Array = others.map(func(m): return m.id)
	var minions: Array = others.filter(func(m): return is_minion_now(w, m))
	var small: bool = others.size() <= 3
	var yes: bool = small and s in ids
	if not yes:
		yes = w.decision_roll(n, "dowser_bluff_yes", float(tune.bluff_small_yes if small else tune.bluff_pad_prob))
	if small and minions.any(func(m): return Evil.public_heat(w, m) >= float(tune.ally_hot_heat)):
		yes = false
	n.dowsed_day = w.day
	var blk: String = w.loc_block(n.loc)
	return {"entry": _entry(w, blk, ids, yes),
		"why": "made up an answer about the crowd everyone saw on %s" % content().block_name(blk)}


## The other answer about the same crowd (FabricationCheck: a better lie).
func bluff_alternatives(w, _n, _plan: Dictionary, _s: String, _mate, entry: Dictionary) -> Array:
	var d: Dictionary = entry.get("data", {})
	return [{"entry": _entry(w, str(d.get("block", "")), d.get("group", []).duplicate(), not d.get("yes", false)),
		"why": "gives the other answer about %s" % d.get("block", "")}]


func fake_medium_reading(w, _n, dd, s: String, _sg, _d, _goods: Array, _other: Callable, e: Dictionary, _demon_implicated: bool) -> Dictionary:
	# The crowd everyone saw them in that day (Michael, Dec 27; playtest 54667).
	var c: Dictionary = crowd_that_day(w, dd, int(e.get("day", -1)))
	if c.is_empty() or not (s in c.ids):
		return {}
	e["phase"] = c.phase
	e.merge(_entry(w, c.block, c.ids, true), true)
	return {"entry": e, "why": "made up a reading from the late Dowser %s that sensed a Minion around %s, evil's scapegoat" % [dd.id, s], "frames": true}


## The crowd `n`'s gift would have read on a day gone by: the first part of the day it was out with two or more others on
## the same street. {phase, block, ids}, or {}. Everyone's whereabouts by day are public.
static func crowd_that_day(w, n, day_num: int) -> Dictionary:
	var C = load("res://sim/content.gd")
	for ph in [C.MORNING, C.AFTERNOON, C.EVENING]:
		var at := func(m) -> String:
			var loc: String = str(m.history.get(w.time_key(day_num, ph), ""))
			return w.loc_block(loc) if C.LOCATIONS.has(loc) else ""
		var blk: String = at.call(n)
		if blk == "":
			continue
		var ids: Array = w.npcs.filter(func(m): return m != n and at.call(m) == blk).map(func(m): return m.id)
		if ids.size() >= 2:
			return {"phase": ph, "block": blk, "ids": ids}
	return {}
