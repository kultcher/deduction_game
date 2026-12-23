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
	LiveActivity._contest_prof_cache.clear()
	LiveActivity._factor_handles.clear()
	var f_weak: Array = LiveActivity._factors_core(c_view, [nw_relay, seer_weak, seen_x_c], [])
	var f_strong_cached: Array = LiveActivity._factors_core(c_view, [nw_relay, seer_strong, seen_x_c], [])
	LiveActivity._contests_result_cache.clear()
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
	LiveActivity._contest_prof_cache.clear()
	var f_no_clk: Array = LiveActivity._factors_core(c_view, [nw_relay, seen_x_c], [])
	var f_clk_weak_cached: Array = LiveActivity._factors_core(c_view, [nw_relay, clerk_weak, seen_x_c], [])
	LiveActivity._contests_result_cache.clear()
	var f_clk_weak_fresh: Array = LiveActivity._factors_core(c_view, [nw_relay, clerk_weak, seen_x_c], [])
	var f_clk_strong_cached: Array = LiveActivity._factors_core(c_view, [nw_relay, clerk_strong, seen_x_c], [])
	LiveActivity._contests_result_cache.clear()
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

	print("Movement cache order: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)
