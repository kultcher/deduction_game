## A bluffing Registrar's choice (Michael, Dec 7): checking a good soul whose claimed gift is on
## its register, it confirms the claim (hiding) unless the case for calling it a lie is strong
## enough (Tuning.Roles.REGISTRAR bluff_incriminate_min): the claimant threatens evil, the town
## already doubts them, the Registrar is bold, less the Registrar's own heat. Never when another
## claimed Registrar could check it.
##   godot --headless --path . --script res://tools/test_registrar_incriminate.gd
extends SceneTree

const Game = preload("res://game/game.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const C = preload("res://sim/content.gd")
const Evil = preload("res://sim/evil.gd")

var checks := 0
var fails := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
	print(("PASS: " if ok else "FAIL: ") + label)


## A game where evil bluffs the Registrar (a script the editor can make: the Registrar on the
## script, forced as a bluff), played to its first day.
func _game():
	for sd in range(9600, 9640):
		var sc = ScriptDef.default_script()
		if not ("registrar" in sc.town):
			sc.town.append("registrar")
		sc.forced_bluffs = ["registrar"]
		var g = Game.new()
		g.log_dir = "user://test_logs"
		g.new_case(sd, 10, sc)
		var guard := 0
		while g.state != "day" and g.state != "over" and guard < 20:
			guard += 1
			match g.state:
				"approach": g.command("decline")
				"night": g.command("sleep")
				"talk": g.command("bye")
				_: g.command("wait")
		var w = g.w
		var bluffer = null
		for n in w.living():
			if n.is_evil() and str(w.evil_plan.get("bluffs", {}).get(n.id, "")) == "registrar":
				bluffer = n
		if bluffer == null:
			continue
		var roles = w.evil_plan.get("registrar_bluff_roles_" + bluffer.id, [])
		var town_roles: Array = roles.filter(func(r): return not C.is_minion(str(r)) and not C.is_demon(str(r))) if roles is Array else []
		var goods: Array = w.living_good().filter(func(m): return m.id != str(w.evil_plan.get("scapegoat", "")))
		if town_roles.is_empty() or goods.size() < 3:
			continue
		return {"g": g, "n": bluffer, "roles": roles, "role": str(town_roles[0]), "goods": goods}
	return {}


func _init() -> void:
	var f: Dictionary = _game()
	if f.is_empty():
		check(false, "a game where evil bluffs the Registrar, with a town gift on its register")
		_done()
		return
	var g = f.g
	var w = g.w
	var n = f.n
	var t = f.goods[0]
	var rdef = C.role_def("registrar")
	t.claim_public = true
	t.claimed_role = f.role
	n.traits["confidence"] = 0.5
	# A trusted claimant who threatens no one: hidden behind a confirmation.
	var quiet: Dictionary = rdef.incriminate_case(w, n, t)
	check(not quiet["incriminate"], "a trusted claimant who threatens no one is confirmed (%s)" % quiet["why"])
	var r1: Dictionary = rdef.generate_bluff_reading(w, n, w.evil_plan, str(w.evil_plan.get("scapegoat", "")), null, [t.id])
	check(r1.get("entry", {}).get("data", {}).get("yes", false) == true, "asked about them, it says they hold one of its roles (%s)" % r1.get("why", ""))
	# Evil knows the claimant may expose them (a threat): called a liar.
	Evil.add_intel(w, n, "threat", t.id, 1.0, "test: was out near me")
	Evil.add_intel(w, n, "threat", t.id, 1.0, "test: saw me again")
	var bold: Dictionary = rdef.incriminate_case(w, n, t)
	check(bold["incriminate"], "a claimant who threatens evil is called a liar (%s)" % bold["why"])
	var plan2: Dictionary = w.evil_plan
	var r2: Dictionary = rdef.generate_bluff_reading(w, n, plan2, str(plan2.get("scapegoat", "")), null, [t.id])
	check(r2.get("entry", {}).get("data", {}).get("yes", true) == false and "a lie" in str(r2.get("why", "")), "asked about them, it says they hold none (%s)" % r2.get("why", ""))
	# ...unless another claimed Registrar could check it.
	var other = f.goods[1]
	other.claim_public = true
	other.claimed_role = "registrar"
	check(not rdef.incriminate_case(w, n, t)["incriminate"], "never while another claimed Registrar could check the claim")
	other.claim_public = false
	other.claimed_role = ""
	# Its own heat holds it back: a Registrar the town is on lies low.
	for i in range(6):
		w.public_log.append({"day": w.day, "kind": "nomination", "subjects": [n.id], "by": "player"})
	var warm: Dictionary = rdef.incriminate_case(w, n, t)
	check(warm["score"] < bold["score"], "the town's heat on the Registrar itself lowers the case (%.2f from %.2f)" % [warm["score"], bold["score"]])
	_done()


func _done() -> void:
	print("Registrar incriminate: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)
