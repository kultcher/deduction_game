## An Unrequited's first-night reading never names their beloved where it could mark them evil: an Archivist's pair, a Seer's first look
## (Michael, Dec 27; playtest 76676: Howell's Archivist reading named Greta).
##   godot --headless --path . --script res://tools/test_unrequited_first_reading.gd
## Real deals, over a fixed run of seeds. The holder's gift is forced onto the script, and their love is set by hand where the deal gave the
## Burden to someone else, then the first night's reading is taken again.
extends SceneTree
const Game = preload("res://game/game.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const Mind = preload("res://sim/mind.gd")
const C = preload("res://sim/content.gd")
const Deal = preload("res://sim/storyteller_deal.gd")

var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	_run.call_deferred()

func _script(role: String):
	var s = ScriptDef.default_script()
	if role not in s.town:
		s.town[0] = role
	s.forced = [role]
	return s

## `role`'s first-night readings by someone in love with each other person in turn: {"asked", "named", "empty": how often it had no
## pair, "free_named": how often it names the same person when there is no love}.
func _readings(role: String, npcs: int, poisoned: bool) -> Dictionary:
	var out := {"asked": 0, "named": 0, "empty": 0, "free_named": 0}
	for seed_v in range(500, 504):
		var g = Game.new()
		g.detailed_logging = false
		g.new_case(seed_v, npcs, _script(role))
		var w = g.w
		var n = w.living_with_role(role)
		if n == null or n.is_evil():
			continue
		w.day = 0
		n.info_log.clear()
		n.poisoned = poisoned
		for m in w.npcs:
			m.secret_mod = ""   # a town has one Burden, and here it's the holder's
		for loved in w.npcs:
			if loved == n or (role == "archivist" and C.is_minion(str(loved.role)) and w.minion_ids.size() == 1):
				continue   # the deal never makes that match (below)
			for burden in ["unrequited", ""]:
				n.secret_mod = burden
				n.beloved = loved.id if burden != "" else ""
				var e: Dictionary = C.role_def(role).generate_reading(w, n, {}, Mind)
				var has: bool = loved.id in e.get("data", {}).get("pair", [])
				if burden == "":
					out.free_named += int(has)
				else:
					out.asked += 1
					out.empty += int(e.get("data", {}).get("pair", []).size() != 2)
					out.named += int(has)
	return out

func _run() -> void:
	for t in [["archivist", 7, false], ["archivist", 10, false], ["archivist", 10, true], ["seer", 7, false], ["seer", 10, false]]:
		var r: Dictionary = _readings(t[0], t[1], t[2])
		check(r.asked >= 15 and r.named == 0 and r.empty == 0 and r.free_named > 0, "%s%s in a town of %d: never names the beloved, and always has a reading (%s)" % ["a poisoned " if t[2] else "the ", C.role_name(t[0]), t[1], str(r)])

	# The deal: an Archivist never loves the town's only Minion.
	var dealt := {"archivists": 0, "minion": 0}
	for seed_v in range(500, 530):
		var s = _script("archivist")
		s.secrets = ["unrequited"]
		var g = Game.new()
		g.detailed_logging = false
		g.new_case(seed_v, 7, s)
		var n = g.w.living_with_role("archivist")
		if n != null and n.secret_mod == "unrequited" and g.w.minion_ids.size() == 1:
			dealt.archivists += 1
			dealt.minion += int(n.beloved in g.w.minion_ids)
	check(dealt.archivists >= 5 and dealt.minion == 0, "an Archivist dealt the Burden never loves the only Minion (%s)" % str(dealt))
	print("%d checks, %d failed" % [checks, fails])
	quit(1 if fails > 0 else 0)
