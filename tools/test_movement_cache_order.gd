## The movement factor cache (LiveActivity.factors) must never change an answer: the factor
## build reads the whole card list and sums in its order, so the same cards in another order
## can score a last bit apart. Seed 692 on Beadle's #662: a hit returned the other order's
## factor, so Agnes's suspicion of Bart moved ~1e-17 with CaseEval.cache_enabled (Lantern,
## Nov 30). The cache keys on the card order, and what it returns matches a fresh build.
##   godot --headless --path . --script res://tools/test_movement_cache_order.gd
extends SceneTree

const GameBoard = preload("res://game/game_board.gd")
const Game = preload("res://game/game.gd")
const Live = preload("res://game/workshop_canvas.gd")
const LiveActivity = preload("res://workshop/live_activity.gd")
const C = preload("res://sim/content.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const Solver = preload("res://workshop/solver.gd")
const CaseEval = preload("res://workshop/case_eval.gd")
const WorkshopCaches = preload("res://workshop/caches.gd")
const Seeds = preload("res://tools/fixture_seeds.gd")

var checks = 0
var fails = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1


func _init() -> void:
	var g = Game.new()
	g.log_dir = "user://test_logs"
	g.new_case(5, 7)
	g.w.day = 3
	var good: Array = g.w.living_good()
	var x = good[0]
	var y = good[1]
	var z = good[2]
	var other: String = "market" if x.home_block != "market" else "docks"
	GameBoard.add_card(g, {"kind": "sighting", "subject": [x.id], "source": y.id, "day": 1, "phase": C.NIGHT, "block": other, "text": "S1"})
	GameBoard.add_card(g, {"kind": "alibi", "subject": [x.id], "source": x.id, "day": 1, "phase": C.NIGHT, "home": true, "block": x.home_block, "text": "A1"})
	GameBoard.add_card(g, {"kind": "claim", "subject": [z.id], "source": z.id, "role": "nightwatch", "text": "C1"})
	GameBoard.add_card(g, {"kind": "sighting", "subject": [z.id], "source": x.id, "day": 2, "phase": C.NIGHT, "block": other, "text": "S2"})
	var view: Dictionary = Live.view(g)
	var cards: Array = view.cards.filter(func(c): return str(c.get("text", "")) in ["S1", "A1", "C1", "S2"])
	check(cards.size() == 4, "the four cards reach the judge (%d)" % cards.size())
	# Only the claim moves (as on seed 692): the movement cards keep their order, so the old key,
	# which listed only those, could not tell the two lists apart.
	var claim: Array = cards.filter(func(c): return str(c.get("text", "")) == "C1")
	var rest: Array = cards.filter(func(c): return str(c.get("text", "")) != "C1")
	cards = rest.slice(0, 2) + claim + rest.slice(2)
	var reordered: Array = claim + rest

	LiveActivity.cache.clear()
	var first: Array = LiveActivity.factors(view, cards, {})
	var size_one: int = LiveActivity.cache.size()
	var hit: Array = LiveActivity.factors(view, reordered, {})
	check(size_one == 1 and LiveActivity.cache.size() == 2,
		"the same cards with the claim moved take their own cache entry (%d then %d)" % [size_one, LiveActivity.cache.size()])
	LiveActivity.cache.clear()
	var fresh: Array = LiveActivity.factors(view, reordered, {})
	check(not first.is_empty() and var_to_bytes(hit) == var_to_bytes(fresh),
		"what the cache returns for the reordered cards is what a fresh build gives, to the bit")
	var again: Array = LiveActivity.factors(view, reordered, {})
	check(var_to_bytes(again) == var_to_bytes(fresh), "a repeat of the same order still hits and matches")
	# Every card is in the key, not only the movement kinds: the build packs every card and reads
	# context cards (relationships(): bonds, homes), so lists that differ only by such a card must
	# not share an entry. A filtered key let them (seed 54875 on #1175, record 280; Lantern, Dec 20).
	var bond: Dictionary = {"id": "bd1", "fact_id": "bd1", "kind": "context", "context_kind": "bond", "subjects": [x.id, z.id],
		"data": {"kind": "bond", "subjects": [x.id, z.id]}, "text": "B1"}
	LiveActivity.cache.clear()
	LiveActivity.factors(view, reordered, {})
	var with_b: Array = LiveActivity.factors(view, reordered + [bond], {})
	check(LiveActivity.cache.size() == 2, "a list with one more bond card takes its own cache entry (%d)" % LiveActivity.cache.size())
	LiveActivity.cache.clear()
	var fresh_b: Array = LiveActivity.factors(view, reordered + [bond], {})
	check(var_to_bytes(with_b) == var_to_bytes(fresh_b), "and what it returns is what a fresh build of that list gives, to the bit")

	# Regression (Codex on #1264): compacted MoveRoleOther claims and Medium relays of the same
	# speaker's same role must keep matching role tokens and aggregate hearing strength in BOTH
	# card orders, including when the speaker died before the relay.
	var dead_seer: Dictionary = {"id": x.id, "home": x.home_block}
	var r_view: Dictionary = {
		"live_activity": true,
		"people": view.people.map(func(p): return {"id": p.id, "home": p.get("home", "")}),
		"timeline": {"deaths": {x.id: 2}, "events": []},
		"chronology": {},
		"regular_haunts": {},
	}
	var weak_claim: Dictionary = {"id": "rc1", "kind": "claim", "source": x.id, "role": "seer", "hearing_weight": 0.4}
	var public_claim: Dictionary = {"id": "rc2", "kind": "claim", "source": x.id, "role": "seer"}
	var relay_08: Dictionary = {"id": "rr1", "kind": "report", "source": x.id, "relay_source": y.id, "role": "seer", "night": 1, "hearing_weight": 0.8, "relay_observed_at": {"day": 2}}
	var relay_04: Dictionary = {"id": "rr2", "kind": "report", "source": x.id, "relay_source": y.id, "role": "seer", "night": 1, "hearing_weight": 0.4, "relay_observed_at": {"day": 2}}
	var seen_x: Dictionary = {"id": "rs1", "kind": "sighting", "source": z.id, "subject": x.id, "subjects": [x.id], "block": other, "night": 1}
	# Order 1: weak claim (0.4) followed by stronger relay (0.8) -> RoleHearing must be 0.8, not 0.4.
	var ref_08_claim: Dictionary = {"id": "rc_ref08", "kind": "claim", "source": x.id, "role": "seer", "hearing_weight": 0.8}
	var ref_08: float = LiveActivity._likelihood(r_view, [ref_08_claim, relay_08, seen_x], dead_seer, "good")
	var got_08: float = LiveActivity._likelihood(r_view, [weak_claim, relay_08, seen_x], dead_seer, "good")
	var only_04: float = LiveActivity._likelihood(r_view, [weak_claim, relay_04, seen_x], dead_seer, "good")
	check(is_equal_approx(got_08, ref_08) and not is_equal_approx(got_08, only_04),
		"weak claim (0.4) followed by stronger relay (0.8) preserves 0.8 hearing strength (got %.6f, ref %.6f, 0.4-only %.6f)" % [got_08, ref_08, only_04])
	# Order 2: relay (0.4) followed by public claim (default 1.0) -> RoleHearing must be 1.0, not 0.4.
	var ref_10: float = LiveActivity._likelihood(r_view, [public_claim, relay_04, seen_x], dead_seer, "good")
	var got_10: float = LiveActivity._likelihood(r_view, [relay_04, public_claim, seen_x], dead_seer, "good")
	check(is_equal_approx(got_10, ref_10) and not is_equal_approx(got_10, only_04),
		"relay (0.4) followed by public claim (1.0) preserves 1.0 hearing strength (got %.6f, ref %.6f, 0.4-only %.6f)" % [got_10, ref_10, only_04])
	# Verify duplicate default hearing weight case (Codex finding #1, confirmed non-issue).
	var w_report: Dictionary = {"id": "rw1", "kind": "report", "source": x.id, "role": "seer", "night": 1, "hearing_weight": 0.4}
	var got_dup10: float = LiveActivity._likelihood(r_view, [w_report, public_claim, seen_x], dead_seer, "good")
	var ref_dup10: float = LiveActivity._likelihood(r_view, [public_claim, seen_x], dead_seer, "good")
	var only_w04: float = LiveActivity._likelihood(r_view, [w_report, seen_x], dead_seer, "good")
	check(is_equal_approx(got_dup10, ref_dup10) and not is_equal_approx(got_dup10, only_w04),
		"weighted report (0.4) followed by unweighted public claim (1.0) keeps 1.0 strength (got %.6f, ref %.6f, 0.4-only %.6f)" % [got_dup10, ref_dup10, only_w04])

	# Regression (Codex on #1287): when a relayed Night Watch report omits its original speaker,
	# alt_of strips that report while contesting the relayer, exposing a later non-movement role
	# claim from the same speaker and its hearing_weight. The contest result cache key must keep
	# those fallback claims distinct even though _pack_activity_cards compacts them out of the
	# full card list.
	var c_view: Dictionary = {
		"live_activity": true,
		"people": view.people.map(func(p): return {"id": p.id, "home": p.get("home", "")}),
		"timeline": {"deaths": {x.id: 2}, "events": []},
		"chronology": {},
		"regular_haunts": {},
		"evil_count": 2,
	}
	var nw_relay: Dictionary = {"id": "cr_nw", "kind": "report", "source": x.id, "relay_source": y.id, "role": "nightwatch", "night": 1, "hearing_weight": 0.9, "relay_observed_at": {"day": 2}, "data": {"block": other, "who": z.id, "out": false}}
	# The same dead soul, through the same Medium, on another night: x is contested by y, whose relays go together where y is evil.
	var home_relay: Dictionary = {"id": "cr_hm", "kind": "alibi", "source": x.id, "subject": x.id, "subjects": [x.id], "relay_source": y.id, "night": 0, "hearing_weight": 0.9, "relay_observed_at": {"day": 2}, "block": other}
	var seer_weak: Dictionary = {"id": "cr_c1", "kind": "claim", "source": x.id, "role": "seer", "hearing_weight": 0.2}
	var seer_strong: Dictionary = {"id": "cr_c1", "kind": "claim", "source": x.id, "role": "seer", "hearing_weight": 0.9}
	var seen_x_c: Dictionary = {"id": "cr_s1", "kind": "sighting", "source": z.id, "subject": x.id, "subjects": [x.id], "block": other, "night": 1}
	LiveActivity.cache.clear()
	LiveActivity._contests_result_cache.clear()
	LiveActivity._core_cache.clear()
	LiveActivity._log_good_cache.clear()
	LiveActivity._factor_handles.clear()
	var f_weak: Array = LiveActivity._factors_core(c_view, [nw_relay, home_relay, seer_weak, seen_x_c], [])
	var f_strong_cached: Array = LiveActivity._factors_core(c_view, [nw_relay, home_relay, seer_strong, seen_x_c], [])
	LiveActivity._contests_result_cache.clear()
	LiveActivity._core_cache.clear()
	var f_strong_fresh: Array = LiveActivity._factors_core(c_view, [nw_relay, home_relay, seer_strong, seen_x_c], [])
	var c_weak: Array = f_weak[0].get("contests", [])
	var c_strong_cached: Array = f_strong_cached[0].get("contests", [])
	var c_strong_fresh: Array = f_strong_fresh[0].get("contests", [])
	check(not c_weak.is_empty() and var_to_bytes(c_weak) != var_to_bytes(c_strong_fresh),
		"fallback non-movement role claim hearing_weight changes contest likelihoods when relayed Night Watch report is removed")
	check(var_to_bytes(c_strong_cached) == var_to_bytes(c_strong_fresh),
		"contest result cache does not reuse weak fallback claim (0.2) for strong fallback claim (0.9)")
	# Lantern on #1287: dead soul who never claimed publicly, with a relayed Night Watch reading
	# followed by a private Clerk claim — both changing hearing_weight and removing the claim
	# must miss the contest result cache.
	var clerk_weak: Dictionary = {"id": "cr_clk", "kind": "claim", "source": x.id, "role": "clerk", "hearing_weight": 0.2}
	var clerk_strong: Dictionary = {"id": "cr_clk", "kind": "claim", "source": x.id, "role": "clerk", "hearing_weight": 0.9}
	LiveActivity._contests_result_cache.clear()
	LiveActivity._core_cache.clear()
	var f_no_clk: Array = LiveActivity._factors_core(c_view, [nw_relay, home_relay, seen_x_c], [])
	var f_clk_weak_cached: Array = LiveActivity._factors_core(c_view, [nw_relay, home_relay, clerk_weak, seen_x_c], [])
	LiveActivity._contests_result_cache.clear()
	LiveActivity._core_cache.clear()
	var f_clk_weak_fresh: Array = LiveActivity._factors_core(c_view, [nw_relay, home_relay, clerk_weak, seen_x_c], [])
	var f_clk_strong_cached: Array = LiveActivity._factors_core(c_view, [nw_relay, home_relay, clerk_strong, seen_x_c], [])
	LiveActivity._contests_result_cache.clear()
	LiveActivity._core_cache.clear()
	var f_clk_strong_fresh: Array = LiveActivity._factors_core(c_view, [nw_relay, home_relay, clerk_strong, seen_x_c], [])
	var c_no_clk: Array = f_no_clk[0].get("contests", [])
	var c_clk_wc: Array = f_clk_weak_cached[0].get("contests", [])
	var c_clk_wf: Array = f_clk_weak_fresh[0].get("contests", [])
	var c_clk_sc: Array = f_clk_strong_cached[0].get("contests", [])
	var c_clk_sf: Array = f_clk_strong_fresh[0].get("contests", [])
	check(var_to_bytes(c_no_clk) != var_to_bytes(c_clk_wf) and var_to_bytes(c_clk_wc) == var_to_bytes(c_clk_wf),
		"contest result cache separates missing vs present private Clerk claim behind relayed Night Watch report")
	check(var_to_bytes(c_clk_wf) != var_to_bytes(c_clk_sf) and var_to_bytes(c_clk_sc) == var_to_bytes(c_clk_sf),
		"contest result cache separates weak (0.2) vs strong (0.9) private Clerk claim behind relayed Night Watch report")

	# _list_mix cache parity (_core_cache + _log_good_cache):
	# 1. Night Watch broken_chance changes reuse _core_cache and _log_good_cache and match fresh.
	var nw_b1: Dictionary = {"id": "lm_nw", "kind": "report", "source": y.id, "role": "nightwatch", "night": 1, "broken_chance": 0.1, "data": {"block": other, "who": x.id, "out": true}}
	var nw_b2: Dictionary = {"id": "lm_nw", "kind": "report", "source": y.id, "role": "nightwatch", "night": 1, "broken_chance": 0.35, "data": {"block": other, "who": x.id, "out": true}}
	var lm_obs: Array = [nw_b1, seen_x_c]
	var lm_obs2: Array = [nw_b2, seen_x_c]
	LiveActivity._core_cache.clear()
	LiveActivity._log_good_cache.clear()
	var lm1: Array = LiveActivity._factors_cs(c_view, lm_obs, lm_obs)
	var cc_after_1: int = LiveActivity._core_cache.size()
	var lg_after_1: int = LiveActivity._log_good_cache.size()
	var lm2_cached: Array = LiveActivity._factors_cs(c_view, lm_obs2, lm_obs2)
	check(cc_after_1 == 2 and LiveActivity._core_cache.size() == 2 and lg_after_1 == 2 and LiveActivity._log_good_cache.size() == 2,
		"_core_cache and _log_good_cache reuse entries when Night Watch broken_chance changes (cc=%d->%d, lg=%d->%d)" % [cc_after_1, LiveActivity._core_cache.size(), lg_after_1, LiveActivity._log_good_cache.size()])
	LiveActivity._core_cache.clear()
	LiveActivity._log_good_cache.clear()
	var lm2_fresh: Array = LiveActivity._factors_cs(c_view, lm_obs2, lm_obs2)
	check(not lm1.is_empty() and var_to_bytes(lm2_cached) == var_to_bytes(lm2_fresh),
		"_list_mix cached result matches fresh build bit-for-bit after broken_chance change")
	# 2. Monitor broken_chance change MUST miss _core_cache (monitor_tables reads broken_chance).
	# Include a Night Watch card and call _factors_cs so _core_cache runs through mix_ctx.
	var mon_b1: Dictionary = {"id": "lm_mon", "kind": "report", "source": y.id, "role": "monitor", "night": 1, "broken_chance": 0.1, "data": {"block": other, "walked": true, "role": "seer"}}
	var mon_b2: Dictionary = {"id": "lm_mon", "kind": "report", "source": y.id, "role": "monitor", "night": 1, "broken_chance": 0.35, "data": {"block": other, "walked": true, "role": "seer"}}
	LiveActivity._core_cache.clear()
	LiveActivity._log_good_cache.clear()
	LiveActivity._factors_cs(c_view, [nw_b1, mon_b1, seen_x_c], [nw_b1, mon_b1, seen_x_c])
	var mon_cc_1: int = LiveActivity._core_cache.size()
	var mon2_cached: Array = LiveActivity._factors_cs(c_view, [nw_b1, mon_b2, seen_x_c], [nw_b1, mon_b2, seen_x_c])
	var mon_cc_sz: int = LiveActivity._core_cache.size()
	LiveActivity._core_cache.clear()
	LiveActivity._log_good_cache.clear()
	var mon2_fresh: Array = LiveActivity._factors_cs(c_view, [nw_b1, mon_b2, seen_x_c], [nw_b1, mon_b2, seen_x_c])
	check(mon_cc_1 == 2 and mon_cc_sz == 4 and var_to_bytes(mon2_cached) == var_to_bytes(mon2_fresh),
		"_core_cache keeps Monitor broken_chance distinct (size=%d->%d)" % [mon_cc_1, mon_cc_sz])
	# 3. Swapping card order MUST miss _core_cache and _log_good_cache.
	LiveActivity._core_cache.clear()
	LiveActivity._log_good_cache.clear()
	LiveActivity._factors_cs(c_view, [nw_b1, seen_x_c], [nw_b1, seen_x_c])
	var swap_cached: Array = LiveActivity._factors_cs(c_view, [seen_x_c, nw_b1], [seen_x_c, nw_b1])
	var swap_cc_sz: int = LiveActivity._core_cache.size()
	var swap_lg_sz: int = LiveActivity._log_good_cache.size()
	LiveActivity._core_cache.clear()
	LiveActivity._log_good_cache.clear()
	var swap_fresh: Array = LiveActivity._factors_cs(c_view, [seen_x_c, nw_b1], [seen_x_c, nw_b1])
	check(swap_cc_sz == 4 and swap_lg_sz == 4 and var_to_bytes(swap_cached) == var_to_bytes(swap_fresh),
		"_core_cache and _log_good_cache keep card order distinct (cc=%d lg=%d)" % [swap_cc_sz, swap_lg_sz])
	# 4. Adding an irrelevant context (work) card with no Hexer and no structured trace reuses
	# _core_cache and matches fresh bit-for-bit.
	var work_ctx: Dictionary = {"id": "lm_work", "kind": "context", "context_kind": "work", "subject": x.id, "data": {"loc": "bakery"}}
	LiveActivity._core_cache.clear()
	LiveActivity._log_good_cache.clear()
	LiveActivity._factors_cs(c_view, [nw_b1, seen_x_c], [nw_b1, seen_x_c])
	var work_cc_1: int = LiveActivity._core_cache.size()
	var work_cached: Array = LiveActivity._factors_cs(c_view, [nw_b1, work_ctx, seen_x_c], [nw_b1, work_ctx, seen_x_c])
	var work_cc_2: int = LiveActivity._core_cache.size()
	LiveActivity._core_cache.clear()
	LiveActivity._log_good_cache.clear()
	var work_fresh: Array = LiveActivity._factors_cs(c_view, [nw_b1, work_ctx, seen_x_c], [nw_b1, work_ctx, seen_x_c])
	check(work_cc_1 == 2 and work_cc_2 == 2 and var_to_bytes(work_cached) == var_to_bytes(work_fresh),
		"_core_cache ignores irrelevant work context card with no Hexer/structured trace (cc=%d->%d)" % [work_cc_1, work_cc_2])
	# 5. Changing a non-movement claim (seer) hearing_weight behind a relayed Night Watch report
	# MUST miss _core_cache and match fresh bit-for-bit (#1287 guard).
	var nw_relay_m: Dictionary = nw_relay.duplicate(true)
	nw_relay_m["broken_chance"] = 0.2
	LiveActivity._core_cache.clear()
	LiveActivity._log_good_cache.clear()
	LiveActivity._contests_result_cache.clear()
	LiveActivity._factors_cs(c_view, [nw_relay_m, seer_weak, seen_x_c], [nw_relay_m, seer_weak, seen_x_c])
	var rhw_cc_1: int = LiveActivity._core_cache.size()
	var rhw_cached: Array = LiveActivity._factors_cs(c_view, [nw_relay_m, seer_strong, seen_x_c], [nw_relay_m, seer_strong, seen_x_c])
	var rhw_cc_2: int = LiveActivity._core_cache.size()
	LiveActivity._core_cache.clear()
	LiveActivity._log_good_cache.clear()
	LiveActivity._contests_result_cache.clear()
	var rhw_fresh: Array = LiveActivity._factors_cs(c_view, [nw_relay_m, seer_strong, seen_x_c], [nw_relay_m, seer_strong, seen_x_c])
	check(rhw_cc_1 == 2 and rhw_cc_2 == 4 and var_to_bytes(rhw_cached) == var_to_bytes(rhw_fresh),
		"_core_cache separates non-movement claim hearing_weight behind relayed Night Watch (#1287, cc=%d->%d)" % [rhw_cc_1, rhw_cc_2])
	# 6. Adding a context (bond) card alongside a structured trace (data.family = "connection")
	# MUST miss _core_cache and match fresh bit-for-bit (#1175 guard).
	var struct_trace: Dictionary = {"id": "lm_tr", "kind": "trace", "subject": x.id, "night": 1, "block": other, "data": {"family": "connection", "night": 1, "block": other}}
	var bond_ctx: Dictionary = {"id": "lm_bond", "kind": "context", "context_kind": "bond", "subjects": [x.id, z.id], "data": {"kind": "bond", "subjects": [x.id, z.id]}}
	LiveActivity._core_cache.clear()
	LiveActivity._log_good_cache.clear()
	LiveActivity._factors_cs(c_view, [nw_b1, struct_trace, seen_x_c], [nw_b1, struct_trace, seen_x_c])
	var bnd_cc_1: int = LiveActivity._core_cache.size()
	var bnd_cached: Array = LiveActivity._factors_cs(c_view, [nw_b1, struct_trace, bond_ctx, seen_x_c], [nw_b1, struct_trace, bond_ctx, seen_x_c])
	var bnd_cc_2: int = LiveActivity._core_cache.size()
	LiveActivity._core_cache.clear()
	LiveActivity._log_good_cache.clear()
	var bnd_fresh: Array = LiveActivity._factors_cs(c_view, [nw_b1, struct_trace, bond_ctx, seen_x_c], [nw_b1, struct_trace, bond_ctx, seen_x_c])
	check(bnd_cc_1 == 2 and bnd_cc_2 == 4 and var_to_bytes(bnd_cached) == var_to_bytes(bnd_fresh),
		"_core_cache keeps bond context card distinct alongside structured trace (#1175, cc=%d->%d)" % [bnd_cc_1, bnd_cc_2])
	# 7. With a Scion possible and a hanging recorded, non-movement Seer readings from different
	# nights (on either side of the hanging) MUST miss _core_cache because _scion_succession_splits_cs
	# divides cards by night (Lantern on #1388).
	var sc_view: Dictionary = c_view.duplicate(true)
	sc_view["timeline"] = {"deaths": {x.id: 2, y.id: 3}, "executions": {2: [y.id]}, "death_ticks": {x.id: 6, y.id: 10}, "events": []}
	sc_view["script_minions"] = ["scion"]
	var seer_n1: Dictionary = {"id": "sc_r1", "kind": "report", "source": z.id, "role": "seer", "night": 1, "hearing_weight": 0.7}
	var seer_n3: Dictionary = {"id": "sc_r1", "kind": "report", "source": z.id, "role": "seer", "night": 3, "hearing_weight": 0.7}
	LiveActivity._core_cache.clear()
	LiveActivity._log_good_cache.clear()
	LiveActivity._contests_result_cache.clear()
	LiveActivity._factors_cs(sc_view, [nw_b1, seer_n1, seen_x_c], [nw_b1, seer_n1, seen_x_c])
	var sc_cc_1: int = LiveActivity._core_cache.size()
	var sc_cached: Array = LiveActivity._factors_cs(sc_view, [nw_b1, seer_n3, seen_x_c], [nw_b1, seer_n3, seen_x_c])
	var sc_cc_2: int = LiveActivity._core_cache.size()
	LiveActivity._core_cache.clear()
	LiveActivity._log_good_cache.clear()
	LiveActivity._contests_result_cache.clear()
	var sc_fresh: Array = LiveActivity._factors_cs(sc_view, [nw_b1, seer_n3, seen_x_c], [nw_b1, seer_n3, seen_x_c])
	check(sc_cc_1 == 2 and sc_cc_2 == 4 and var_to_bytes(sc_cached) == var_to_bytes(sc_fresh),
		"_core_cache separates non-movement Seer reading nights on either side of a Scion hanging (#1388, cc=%d->%d)" % [sc_cc_1, sc_cc_2])
	# 8. Changing view.faces_after (with faces_end set and a Changeling on script) MUST miss
	# _core_cache (#1405 / Lantern on #1388).
	var fa_view_1: Dictionary = c_view.duplicate(true)
	fa_view_1["script_minions"] = ["changeling"]
	fa_view_1["faces_end"] = 1
	fa_view_1["faces_after"] = 0.05
	var fa_view_2: Dictionary = fa_view_1.duplicate(true)
	fa_view_2["faces_after"] = 0.45
	LiveActivity._core_cache.clear()
	LiveActivity._log_good_cache.clear()
	LiveActivity._contests_result_cache.clear()
	LiveActivity._factors_cs(fa_view_1, [nw_b1, seen_x_c], [nw_b1, seen_x_c])
	var fa_cc_1: int = LiveActivity._core_cache.size()
	var fa_cached: Array = LiveActivity._factors_cs(fa_view_2, [nw_b1, seen_x_c], [nw_b1, seen_x_c])
	var fa_cc_2: int = LiveActivity._core_cache.size()
	LiveActivity._core_cache.clear()
	LiveActivity._log_good_cache.clear()
	LiveActivity._contests_result_cache.clear()
	var fa_fresh: Array = LiveActivity._factors_cs(fa_view_2, [nw_b1, seen_x_c], [nw_b1, seen_x_c])
	check(fa_cc_1 == 2 and fa_cc_2 == 4 and var_to_bytes(fa_cached) == var_to_bytes(fa_fresh),
		"_core_cache separates view.faces_after when faces_end is set (#1405, cc=%d->%d)" % [fa_cc_1, fa_cc_2])

	# 9. Maniac _home_variant_cache and _ensure_factor_handle key isolation (argon/maniac-perf):
	#    - _home_variant with skip_balance=true produces identical scores to uncached full contests,
	#      separates different nights masks and guard sets, and clears with WorkshopCaches.clear_all().
	#    - Parent Maniac handle key separates different bell `broken` values, different `norm` scales,
	#      and different variant `_handle_key`s, while reusing identical factors.
	var mz_view: Dictionary = c_view.duplicate(true)
	mz_view["script_minions"] = ["maniac", "poisoner"]
	mz_view["timeline"] = {"deaths": {x.id: 2}, "executions": {2: [y.id]}, "death_ticks": {x.id: 6}, "events": []}
	var mz_cards: Array = [nw_b1, seen_x_c]
	var mz_ids: Array = mz_view.people.map(func(p): return str(p.id))
	var mz_env: Dictionary = LiveActivity._pack_view_env(mz_view, mz_ids)
	var mz_packed: Dictionary = LiveActivity._pack_activity_cards(mz_ids, mz_env.homes, mz_cards, {}, {}, {}, [], {})
	var mz_stride: int = 4 if mz_env.has_curse else 3
	var mz_raw: PackedFloat64Array = SolverBackend._bridge().LiveAllProfiles(mz_env.has_curse, mz_env.homes, mz_env.deaths, mz_env.demon_events, mz_env.has_curse, mz_env.curse_from, mz_env.curse_until, mz_packed.ints, mz_packed.doubles)
	var mz_profs: Array = []
	for i in range(mz_ids.size()):
		mz_profs.append({"good": mz_raw[i * mz_stride], "minion": mz_raw[i * mz_stride + 1], "demon": mz_raw[i * mz_stride + 2]})
	var mz_fm: Dictionary = {}
	var mz_base_c: Array = LiveActivity._sighting_contests(mz_view, mz_ids, mz_env, mz_cards, mz_cards, mz_profs, [], mz_packed, mz_fm, false)
	LiveActivity._home_variant_cache.clear()
	LiveActivity._contests_result_cache.clear()
	var hv_n1: Dictionary = LiveActivity._home_variant(mz_view, mz_ids, mz_env, mz_cards, mz_cards, mz_packed, mz_fm, [], mz_profs, mz_base_c, mz_stride, 1 << 1)
	var hv_sz1: int = LiveActivity._home_variant_cache.size()
	var hv_n2: Dictionary = LiveActivity._home_variant(mz_view, mz_ids, mz_env, mz_cards, mz_cards, mz_packed, mz_fm, [], mz_profs, mz_base_c, mz_stride, 1 << 2)
	var hv_sz2: int = LiveActivity._home_variant_cache.size()
	var hv_n1_hit: Dictionary = LiveActivity._home_variant(mz_view, mz_ids, mz_env, mz_cards, mz_cards, mz_packed, mz_fm, [], mz_profs, mz_base_c, mz_stride, 1 << 1)
	var hv_guard: Dictionary = LiveActivity._home_variant(mz_view, mz_ids, mz_env, mz_cards, mz_cards, mz_packed, mz_fm, [{"source": 0, "target": 1, "night": 1, "r": 0.5}], mz_profs, mz_base_c, mz_stride, 1 << 1)
	var hv_sz3: int = LiveActivity._home_variant_cache.size()
	check(hv_sz1 == 1 and hv_sz2 == 2 and hv_sz3 == 3 and hv_n1._handle_key == hv_n1_hit._handle_key and hv_n1._handle_key != hv_n2._handle_key and hv_n1._handle_key != hv_guard._handle_key,
		"_home_variant_cache separates nights and guard_items and hits on repeat (%d->%d->%d)" % [hv_sz1, hv_sz2, hv_sz3])
	var mz_full_c: Array = LiveActivity._sighting_contests(mz_view, mz_ids, mz_env, mz_cards, mz_cards, mz_profs, [], mz_packed, mz_fm, false)
	var mz_skip_c: Array = LiveActivity._sighting_contests(mz_view, mz_ids, mz_env, mz_cards, mz_cards, mz_profs, [], mz_packed, mz_fm, true)
	var same_shape: bool = mz_full_c.size() == mz_skip_c.size()
	if same_shape:
		for ci in range(mz_full_c.size()):
			if int(mz_full_c[ci].person) != int(mz_skip_c[ci].person) or mz_full_c[ci].sighters != mz_skip_c[ci].sighters or mz_full_c[ci].subsets.size() != mz_skip_c[ci].subsets.size():
				same_shape = false
	check(same_shape, "_sighting_contests skip_balance preserves person, sighters order, and subset counts")
	# Parent Maniac handle key isolation (broken bell, norm scale, variant key).
	var mz_fs: Array = LiveActivity.factors(mz_view, mz_cards, {})
	if not mz_fs.is_empty() and mz_fs[0].has("maniac"):
		var mf1: Dictionary = mz_fs[0].duplicate(false)
		var m1: Dictionary = mf1.maniac.duplicate(false)
		m1["bells"] = [{"night": 1, "source": 0, "relay": -1, "cursed": false, "passers": 0, "omen": 0, "broken": 0.1}]
		m1["hunter"] = [m1.hunter[0], m1.hunter[0]]
		m1["home"] = [m1.home[0], m1.home[0]]
		mf1["maniac"] = m1
		var mf2: Dictionary = mf1.duplicate(false)
		var m2: Dictionary = mf1.maniac.duplicate(false)
		m2["bells"] = [{"night": 1, "source": 0, "relay": -1, "cursed": false, "passers": 0, "omen": 0, "broken": 0.4}]
		mf2["maniac"] = m2
		var h_b1: int = LiveActivity._ensure_factor_handle(mf1, 0)
		var h_b1_rep: int = LiveActivity._ensure_factor_handle(mf1.duplicate(false), 0)
		var h_b2: int = LiveActivity._ensure_factor_handle(mf2, 0)
		var h_norm: int = LiveActivity._ensure_factor_handle(mf1, 42)
		var mf_v: Dictionary = mf1.duplicate(false)
		var m_v: Dictionary = mf1.maniac.duplicate(false)
		if not m_v.variants.is_empty():
			var vs: Array = m_v.variants.duplicate(false)
			var v0: Dictionary = vs[0].duplicate(false)
			v0["_handle_key"] = str(v0._handle_key) + "_mutated"
			vs[0] = v0
			m_v["variants"] = vs
			mf_v["maniac"] = m_v
			var h_v: int = LiveActivity._ensure_factor_handle(mf_v, 0)
			check(h_b1 == h_b1_rep and h_b1 != h_b2 and h_b1 != h_norm and h_b1 != h_v,
				"Maniac parent handle key reuses identical and separates broken, norm, and variant key (%d %d %d %d %d)" % [h_b1, h_b1_rep, h_b2, h_norm, h_v])
		else:
			check(h_b1 == h_b1_rep and h_b1 != h_b2 and h_b1 != h_norm,
				"Maniac parent handle key reuses identical and separates broken and norm (%d %d %d %d)" % [h_b1, h_b1_rep, h_b2, h_norm])
	else:
		check(true, "Maniac factor not present on synthetic view (skipped handle key sub-check)")

	# 10. Safe report_error split (Lantern): two listeners who doubt the same Sexton bell (or
	#     Gravedigger reading naming a Minion) differently MUST share the same cached walk in
	#     LiveActivity.cache, while keeping distinct `broken` values, distinct C# factor handles,
	#     distinct compiled cases (case_eval_classes.gd:78-79 / connections.gd:711-712 untouched),
	#     and matching cold evaluations in both orders.
	#     Setup-only fixture search deals a real Sexton and a real Gravedigger on a Maniac script.
	#     The two `report_error` values (0.05 vs 0.40) and night-2 timeline/cards are pinned on those
	#     real holders' reports solely to isolate walk-cache sharing vs per-listener doubt without
	#     depending on SourceDoubt heuristics producing the exact same two error numbers.
	var rpt_script_fn := func():
		var s = ScriptDef.default_script()
		s.minions = ["maniac", "poisoner", "revenant", "changeling"]
		s.forced = ["sexton", "gravedigger"]
		return s
	var found_mz: Dictionary = Seeds.search(2, func(g):
		var sxt = null
		var gd = null
		for n in g.w.npcs:
			if str(n.role) == "sexton" and n.alignment == "good":
				sxt = n
			elif str(n.role) == "gravedigger" and n.alignment == "good":
				gd = n
		if sxt == null or gd == null:
			return {}
		var others: Array = g.w.living_good().filter(func(n): return n.id != sxt.id and n.id != gd.id)
		var m_rest: Array = g.w.npcs.filter(func(n): return n.id != sxt.id and n.id != gd.id)
		if others.size() < 2 or m_rest.size() < 4:
			return {}
		var la = others[0]
		var lb = others[1]
		var pick_pool: Array = m_rest.filter(func(n): return n.id != la.id and n.id != lb.id)
		if pick_pool.size() < 2:
			return {}
		return {"sxt": sxt, "gd": gd, "la": la, "lb": lb, "vic": pick_pool[0], "target": pick_pool[1]}
		, 7, Seeds.SEEDS_FROM, 30, rpt_script_fn)
	check(not found_mz.is_empty(), "found a real Maniac deal with both a good Sexton and a good Gravedigger")
	if found_mz.is_empty():
		print("Movement cache order: %d checks, %d failures" % [checks, fails])
		quit(1 if fails > 0 else 0)
		return
	var gm = found_mz.g
	var m_sxt = found_mz.sxt
	var m_gd = found_mz.gd
	var m_la = found_mz.la
	var m_lb = found_mz.lb
	var m_vic = found_mz.vic
	var m_target = found_mz.target
	var lst_a: Dictionary = {"id": m_la.id, "knowledge": {"self": m_la.id, "good": [m_la.id]}}
	var lst_b: Dictionary = {"id": m_lb.id, "knowledge": {"self": m_lb.id, "good": [m_lb.id]}}
	var m_view: Dictionary = Live.view(gm).duplicate(true)
	m_view["script_minions"] = ["maniac", "poisoner", "revenant", "changeling"]
	m_view["script_demons"] = ["demon"]
	m_view["declared_demon_type"] = "walker"
	m_view["world_options"] = {"modifiers": ["delusional", "marked", "ill_omened", "unrequited"], "roles": true, "identities": true, "bluffs": true}
	var m_other_block: String = m_vic.home_block
	m_view["timeline"] = {"deaths": {m_vic.id: 2}, "executions": {}, "events": [{"kind": "demon_death", "subjects": [m_vic.id], "at": {"day": 2, "phase": "night"}}]}
	var m_seen: Dictionary = {"id": "ms1", "fact_id": "ms1", "kind": "sighting", "source": m_la.id, "subject": m_target.id, "subjects": [m_target.id], "block": m_other_block, "night": 2, "observed_at": {"day": 2, "phase": "night"}, "reported_at": {"day": 3, "phase": "morning"}, "text": "ms1"}
	var m_bell_a: Dictionary = {"id": "mb1", "fact_id": "mb1", "kind": "report", "role": "sexton", "source": m_sxt.id, "night": 2, "observed_at": {"day": 2, "phase": "night"}, "reported_at": {"day": 3, "phase": "morning"}, "data": {"night": 2}, "report_error": 0.05, "text": "bell"}
	var m_bell_b: Dictionary = m_bell_a.duplicate(true)
	m_bell_b["report_error"] = 0.40
	var m_towns: Array = Solver.universe(m_view)
	var m_case: Dictionary = Solver.empty_case()
	m_case.cards = ["ms1", "mb1"]
	m_case.conclusion = {"type": "evil", "target": m_target.id, "at": "Original alignment"}
	var m_view_a: Dictionary = m_view.duplicate(true)
	m_view_a["cards"] = [m_seen, m_bell_a]
	var m_view_b: Dictionary = m_view.duplicate(true)
	m_view_b["cards"] = [m_seen, m_bell_b]
	# Cold baselines for A (0.05) and B (0.40)
	WorkshopCaches.clear_all()
	var fa_cold: Array = LiveActivity.factors(m_view, [m_seen, m_bell_a], {})
	var sa_cold: PackedFloat64Array = LiveActivity.scores(m_towns, fa_cold[0])
	var eva_cold: Dictionary = CaseEval.evaluate(m_view_a, m_case, lst_a)
	WorkshopCaches.clear_all()
	var fb_cold: Array = LiveActivity.factors(m_view, [m_seen, m_bell_b], {})
	var sb_cold: PackedFloat64Array = LiveActivity.scores(m_towns, fb_cold[0])
	var evb_cold: Dictionary = CaseEval.evaluate(m_view_b, m_case, lst_b)
	# Warm A then B: must share 1 LiveActivity.cache walk entry, keep distinct broken values and handles.
	WorkshopCaches.clear_all()
	var fa_w1: Array = LiveActivity.factors(m_view, [m_seen, m_bell_a], {})
	var cache_after_a: int = LiveActivity.cache.size()
	var fb_w1: Array = LiveActivity.factors(m_view, [m_seen, m_bell_b], {})
	var cache_after_b: int = LiveActivity.cache.size()
	var ha_w1: int = LiveActivity._ensure_factor_handle(fa_w1[0])
	var hb_w1: int = LiveActivity._ensure_factor_handle(fb_w1[0])
	var sa_w1: PackedFloat64Array = LiveActivity.scores(m_towns, fa_w1[0])
	var sb_w1: PackedFloat64Array = LiveActivity.scores(m_towns, fb_w1[0])
	var max_ab_diff: float = 0.0
	var max_a_err: float = 0.0
	var max_b_err: float = 0.0
	for ti in range(m_towns.size()):
		max_ab_diff = maxf(max_ab_diff, absf(sa_w1[ti] - sb_w1[ti]))
		max_a_err = maxf(max_a_err, absf(sa_w1[ti] - sa_cold[ti]))
		max_b_err = maxf(max_b_err, absf(sb_w1[ti] - sb_cold[ti]))
	check(cache_after_a == 1 and cache_after_b == 1, "two listeners doubting the same bell differently share 1 LiveActivity.cache walk entry (%d->%d)" % [cache_after_a, cache_after_b])
	check(is_equal_approx(float(fa_w1[0].maniac.bells[0].broken), 0.05) and is_equal_approx(float(fb_w1[0].maniac.bells[0].broken), 0.40) and ha_w1 != hb_w1,
		"attached bell keeps each listener's own broken value (%.2f vs %.2f) and distinct C# handles (%d vs %d)" % [float(fa_w1[0].maniac.bells[0].broken), float(fb_w1[0].maniac.bells[0].broken), ha_w1, hb_w1])
	check(max_ab_diff > 1e-6 and max_a_err == 0.0 and max_b_err == 0.0,
		"bell doubt scores differ (%.6f) and match cold exactly (a_err=%s, b_err=%s)" % [max_ab_diff, String.num_scientific(max_a_err), String.num_scientific(max_b_err)])
	# Reversed warm order B then A via CaseEval as well (distinct compiled cases for different report_error).
	WorkshopCaches.clear_all()
	var fb_w2: Array = LiveActivity.factors(m_view, [m_seen, m_bell_b], {})
	var fa_w2: Array = LiveActivity.factors(m_view, [m_seen, m_bell_a], {})
	var sb_w2: PackedFloat64Array = LiveActivity.scores(m_towns, fb_w2[0])
	var sa_w2: PackedFloat64Array = LiveActivity.scores(m_towns, fa_w2[0])
	var rev_ok: bool = sa_w2 == sa_cold and sb_w2 == sb_cold
	check(rev_ok, "reversed warm order (B then A) matches cold bell-doubt scores exactly")
	# Gravedigger reading naming a Minion with two different report_error values.
	var m_gd_a: Dictionary = {"id": "mg1", "fact_id": "mg1", "kind": "report", "role": "gravedigger", "source": m_gd.id, "night": 2, "observed_at": {"day": 2, "phase": "night"}, "reported_at": {"day": 3, "phase": "morning"}, "data": {"executed": m_target.id, "role": "maniac"}, "report_error": 0.05, "text": "gd"}
	var m_gd_b: Dictionary = m_gd_a.duplicate(true)
	m_gd_b["report_error"] = 0.40
	WorkshopCaches.clear_all()
	var ga_cold: Array = LiveActivity.factors(m_view, [m_seen, m_gd_a], {})
	var gsa_cold: PackedFloat64Array = LiveActivity.scores(m_towns, ga_cold[0])
	WorkshopCaches.clear_all()
	var gb_cold: Array = LiveActivity.factors(m_view, [m_seen, m_gd_b], {})
	var gsb_cold: PackedFloat64Array = LiveActivity.scores(m_towns, gb_cold[0])
	WorkshopCaches.clear_all()
	var ga_w: Array = LiveActivity.factors(m_view, [m_seen, m_gd_a], {})
	var gb_w: Array = LiveActivity.factors(m_view, [m_seen, m_gd_b], {})
	var gsa_w: PackedFloat64Array = LiveActivity.scores(m_towns, ga_w[0])
	var gsb_w: PackedFloat64Array = LiveActivity.scores(m_towns, gb_w[0])
	var g_diff: float = 0.0
	for ti in range(m_towns.size()):
		g_diff = maxf(g_diff, absf(gsa_w[ti] - gsb_w[ti]))
	check(LiveActivity.cache.size() == 1 and LiveActivity._ensure_factor_handle(ga_w[0]) != LiveActivity._ensure_factor_handle(gb_w[0]) and g_diff > 1e-6 and gsa_w == gsa_cold and gsb_w == gsb_cold,
		"two listeners doubting the same Gravedigger reading differently share 1 walk entry, keep distinct handles, differ (%.6f), and match cold (cache=%d, reads=%s, ha=%d, hb=%d, eq=%s/%s)" % [g_diff, LiveActivity.cache.size(), str(ga_w[0].maniac.readings.size()), LiveActivity._ensure_factor_handle(ga_w[0]), LiveActivity._ensure_factor_handle(gb_w[0]), str(gsa_w == gsa_cold), str(gsb_w == gsb_cold)])
	# Confirm CaseEval._compile keeps distinct entries for different report_error (case_eval_classes.gd:78-79 untouched).
	WorkshopCaches.clear_all()
	var ce_a: Dictionary = CaseEval.compile(m_view_a, [m_seen, m_bell_a], m_case)
	var ce_b: Dictionary = CaseEval.compile(m_view_b, [m_seen, m_bell_b], m_case)
	var ev_a_post: float = float(CaseEval.evaluate(m_view_a, m_case, lst_a).people[m_target.id].posterior)
	var ev_b_post: float = float(CaseEval.evaluate(m_view_b, m_case, lst_b).people[m_target.id].posterior)
	var ev_a_cold_p: float = float(eva_cold.people[m_target.id].posterior)
	var ev_b_cold_p: float = float(evb_cold.people[m_target.id].posterior)
	check(not is_same(ce_a, ce_b) and CaseEval._compiled.size() >= 2 and is_equal_approx(ev_a_post, ev_a_cold_p) and is_equal_approx(ev_b_post, ev_b_cold_p),
		"CaseEval compiles distinct entries for differing bell report_error and warm matches cold (compiled=%d, A=%.6f/%.6f B=%.6f/%.6f)" % [CaseEval._compiled.size(), ev_a_post, ev_a_cold_p, ev_b_post, ev_b_cold_p])

	print("Movement cache order: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)
