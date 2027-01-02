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


## How often the reveal's notes on `reader` disagree with what they heard: a true answer noted as misleading, or a false one left out or noted as
## something else. The Steward's Dec 14 F1 feared an answer turned back to the truth for the Demon frame would keep its note. It can't: the frame
## is always good (a turned one is replaced), so the answer that clears it is the true one, and turning it always makes it false.
func _misnoted(w, reader, readings: int, read: Callable) -> int:
	var bad: int = 0
	for i in readings:
		var from: int = w.storyteller.drama.size()
		var e: Dictionary = read.call()
		if e.is_empty():
			continue
		var notes: Array = w.storyteller.drama.slice(from).filter(func(d): return d.kind == "poisoned" and d.get("reader", "") == reader.id)
		if notes.map(func(d): return d.reported) != ([] if e["true"] else [e.data.same]):
			bad += 1
	return bad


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
				var misnoted: int = _misnoted(w, mag, 300, func(): return C.role_def("magistrate").generate_reading(w, mag, {}, Mind))
				_check(misnoted == 0, "a broken Magistrate, %s: the reveal notes the answers it heard that were false, and no others (%d of 300 wrong)" % [mode, misnoted])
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
				var misnoted: int = _misnoted(w, surveyor, 600, func(): return C.role_def("surveyor").generate_reading(w, surveyor, {}, Mind))
				_check(misnoted == 0, "a broken Surveyor, %s: the same (%d of 600 wrong)" % [mode, misnoted])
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

	# ---- 5. A broken Registrar never says "yes" on the Demon frame against a register with no
	# Minion (the player asked them to check the frame; the register is three town roles).
	var reg = others[0]
	var town_roles: Array = w.case_script.town.filter(func(r): return r != "registrar")
	_as_broken(reg, "registrar", func():
		reg.registrar_roles = [str(df_soul.role)] + town_roles.filter(func(r): return r != str(df_soul.role)).slice(0, 2)
		for mode in ["neutral", "evil", "good"]:
			_lean(w, mode)
			var yes_n: int = 0
			var n_df: int = 0
			for i in 300:
				reg.gift_request = {"night": w.day, "role": "registrar", "targets": [df]}
				reg.info_log = reg.info_log.filter(func(e): return e.get("role", "") != "registrar")
				var e: Dictionary = C.role_def("registrar").generate_reading(w, reg, {}, Mind)
				if e.is_empty() or str(e.data.get("target", "")) != df:
					continue
				n_df += 1
				if bool(e.data.yes):
					yes_n += 1
			_check(n_df > 0 and yes_n == 0, "a broken Registrar on the Demon frame, %s: never \"yes\" (%d of %d)" % [mode, yes_n, n_df])
		reg.registrar_roles = []
		reg.gift_request = {})

	# ---- 6. A broken Rumormonger never names the Demon frame in its pair.
	var rum = others[1]
	_as_broken(rum, "rumormonger", func():
		for mode in ["neutral", "evil", "good"]:
			_lean(w, mode)
			var named: int = 0
			for i in 300:
				var e: Dictionary = C.role_def("rumormonger").generate_reading(w, rum, {}, Mind)
				if df in e.data.pair:
					named += 1
			_check(named == 0, "a broken Rumormonger, %s: never names the Demon frame (%d)" % [mode, named]))

	# ---- 7. A broken Confessor visiting the Demon frame forgets (it already did for any good soul).
	var conf = others[0]
	_as_broken(conf, "confessor", func():
		for mode in ["neutral", "evil", "good"]:
			_lean(w, mode)
			var cleared: int = 0
			for i in 200:
				var e: Dictionary = C.role_def("confessor").generate_reading(w, conf, {"confessor_t": df}, Mind)
				if not e.is_empty() and str(e.data.get("target", "")) == df:
					cleared += 1
			_check(cleared == 0, "a broken Confessor visiting the Demon frame, %s: never remembers them as good (%d)" % [mode, cleared]))

	# ---- 8. A broken Augur never reads Cold or Warm where the Demon frame was (Warm or Hot when
	# it was elsewhere on the block). Staged as test_storyteller_batch2: the Augur works the morning
	# and spends day 2's afternoon at `here`; everyone else is on another block.
	var ag = others[1]
	var here: String = ""
	var near: String = ""
	var far: String = ""
	for l1 in C.LOCATIONS.keys():
		for l2 in C.LOCATIONS.keys():
			if l1 != l2 and w.loc_block(l1) == w.loc_block(l2) and here == "":
				here = l1
				near = l2
	for l3 in C.LOCATIONS.keys():
		if w.loc_block(l3) != w.loc_block(here) and far == "":
			far = l3
	if here != "" and far != "":
		var saved_phase = w.phase
		var saved_work = ag.work_phases
		w.phase = C.NIGHT
		ag.work_phases = [C.MORNING]
		var key: String = w.time_key(2, C.AFTERNOON)
		var saved_hist: Dictionary = {}
		for m in w.npcs:
			saved_hist[m.id] = m.history.get(key, null)
			m.history[key] = far
		ag.history[key] = here
		for case in [[here, ["cold", "warm"]], [near, ["cold"]]]:
			df_soul.history[key] = case[0]
			_as_broken(ag, "augur", func():
				for mode in ["neutral", "evil", "good"]:
					_lean(w, mode)
					var bad: int = 0
					for i in 300:
						ag.info_log = ag.info_log.filter(func(e): return e.get("role", "") != "augur")
						var e: Dictionary = C.role_def("augur").generate_reading(w, ag, {"night_start": true}, Mind)
						if not e.is_empty() and str(e.data.level) in case[1]:
							bad += 1
					_check(bad == 0, "a broken Augur with the Demon frame %s, %s: never %s (%d)" % ["at the same place" if case[0] == here else "on the block", mode, " or ".join(PackedStringArray(case[1])), bad]))
		for m in w.npcs:
			if saved_hist[m.id] == null:
				m.history.erase(key)
			else:
				m.history[key] = saved_hist[m.id]
		ag.work_phases = saved_work
		w.phase = saved_phase

	# ---- 8b. A broken Medium's message (the evil-bluffer kind) never relays a reading that clears
	# the Demon frame (Codex on #987: staged so the relay path is reached). The case: a good soul the
	# Demon killed yesterday, who had claimed the Dowser in public, relayed as having found no evil
	# around the Demon, whose neighbours on its block include the frame; the town has already heard
	# a reading naming the Demon (the bluff's "implicated" case). Set by hand on this deal.
	var demon = w.by_id[w.demon_id]
	var block_goods: Array = w.living_good().filter(func(x): return x.home_block == demon.home_block)
	var dead = null
	for g in others:
		if g.home_block != demon.home_block:
			dead = g
			break
	var med = null
	for g in others:
		if g != dead and g.home_block != demon.home_block:
			med = g
	if dead != null and med != null and not block_goods.is_empty():
		var saved: Dictionary = {"alive": dead.alive, "dd": dead.death_day, "cause": dead.death_cause,
			"claim": dead.claimed_role, "public": dead.claim_public, "log": dead.info_log.duplicate(true), "df": w.evil_plan.get("demon_frame", "")}
		dead.alive = false
		dead.death_day = w.day - 1
		dead.death_cause = "demon"
		dead.claimed_role = "dowser"
		dead.claim_public = true
		dead.info_log = []
		# A Dowser reads the crowd they stood in by day (Michael, Dec 27), so everyone is put together at the tavern on the
		# day the relay would be about: the Demon, that neighbour and whoever else evil frames. The Minions are kept out of it,
		# or "a Minion among them" would be true, which a broken gift never says.
		var crowd_key: String = w.time_key(maxi(1, dead.death_day - 1), C.MORNING)
		var crowd: Array = w.npcs.duplicate()
		var stood: Array = crowd.map(func(x): return x.history.get(crowd_key, ""))
		for x in crowd:
			x.history[crowd_key] = "home" if x.is_evil() and x != demon else "tavern"
		w.evil_plan["demon_frame"] = block_goods[0].id  # first of the Demon's good neighbours
		w.public_log.push_back({"day": w.day - 1, "kind": "reading", "by": others[0].id, "subjects": [w.demon_id]})
		var tally: Dictionary = {"readings": 0, "cleared": 0}
		_as_broken(med, "medium", func():
			for mode in ["neutral", "evil", "good"]:
				_lean(w, mode)
				for i in 300:
					w.evil_plan["medium_frames"] = 0
					var it: Dictionary = C.role_def("medium")._broken_item(w, med, dead, st)
					if it.is_empty() or str(it.get("type", "")) != "reading":
						continue
					tally.readings += 1
					if EvilFrames.clears_demon_frame(w, {"role": "medium", "data": {"item": it}}):
						tally.cleared += 1)
		_check(tally.readings > 0, "a broken Medium relays made-up readings in this staging (%d)" % tally.readings)
		_check(tally.cleared == 0, "a broken Medium never relays a reading that clears the Demon frame (%d of %d)" % [tally.cleared, tally.readings])
		w.public_log.pop_back()
		for i in crowd.size():
			crowd[i].history[crowd_key] = stood[i]
		w.evil_plan["demon_frame"] = saved.df
		dead.alive = saved.alive
		dead.death_day = saved.dd
		dead.death_cause = saved.cause
		dead.claimed_role = saved.claim
		dead.claim_public = saved.public
		dead.info_log = saved.log
	else:
		print("test_storyteller_demon_frame: no Medium staging on this deal")

	# ---- 9. Off: the world's own draws, untouched (a broken Clerk may seat anyone).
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
