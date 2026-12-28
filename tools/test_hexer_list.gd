## The Hexer weighs its victims by the list every Demon uses (Michael, Dec 23; Evil.kill_parts):
##   - someone claiming a gift that can find evil draws it more than someone who has claimed nothing, and a gift
##     told to evil in private counts the same;
##   - it spares whom any Demon would: the one framed as the Demon, and a gift already spent is worth less;
##   - someone who can only be the Augur that read it Hot comes first;
##   - living alone draws a Demon that walks, not the Hexer, and the choice by day takes none of the world's draws;
##   - with nobody worth going for, it keeps to its ordinary day.
##   godot --headless --path . --script res://tools/test_hexer_list.gd
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const Evil = preload("res://sim/evil.gd")
const C = preload("res://sim/content.gd")

var checks := 0
var fails := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1
		push_error(label)


func _init() -> void:
	_run()
	print("Hexer list: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)


## The first day's meeting with a Hexer, before anyone has had the chance to claim: a living Seer and a plain good soul who haven't claimed, and nobody already standing out.
func _pick(g) -> Dictionary:
	var w = g.w
	if w.demon() == null or w.demon().role != "daykiller":
		return {}
	var seer: Array = w.living_good().filter(func(n): return n.role == "seer" and not n.claim_public)
	var clerk: Array = w.living_good().filter(func(n): return n.role != "seer" and not n.claim_public)
	return {"seer": seer[0].id, "other": clerk[0].id} if not seer.is_empty() and clerk.size() >= 2 and w.living().size() > 5 else {}


func _run() -> void:
	var sc = load("res://sim/script_def.gd").default_script()
	sc.demons = ["demon", "daykiller"]
	sc.forced = sc.forced + ["daykiller", "seer"]
	var found: Dictionary = Seeds.search(1, _pick, 10, Seeds.SEEDS_FROM, 80, sc)
	check(not found.is_empty(), "a deal for it (setup only): seed %s" % str(found.get("seed", "none")))
	if found.is_empty():
		return
	var w = found.g.w
	var d = w.demon()
	var Hex = C.role_def("daykiller")
	var seer = w.by_id[found.seer]
	var other = w.by_id[found.other]
	# A clean slate, so each check weighs one thing.
	w.public_claims.clear()
	w.public_log.clear()
	d.intel.clear()
	for n in w.living_good():
		n.claim_public = false
		n.claimed_role = ""
	for k in ["scapegoat", "demon_frame", "omen_holder", "augur_target"]:
		w.evil_plan[k] = ""
	w.evil_plan["failed"] = []
	w.evil_plan["spared"] = []
	w.evil_plan["caution"] = 0.0
	w.evil_plan["mood"] = "hungry"
	var rng: int = w.rng.state
	check(Evil.hex_worth(w, d, other) == 0.0 and Hex.preferred_target(w, d, Evil) == null, "knowing nothing of anyone, it goes out of its way for nobody")
	# Told to evil in private, then claimed before the town.
	Evil.add_intel(w, d, "heard_claim", seer.id, 0.0, "told me they're the Seer", {"role": "seer", "teller": seer.id, "hearer": d.id, "day": w.day})
	var private_worth: float = Evil.hex_worth(w, d, seer)
	check(Hex.preferred_target(w, d, Evil) == seer, "a Seer known to evil in private is the one it wants (%.1f)" % private_worth)
	d.intel.clear()
	Seeds.inject_claim(seer, "seer")
	w.public_claims.append({"who": seer.id, "role": "seer", "day": w.day})
	var open_worth: float = Evil.hex_worth(w, d, seer)
	check(is_equal_approx(open_worth, private_worth) and Hex.preferred_target(w, d, Evil) == seer, "and worth the same once they've claimed (%.1f)" % open_worth)
	# The same list as the night kill, less what only a walk brings.
	var night: Dictionary = Evil.kill_parts(w, d, seer, false, true)
	var day: Dictionary = Evil.kill_parts(w, d, seer, false, false)
	for k in ["lives_alone", "mood_hungry"]:
		night.erase(k)
	check(night == day and not day.has("lives_alone") and not day.has("mood_hungry"), "the list is the night kill's, without living alone or the mood's luck: %s" % str(day))
	w.rng.state = rng
	Hex.preferred_target(w, d, Evil)
	check(w.rng.state == rng, "and choosing by day takes no draw from the world")
	# Spared as by any Demon.
	w.evil_plan["demon_frame"] = seer.id
	w.evil_plan["scapegoat"] = other.id
	check(Evil.hex_worth(w, d, seer) < open_worth, "framed as the Demon, they're worth more alive (%.1f)" % Evil.hex_worth(w, d, seer))
	w.evil_plan["demon_frame"] = ""
	w.evil_plan["scapegoat"] = ""
	# The only one who can be the Augur.
	w.evil_plan["augur_target"] = other.id
	check(Hex.preferred_target(w, d, Evil) == other, "someone who can only be the Augur comes first")
