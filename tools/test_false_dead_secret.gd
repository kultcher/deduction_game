## Evil's Medium can say a dead person held a gift, or a Burden, that they never told the town, as a real one can learn (Michael, Dec 29; docs/roles/medium.md,
## Part 3, row 5): what evil knows of them, else one its frame claims, else a guess that crosses nobody.
## The deals are found by cast alone. Injected: the murder, what's been claimed or told to evil, and the frame.
##   godot --headless --path . --script res://tools/test_false_dead_secret.gd
extends SceneTree

const C = preload("res://sim/content.gd")
const Seeds = preload("res://tools/fixture_seeds.gd")
const Evil = preload("res://sim/evil.gd")
const Secret = preload("res://sim/false_dead_secret.gd")
const Cards = preload("res://workshop/live_assessment_cards.gd")

var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	var g = preload("res://game/game.gd").new()
	g.detailed_logging = false
	g.new_case(Seeds.SEEDS_FROM, 10)
	var w = g.w
	w.day = 2
	var n = w.minion()
	w.evil_plan["bluffs"][n.id] = "medium"
	var good: Array = w.living_good()
	var dd = good[0]
	var frame = good[1]
	dd.alive = false
	dd.death_cause = "demon"
	dd.death_day = 1
	dd.info_log = []
	dd.told_to = {}
	dd.secret_mod = ""
	# Which Burdens the script has is set, so that both kinds can come up.
	w.case_script.secrets = ["marked", "unrequited"]
	# What it gives across many draws: {"gift:<role>" or "burden:<kind>": times}.
	var gives := func(id: String, raw: bool = false) -> Dictionary:
		var out := {}
		for i in 80:
			var o: Dictionary = Secret.option(w, n, dd, id, raw)
			var k: String = "none" if o.is_empty() else "%s:%s" % [o.item.type, o.item.get("role", o.item.get("secret", ""))]
			out[k] = int(out.get(k, 0)) + 1
		return out
	var ours: Array = w.evil_team().map(func(x): return str(w.evil_plan["bluffs"].get(x.id, "")))
	var guesses: Dictionary = gives.call("")
	check(guesses.keys().any(func(k): return k.begins_with("gift:")) and guesses.keys().any(func(k): return k.begins_with("burden:")), "knowing nothing, it guesses at a gift or a Burden (%s)" % str(guesses))
	check(not guesses.keys().any(func(k): return k.trim_prefix("gift:") in ours) and not guesses.has("burden:delusional"), "never a teammate's bluff, nor Delusional")
	# Whatever it can say, the Workshop's card takes, or the card would give the bluff away (Herald, Dec 31).
	var every := {}
	var town: Array = w.case_script.town
	for role in C.ROLES:
		w.case_script.town = w.case_script.town + ([role] if str(C.ROLES[role].get("align", "")) == "good" and not role in w.case_script.town else [])
	for i in 600:
		var o: Dictionary = Secret.option(w, n, dd, "")
		every[str(o.item.get("role", o.item.get("secret", "")))] = o.item.type
	w.case_script.town = town
	check(every.keys().all(func(k): return k in (C.GOOD_ROLES if every[k] == "gift" else Cards.CLAIMABLE_BURDENS)), "every gift and Burden it can name is one the Workshop's card takes (%s)" % str(every))
	Seeds.inject_claim(frame, frame.role)
	var framed: Dictionary = gives.call(frame.id)
	check(framed.keys().filter(func(k): return k.begins_with("gift:")) == ["gift:" + frame.role], "it gives the dead the gift its frame claims (%s)" % str(framed))
	check(not gives.call("").has("gift:" + frame.role), "and never a gift somebody claims when it's to harm nobody")
	var mate = w.demon()
	w.evil_plan["bluffs"][mate.id] = frame.role
	check(not gives.call(frame.id).has("gift:" + frame.role), "nor one a teammate means to claim")
	w.evil_plan["bluffs"][mate.id] = ours[w.evil_team().find(mate)]
	w.burden_claims["marked"] = [frame.id]
	w.burden_claims["marked:public"] = [frame.id]
	check(gives.call(frame.id).keys().filter(func(k): return k.begins_with("burden:")) == ["burden:marked"], "a Burden its frame claims, the same")
	w.burden_claims.erase("marked")
	w.burden_claims.erase("marked:public")
	# What they told evil in private.
	n.intel["test"] = {"kind": "heard_claim", "about": dd.id, "teller": dd.id, "hearer": n.id, "role": dd.role, "day": 1}
	check(gives.call(frame.id).keys().filter(func(k): return k.begins_with("gift:")) == ["gift:" + dd.role], "knowing the truth, it tells the truth")
	n.intel.erase("test")
	var broken: Dictionary = gives.call("", true)
	check(not broken.has("gift:" + dd.role), "the Storyteller's broken Medium never gives the true one")
	Secret.note(w, dd, {"type": "gift", "role": "archivist"})
	Secret.note(w, dd, {"type": "burden", "secret": "marked"})
	check(gives.call(frame.id).keys() == ["none"] and Secret.gift_said(w, dd.id) == "archivist", "said once, it isn't said again, or otherwise")
	w.evil_plan.erase("dead_gift_said")
	w.evil_plan.erase("dead_burden_said")
	# Two people can't hold one gift or Burden, so what it has given another of the dead is out, the frame's claim included (Codex on #1737).
	var other = good[2]
	Secret.note(w, other, {"type": "gift", "role": frame.role})
	Secret.note(w, other, {"type": "burden", "secret": "marked"})
	var second: Dictionary = gives.call(frame.id)
	check(not second.has("gift:" + frame.role) and not second.keys().any(func(k): return k.begins_with("burden:")) and second.keys().any(func(k): return k.begins_with("gift:")), "what it said one of the dead held, it doesn't say of another, nor any Burden, as the case has one (%s)" % str(second))
	w.evil_plan.erase("dead_gift_said")
	w.evil_plan.erase("dead_burden_said")
	w.evil_plan["burden_bluffs"] = {mate.id: "marked"}
	check(not gives.call("").keys().any(func(k): return k.begins_with("burden:")), "nor any Burden once a teammate has claimed one")
	w.evil_plan.erase("burden_bluffs")
	w.evil_plan["dead_inventions"] = {"%s:%s" % [n.id, other.id]: {"dead": other.id, "on": true, "entry": {"role": frame.role}}}
	check(not gives.call(frame.id).has("gift:" + frame.role) and Secret.gifts_elsewhere(w, other.id).is_empty(), "nor the gift of a reading it says another of them confided")
	w.evil_plan.erase("dead_inventions")
	Seeds.inject_claim(dd, dd.role)
	dd.secret_public = true
	check(gives.call(frame.id).keys() == ["none"], "nor what the town already knows of them")
	dd.claim_public = false
	w.public_claims = w.public_claims.filter(func(c): return str(c.who) != dd.id)
	dd.secret_public = false
	# The whole message, as the bluff gives it.
	var kinds := {}
	var worded := true
	for i in 300:
		w.evil_plan.erase("dead_gift_said")
		w.evil_plan.erase("dead_burden_said")
		var it: Dictionary = Evil._fake_medium_item(w, n, dd, frame.id).get("item", {})
		kinds[it.get("type", "")] = int(kinds.get(it.get("type", ""), 0)) + 1
		worded = worded and C.role_def("medium").medium_text(w, dd, it) != ""
	check(kinds.has("gift") and kinds.has("burden") and worded and int(kinds.get("gift", 0)) + int(kinds.burden) < 200, "it's one kind of message among several (%s)" % str(kinds))
	print("evil's word on the dead's gift: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
