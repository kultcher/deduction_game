## Augur role definition and simulation hooks.
##
## The Augur rework (docs/design/augur_rework.md; Michael, Nov 21-22, released Nov 28). Each
## evening (from day 1) it learns how close it came to evil in its first free part of the day
## (the morning, else the afternoon, if it didn't work it), at the place it spent it:
##   hot:  the Demon was at the same place;
##   warm: the Demon was elsewhere on that block, or a Minion was at the same place;
##   cold: neither.
## A Marked townsfolk registers as the Demon (Setup.MARKED_DEMON_CHANCE): a false Hot at the
## place, a false Warm on the block. A Scion that hasn't risen is a Minion, not the Demon. A
## first free part spent at home (or anywhere but the town's places) gives no reading. The
## reading's data: {level, phase (0 morning, 1 afternoon), loc}. The judge: Solver.augur_*.
extends "res://sim/role_def.gd"


func _init() -> void:
	id = "augur"
	display_name = "Augur"
	align = "good"
	kind = "info"
	tags = ["ongoing_info", "demon_id"]
	day = true
	# Its reading is of the day, learned at the start of that night (Michael, Dec 7).
	learns_at_night = true
	# Michael's card text (Nov 22).
	desc = "Each night, learns how close they came to evil that day. Hot: the Demon was at the same building as them. The Demon also learns this. Warm: the Demon was on their block, or a Minion was at the same building. Cold: Neither. Its reading of the day is broken if it was poisoned the night before."
	shape = "AUGUR_CROSSING"
	marked_registers = true
	min_gift_day = 1


## A reading of the day, stamped the evening of that day (day >= 1). It's learned at the start
## of the night (Michael, Dec 7) but stamped as of the day it reads, so the judge's rule for a
## by-day reading holds unchanged: the poison that broke it is the night before's.
func is_valid_gift_time(observed_at: Dictionary) -> bool:
	return int(observed_at.get("day", -1)) >= 1 and str(observed_at.get("phase", "")) == "evening"


const LEVELS: Array = ["cold", "warm", "hot"]


## The log's short form (Michael, Nov 28): "HOT at the smithy (morning)".
func short_text(d: Dictionary, _src: String, _nm: Callable) -> String:
	return "%s at %s (%s)" % [str(d.get("level", "?")).to_upper(), content().loc_name(str(d.get("loc", ""))), "morning" if int(d.get("phase", 0)) == 0 else "afternoon"]


## Michael's wording (Nov 28). Every spoken form of a reading comes through here: the
## day as an ordinal, the part of the day and the place named, so "evening" (when the gift
## speaks) isn't heard as when it was close. `data` is the reading's {level, phase, loc}.
func reading_text(data: Dictionary, day: int) -> String:
	var slots: Dictionary = reading_slots(data, day)
	match str(data.get("level", "cold")):
		"hot":
			return "In the %s of %s, at %s, my reading ran Hot: the Demon was there with me." % [slots.phase, slots.day, slots.building]
		"warm":
			return "In the %s of %s, at %s, my reading ran Warm: evil was close by." % [slots.phase, slots.day, slots.building]
		_:
			return "In the %s of %s, at %s, my reading ran Cold: no evil came near me." % [slots.phase, slots.day, slots.building]


## The slots a voice line fills (keys augur_reading_hot / _warm / _cold): {level, phase,
## building, day, when}.
func reading_slots(data: Dictionary, day: int) -> Dictionary:
	var C = content()
	var phase: String = "morning" if int(data.get("phase", 0)) == 0 else "afternoon"
	return {"level": str(data.get("level", "cold")), "phase": phase, "building": C.loc_name(str(data.get("loc", ""))),
		"day": C.spoken_day(day), "when": "the %s of %s" % [phase, C.spoken_day(day)]}


func _spoken_text(level: String, day: int, phase: int, loc: String) -> String:
	return reading_text({"level": level, "phase": phase, "loc": loc}, day)


## At the very start of the night (World.resolve_night, before the poison of the night before
## wears off and before the Demon chooses its kill; Michael, Dec 7): the Augur learns how close it
## came to evil that day. Last night's poison, which covered the day it saw, breaks the reading.
## On a real Hot the Demon learns of it before it chooses whom to kill.
func run_night_start(w, ag, mind) -> void:
	if w.day < min_gift_day or w.phase != content().NIGHT:
		return
	# Good during the day it reads: a soul the Revenant's curse turned at this evening's hanging
	# still learned its day, as when the reading came before the meeting (Codex on #817).
	var good_that_day: bool = not ag.is_evil() or (bool(ag.turned) and int(ag.turned_day) == w.day)
	if good_that_day and not ag.info_log.any(func(e): return e.get("role", "") == "augur" and int(e.get("day", -1)) == w.day):
		var entry: Dictionary = generate_reading(w, ag, {"night_start": true}, mind)
		if not entry.is_empty():
			entry["phase"] = content().EVENING  # stamped as of the day it reads (is_valid_gift_time)
			w._add_info(ag, entry)
			if not broken_on_day(ag, w.day) and ag.gift_broken() and bool(entry.get("true", true)):
				entry["why"] = ""  # only the omen of this evening's hanging, after the day it read
			mind.update_from_own_info(w)
			# The Demon learns of a Hot on it (Michael, Nov 22): only when it was really there,
			# not a Marked soul's or a broken gift's.
			var dd: Dictionary = entry.get("data", {})
			# The day's Demon, and only while it's still the Demon (not one hanged that evening).
			if str(dd.get("level", "")) == "hot" and w.demon() != null and w.demon().id == demon_on_day(w, w.day) and _place_at(w, w.demon(), w.day, int(dd.get("phase", 0))) == str(dd.get("loc", "")):
				load("res://sim/evil.gd").note_augur_hot(w, w.day)


## The Augur's first free part of the day (0 morning, 1 afternoon) and the town place it
## spent it at: {} if it worked both, or spent the first free one anywhere but a town place.
func first_free(w, npc, day_num: int) -> Dictionary:
	var C = content()
	for ph in [C.MORNING, C.AFTERNOON]:
		if ph in npc.work_phases:
			continue
		var h: String = str(npc.history.get(w.time_key(day_num, ph), ""))
		if not C.LOCATIONS.has(h):
			return {}
		return {"phase": ph, "loc": h}
	return {}


func _place_at(w, npc, day_num: int, phase_num: int) -> String:
	return str(npc.history.get(w.time_key(day_num, phase_num), ""))


## What a healthy Augur at `loc` in `phase` would learn, ignoring `skip` (itself), and why.
## {level, marked: a Marked soul made it, demon_at, crowd: everyone else at the place}.
## With `with_marked` false, a Marked soul doesn't register (the level the reading would have
## had without it: whether a Marked registration changed it).
## `reader`: the Augur whose reading this is. Its Marked check is the Storyteller's call
## (marked_check, at the judge's rate under neutral); without one (evil's bluffs) the world draws.
func true_level(w, me, day_num: int, phase: int, loc: String, with_marked: bool = true, reader = null) -> Dictionary:
	var C = content()
	var blk: String = C.loc_block(loc)
	var hot: bool = false
	var warm: bool = false
	var marked: bool = false
	var demon_at: bool = false
	var demon_near: bool = false
	var crowd: Array = []
	var demon_then: String = demon_on_day(w, day_num)
	for m in w.npcs:
		if m == me:
			continue
		var at: String = _place_at(w, m, day_num, phase)
		var same: bool = at == loc
		var near: bool = not same and C.LOCATIONS.has(at) and C.loc_block(at) == blk
		if same:
			crowd.append(m.id)
		if m.id == demon_then:
			if same:
				hot = true
				demon_at = true
			elif near:
				warm = true
				demon_near = true
		elif str(C.ROLES.get(m.role, {}).get("align", "")) == "evil":
			# A Minion by role, as the judge's evil team: a soul the curse turned keeps its
			# good role and doesn't warm the reading (Codex on #609).
			if same:
				warm = true
		elif with_marked and m.secret_mod == "marked" and (same or near) and _marked_registers(w, reader, m):
			marked = true
			if same:
				hot = true
			else:
				warm = true
	return {"level": "hot" if hot else ("warm" if warm else "cold"), "marked": marked, "demon_at": demon_at, "demon_near": demon_near, "crowd": crowd}


## Whether the Augur's gift was broken for a day it reads: last night's poison (still on at the
## start of the night, before it wears off) or Delusion, or an omen that fell on an earlier
## evening. Not an omen that fell at this day's meeting, after the day it reads (Codex on #817):
## the judge's omen window starts at that night.
static func broken_on_day(ag, day_num: int) -> bool:
	return ag.poisoned or ag.secret_mod == "delusional" or (int(ag.omen_poisoned_day) >= 0 and int(ag.omen_poisoned_day) < day_num)


## The Demon as of a day's morning and afternoon. The reading is learned at the start of the
## night, after the meeting, so a Scion that rose at that day's hanging wasn't the Demon yet:
## the hanged Demon was, and the Scion was a Minion (Codex on #817; the judge reads it the
## same way, Solver.augur_later_hangings).
static func demon_on_day(w, day_num: int) -> String:
	if str(w.scion_rose) != "" and day_num <= int(w.scion_rose_day) and str(w.scion_rose_from) != "":
		return str(w.scion_rose_from)
	return str(w.demon_id)


func _marked_registers(w, reader, m) -> bool:
	if reader != null and w.storyteller != null and w.storyteller.is_active():
		return w.storyteller.marked_check(w, reader, m, "the Demon")
	return w.registers_demon(m)


## For evil's bluffs (Beadle's): the level a healthy Augur at `loc` in `phase` today would have
## learned, by the same rules as the reading and the judge (true_level, Marked included).
func plausible_level(w, n, phase: int, loc: String) -> String:
	return str(true_level(w, n, w.day, phase, loc).level)


func generate_reading(w, ag, ctx: Dictionary, _mind) -> Dictionary:
	var C = content()
	if not ctx.get("night_start", false) or w.day < min_gift_day or w.phase != C.NIGHT:
		return {}
	var free: Dictionary = first_free(w, ag, w.day)
	if free.is_empty():
		return {}
	var seen: Dictionary = true_level(w, ag, w.day, int(free.phase), str(free.loc), true, ag)
	var level: String = str(seen.level)
	var why: String = "a Marked soul reads as the Demon" if seen.marked else ""
	var st = w.storyteller
	if broken_on_day(ag, w.day):
		if st != null and st.is_active():
			level = _broken_level(w, ag, seen, st)
			level = _not_clearing(w, ag, level, str(seen.level), int(free.phase), str(free.loc))
		else:
			var others: Array = LEVELS.filter(func(l): return l != level)
			level = others[w.rng.randi() % others.size()]
		if level != str(seen.level) and st != null:
			st.note_reading(w, st.broken_cause(ag), ag, seen.crowd, level, str(seen.level))
	elif seen.marked and st != null:
		st.note_reading(w, "marked", ag, seen.crowd, level, str(true_level(w, ag, w.day, int(free.phase), str(free.loc), false).level))
	# True when the level said is the one with no Marked soul registering (Codex on #609): a
	# Hot the Demon at the place makes anyway is accurate, a Hot only a Marked soul made isn't,
	# and a broken gift that lands on the unregistered level by chance tells the truth.
	var plain: String = str(seen.level) if not seen.marked else str(true_level(w, ag, w.day, int(free.phase), str(free.loc), false).level)
	var truth: bool = level == plain
	return {
		"data": {"level": level, "phase": int(free.phase), "loc": str(free.loc)},
		"true": truth,
		"why": why,
		"text": _spoken_text(level, w.day, int(free.phase), str(free.loc)),
	}


## A broken Augur's level (Michael, Dec 6-7: it mirrors the Seer). Wrong AUGUR_BROKEN_WRONG of the
## time; never simply the gift working, whatever the lean (poison is evil's). Leaning evil: when
## the Demon made the level, it reads Cold (hidden); when a Marked soul made it, the misleading
## level stands; otherwise wrong at the same rate. The wrong level, leaning evil, is a Hot on
## the people present (a false lead on whoever shared the building) where there are any; under
## neutral that's plausible about half the time, any other wrong level the rest.
func _broken_level(w, ag, seen: Dictionary, st) -> String:
	var healthy: String = str(seen.level)
	var demon_made: bool = bool(seen.demon_at) or (bool(seen.demon_near) and healthy == "warm")
	var p_evil: float = Tuning.Storyteller.AUGUR_BROKEN_WRONG
	if demon_made:
		p_evil = 1.0
	elif bool(seen.marked):
		p_evil = 0.0
	var wrong: bool = st.choose_chance(w, "augur_broken", Tuning.Storyteller.AUGUR_BROKEN_WRONG, true,
		{"for": ag.id, "level": healthy}, false, true, p_evil)
	if not wrong:
		return healthy
	if demon_made and st.lean == "evil":
		return "cold"
	var others: Array = LEVELS.filter(func(l): return l != healthy)
	var plausible: Array = ["hot"] if healthy != "hot" and not seen.crowd.is_empty() else []
	if demon_made:
		plausible = ["cold"]
	var arbitrary: Array = others.filter(func(l): return not l in plausible)
	return str(st.choose_mistaken(w, "augur_mistaken", plausible, arbitrary, {"for": ag.id, "level": healthy}))


## No broken reading clears evil's Demon frame (Michael, Dec 12): a Cold or Warm where the frame
## spent that part of the day (EvilFrames.clears_demon_frame) becomes the nearest level that
## doesn't clear it, other than the healthy one: Warm, then Hot. With none left, the healthy level
## (the fallback, as the Dowser's A1).
func _not_clearing(w, ag, level: String, healthy: String, phase: int, loc: String) -> String:
	var EF = load("res://sim/evil_frames.gd")
	var probe := func(l: String) -> bool:
		return EF.clears_demon_frame(w, {"role": "augur", "day": w.day, "data": {"level": l, "phase": phase, "loc": loc}})
	if not probe.call(level):
		return level
	for l in ["warm", "hot"]:
		if l != healthy and not probe.call(l):
			return l
	return healthy


## An evil Augur claimant's made-up reading for today, close to what a real Augur where it was
## would have learned (the Dowser's guideline, #160: stay close to the truth). It shields the
## Demon when it was at the place in a small crowd, and may frame the scapegoat if it was there.
func generate_bluff_reading(w, n, _plan: Dictionary, s: String, _mate, _asked: Array) -> Dictionary:
	var C = content()
	if w.day < min_gift_day or w.phase != C.NIGHT:
		return {}
	# Any Augur reading of the day, made up or real: a soul the curse turned at this evening's
	# hanging already learned its day (run_night_start), so it makes nothing up on top of it.
	if n.info_log.any(func(e): return e.get("role", "") == "augur" and int(e.get("day", -1)) == w.day):
		return {}
	var free: Dictionary = first_free(w, n, w.day)
	if free.is_empty():
		return {}
	var ph: int = int(free.phase)
	var loc: String = str(free.loc)
	var seen: Dictionary = true_level(w, n, w.day, ph, loc)
	var level: String = str(seen.level)
	var why: String = "told what a real Augur at %s would have learned" % C.loc_name(loc)
	var sg = w.by_id.get(s)
	if seen.demon_at and seen.crowd.size() < Tuning.Evil.AUGUR_DEMON_CROWD:
		level = "warm"
		why = "softened the Demon's being at %s to a Warm, in a small crowd" % C.loc_name(loc)
	elif sg != null and sg != n and _place_at(w, sg, w.day, ph) == loc and level != "hot" and w.chance(0.75):
		level = "hot"
		why = "claimed the Demon was at %s, where %s, evil's scapegoat, had been" % [C.loc_name(loc), s]
	return {
		"entry": {"data": {"level": level, "phase": ph, "loc": loc}, "text": _spoken_text(level, w.day, ph, loc), "phase": C.EVENING},
		"why": why,
	}


func fake_medium_reading(w, _n, dd, s: String, _sg, d, _goods: Array, _other: Callable, e: Dictionary, demon_implicated: bool) -> Dictionary:
	var C = content()
	var r_day: int = maxi(1, int(e.get("day", 1)))
	e["day"] = r_day
	e["phase"] = C.EVENING
	var sg = w.by_id.get(s)
	var loc: String = _place_at(w, sg, r_day, C.MORNING) if sg != null else ""
	if not C.LOCATIONS.has(loc):
		loc = _place_at(w, dd, r_day, C.MORNING)
	if not C.LOCATIONS.has(loc):
		loc = C.LOCATIONS.keys()[0]
	if d != null and d.alive and demon_implicated and w.chance(0.5):
		e["data"] = {"level": "cold", "phase": C.MORNING, "loc": loc}
		e["text"] = _spoken_text("cold", r_day, C.MORNING, loc)
		return {"entry": e, "why": "made up a reading from the late Augur %s that felt no evil near on %s" % [dd.id, content().spoken_day(r_day)], "frames": false}
	e["data"] = {"level": "hot", "phase": C.MORNING, "loc": loc}
	e["text"] = _spoken_text("hot", r_day, C.MORNING, loc)
	return {"entry": e, "why": "made up a reading from the late Augur %s that felt the Demon close on %s, pointing toward %s" % [dd.id, content().spoken_day(r_day), s], "frames": true}


## The other levels (FabricationCheck: a better lie).
func bluff_alternatives(w, _n, _plan: Dictionary, _s: String, _mate, entry: Dictionary) -> Array:
	var d: Dictionary = entry.get("data", {})
	var out: Array = []
	for level in LEVELS:
		if level == str(d.get("level", "")):
			continue
		out.append({"entry": {"data": {"level": level, "phase": int(d.get("phase", 0)), "loc": str(d.get("loc", ""))},
			"text": _spoken_text(level, int(entry.get("day", w.day)), int(d.get("phase", 0)), str(d.get("loc", "")))}, "why": "gives another level"})
	return out
