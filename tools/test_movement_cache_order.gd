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
	var nw_relay: Dictionary = {"id": "cr_nw", "kind": "report", "source": x.id, "relay_source": y.id, "role": "nightwatch", "night": 1, "hearing_weight": 0.9, "relay_observed_at": {"day": 2}, "data": {"block": other, "seen": []}}
	var seer_weak: Dictionary = {"id": "cr_c1", "kind": "claim", "source": x.id, "role": "seer", "hearing_weight": 0.2}
	var seer_strong: Dictionary = {"id": "cr_c1", "kind": "claim", "source": x.id, "role": "seer", "hearing_weight": 0.9}
	var seen_x_c: Dictionary = {"id": "cr_s1", "kind": "sighting", "source": z.id, "subject": x.id, "subjects": [x.id], "block": other, "night": 1}
	LiveActivity.cache.clear()
	LiveActivity._contests_result_cache.clear()
	LiveActivity._core_cache.clear()
	LiveActivity._log_good_cache.clear()
	LiveActivity._factor_handles.clear()
	var f_weak: Array = LiveActivity._factors_core(c_view, [nw_relay, seer_weak, seen_x_c], [])
	var f_strong_cached: Array = LiveActivity._factors_core(c_view, [nw_relay, seer_strong, seen_x_c], [])
	LiveActivity._contests_result_cache.clear()
	LiveActivity._core_cache.clear()
	var f_strong_fresh: Array = LiveActivity._factors_core(c_view, [nw_relay, seer_strong, seen_x_c], [])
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
	var f_no_clk: Array = LiveActivity._factors_core(c_view, [nw_relay, seen_x_c], [])
	var f_clk_weak_cached: Array = LiveActivity._factors_core(c_view, [nw_relay, clerk_weak, seen_x_c], [])
	LiveActivity._contests_result_cache.clear()
	LiveActivity._core_cache.clear()
	var f_clk_weak_fresh: Array = LiveActivity._factors_core(c_view, [nw_relay, clerk_weak, seen_x_c], [])
	var f_clk_strong_cached: Array = LiveActivity._factors_core(c_view, [nw_relay, clerk_strong, seen_x_c], [])
	LiveActivity._contests_result_cache.clear()
	LiveActivity._core_cache.clear()
	var f_clk_strong_fresh: Array = LiveActivity._factors_core(c_view, [nw_relay, clerk_strong, seen_x_c], [])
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
	var nw_b1: Dictionary = {"id": "lm_nw", "kind": "report", "source": y.id, "role": "nightwatch", "night": 1, "broken_chance": 0.1, "data": {"block": other, "seen": [x.id]}}
	var nw_b2: Dictionary = {"id": "lm_nw", "kind": "report", "source": y.id, "role": "nightwatch", "night": 1, "broken_chance": 0.35, "data": {"block": other, "seen": [x.id]}}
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

	print("Movement cache order: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)
