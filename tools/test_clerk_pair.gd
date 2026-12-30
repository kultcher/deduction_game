## A Clerk's "one of A and B is the Warden" (Michael, Dec 26; docs/roles/clerk.md, Part 3):
##   - the Demon, once it has heard it, finds each of the two who could hold a gift it wants dead a bit more worth killing;
##   - a careful Clerk is slower to tell the town while the pair hasn't been told, when the gift is one that hides, and tells them when they talk. A
##     careless one isn't slowed. A bluffer keeps to the same rule.
## The deal is found by cast alone. What's injected is said beside it.
##   godot --headless --path . --script res://tools/test_clerk_pair.gd
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const Evil = preload("res://sim/evil.gd")
const Social = preload("res://sim/social.gd")
const Clerk = preload("res://sim/roles/clerk.gd")
const C = preload("res://sim/content.gd")
const Tuning = preload("res://sim/tuning.gd")
const ScriptDef = preload("res://sim/script_def.gd")

var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

## An honest Clerk whose reading names a gift that hides, both of its pair good, and the Demon with nothing else to go on.
func _deal() -> Dictionary:
	return Seeds.search_deal(func(g):
		var c = g.w.living_with_role("clerk")
		if c == null or c.is_evil():
			return {}
		for e in c.info_log:
			if str(e.role) == "clerk" and str(e.data.role) in ["warden", "nightwatch", "seer"] and e.data.pair.all(func(p): return not g.w.by_id[p].is_evil()):
				return {"c": c, "e": e, "a": g.w.by_id[e.data.pair[0]], "b": g.w.by_id[e.data.pair[1]]}
		return {}, 10, Seeds.SEEDS_FROM, 200, func():
			var sc = ScriptDef.default_script()
			sc.forced = ["clerk"]
			return sc)

func _init() -> void:
	_lead()
	_careful()
	print("Clerk pair: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

func _lead() -> void:
	var f: Dictionary = _deal()
	check(not f.is_empty(), "an honest Clerk naming a gift that hides (setup only)")
	if f.is_empty():
		return
	var w = f.g.w
	var d = w.demon()
	w.day = 2
	d.intel.clear()
	var lead := func(n) -> float: return float(Evil.kill_parts(w, d, n, false).get("clerk_pair", 0.0))
	check(lead.call(f.a) == 0.0 and lead.call(f.b) == 0.0, "nothing before the Demon has heard the reading")
	Evil.note_told_town(w, f.c.id, f.e)
	var half: float = lead.call(f.a)
	var claim: float = Evil.public_claim_value(str(f.e.data.role), 2)
	check(half > 0.0 and half == lead.call(f.b) and half < claim, "told the town: each of the two is worth a bit more, and less than claiming the gift (%.2f of %.2f)" % [half, claim])
	var out = w.living_good().filter(func(n): return not n in [f.a, f.b, f.c])[0]
	check(lead.call(out) == 0.0, "nobody else is")
	# Injected: claims of other gifts, then of the one named.
	var spare: Array = w.case_script.town.filter(func(r): return r != str(f.e.data.role) and r != "clerk")
	Seeds.inject_claim(f.b, spare[0], true, "only that it claims some other gift matters here")
	check(lead.call(f.b) == 0.0 and lead.call(f.a) > half, "one of them claims another gift: the other is likelier the one (%.2f)" % lead.call(f.a))
	f.b.claim_public = false
	f.b.claimed_role = ""
	Seeds.inject_claim(out, str(f.e.data.role), true, "somebody outside the pair claims the named gift")
	check(lead.call(f.a) == 0.0, "nothing once somebody good claims the gift")
	out.claim_public = false
	out.claimed_role = ""
	f.e["disowned"] = true
	check(lead.call(f.a) == 0.0, "nor once the Clerk has taken it back")
	f.e.erase("disowned")
	w.evil_plan.erase("told_town")
	d.talked_with[f.c.id] = 2
	Evil.add_intel(w, d, "heard_reading", f.c.id, 0.0, "test", {"role": "clerk", "entry": f.e.duplicate(true), "hearer": d.id, "teller": f.c.id})   # injected: told in private
	check(lead.call(f.a) == half, "a reading told to evil in private counts the same")
	# Passed on in private by somebody else, who hides whose reading it was (Codex on #1692). Heard as the game hears it.
	d.intel.clear()
	var item: Dictionary = {"kind": "reading", "from": f.c.id, "entry": f.e.duplicate(true), "relay": true}
	Evil.note_heard(w, d, out, item)
	check(d.intel.values().any(func(it): return bool(it.get("anon", false))), "the Demon wasn't told whose reading it is")
	check(lead.call(f.a) == half, "a reading passed on with no name attached counts the same")
	for it in d.intel.values():
		it["entry"]["data"]["pair"] = [out.id, f.c.id]   # injected: some other pair
	check(lead.call(f.a) == 0.0, "having heard some other pair from that Clerk tells it nothing of these two")

func _careful() -> void:
	var f: Dictionary = _deal()
	if f.is_empty():
		return
	var w = f.g.w
	var c = f.c
	w.day = 1
	var held := func(n) -> float:
		var parts: Dictionary = {}
		C.role_def("clerk").score_public_claim(w, n, parts)
		return -float(parts.get("pair_first", 0.0))
	# Set: how private and how sharp it is.
	c.traits["privacy"] = 0.3
	c.traits["insight"] = 0.3
	check(held.call(c) == 0.0 and Clerk.to_tell(w, c).is_empty(), "a careless Clerk isn't slowed")
	c.traits["insight"] = 0.9
	var sharp: float = held.call(c)
	c.traits["insight"] = 0.3
	c.traits["privacy"] = 0.9
	check(sharp > 0.0 and is_equal_approx(sharp, held.call(c)), "a sharp or a private one is")
	var pair_w: float = w.pair_weight(c, f.a)
	var role: String = f.e.data.role
	f.e.data["role"] = "clerk"   # injected: a gift with nothing to hide, in place of the one named
	check(held.call(c) == 0.0 and w.pair_weight(c, f.a) < pair_w, "not for a gift that doesn't hide; and it seeks the pair out only for one that does")
	f.e.data["role"] = role
	check(C.role_def("clerk").maybe_tell_pair(w, c, f.a) and not f.e.get("shared", false), "talking with one of them, it tells them, and not the town")
	check(Clerk.to_tell(w, c) == [f.b.id] and held.call(c) > 0.0, "the other is still to tell")
	var out = w.living_good().filter(func(n): return not n in [f.a, f.b, c])[0]
	check(not C.role_def("clerk").maybe_tell_pair(w, c, out), "nobody outside the pair is told this way")
	f.b.alive = false
	check(held.call(c) == 0.0, "nothing holds it once those living have been told")
	f.b.alive = true
	Seeds.inject_claim(f.b, role, true, "one of the pair claims the named gift")
	w.public_claims.append({"day": 1, "who": f.b.id, "role": role})
	check(held.call(c) == 0.0, "nor once the gift is claimed")
	w.public_claims.pop_back()
	f.b.claim_public = false
	f.b.claimed_role = ""
	# A Minion bluffing the Clerk. Injected: the bluff and its reading.
	var m = w.minion()
	if m != null:
		w.evil_plan["bluffs"][m.id] = "clerk"
		m.traits["privacy"] = 0.9
		var e2: Dictionary = f.e.duplicate(true)
		e2["fake"] = true
		e2["shared"] = false
		m.info_log.append(e2)
		check(held.call(m) == sharp, "a bluffer is as slow as an honest one, so the timing gives nothing away")
