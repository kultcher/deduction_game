## Storyteller Phase 1 Gentle Deal Curation tests and 200-seed distribution probe.
##   godot --headless --path . --script res://tools/test_storyteller_deal.gd
extends SceneTree

const Game = preload("res://game/game.gd")
const C = preload("res://sim/content.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const ScriptBuilder = preload("res://sim/script_builder.gd")
const StorytellerDeal = preload("res://sim/storyteller_deal.gd")
const Tuning = preload("res://sim/tuning.gd")
const LogReplay = preload("res://tools/log_replay.gd")

var checks: int = 0
var fails: int = 0


func _check(ok: bool, msg: String) -> void:
	checks += 1
	if not ok:
		fails += 1
		push_error("FAIL: " + msg)


func _deal_snapshot(sd: int, size: int, sc, curate: int) -> Dictionary:
	StorytellerDeal.enabled_override = curate
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(sd, size, sc)
	StorytellerDeal.enabled_override = -1
	var w = g.w
	var roles: Dictionary = {}
	var good_roles: Array = []
	var min_roles: Array = []
	var demon_role: String = ""
	var evil_blocks: Dictionary = {}
	var holder = null
	for n in w.npcs:
		roles[n.id] = [n.role, n.secret_mod, n.beloved, n.alignment, n.home_block]
		if n.id == w.demon_id:
			demon_role = n.role
			evil_blocks[n.home_block] = true
		elif n.id in w.minion_ids:
			min_roles.append(n.role)
			evil_blocks[n.home_block] = true
		else:
			good_roles.append(n.role)
			if n.secret_mod != "":
				holder = n
	return {
		"roles": roles,
		"good": good_roles,
		"mins": min_roles,
		"demon": demon_role,
		"bluffs": w.bluffs.duplicate(),
		"evil_blocks": evil_blocks.size(),
		"holder": holder,
		"w": w,
	}


func _collect_stats(seed_start: int, count: int, size: int, curate: int) -> Dictionary:
	var st := {
		"low_ongoing": 0,
		"all_evil_one_block": 0,
		"no_walker_bluff": 0,
		"thin_delusional_town": 0,
		"delusional_total": 0,
		"low_reader_marked": 0,
		"marked_total": 0,
		"same_block_unrequited": 0,
		"unrequited_total": 0,
		"burdens": {"delusional": 0, "marked": 0, "ill_omened": 0, "unrequited": 0},
		"legal_all": true,
	}
	var floor_need: int = 3 if size >= 9 else 2
	for sd in range(seed_start, seed_start + count):
		var d: Dictionary = _deal_snapshot(sd, size, null, curate)
		var w = d.w
		var good: Array = d.good
		var mins: Array = d.mins
		var holder = d.holder
		var b_kind: String = holder.secret_mod if holder != null else ""

		var start_ok: bool = good.filter(func(r): return r in C.START_ROLES).size() >= 2
		var id_ok: bool = good.any(func(r): return r in C.IDENTIFIER_ROLES)
		var band_ok: bool = ScriptDef.deal_ok(good + mins, size, b_kind)
		var place_ok: bool = holder == null or ScriptDef.placement_allows(b_kind, holder.role)
		st.legal_all = st.legal_all and start_ok and id_ok and band_ok and place_ok

		var ongoing_cnt: int = good.filter(func(r): return StorytellerDeal.is_curated_ongoing_info(r)).size()
		if ongoing_cnt < floor_need:
			st.low_ongoing += 1
		if d.evil_blocks == 1:
			st.all_evil_one_block += 1
		var evil_walks: bool = ("night_walker" in ScriptDef.tags_of(d.demon)) or mins.any(func(m): return "night_walker" in ScriptDef.tags_of(m))
		if evil_walks and not d.bluffs.any(func(b): return "night_walker" in ScriptDef.tags_of(b)):
			st.no_walker_bluff += 1
		if b_kind != "" and st.burdens.has(b_kind):
			st.burdens[b_kind] += 1
		if b_kind == "delusional":
			st.delusional_total += 1
			if ongoing_cnt < floor_need:
				st.thin_delusional_town += 1
		if b_kind == "marked":
			st.marked_total += 1
			var readers: int = 0
			for role in good:
				var rdef = C.role_def(role)
				if rdef != null and bool(rdef.marked_registers):
					readers += 1
			if readers < 2:
				st.low_reader_marked += 1
		if b_kind == "unrequited":
			st.unrequited_total += 1
			if holder.beloved != "" and w.by_id[holder.beloved].home_block == holder.home_block:
				st.same_block_unrequited += 1
	return st


func _init() -> void:
	# 1. Determinism when curated ON.
	var a1: Dictionary = _deal_snapshot(4242, 10, null, 1)
	var a2: Dictionary = _deal_snapshot(4242, 10, null, 1)
	_check(a1.roles == a2.roles and a1.bluffs == a2.bluffs, "curated deal is deterministic by seed")

	# 2. Custom forced roles, forced bluffs, forced burden stay respected.
	var custom = ScriptDef.default_script()
	custom.forced = ["sexton", "medium", "scion", "unrequited"]
	custom.forced_bluffs = ["seer", "clerk"]
	var custom_ok: bool = true
	for sd in range(700, 725):
		var c: Dictionary = _deal_snapshot(sd, 10, custom, 1)
		var g: Array = c.good
		var m: Array = c.mins
		var bl: Array = c.bluffs
		var h = c.holder
		custom_ok = custom_ok and ("sexton" in g) and ("medium" in g) and ("scion" in m)
		custom_ok = custom_ok and ("seer" in bl) and ("clerk" in bl)
		custom_ok = custom_ok and h != null and h.secret_mod == "unrequited"
		custom_ok = custom_ok and ScriptDef.deal_ok(g + m, 10, "unrequited")
		custom_ok = custom_ok and ScriptDef.placement_allows("unrequited", h.role)
	_check(custom_ok, "curated deals respect custom forced roles, forced bluffs, forced Unrequited, and walker band")

	# 3. 100 curated 7-NPC deals remain 100% legal.
	var st7_on: Dictionary = _collect_stats(2000, 100, 7, 1)
	_check(st7_on.legal_all, "100 curated 7-NPC deals satisfy DRAW_RULES, DEAL_RULES (incl. Unrequited), and PLACEMENT_RULES")

	# 4. 200-seed 10-NPC before/after comparison.
	var st_off: Dictionary = _collect_stats(1000, 200, 10, 0)
	var st_on: Dictionary = _collect_stats(1000, 200, 10, 1)
	_check(st_on.legal_all, "200 curated 10-NPC deals satisfy DRAW_RULES, DEAL_RULES (incl. Unrequited), and PLACEMENT_RULES")
	_check(st_on.low_ongoing <= st_off.low_ongoing, "curated low-ongoing (<3) deals <= baseline (%d vs %d)" % [st_on.low_ongoing, st_off.low_ongoing])
	_check(st_on.all_evil_one_block <= st_off.all_evil_one_block, "curated all-evil-on-one-block <= baseline (%d vs %d)" % [st_on.all_evil_one_block, st_off.all_evil_one_block])
	_check(st_on.no_walker_bluff <= st_off.no_walker_bluff, "curated zero-walker bluff pools <= baseline (%d vs %d)" % [st_on.no_walker_bluff, st_off.no_walker_bluff])
	_check(st_on.thin_delusional_town <= st_off.thin_delusional_town, "curated thin-town Delusional deals <= baseline (%d vs %d)" % [st_on.thin_delusional_town, st_off.thin_delusional_town])
	_check(st_on.low_reader_marked <= st_off.low_reader_marked, "curated low-reader (<2) Marked deals <= baseline (%d vs %d)" % [st_on.low_reader_marked, st_off.low_reader_marked])
	_check(st_on.same_block_unrequited <= st_off.same_block_unrequited, "curated same-block Unrequited beloved <= baseline (%d vs %d)" % [st_on.same_block_unrequited, st_off.same_block_unrequited])
	var all_burdens_present: bool = true
	for bk in st_on.burdens:
		all_burdens_present = all_burdens_present and int(st_on.burdens[bk]) >= 30
	_check(all_burdens_present, "all 4 burdens stay well-represented (>= 30/200) under curation (%s)" % str(st_on.burdens))

	# 5. Posthumous evil-identifiers (Executor, Gravedigger) are their own, softer pool
	#    (Michael, Dec 4): kept out of the live evil-ID count, penalised only as a pair.
	_check(StorytellerDeal.is_posthumous_evil_id("executor") and StorytellerDeal.is_posthumous_evil_id("gravedigger"),
		"Executor and Gravedigger are posthumous evil-identifiers")
	_check(not StorytellerDeal.is_posthumous_evil_id("seer") and not StorytellerDeal.is_posthumous_evil_id("archivist"),
		"Seer and Archivist are not posthumous")
	_check(not StorytellerDeal.is_live_evil_id("executor") and StorytellerDeal.is_live_evil_id("dowser") and StorytellerDeal.is_live_evil_id("seer"),
		"the live evil-ID pool leaves out the posthumous roles and keeps Dowser and Seer")
	var w10: Dictionary = {"n_npcs": 10}
	var rest: Array = ["gravedigger", "clerk", "archivist", "lamplighter", "monitor", "nightwatch", "registrar"]
	var with_pair: float = StorytellerDeal._score_town_bag(w10, ["executor"] + rest, ["poisoner"], "")
	var without: float = StorytellerDeal._score_town_bag(w10, ["martyr"] + rest, ["poisoner"], "")
	_check(is_equal_approx(with_pair - without, float(Tuning.Storyteller.POSTHUMOUS_EVIL_ID_EXCESS)),
		"dealing both posthumous readers costs POSTHUMOUS_EVIL_ID_EXCESS and nothing else (%.2f vs %.2f)" % [with_pair, without])

	# 6. A challenge that admits no legal town is re-picked, never dealt illegally (Codex on
	#    #751): forcing these six leaves the 7-NPC night-walker band short unless the
	#    Minion walks.
	var tight = ScriptDef.default_script()
	tight.forced = ["archivist", "clerk", "seer", "gravedigger", "martyr", "marked"]
	var tight_ok: bool = true
	for sd in range(900, 940):
		var c: Dictionary = _deal_snapshot(sd, 7, tight, 1)
		var burden: String = c.holder.secret_mod if c.holder != null else ""
		tight_ok = tight_ok and ScriptDef.deal_ok(c.good + c.mins, 7, burden)
	_check(tight_ok, "curated 7-NPC deals with a tight forced script stay legal (Minion re-picked)")

	# 7. Replaying a log deals the same town it was played with: curated logs carry a
	#    storyteller_deal record, and the replay follows it, not the build's setting.
	for mode in [1, 0]:
		StorytellerDeal.enabled_override = mode
		var gp = Game.new()
		gp.new_case(4242, 10)
		var events: Array = gp.w.dlog.entries.duplicate(true)
		var played: Array = gp.w.npcs.map(func(n): return n.role)
		StorytellerDeal.enabled_override = 1 - mode  # the replaying build leans the other way
		var gr = LogReplay.new_game(events)
		StorytellerDeal.enabled_override = -1
		var replayed: Array = gr.w.npcs.map(func(n): return n.role) if gr != null else []
		_check(replayed == played, "replay of %s log deals the same roles" % ("a curated" if mode == 1 else "an uncurated"))

	print("STORYTELLER 200-SEED 10-NPC COMPARISON (1000..1199):")
	print("  low_ongoing (<3):           off=%d/200  on=%d/200" % [st_off.low_ongoing, st_on.low_ongoing])
	print("  all_evil_same_block:        off=%d/200  on=%d/200" % [st_off.all_evil_one_block, st_on.all_evil_one_block])
	print("  no_walker_bluff:            off=%d/200  on=%d/200" % [st_off.no_walker_bluff, st_on.no_walker_bluff])
	print("  thin_delusional_town:       off=%d/%d   on=%d/%d" % [st_off.thin_delusional_town, st_off.delusional_total, st_on.thin_delusional_town, st_on.delusional_total])
	print("  low_reader_marked (<2):     off=%d/%d   on=%d/%d" % [st_off.low_reader_marked, st_off.marked_total, st_on.low_reader_marked, st_on.marked_total])
	print("  same_block_unrequited:      off=%d/%d   on=%d/%d" % [st_off.same_block_unrequited, st_off.unrequited_total, st_on.same_block_unrequited, st_on.unrequited_total])
	print("  burdens_off=%s" % str(st_off.burdens))
	print("  burdens_on =%s" % str(st_on.burdens))
	print("STORYTELLER 100-SEED 7-NPC CURATED: low_ongoing=%d/100 all_evil_1blk=%d/100 no_walk_bluff=%d/100 thin_del=%d/%d low_mk=%d/%d same_blk_unreq=%d/%d burdens=%s" % [
		st7_on.low_ongoing, st7_on.all_evil_one_block, st7_on.no_walker_bluff,
		st7_on.thin_delusional_town, st7_on.delusional_total,
		st7_on.low_reader_marked, st7_on.marked_total,
		st7_on.same_block_unrequited, st7_on.unrequited_total, str(st7_on.burdens)])

	if fails == 0:
		print("test_storyteller_deal: ALL %d CHECKS PASSED" % checks)
		quit(0)
	else:
		printerr("test_storyteller_deal: %d/%d FAILED" % [fails, checks])
		quit(1)
