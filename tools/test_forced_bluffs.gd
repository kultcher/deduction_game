## Forced evil bluffs (Michael, Nov 30, via Herald): a custom script can name town roles evil
## must take among its bluffs, so a specific bluff can be tested. They're never dealt to the
## town, they lead the bluff list, and the Demon claims the first. An empty list deals exactly
## as before.
##   godot --headless --path . --script res://tools/test_forced_bluffs.gd
extends SceneTree

const Game = preload("res://game/game.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const C = preload("res://sim/content.gd")

var fails = 0
var checks = 0

func _init() -> void:
	_deal()
	_unchanged_when_empty()
	_round_trip_and_checks()
	print("Forced bluffs: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

func _check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _game(sd: int, size: int, sc):
	var g = Game.new()
	g.log_dir = "user://test_logs"
	g.new_case(sd, size, sc)
	return g

## A non-info town role on the default script: today's plan would put info bluffs first.
func _non_info_role(sc) -> String:
	for r in sc.town:
		if not (r in C.INFO_ROLES):
			return r
	return ""

func _deal() -> void:
	for size in [10, 7]:
		var sc = ScriptDef.default_script()
		var r: String = _non_info_role(sc)
		sc.forced_bluffs = [r]
		var dealt = 0
		var first = 0
		var demon_claims = 0
		var games = 0
		for sd in range(9500, 9520):
			var w = _game(sd, size, sc.duplicate_script()).w
			games += 1
			dealt += int(w.npcs.any(func(n): return n.role == r))
			first += int(not w.bluffs.is_empty() and w.bluffs[0] == r)
			demon_claims += int(str(w.evil_plan["bluffs"].get(w.demon_id, "")) == r)
		_check(dealt == 0, "%d-NPC town: a forced bluff is never dealt to the town (%d of %d)" % [size, dealt, games])
		_check(first == games, "%d-NPC town: it leads the bluff list (%d of %d)" % [size, first, games])
		_check(demon_claims == games, "%d-NPC town: the Demon bluffs it (%d of %d)" % [size, demon_claims, games])

func _unchanged_when_empty() -> void:
	var same = 0
	for sd in range(9530, 9540):
		var a = _game(sd, 10, ScriptDef.default_script()).w
		var sc = ScriptDef.default_script()
		sc.forced_bluffs = []
		var b = _game(sd, 10, sc).w
		var ra: Array = a.npcs.map(func(n): return n.role)
		var rb: Array = b.npcs.map(func(n): return n.role)
		same += int(ra == rb and a.bluffs == b.bluffs and str(a.evil_plan["bluffs"]) == str(b.evil_plan["bluffs"]))
	_check(same == 10, "with none forced, the deal and the bluffs are unchanged (%d of 10)" % same)

func _round_trip_and_checks() -> void:
	var sc = ScriptDef.default_script()
	_check(not sc.to_dict().has("forced_bluffs"), "a script without forced bluffs keeps its saved form")
	var r: String = _non_info_role(sc)
	sc.forced_bluffs = [r]
	var back = ScriptDef.from_dict(sc.to_dict())
	_check(back.forced_bluffs == [r], "forced bluffs survive a save and load")
	_check(not back.is_default(), "and the script no longer counts as the default")
	_check(sc.check(10)["errors"].is_empty(), "a valid forced bluff raises no error")
	var bad = ScriptDef.default_script()
	bad.forced_bluffs = [bad.minions[0]]
	_check(not bad.check(10)["errors"].is_empty(), "a minion can't be forced as a bluff")
	var both = ScriptDef.default_script()
	both.forced = [r]
	both.forced_bluffs = [r]
	_check(not both.check(10)["errors"].is_empty(), "nor a role both forced into play and forced as a bluff")
