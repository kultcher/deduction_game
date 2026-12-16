## Evil bluffing the Sexton fakes one toll (Michael, Nov 30; playtest 90470, Coroner #665):
## on a night a real Sexton would toll (the same weighing), once per case, logged as a lie;
## asked about that night it gives the Sexton's duty story; it tells of the toll only once the
## bell would have worn off; and it rings nothing (no suppression).
##   godot --headless --path . --script res://tools/test_sexton_fake_toll.gd
extends SceneTree

const FixtureSeeds = preload("res://tools/fixture_seeds.gd")
const DEAL_LIMIT = 12
const ScriptDef = preload("res://sim/script_def.gd")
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

# Codex on #1020. Select the cast before exercising any toll decision.
func _deal(sc) -> Dictionary:
	var pick := func(g) -> Dictionary:
		var d = g.w.demon()
		if d == null or g.w.evil_plan.bluffs.get(d.id) != "sexton" or g.w.npcs.any(func(m): return m.role == "sexton"):
			return {}
		return {"demon": d}
	var found := FixtureSeeds.search_deal(pick, 7, FixtureSeeds.SEEDS_FROM, DEAL_LIMIT, sc)
	check(not found.is_empty(), "need a Demon bluffing an absent Sexton within %d deals" % DEAL_LIMIT)
	return found


# The script assigns its first forced bluff to the Demon. Exercise the real
# fabrication pass without simulating several days of unrelated meetings.
func _run() -> void:
	var sc = ScriptDef.default_script()
	sc.forced_bluffs = ["sexton"]
	if not sc.ok(7):
		check(false, str(sc.check(7).errors))
		quit(1)
		return
	var deal := _deal(sc)
	if deal.is_empty():
		quit(1)
		return
	var w = deal.g.w
	var d = deal.demon
	var sdef = C.role_def("sexton")
	check(w.evil_plan.bluffs.get(d.id) == "sexton" and not w.npcs.any(func(m): return m.role == "sexton"), "only a bluff")
	w.phase = C.NIGHT
	w.day = 0
	var draw := Draw.new(w, d.id, "sexton_toll", null, "", "", -1, false)
	check(sdef.generate_bluff_reading(w, d, w.evil_plan, "", null, []).is_empty(), "no toll on setup night")
	check(draw.finish(w), "setup night skips the roll")
	var nd := 1
	w.day = nd
	draw = Draw.new(w, d.id, "sexton_toll", 1.0)
	check(sdef.generate_bluff_reading(w, d, w.evil_plan, "", null, []).is_empty(), "high roll declines")
	check(draw.finish(w) and not d.dialogue_memory.has("fake_toll_night"), "declining does not spend the toll")
	# Start the positive case on a fresh deal so it really is the first attempt.
	deal = _deal(sc)
	if deal.is_empty():
		quit(1)
		return
	w = deal.g.w
	d = deal.demon
	w.phase = C.NIGHT
	w.day = nd
	check(w.evil_plan.bluffs.get(d.id) == "sexton", "Demon assigned the forced bluff")
	# A missing draw on this eligible night is a failure. Never try another deal.
	draw = Draw.new(w, d.id, "sexton_toll", 0.0)
	w.resolve_night()
	check(draw.finish(w) and d.dialogue_memory.get("fake_toll_night") == nd, "night one rolls once and spends the toll")
	var fakes: Array = d.info_log.filter(func(e): return str(e.get("role", "")) == "sexton")
	check(fakes.size() == 1 and int(fakes[0].get("day", -1)) == nd and nd >= 1, "one fake toll, on night %d (not night 0)" % nd)
	check(fakes.size() == 1 and bool(fakes[0].get("fake", false)) and str(fakes[0].get("why", "")).begins_with("evil fabrication"), "it's a logged lie, with its reason")
	check(w.sexton_suppression_night != nd and w.sexton_tolled_night != nd, "no bell actually rang: minions aren't suppressed")
	if fakes.size() != 1:
		quit(1)
		return
	w.day = nd + 1
	draw = Draw.new(w, d.id, "sexton_toll", null, "", "", -1, false)
	w.resolve_night()
	check(draw.finish(w), "spent toll never rolls on the next night")
	w.phase = C.EVENING
	check(d.info_log.filter(func(e): return str(e.get("role", "")) == "sexton").size() == 1, "never a second toll")
	# The night's story, once it has claimed the Sexton.
	d.claimed_role = "sexton"
	check(sdef.uses_night_duty_alibi(w, d, nd, false), "asked about night %d, it tells the Sexton's duty story even though it stayed home" % nd)
	check(not sdef.uses_night_duty_alibi(w, d, nd + 1, false), "but not for another night")
	# Told on the real Sexton's timing.
	var e: Dictionary = fakes[0]
	# Nor in private gossip: the NPC-to-NPC share offers it only on that timing (Codex on #741).
	var Social = load("res://sim/social.gd")
	var listener = w.living_good()[0]
	d.npc_trust[listener.id] = 1.0
	w.dlog.live_feed.enabled = true
	# At the meeting (Codex on #741): out as the Sexton, it tells the town of the toll on the
	# real one's timing, in the real one's words, once.
	var MM = load("res://sim/mind_meeting.gd")
	var told: Callable = func() -> bool:
		var ls: Array = []
		var fs: Array = []
		MM._go_public(w, d, ls, fs)
		return fs.any(func(x): return str(x.get("duty", "")) == "sexton" and bool(x.get("public", false)) and int(x.get("day", -1)) == nd)
	d.claim_public = true
	check(not d.dialogue_memory.get("toll_told_public", false), "toll still private")
	# Inspect eligibility before disclosure on each day. No sampling or rewinding.
	for day in [nd + 1, nd + 2]:
		w.day = day
		w.dlog.configure_trace(true)
		var item = Social._pick_item(w, d, listener)
		var rolls = w.dlog.trace_events().filter(func(ev): return ev.type == "decision" and ev.data.kind == "npc_share")
		var due: bool = day == nd + 2
		# With no other gossip on day two, _pick_item returns null before
		# drawing. Day three must still produce a roll with the toll in it.
		var key := "reading:%d:sexton" % nd
		var empty_pool: bool = rolls.is_empty() and item == null
		var valid: bool = rolls.size() == 1 and rolls[0].data.details.weights.has(key) == due
		check(valid or (not due and empty_pool), "gossip eligibility on day %d" % day)
		check(sdef.may_share_reading(w, d, e) == due, "gift timing on day %d" % day)
		check(told.call() == due, "public toll on day %d only when due" % day)
	check(not told.call(), "and only once")
	print("Sexton fake toll (seed %d): %d checks, %d failures" % [w.seed_value, checks, fails])
	quit(1 if fails else 0)
