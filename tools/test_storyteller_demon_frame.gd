## No reading the Storyteller breaks clears evil's Demon frame (Michael, Dec 12), for the gifts
## beyond the Dowser (#953): a broken Clerk never seats it, a broken Hearthwitch never reads 0 with
## it a neighbour, a broken Magistrate never puts it on the good side beside the other party, and a
## broken Surveyor never reads its block's parity so as to clear it. In every lean; with the
## Storyteller off, the world's own draws as before. (The Seer's "Yes" is in test_storyteller_batch1.)
## Calls the hooks on a dealt 10-NPC case with the Storyteller's mode set by hand.
extends SceneTree

const C = preload("res://sim/content.gd")
const Mind = preload("res://sim/mind.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")
const Storyteller = preload("res://sim/storyteller.gd")
const EvilFrames = preload("res://sim/evil_frames.gd")
const SurveyorDef = preload("res://sim/roles/surveyor.gd")

var checks: int = 0
var fails: int = 0


func _check(ok: bool, msg: String) -> void:
	checks += 1
	if not ok:
		fails += 1
		push_error("FAIL: " + msg)


func _lean(w, mode: String) -> void:
	w.storyteller.mode = mode
	var d: int = w.day
	w.day = 1
	w.storyteller.read_town(w)
	w.day = d


## Runs `f` with `holder` holding `role`, poisoned, and puts both back.
func _as_broken(holder, role: String, f: Callable) -> void:
	var saved_role: String = holder.role
	var saved_poison = holder.poisoned
	holder.role = role
	holder.poisoned = true
	f.call()
	holder.role = saved_role
	holder.poisoned = saved_poison


func _init() -> void:
	Storyteller.mode_override = ""
	var found: Dictionary = FixtureSeeds.search_deal(func(g):
		var w = g.w
		var goods: Array = w.npcs.filter(func(m): return not m.is_evil())
		return {"ok": true} if goods.size() >= 6 and w.evil_team().size() >= 2 and not EvilFrames.one_frame(w) else {}, 10)
	_check(not found.is_empty(), "found a 10-NPC deal with six good souls, two evil and two frames")
	if found.is_empty():
		printerr("test_storyteller_demon_frame: no fixture deal found")
		quit(1)
		return
	var w = found.g.w
	var st = w.storyteller
	w.day = 2
	var goods: Array = w.npcs.filter(func(m): return not m.is_evil())
	var evils: Array = w.npcs.filter(func(m): return m.is_evil())
	# The Demon frame: a good soul whose ring neighbours include another good soul, who holds the
	# Hearthwitch below (evil's plan picks its frames; set here so every gift can be put beside it).
	var df_soul = null
	var witch = null
	for g in goods:
		for nb in w.living_neighbours(g):
			if not nb.is_evil() and witch == null:
				df_soul = g
				witch = nb
	_check(df_soul != null, "found a good soul with a good neighbour")
	w.evil_plan["demon_frame"] = df_soul.id
	var df: String = df_soul.id
	_check(EvilFrames.frame(w, "demon") == df, "the Demon frame is the soul set by hand")
	var others: Array = goods.filter(func(m): return m != df_soul and m != witch)

	# ---- 1. A broken Clerk never seats the Demon frame (its word names a good role).
	var clerk = others[0]
	_as_broken(clerk, "clerk", func():
		for mode in ["neutral", "evil", "good"]:
			_lean(w, mode)
			var seated: int = 0
			for i in 400:
				var e: Dictionary = C.role_def("clerk").generate_reading(w, clerk, {}, Mind)
				if df in e.data.pair:
					seated += 1
			_check(seated == 0, "a broken Clerk, %s: never seats the Demon frame (%d)" % [mode, seated]))

	# ---- 2. A broken Hearthwitch with the Demon frame a neighbour never reads 0.
	_as_broken(witch, "hearthwitch", func():
		for mode in ["neutral", "evil", "good"]:
			_lean(w, mode)
			var zeros: int = 0
			var n_hood: int = 0
			for i in 400:
				var e: Dictionary = C.role_def("hearthwitch").generate_reading(w, witch, {}, Mind)
				if df in e.data.nbrs:
					n_hood += 1
					if int(e.data.count) == 0:
						zeros += 1
			_check(n_hood > 0 and zeros == 0, "a broken Hearthwitch beside the Demon frame, %s: never 0 (%d of %d)" % [mode, zeros, n_hood]))

	# ---- 3. A broken Magistrate never puts the Demon frame on the good side beside the other
	# party. A nomination of the frame, as the meeting records one (first of the day).
	var mag = others[1]
	for nominator in [others[2], evils[0]]:
		w.public_log.push_front({"day": w.day, "kind": "nomination", "by": nominator.id, "subjects": [df]})
		_as_broken(mag, "magistrate", func():
			for mode in ["neutral", "evil", "good"]:
				_lean(w, mode)
				var cleared: int = 0
				for i in 300:
					var e: Dictionary = C.role_def("magistrate").generate_reading(w, mag, {}, Mind)
					if e.is_empty():
						continue
					if EvilFrames.clears_demon_frame(w, {"role": "magistrate", "data": e.data}):
						cleared += 1
				_check(cleared == 0, "a broken Magistrate on a nomination of the Demon frame by a %s soul, %s: never clears it (%d)" % ["evil" if nominator.is_evil() else "good", mode, cleared]))
		w.public_log.pop_front()

	# ---- 4. A broken Surveyor reading the Demon frame's block never clears it.
	var surveyor = null
	for g in others:
		if g.home_block != df_soul.home_block:
			surveyor = g
			break
	var res_n: int = w.npcs.filter(func(m): return m.home_block == df_soul.home_block).size()
	if surveyor != null and res_n >= 2:
		_as_broken(surveyor, "surveyor", func():
			for mode in ["neutral", "evil", "good"]:
				_lean(w, mode)
				var on_block: int = 0
				var cleared: int = 0
				for i in 600:
					var e: Dictionary = C.role_def("surveyor").generate_reading(w, surveyor, {}, Mind)
					if e.is_empty() or str(e.data.block) != df_soul.home_block:
						continue
					on_block += 1
					if SurveyorDef.clears_demon_frame(w, str(e.data.block), bool(e.data.same)):
						cleared += 1
				_check(cleared == 0, "a broken Surveyor on the Demon frame's block, %s: never clears it (%d of %d)" % [mode, cleared, on_block]))
	else:
		print("test_storyteller_demon_frame: no Surveyor block case on this deal")
	# The parity check itself: "same" with every other resident good clears; "not the same" with
	# every other resident evil clears; anything else doesn't.
	var blk: String = df_soul.home_block
	var rest: Array = w.npcs.filter(func(m): return m.home_block == blk and m != df_soul)
	if not rest.is_empty():
		var all_good: bool = rest.all(func(m): return not m.is_evil())
		var all_evil: bool = rest.all(func(m): return m.is_evil())
		_check(SurveyorDef.clears_demon_frame(w, blk, true) == all_good, "Surveyor parity: \"same\" clears exactly when the other residents are all good")
		_check(SurveyorDef.clears_demon_frame(w, blk, false) == all_evil, "Surveyor parity: \"not the same\" clears exactly when the other residents are all evil")

	# ---- 5. Off: the world's own draws, untouched (a broken Clerk may seat anyone).
	st.mode = "off"
	var off_reads: Array = []  # a lambda can't assign a captured local; it can append
	_as_broken(clerk, "clerk", func():
		for i in 300:
			var e: Dictionary = C.role_def("clerk").generate_reading(w, clerk, {}, Mind)
			if not e.is_empty():
				off_reads.append(e))
	_check(not off_reads.is_empty(), "Storyteller off: a broken Clerk still reads")

	print("test_storyteller_demon_frame: %d checks, %d failed" % [checks, fails])
	quit(1 if fails > 0 else 0)
