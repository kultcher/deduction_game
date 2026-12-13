## Evil bluffing the Sexton fakes one toll (Michael, Nov 30; playtest 90470, Coroner #665):
## on a night a real Sexton would toll (the same weighing), once per case, logged as a lie;
## asked about that night it gives the Sexton's duty story; it tells of the toll only once the
## bell would have worn off; and it rings nothing (no suppression).
##   godot --headless --path . --script res://tools/test_sexton_fake_toll.gd
extends SceneTree

const Game = preload("res://game/game.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")
const C = preload("res://sim/content.gd")
const Draw = preload("res://tools/fixtures/decision_draw.gd")

var checks: int = 0
var fails: int = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
		print("FAIL ", label)

func _initialize() -> void:
	call_deferred("_run")

func _step_to_night(g) -> void:
	for _i in range(200):
		if g.state in ["night", "over"]:
			break
		match str(g.state):
			"approach": g.command("decline")
			"nomination": g.command("vote no" if g.w.meeting.pending.get("proceeded", false) else "hear")
			"meeting": g.command("done" if g.town_quiet else "wait")
			_: g.command("wait")

## The first fixture seed whose Demon gets the forced Sexton bluff, made to fake its toll on
## night 1 (Beadle, Dec 6): the toll is a nightly weighing, and waiting for one cost minutes of
## play on some deals. Only that first draw is replaced after consumption; later nights run
## unforced, so the once-per-case guard is tested honestly. {g, n, night, seed}.
func _faked() -> Dictionary:
	for seed_v in range(FixtureSeeds.SEEDS_FROM, FixtureSeeds.SEEDS_FROM + FixtureSeeds.SEEDS_COUNT):
		var sc = ScriptDef.default_script()
		if not "sexton" in sc.town:
			continue
		sc.forced_bluffs = ["sexton"]
		var g := Game.new()
		g.new_case(seed_v, 10, sc)
		var d = g.w.demon()
		if str(g.w.evil_plan["bluffs"].get(d.id, "")) != "sexton":
			continue
		# A forced bluff is out of play, so forcing the topic moves only the bluffer.
		if g.w.npcs.any(func(m): return m.alive and not m.is_evil() and m.role == "sexton"):
			continue
		_step_to_night(g)
		if g.state == "over":
			continue
		var draw := Draw.new(g.w, d.id, "sexton_toll", 0.0, "", "", C.NIGHT)
		g.command("sleep")
		if not draw.finish(g.w):
			return {}
		var fn: int = int(d.dialogue_memory.get("fake_toll_night", -1))
		if fn >= 0:
			return {"g": g, "n": d, "night": fn, "seed": seed_v}
	return {}

func _run() -> void:
	var f: Dictionary = _faked()
	check(not f.is_empty(), "the Sexton-bluffing Demon, made to toll on night 1, fakes it then")
	if f.is_empty():
		print("Sexton fake toll: %d checks, %d failures" % [checks, fails])
		quit(1)
		return
	var g = f.g
	var w = g.w
	var d = f.n
	var nd: int = int(f.night)
	var sdef = C.role_def("sexton")
	var fakes: Array = d.info_log.filter(func(e): return str(e.get("role", "")) == "sexton")
	check(fakes.size() == 1 and int(fakes[0].get("day", -1)) == nd and nd >= 1, "one fake toll, on night %d (not night 0)" % nd)
	check(fakes.size() == 1 and bool(fakes[0].get("fake", false)) and str(fakes[0].get("why", "")).begins_with("evil fabrication"), "it's a logged lie, with its reason")
	check(w.sexton_suppression_night != nd and w.sexton_tolled_night != nd, "no bell actually rang: minions aren't suppressed")
	# More nights: still only one.
	for _n in range(3):
		if g.state == "over":
			break
		_step_to_night(g)
		if g.state == "over":
			break
		g.command("sleep")
	check(d.info_log.filter(func(e): return str(e.get("role", "")) == "sexton").size() == 1, "never a second toll")
	# The night's story, once it has claimed the Sexton.
	d.claimed_role = "sexton"
	check(sdef.uses_night_duty_alibi(w, d, nd, false), "asked about night %d, it tells the Sexton's duty story even though it stayed home" % nd)
	check(not sdef.uses_night_duty_alibi(w, d, nd + 1, false), "but not for another night")
	# Told on the real Sexton's timing.
	var e: Dictionary = fakes[0]
	var day_was: int = w.day
	w.day = nd + 1
	check(not sdef.may_share_reading(w, d, e), "the day after the 'toll' it keeps quiet, as a real Sexton does while the bell holds")
	# Nor in private gossip: the NPC-to-NPC share offers it only on that timing (Codex on #741).
	var Social = load("res://sim/social.gd")
	# A good listener, living if any is left (the extra nights can leave the town with none).
	var goods: Array = w.npcs.filter(func(m): return not m.is_evil())
	goods.sort_custom(func(a, b): return a.alive and not b.alive)
	var listener = goods[0]
	var offers: Callable = func() -> bool:
		for i in 40:
			var it = Social._pick_item(w, d, listener)
			if it is Dictionary and str(it.get("kind", "")) == "reading" and str(it.get("entry", {}).get("role", "")) == "sexton":
				return true
		return false
	var was_shared: bool = bool(e.get("shared", false))
	e["shared"] = false
	check(not offers.call(), "nor gossips of it the day after")
	w.day = nd + 2
	check(sdef.may_share_reading(w, d, e), "from the second morning it may tell of it")
	e["shared"] = was_shared
	# At the meeting (Codex on #741): out as the Sexton, it tells the town of the toll on the
	# real one's timing, in the real one's words, once.
	var MM = load("res://sim/mind_meeting.gd")
	var told: Callable = func() -> bool:
		var ls: Array = []
		var fs: Array = []
		MM._go_public(w, d, ls, fs)
		return fs.any(func(x): return str(x.get("duty", "")) == "sexton" and bool(x.get("public", false)) and int(x.get("day", -1)) == nd)
	d.claim_public = true
	d.dialogue_memory.erase("toll_told_public")
	w.day = nd + 1
	check(not told.call(), "at the meeting the day after, it doesn't yet tell of the toll")
	w.day = nd + 2
	check(told.call(), "from the second day, it tells the town it tolled the bell, as a real Sexton does")
	check(not told.call(), "and only once")
	w.day = day_was
	print("Sexton fake toll (seed %d): %d checks, %d failures" % [int(f.seed), checks, fails])
	quit(1 if fails else 0)
