## Surveyor role definition and simulation hooks.
##
## Shape: BLOCK_PARITY (starts knowing whether or not all residents on a random block
## other than their own — with at least two residents — share the same alignment).
extends "res://sim/role_def.gd"


func _init() -> void:
	id = "surveyor"
	display_name = "Surveyor"
	align = "good"
	kind = "info"
	tags = ["first_night_info", "evil_id"]
	first_night = true
	desc = "Starts knowing whether or not all the residents on a random block (not their own) share the same alignment."
	shape = "GROUP_COUNT"
	count_mode = "blocks"
	marked_registers = true


## A parity reading ({block, same}) is about the block's residents; a count names no block.
func residents_block(d: Dictionary) -> String:
	return str(d.get("block", "")) if d.has("same") else ""

func short_text(d: Dictionary, _src: String, _nm: Callable) -> String:
	if d.has("block") and d.has("same"):
		var bname: String = content().block_name(str(d.get("block", "square"))).trim_prefix("the ")
		return "%s: %s" % [bname, "one side" if bool(d.get("same", false)) else "mixed"]
	var c: int = int(d.get("count", 0))
	return "Evil on %d block%s" % [c, "" if c == 1 else "s"]


func _eligible_blocks(w, n) -> Array:
	var C = content()
	var out: Array = []
	for b in C.BLOCKS.keys():
		if b == n.home_block:
			continue
		var res: Array = w.npcs.filter(func(m): return m.home_block == b)
		if res.size() >= 2:
			out.append(b)
	return out


func _spoken_text(b: String, same: bool) -> String:
	var bname: String = content().block_name(b)
	if same:
		return "I learned that all the folk living on %s share the same alignment" % bname
	return "I learned that not everyone living on %s shares the same alignment" % bname


func generate_reading(w, n, _ctx: Dictionary, _mind) -> Dictionary:
	var broken: bool = n.gift_broken()
	var eligible: Array = _eligible_blocks(w, n)
	if eligible.is_empty():
		return {}
	var st = w.storyteller
	var active: bool = st != null and st.is_active()
	var blk: String
	if broken and active:
		# A broken Surveyor's block is the Storyteller's (Michael, Dec 7): leaning evil, an all-good
		# block, read as not sharing an alignment.
		blk = str(st.choose(w, "surveyor_broken_block", eligible, func(b): return 1.0 if w.npcs.filter(func(m): return m.home_block == b).all(func(m): return not m.is_evil()) else 0.0, {"for": n.id}, false, true))
	else:
		blk = w.pick(eligible)
	var res: Array = w.npcs.filter(func(m): return m.home_block == blk)
	# Batch 3 (Michael, Dec 6-7): a Marked resident registers at the Storyteller's per-lean rate; a
	# broken answer is wrong three times in four. Leaning evil, an all-good block always reads "not
	# the same"; any other block keeps the three in four, so a first-night poisoned Surveyor isn't
	# simply invertible (Michael, Dec 22). Off: always the opposite, as before.
	var reg_evil_cnt: int = res.filter(func(m): return st.registers_evil(w, n, m) if st != null else w.registers_evil(m)).size()
	var true_evil_cnt: int = res.filter(func(m): return m.is_evil()).size()
	var same: bool = (reg_evil_cnt == 0 or reg_evil_cnt == res.size())
	var truth_same: bool = (true_evil_cnt == 0 or true_evil_cnt == res.size())
	var swhy: String = ""
	var subjects: Array = res.map(func(m): return m.id)
	if broken and active:
		var all_good: bool = true_evil_cnt == 0
		same = st.broken_yes_no(w, "surveyor_broken", n, truth_same, false if all_good else null, subjects, {"block": blk})
		# No broken reading clears evil's Demon frame (Michael, Dec 12): a parity answer that puts
		# it on the good side, by its neighbours' alignments, is turned.
		if clears_demon_frame(w, blk, same):
			same = not same
			if same != truth_same:
				st.note_reading(w, st.broken_cause(n), n, subjects, same, truth_same)
	elif broken:
		same = not truth_same
	elif same != truth_same:
		swhy = "a Marked soul reads as evil"
		if st != null:
			st.note_reading(w, "marked", n, subjects, same, truth_same)
	return {
		"data": {"block": blk, "same": same},
		"true": same == truth_same,
		"why": swhy,
		"text": _spoken_text(blk, same),
	}


## Whether a parity reading of `blk` would clear evil's Demon frame living there (Michael, Dec 12;
## EvilFrames.clears_demon_frame asks this for evil's made-up readings): "same" when every other resident
## is good, or "not the same" when every other resident is evil, puts the frame on the good side.
## By who was evil on the first night, when the reading is taken, since evil's own are looked at again
## days later, after a Revenant's curse may have turned a neighbour (the stand-in review of #1291).
static func clears_demon_frame(w, blk: String, same: bool) -> bool:
	var df: String = load("res://sim/evil_frames.gd").frame(w, "demon")
	if df == "" or not w.by_id.has(df) or w.by_id[df].home_block != blk:
		return false
	var others: Array = w.npcs.filter(func(m): return m.home_block == blk and m.id != df)
	if others.is_empty():
		return false
	var FC = load("res://sim/fabrication_check.gd")
	var taken: Dictionary = {"role": "surveyor", "day": 0}
	if same:
		return others.all(func(m): return not FC.evil_as_taken(m, taken))
	return others.all(func(m): return FC.evil_as_taken(m, taken))


## Whether a made-up "mixed" on `blk` would point straight at the Demon: only it and someone evil is framing
## live there. Evil says "same" instead (Michael, Dec 22: keep "mixed" beside a teammate, "but avoid doing it if
## the demon is on the block").
static func mixed_points_at_demon(w, blk: String) -> bool:
	var res: Array = w.npcs.filter(func(m): return m.home_block == blk)
	var EF = load("res://sim/evil_frames.gd")
	if res.size() != 2 or not res.any(func(m): return EF.was_demon(w, m.id)):
		return false
	return res.any(func(m): return EF.is_frame(w, m.id))


func generate_bluff_reading(w, n, _plan: Dictionary, s: String, mate, _asked: Array) -> Dictionary:
	if w.day != 0:
		return {}
	var eligible: Array = _eligible_blocks(w, n)
	if eligible.is_empty():
		return {}
	var sg = w.by_id.get(s)
	var blk: String = ""
	var same: bool = false
	var why: String = ""
	if sg != null and sg.home_block in eligible and w.chance(0.6):
		blk = sg.home_block
		var res_sg: Array = w.npcs.filter(func(m): return m.home_block == blk)
		var has_mate: bool = res_sg.any(func(m): return m.is_evil())
		# Beside the Demon it leans to "same", which speaks for them both (Michael, Dec 22).
		var has_demon: bool = res_sg.any(func(m): return m.id == w.demon_id)
		same = false if not has_mate else w.chance(Tuning.Roles.SURVEYOR_SAME_WITH_DEMON if has_demon else 0.35)
		why = "cast doubt on %s's street" % s
		if mixed_points_at_demon(w, blk):
			same = true
			why = "cleared the street of %s, a fellow evil" % w.demon_id
	elif mate != null and mate != n and mate.home_block in eligible and w.chance(0.5):
		blk = mate.home_block
		same = true
		why = "cleared the street of %s, a fellow evil" % mate.id
	else:
		blk = w.pick(eligible)
		same = w.chance(0.5)
		same = same or mixed_points_at_demon(w, blk)
		why = "claimed %s's households %s all on one side" % [content().block_name(blk), "were" if same else "weren't"]
	var entry: Dictionary = {
		"data": {"block": blk, "same": same},
		"text": _spoken_text(blk, same),
	}
	return {"entry": entry, "why": why}


func fake_medium_reading(w, _n, dd, s: String, sg, d, _goods: Array, _other: Callable, e: Dictionary, demon_implicated: bool) -> Dictionary:
	var eligible: Array = _eligible_blocks(w, dd)
	if eligible.is_empty():
		return {}
	if d != null and d.alive and demon_implicated and d.home_block in eligible and w.chance(0.5):
		e["data"] = {"block": d.home_block, "same": true}
		e["text"] = _spoken_text(d.home_block, true)
		return {"entry": e, "why": "made up a reading from the late Surveyor %s that cleared the Demon %s's street" % [dd.id, d.id], "frames": false}
	var blk: String = sg.home_block if (sg != null and sg.home_block in eligible) else w.pick(eligible)
	var frames_sg: bool = (sg != null and blk == sg.home_block)
	if frames_sg and mixed_points_at_demon(w, blk):
		frames_sg = false  # "mixed" would point at the Demon as much as at them
	var same: bool = false if frames_sg else true
	e["data"] = {"block": blk, "same": same}
	e["text"] = _spoken_text(blk, same)
	return {"entry": e, "why": "made up a reading from the late Surveyor %s about who lives on %s" % [dd.id, content().block_name(blk)], "frames": frames_sg}


## The other answer on the same quarter (FabricationCheck: a better lie).
func bluff_alternatives(w, _n, _plan: Dictionary, _s: String, _mate, entry: Dictionary) -> Array:
	var d: Dictionary = entry.get("data", {})
	var blk: String = str(d.get("block", ""))
	var same: bool = not bool(d.get("same", false))
	if not same and mixed_points_at_demon(w, blk):
		return []
	return [{"entry": {"data": {"block": blk, "same": same}, "text": _spoken_text(blk, same)}, "why": "gives the other answer on %s" % blk}]
