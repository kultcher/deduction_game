## Verifies exact leaf reuse across Lamplighter count-mix branches and dark=1 balance C (PR 1):
## - Zero in-place mutation of cached/shared base packed arrays, profiles, guards, scene tables,
##   monitor tables, or Scion splits when count-broken leaves reuse them.
## - Bit-for-bit identical LiveActivity._factors_cs results and Connections beliefs between
##   LiveActivity.leaf_reuse_enabled = true and false on real deals (mixed + spare Lamplighter
##   counts, Night Watch list + Lamplighter count, Vindictus dark=1 + Scion + Monitor).
## - _all_leaves_have_contests guards dark=1 skip_balance when usual lacks contests.
## - Scene tables recompute properly when a flipped Lamplighter count falls on a searched scene night.
## - Connections.cache_verify stays clean (wrong == 0).
##   godot --headless --path . --script res://tools/test_list_mix_leaf_reuse.gd
extends SceneTree

const LiveActivity = preload("res://workshop/live_activity.gd")
const Connections = preload("res://workshop/connections.gd")
const Caches = preload("res://workshop/caches.gd")
const CaseEval = preload("res://workshop/case_eval.gd")
const Game = preload("res://game/game.gd")
const GameBoard = preload("res://game/game_board.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const Canvas = preload("res://game/workshop_canvas.gd")
const C = preload("res://sim/content.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")

var checks := 0
var fails := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1


## The same in everything that's scored. Left out: a mix's cache key, which covers a balance that's since been overwritten, and the old Maniac
## variants neither `hunter` nor `home` points to, which may keep a skipped balance (_but_the_demon).
func _bit_eq(a, b) -> bool:
	if typeof(a) != typeof(b):
		if (a is int or a is float) and (b is int or b is float):
			return float(a) == float(b)
		return false
	if a is float:
		return a == b
	if a is Dictionary:
		if a.size() != b.size():
			return false
		var maniac: bool = a.has("variants") and a.has("hunter") and a.has("home")
		for k in a:
			if not b.has(k):
				return false
			if str(k) in ["key", "_handle_key"] or (maniac and str(k) == "variants"):
				continue
			if not _bit_eq(a[k], b[k]):
				return false
		if maniac:
			if a.variants.size() != b.variants.size():
				return false
			for i in Array(a.hunter) + a.home.reduce(func(all, at): return all + Array(at), []):
				if int(i) >= 0 and not _bit_eq(a.variants[int(i)], b.variants[int(i)]):
					return false
		return true
	if a is Array:
		if a.size() != b.size():
			return false
		for i in range(a.size()):
			if not _bit_eq(a[i], b[i]):
				return false
		return true
	return a == b


func _new_sinners() -> ScriptDef:
	return ScriptDef.from_dict({
		"demons": ["vindictus"],
		"forced": [],
		"minions": ["changeling", "poisoner", "revenant", "scion"],
		"name": "New Sinners",
		"secrets": ["delusional", "ill_omened", "marked", "unrequited"],
		"town": ["archivist", "clerk", "gravedigger", "lamplighter", "medium", "monitor", "seer", "surveyor", "veteran", "warden", "diviner", "nightwatch", "gainsayer", "martyr", "coroner"],
	})


func _new_sinners_maniac() -> ScriptDef:
	return ScriptDef.from_dict({
		"demons": ["vindictus"],
		"forced": ["maniac"],
		"minions": ["changeling", "poisoner", "revenant", "maniac"],
		"name": "New Sinners Maniac",
		"secrets": ["delusional", "ill_omened", "marked", "unrequited"],
		"town": ["archivist", "clerk", "gravedigger", "lamplighter", "medium", "monitor", "seer", "surveyor", "veteran", "warden", "diviner", "nightwatch", "gainsayer", "martyr", "coroner"],
	})


func _play_to_day(seed_v: int, npcs: int, script_def, target_day: int, verify_cache: bool = false) -> Dictionary:
	Caches.clear_all()
	Connections.cache_enabled = true
	Connections.cache_stats = {"hits": 0, "misses": 0, "wrong": 0}
	Connections.cache_verify = verify_cache
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(seed_v, npcs, script_def)
	var steps := 0
	while g.state != "over" and g.w.day < target_day and steps < 220:
		steps += 1
		g.command({"approach": "decline", "day": "wait", "talk": "bye", "night": "sleep",
			"meeting": "done" if g.town_quiet else "wait",
			"nomination": "vote no" if g.w.meeting.get("pending", {}).get("proceeded", false) else "hear"}.get(g.state, "wait"))
	var sus: Dictionary = {}
	for p in g.w.npcs:
		sus[str(p.id)] = p.suspicion.duplicate(true)
	var wrong: int = int(Connections.cache_stats.wrong)
	Connections.cache_verify = false
	return {"g": g, "sus": sus, "wrong": wrong}


## The player's board as the judge reads it: with the script, which Canvas.view leaves out. Without it no night is ever weighed as dark
## (DarkNights.share), and no Maniac is thought of.
func _judges_view(g) -> Dictionary:
	var v: Dictionary = Canvas.view(g)
	var s = g.w.case_script
	return v.merged({"script_town": s.town.duplicate(), "script_minions": s.minions.duplicate(), "script_demons": s.demons.duplicate()}, true)


func _compare_factors(view: Dictionary, cards: Array, label: String) -> void:
	Caches.clear_all()
	LiveActivity.leaf_reuse_enabled = false
	var expected = LiveActivity._factors_cs(view, cards, cards)
	Caches.clear_all()
	LiveActivity.leaf_reuse_enabled = true
	var actual = LiveActivity._factors_cs(view, cards, cards)
	check(_bit_eq(expected, actual), "%s: reuse on == off bit-for-bit" % label)


func _test_all_leaves_have_contests_guard() -> void:
	var no_c := {"profiles": []}
	var has_c := {"profiles": [], "contests": []}
	var mix_ok := {"list_mix": {"next": has_c, "alt": has_c}}
	var mix_partial := {"list_mix": {"next": has_c, "alt": no_c}}
	check(LiveActivity._all_leaves_have_contests(has_c), "_all_leaves_have_contests true when leaf has contests")
	check(not LiveActivity._all_leaves_have_contests(no_c), "_all_leaves_have_contests false when leaf lacks contests")
	check(LiveActivity._all_leaves_have_contests(mix_ok), "_all_leaves_have_contests true when all mix leaves have contests")
	check(not LiveActivity._all_leaves_have_contests(mix_partial), "_all_leaves_have_contests false when any mix leaf lacks contests")


func _test_immutability(view: Dictionary, cards: Array) -> void:
	Caches.clear_all()
	LiveActivity.leaf_reuse_enabled = true
	var mixed: Array = LiveActivity._mixed_lists(view, cards)
	var all_lists: Array = LiveActivity._spare_counts(view, cards, mixed) + mixed
	var has_count: bool = all_lists.any(func(li): return str(li.get("role", "")) == "lamplighter")
	check(has_count, "immutability fixture has Lamplighter counts in _list_mix (%d lists)" % all_lists.size())
	if not has_count:
		return
	var mix_ctx: Dictionary = LiveActivity._build_mix_ctx(view, cards)
	var count_delta: Dictionary = {"base": {}, "flipped_idx": [], "flipped_nights": {}, "flipped_tellers": {}, "has_nw": false}
	var base_res: Dictionary = LiveActivity._factors_core(view, cards, cards, str(mix_ctx.core_env_key), mix_ctx.core_sigs, false, false, count_delta)[0]
	check(count_delta.base.has("packed_checked"), "base leaf captured packed_checked for immutability check")
	if not count_delta.base.has("packed_checked"):
		return
	var orig_base_packed: Dictionary = count_delta.base.packed_checked
	var base_ints_snap := PackedInt32Array(orig_base_packed.ints)
	var base_dbls_snap := PackedFloat64Array(orig_base_packed.doubles)
	var base_prof_snap: Array = base_res.profiles.duplicate(true)
	var base_guards_snap: Dictionary = base_res.get("guards", {}).duplicate(true)
	var base_scenes_snap: Array = base_res.get("scene_tables", []).duplicate(true)
	var base_mons_snap: Array = base_res.get("monitor_tables", []).duplicate(true)
	var base_splits_snap: Array = base_res.get("scion_splits", []).duplicate(true)

	# Clear _core_cache isn't needed: _factors_core keeps an existing packed_checked in count_delta.base,
	# so the broken leaves exercise the in-place-copy FlagDutyOnly path against orig_base_packed.
	var _mixed_out: Dictionary = LiveActivity._list_mix(view, cards, cards, all_lists, {}, mix_ctx, mix_ctx.core_sigs, mix_ctx.lg_sigs, false, false, count_delta)
	check(orig_base_packed.ints == base_ints_snap, "immutability: base packed_checked.ints untouched after count-broken leaves")
	check(orig_base_packed.doubles == base_dbls_snap, "immutability: base packed_checked.doubles untouched after count-broken leaves")
	check(_bit_eq(base_res.profiles, base_prof_snap), "immutability: base profiles untouched after 1-person delta")
	check(_bit_eq(base_res.get("guards", {}), base_guards_snap), "immutability: base guards untouched")
	check(_bit_eq(base_res.get("scene_tables", []), base_scenes_snap), "immutability: base scene_tables untouched")
	check(_bit_eq(base_res.get("monitor_tables", []), base_mons_snap), "immutability: base monitor_tables untouched")
	check(_bit_eq(base_res.get("scion_splits", []), base_splits_snap), "immutability: base scion_splits untouched")


## Adds three Lamplighter counts (2 mixed + 1 spare) from the real dealt Lamplighter, a Monitor
## report on another night, and a Night Watch report on the same card set (same pattern as
## test_lamplighter_count_mix._third_count: the holder and world are real deal state; the cards
## ensure every branch—mixed, spare, NW+count, Monitor, Scion split, dark=1—is exercised).
func _add_count_fixture_cards(g, lamp_id: String, other_id: String, nw_id: String, mon_id: String) -> void:
	g.w.day = maxi(g.w.day, 4)
	for d in [1, 2, 3]:
		GameBoard.add_card(g, {"kind": "info", "source": lamp_id, "role": "lamplighter", "day": d, "phase": C.NIGHT, "data": {"count": 1}, "text": "L: night %d, 1 other out (pr1)" % d})
	if mon_id != "":
		GameBoard.add_card(g, {"kind": "info", "source": mon_id, "role": "monitor", "day": 2, "phase": C.NIGHT, "data": {"walked": true, "block": g.w.by_id[mon_id].home_block, "role": "lamplighter"}, "text": "M: night 2 (pr1)"})
	if nw_id != "":
		GameBoard.add_card(g, {"kind": "info", "source": nw_id, "role": "nightwatch", "day": 2, "phase": C.NIGHT, "data": {"block": g.w.by_id[other_id].home_block, "seen": [other_id]}, "text": "NW: night 2 (pr1)"})


## A night counts as possibly dark only if somebody was seen or watched for on it (DarkNights.to_weigh), and a sighting is what makes a contest,
## whose balance is what's skipped. Someone evil tells these, as evil may make one up.
func _add_sightings(g, whom: String, near: String, nights: Array) -> void:
	var teller: String = str(g.w.npcs.filter(func(p): return p.is_evil() and str(p.id) != whom)[0].id)
	for d in nights:
		GameBoard.add_card(g, {"kind": "sighting", "subject": [whom], "source": teller, "block": g.w.by_id[near].home_block, "day": d, "phase": C.NIGHT, "text": "S: night %d (pr1)" % d})


func _init() -> void:
	_test_all_leaves_have_contests_guard()

	# 1. Real Lamplighter + Vindictus + Scion + Monitor (New Sinners, found via FixtureSeeds)
	var f_lamp: Dictionary = FixtureSeeds.search_deal(func(g0):
		var lid := ""
		var mid := ""
		var oid := ""
		for p in g0.w.npcs:
			if p.alignment == "good" and p.role == "lamplighter":
				lid = str(p.id)
			elif p.alignment == "good" and p.role == "monitor":
				mid = str(p.id)   # a real one, as it's given a Monitor's reading (Codex on #1803)
			elif oid == "":
				oid = str(p.id)
		return {"lamp": lid, "mon": mid, "other": oid} if lid != "" and mid != "" and oid != "" else {},
		10, FixtureSeeds.SEEDS_FROM, 120, _new_sinners)
	check(not f_lamp.is_empty(), "FixtureSeeds found New Sinners deal with a real good Lamplighter and a real Monitor")
	if not f_lamp.is_empty():
		var lamp_seed: int = int(f_lamp.seed)
		LiveActivity.leaf_reuse_enabled = true
		var p_lamp: Dictionary = _play_to_day(lamp_seed, 10, _new_sinners(), 3, true)
		check(p_lamp.wrong == 0, "seed %d (real Lamplighter): Connections.cache_verify clean (wrong=%d)" % [lamp_seed, p_lamp.wrong])
		LiveActivity.leaf_reuse_enabled = false
		var p_lamp_off: Dictionary = _play_to_day(lamp_seed, 10, _new_sinners(), 3, false)
		check(_bit_eq(p_lamp.sus, p_lamp_off.sus), "seed %d day 3: exact belief parity reuse on == off" % lamp_seed)

		var g = p_lamp.g
		var lamp_id: String = str(f_lamp.lamp)
		var mon_id: String = str(f_lamp.mon)
		var other_id: String = str(f_lamp.other)
		_add_count_fixture_cards(g, lamp_id, other_id, "", mon_id)
		_add_sightings(g, other_id, lamp_id, [2])
		var v_lamp: Dictionary = _judges_view(g)
		var listener: Dictionary = {"id": other_id}
		var tagged: Array = CaseEval._list_broken(v_lamp, v_lamp.cards, listener)
		# Guarantee dark=1 runs even if the passive game hasn't hanged yet (same view, real cast).
		if not v_lamp.get("timeline", {}).get("executions", {}).has("2"):
			var tl: Dictionary = v_lamp.get("timeline", {}).duplicate(true)
			var ex: Dictionary = tl.get("executions", {})
			ex["2"] = [str(g.w.npcs.filter(func(p): return not p.is_evil() and not str(p.id) in [lamp_id, mon_id, other_id])[0].id)]
			tl["executions"] = ex
			v_lamp["timeline"] = tl
		_test_immutability(v_lamp, tagged)
		Caches.clear_all()
		var dark: Dictionary = LiveActivity._factors_cs(v_lamp, tagged, tagged)[0].get("dark_mix", {}).get("alt", {})
		check(dark.has("contests") and dark.has("list_mix"), "seed %d weighs a dark night, with a contest and a count under it" % lamp_seed)
		_compare_factors(v_lamp, tagged, "seed %d (2 mixed + 1 spare + Vindictus + Scion + Monitor)" % lamp_seed)

		# Same-night searched crime scene fallback (forces scene_tables recompute instead of reuse).
		# Deliberately synthetic: a real passive game doesn't always search a two-trace scene on
		# the exact night of a flipped Lamplighter count.
		var v_sc: Dictionary = v_lamp.duplicate(false)
		var people_ids: Array = v_sc.people.map(func(p): return str(p.id))
		var ta_list: Array = v_sc.get("trace_assessments", []).duplicate(false)
		ta_list.append({"scenes": [{
			"scene": "synthetic_same_night_scene",
			"night": 2,
			"scene_block": str(v_sc.people[0].home),
			"victim_id": people_ids[0],
			"two_cited": true,
			"scene_trace_count": 2,
			"w1": people_ids.map(func(_id): return 0.25),
			"w2": people_ids.map(func(_id): return 0.5),
		}]})
		v_sc["trace_assessments"] = ta_list
		_compare_factors(v_sc, tagged, "same-night searched crime scene fallback")

	# 2. Night Watch list + Lamplighter count (default script, found via FixtureSeeds)
	var f_nw: Dictionary = FixtureSeeds.search_deal(func(g0):
		var lid := ""
		var nwid := ""
		var oid := ""
		for p in g0.w.npcs:
			if p.role == "lamplighter":
				lid = str(p.id)
			elif p.role == "nightwatch":
				nwid = str(p.id)
			elif oid == "":
				oid = str(p.id)
		return {"lamp": lid, "nw": nwid, "other": oid} if lid != "" and nwid != "" and oid != "" else {},
		10, FixtureSeeds.SEEDS_FROM, 120)
	check(not f_nw.is_empty(), "FixtureSeeds found default deal with both Lamplighter and Night Watch")
	if not f_nw.is_empty():
		var nw_seed: int = int(f_nw.seed)
		LiveActivity.leaf_reuse_enabled = true
		var p_nw: Dictionary = _play_to_day(nw_seed, 10, null, 2, true)
		check(p_nw.wrong == 0, "seed %d (NW + Lamplighter): Connections.cache_verify clean (wrong=%d)" % [nw_seed, p_nw.wrong])
		var g2 = p_nw.g
		var l2: String = str(f_nw.lamp)
		var nw2: String = str(f_nw.nw)
		var o2: String = str(f_nw.other)
		_add_count_fixture_cards(g2, l2, o2, nw2, "")
		var v_nw: Dictionary = _judges_view(g2)
		var c_nw: Array = CaseEval._list_broken(v_nw, v_nw.cards, {"id": o2})
		for c in c_nw:
			if str(c.get("kind", "")) == "report" and str(c.get("role", "")) == "nightwatch" and not bool(c.get("quoted", false)):
				c["broken_chance"] = 0.25
				break
		_compare_factors(v_nw, c_nw, "seed %d (NW list + Lamplighter counts)" % nw_seed)

	# 3. Maniac + Vindictus + real good Lamplighter with counts and two dark nights (Lantern on #1803)
	var f_man: Dictionary = FixtureSeeds.search_deal(func(g0):
		var lid := ""
		var man_id := ""
		var others: Array = []
		for p in g0.w.npcs:
			if p.alignment == "good" and p.role == "lamplighter":
				lid = str(p.id)
			elif p.role == "maniac":
				man_id = str(p.id)
			else:
				others.append(str(p.id))
		return {"lamp": lid, "maniac": man_id, "others": others} if lid != "" and man_id != "" else {},
		10, FixtureSeeds.SEEDS_FROM, 120, _new_sinners_maniac)
	check(not f_man.is_empty(), "FixtureSeeds found Maniac + Vindictus deal with real good Lamplighter")
	if not f_man.is_empty():
		var man_seed: int = int(f_man.seed)
		LiveActivity.leaf_reuse_enabled = true
		var p_man: Dictionary = _play_to_day(man_seed, 10, _new_sinners_maniac(), 2, true)
		check(p_man.wrong == 0, "seed %d (Maniac + Lamplighter): Connections.cache_verify clean (wrong=%d)" % [man_seed, p_man.wrong])
		LiveActivity.leaf_reuse_enabled = false
		var p_man_off: Dictionary = _play_to_day(man_seed, 10, _new_sinners_maniac(), 2, false)
		check(_bit_eq(p_man.sus, p_man_off.sus), "seed %d day 2 (Maniac): exact belief parity reuse on == off" % man_seed)

		var g3 = p_man.g
		var l3: String = str(f_man.lamp)
		var hanged: Array = f_man.others.slice(0, 2)
		var o3: String = str(f_man.others[2])
		_add_count_fixture_cards(g3, l3, o3, "", "")
		_add_sightings(g3, o3, l3, [1, 2])
		var v_man: Dictionary = _judges_view(g3)
		var tl_m: Dictionary = v_man.get("timeline", {}).duplicate(true)
		var ex_m: Dictionary = tl_m.get("executions", {})
		# Two hangings, for two possibly dark nights: injected, as a passive game may not have had both.
		for d in 2:
			if not ex_m.has(str(d + 1)):
				ex_m[str(d + 1)] = [hanged[d]]
		tl_m["executions"] = ex_m
		v_man["timeline"] = tl_m
		var c_man: Array = CaseEval._list_broken(v_man, v_man.cards, {"id": o3})
		Caches.clear_all()
		var two: Dictionary = LiveActivity._factors_cs(v_man, c_man, c_man)[0].get("dark_mix", {}).get("alt", {})
		check(two.has("dark_mix") and two.dark_mix.alt.has("contests") and two.dark_mix.alt.has("maniac") and two.dark_mix.alt.has("list_mix"),
			"the Maniac town weighs two dark nights, with a contest and a count under them")
		_compare_factors(v_man, c_man, "seed %d (Maniac + Vindictus + Lamplighter counts + 2 dark nights)" % man_seed)

	LiveActivity.leaf_reuse_enabled = true
	print("list_mix_leaf_reuse: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
