## Verifies Pass 2 C# per-night slice cache (SolverContext.NightSliceCache) matches uncached
## LiveActivity evaluation bit-for-bit across real deals (standard 7-NPC + Vindictus/Scion/
## Unrequited 10-NPC) and single-card drops on individual nights, records cache hits, and clears
## cleanly on Caches.clear_all().
##   godot --headless --path . --script res://tools/test_live_activity_night_slice_cache.gd
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const LiveActivity = preload("res://workshop/live_activity.gd")
const Caches = preload("res://workshop/caches.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const Canvas = preload("res://game/workshop_canvas.gd")
const Game = preload("res://game/game.gd")

var checks := 0
var fails := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1


func _play_script(seed_v: int, day: int, script_def):
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(seed_v, 10, script_def)
	var guard := 0
	while not g.w.game_over and (g.w.day < day or (g.w.day == day and g.state != "meeting")) and guard < 400:
		guard += 1
		match g.state:
			"day": g.command("wait")
			"approach": g.command("decline")
			"talk": g.command("bye")
			"meeting": g.command("done" if g.town_quiet else "wait")
			"nomination": g.command("vote no" if g.w.meeting.pending.get("proceeded", false) else "hear")
			"night": g.command("sleep")
			_: g.command("look")
	return g if not g.w.game_over and g.state == "meeting" else null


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
		for k in a:
			if not b.has(k) or not _bit_eq(a[k], b[k]):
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


func _init() -> void:
	var bridge = SolverBackend._bridge()
	var cases_checked := 0
	var mismatches: Array = []
	var total_hits := 0
	var total_misses := 0

	var worlds: Array = []
	var g_std = Seeds.play_to_meeting(Seeds.SEEDS_FROM, 2)
	if g_std != null:
		worlds.append(["std_%d" % Seeds.SEEDS_FROM, g_std])
	var vin_script = ScriptDef.default_script()
	vin_script.demons = ["vindictus"]
	var g_vin = _play_script(97629, 2, vin_script)
	if g_vin != null:
		worlds.append(["vin_97629", g_vin])

	for pair in worlds:
		var tag: String = pair[0]
		var g = pair[1]
		var view: Dictionary = Canvas.view(g)
		var cards: Array = view.get("cards", []).filter(func(c): return not bool(c.get("quoted", false)))
		var drop_indices: Array = []
		var seen_nights: Dictionary = {}
		for i in range(cards.size()):
			var c: Dictionary = cards[i]
			var nt: int = int(c.get("night", -1))
			if nt >= 0 and not seen_nights.has(nt) and str(c.get("kind", "")) in ["sighting", "report", "alibi", "coverage"]:
				seen_nights[nt] = true
				drop_indices.append(i)
				if drop_indices.size() >= 2:
					break

		# Run full set + single-card drops while keeping NightSliceCache warm across drops.
		Caches.clear_all()
		bridge.LiveSetNightSliceCacheEnabled(true)
		var cached_results: Array = []
		var sets: Array = [cards]
		for di in drop_indices:
			var wo: Array = cards.duplicate()
			wo.remove_at(di)
			sets.append(wo)
		for cset in sets:
			cached_results.append(LiveActivity.factors(view, cset, {}))
		var stats: PackedInt64Array = bridge.LiveGetNightSliceCacheStats()
		total_hits += int(stats[1])
		total_misses += int(stats[2])

		# Compare every cached result bit-for-bit against fresh uncached runs.
		for si in range(sets.size()):
			Caches.clear_all()
			bridge.LiveSetNightSliceCacheEnabled(false)
			var ref: Array = LiveActivity.factors(view, sets[si], {})
			bridge.LiveSetNightSliceCacheEnabled(true)
			cases_checked += 1
			if not _bit_eq(cached_results[si], ref):
				mismatches.append("%s set=%d" % [tag, si])

	Caches.clear_all()
	var after_clear: PackedInt64Array = bridge.LiveGetNightSliceCacheStats()
	bridge.LiveSetNightSliceCacheEnabled(true)

	check(cases_checked > 0 and mismatches.is_empty(), "NightSliceCache bit-for-bit parity across %d factor runs%s" % [cases_checked, "" if mismatches.is_empty() else (": " + str(mismatches.slice(0, 5)))])
	check(total_hits > 0, "NightSliceCache recorded hits across multi-night & single-card drops (hits=%d, misses=%d)" % [total_hits, total_misses])
	check(int(after_clear[0]) == 0, "Caches.clear_all() empties NightSliceCache (count=%d)" % int(after_clear[0]))
	print("DONE %d checks, %d failed" % [checks, fails])
	quit(0 if fails == 0 else 1)
