## Verifies per-target lazy ReasonAttribution (WorkshopOwnership.reasons_for(g, n, target))
## matches full attribution (reasons_for(g, n, "")) identically across real deals, while
## leaving unrequested suspects uncomputed and caching repeated requests for the same target.
##   godot --headless --path . --script res://tools/test_reason_attribution_per_target.gd
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const Ownership = preload("res://game/workshop_ownership.gd")
const RA = preload("res://workshop/reason_attribution.gd")

const TOWNS = 3

var checks := 0
var fails := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1


func _init() -> void:
	var minds_checked := 0
	var targets_checked := 0
	var lazy_verified := false
	var multi_suspect_verified := false
	var fallback_verified := false
	var if_asked_unasked_ok := true
	var if_asked_after_ok := true
	var frozen_verified := false
	var mismatch: Array = []

	for s in range(Seeds.SEEDS_FROM, Seeds.SEEDS_FROM + TOWNS):
		var g = Seeds.play_to_meeting(s, 2)
		if g == null:
			continue
		for n in g.w.living_good():
			g.w.workshop_refresh.call(n)
			var key: String = n.id + ":good"
			var ctx: Dictionary = g._workshop_reason_ctx.get(key, {})
			if ctx.is_empty():
				continue
			var rctx: Dictionary = ctx.rctx
			var ins: Array = rctx.get("inputs", [])
			if ins.size() < 9:
				continue
			minds_checked += 1

			# Baseline: full attribution from a clean rctx.
			rctx.erase("computed")
			n.workshop_state["reasons"] = {}
			n.workshop_state["reasons_pending"] = true
			ctx["reasons_done"] = {}
			Ownership.reasons_for(g, n, "")
			var full_reasons: Dictionary = n.workshop_state.get("reasons", {}).duplicate(true)

			# Reset for per-target lazy attribution in reverse order.
			rctx.erase("computed")
			n.workshop_state["reasons"] = {}
			n.workshop_state["reasons_pending"] = true
			ctx["reasons_done"] = {}
			ctx["reasons_asked"] = false
			var all_ids: Array = g.w.npcs.map(func(p): return str(p.id))
			all_ids.reverse()
			var ev: Dictionary = ins[7]
			var cx: Dictionary = ins[9] if ins.size() >= 10 else {}
			var pub_good: Array = rctx.get("public_good", [])
			var suspects: Array = RA.suspect_ids_for(ins[0], str(ins[5].get("id", "")), ins[8], cx) if not ev.get("impossible", false) else []
			var active_suspects: Array = suspects.filter(func(pid): return not (pid in pub_good))

			if not active_suspects.is_empty():
				var first_t: String = str(active_suspects[0])
				# Before the mind has been asked, "if_asked" must leave reasons empty and pending.
				Ownership.reasons_for(g, n, first_t, "if_asked")
				if not n.workshop_state.get("reasons", {}).is_empty() or not n.workshop_state.get("reasons_pending", false):
					if_asked_unasked_ok = false
				Ownership.reasons_for(g, n, first_t)
				if active_suspects.size() >= 2:
					multi_suspect_verified = true
					var other_t: String = str(active_suspects[1])
					if n.workshop_state.get("reasons_pending", false) and rctx.get("computed_targets", {}).has(first_t) and not rctx.get("computed_targets", {}).has(other_t):
						lazy_verified = true
					# After being asked once, "if_asked" for another suspect must compute it identically.
					Ownership.reasons_for(g, n, other_t, "if_asked")
					var got_o: bool = n.workshop_state.get("reasons", {}).has(other_t)
					var want_o: bool = full_reasons.has(other_t)
					if got_o != want_o or (got_o and n.workshop_state.reasons[other_t] != full_reasons[other_t]):
						if_asked_after_ok = false
				# Second call for the same target should be a no-op with identical state.
				var before_repeat: Dictionary = n.workshop_state.get("reasons", {}).duplicate(true)
				Ownership.reasons_for(g, n, first_t)
				if n.workshop_state.get("reasons", {}) != before_repeat:
					mismatch.append("%d %s repeat %s changed reasons" % [s, n.id, first_t])

			for pid in all_ids:
				targets_checked += 1
				Ownership.reasons_for(g, n, pid)
				var got_has: bool = n.workshop_state.get("reasons", {}).has(pid)
				var want_has: bool = full_reasons.has(pid)
				if got_has != want_has or (got_has and n.workshop_state.reasons[pid] != full_reasons[pid]):
					mismatch.append("%d %s on %s: got_has=%s want_has=%s" % [s, n.id, pid, str(got_has), str(want_has)])
				if want_has and not full_reasons[pid].is_empty() and str(full_reasons[pid][0].get("channel", "")) == "elimination":
					fallback_verified = true

			# Finishing with target="" after per-target calls should leave exact same full dict.
			Ownership.reasons_for(g, n, "")
			if n.workshop_state.get("reasons", {}) != full_reasons:
				mismatch.append("%d %s final full reasons mismatch" % [s, n.id])

			# Mixed path: compute one suspect lazily, then call target="" directly.
			if active_suspects.size() >= 2:
				rctx.erase("computed")
				n.workshop_state["reasons"] = {}
				n.workshop_state["reasons_pending"] = true
				ctx["reasons_done"] = {}
				ctx["reasons_asked"] = false
				Ownership.reasons_for(g, n, str(active_suspects[0]))
				Ownership.reasons_for(g, n, "")
				if n.workshop_state.get("reasons", {}) != full_reasons:
					mismatch.append("%d %s partial->full mismatch" % [s, n.id])

			# Frozen inputs: mutating live state.presentations / state.requested after refresh
			# must not alter reasons attributed for a target asked later.
			if not frozen_verified and not active_suspects.is_empty():
				var ft: String = str(active_suspects[0])
				var saved_pres: Dictionary = n.workshop_state.get("presentations", {}).duplicate(true)
				var saved_req: Dictionary = n.workshop_state.get("requested", {}).duplicate(true)
				var saved_circ: Dictionary = n.workshop_state.get("circumstantial_incidents", {}).duplicate(true)
				rctx.erase("computed")
				n.workshop_state["reasons"] = {}
				n.workshop_state["reasons_pending"] = true
				ctx["reasons_done"] = {}
				ctx["reasons_asked"] = false
				n.workshop_state["presentations"] = {"__mutated__": {"venue": "meeting"}}
				n.workshop_state["requested"] = {}
				n.workshop_state["circumstantial_incidents"] = {}
				Ownership.reasons_for(g, n, ft)
				var got_f: bool = n.workshop_state.get("reasons", {}).has(ft)
				var want_f: bool = full_reasons.has(ft)
				frozen_verified = (got_f == want_f) and (not got_f or n.workshop_state.reasons[ft] == full_reasons[ft])
				n.workshop_state["presentations"] = saved_pres
				n.workshop_state["requested"] = saved_req
				n.workshop_state["circumstantial_incidents"] = saved_circ

	check(minds_checked > 0, "checked %d living minds across %d towns" % [minds_checked, TOWNS])
	check(targets_checked > 0, "checked %d (mind, target) pairs" % targets_checked)
	check(mismatch.is_empty(), "exact parity between per-target and full attribution%s" % ("" if mismatch.is_empty() else (": " + str(mismatch.slice(0, 5)))))
	check(multi_suspect_verified and lazy_verified, "per-target call keeps reasons_pending=true and leaves other suspects uncomputed")
	check(if_asked_unasked_ok, "if_asked on an unasked mind leaves reasons empty and pending")
	check(if_asked_after_ok, "if_asked after an earlier ask fills another target identically")
	check(frozen_verified, "live state mutation after refresh does not affect frozen inputs")
	print("INFO: fallback_verified=%s" % str(fallback_verified))
	print("DONE %d checks, %d failed" % [checks, fails])
	quit(0 if fails == 0 else 1)
