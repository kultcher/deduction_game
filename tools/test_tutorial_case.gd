## The tutorial's scripted case (sim/tutorial_case.gd over sim/scripted_case.gd): the fixed deal,
## and nights 0 and 1 as docs/design/tutorial.md lays them out. An ordinary case is untouched.
##   godot --headless --path . --script res://tools/test_tutorial_case.gd
extends SceneTree

const Game = preload("res://game/game.gd")
const TutorialCase = preload("res://sim/tutorial_case.gd")
const C = preload("res://sim/content.gd")
const LogReplay = preload("res://tools/log_replay.gd")

var fails = 0
var checks = 0

func _init() -> void:
	_deal_and_night_0()
	_night_1()
	_replay_deals_the_same()
	_ordinary_untouched()
	print("Tutorial case: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

func _check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _game():
	var g = Game.new()
	g.log_dir = "user://test_logs"
	g.detailed_logging = false
	g.new_case(TutorialCase.SEED, 7, TutorialCase.case_script(), TutorialCase.scripted())
	return g

func _reading(n, nd: int) -> Dictionary:
	for e in n.info_log:
		if int(e.get("day", -1)) == nd:
			return e
	return {}

func _deal_and_night_0() -> void:
	var w = _game().w
	var sc: Dictionary = TutorialCase.scripted()
	var ids: Array = w.npcs.map(func(n): return n.id)
	_check(ids == sc["cast"], "the town is the tutorial's seven")
	var roles_ok: bool = w.npcs.all(func(n): return n.role == sc["roles"][n.id] and n.home_block == sc["homes"][n.id])
	_check(roles_ok, "each holds its role and lives where the case says")
	_check(w.demon_id == "dorian" and w.minion_ids == ["hollis"], "Dorian is the Demon, Hollis the Poisoner")
	_check(w.evil_plan["bluffs"]["hollis"] == "clerk" and w.evil_plan["bluffs"]["dorian"] == "magistrate", "Hollis bluffs Clerk, Dorian Magistrate")
	_check(w.npcs.all(func(n): return str(n.secret_mod) == ""), "no burden is dealt")
	_check(w.by_id["constance"].red_herring == "bart", "Bartholomew is the Seer's Red Herring")
	var ag: Dictionary = _reading(w.by_id["agnes"], 0)
	_check(ag.get("data", {}).get("pair", []) == ["hollis", "nisha"] and ag.get("data", {}).get("role", "") == "poisoner", "night 0: Agnes learns Hollis or Nisha is the Poisoner")
	_check(str(ag.get("text", "")).contains("Hollis") and str(ag.get("text", "")).contains("Poisoner"), "in the Archivist's own words")
	var co: Dictionary = _reading(w.by_id["constance"], 0)
	_check(co.get("data", {}).get("pair", []) == ["dorian", "agnes"] and not bool(co.get("data", {}).get("yes", true)) and not bool(co.get("true", true)), "night 0: Constance, poisoned, gets a false No on Dorian and Agnes")
	_check(w.dlog.entries.any(func(e): return e["type"] == "poison" and e["actor"] == "hollis" and e["target"] == "constance" and int(e["day"]) == 0), "Hollis poisons Constance on night 0")
	var ho: Dictionary = {}
	for e in w.by_id["hollis"].info_log:
		if e.get("fake", false):
			ho = e
	_check(ho.get("data", {}).get("pair", []) == ["dorian", "greta"] and ho.get("data", {}).get("role", "") == "magistrate", "Hollis's Clerk lie: Dorian or Greta is the Magistrate")
	_check(str(ho.get("why", "")).begins_with("evil fabrication:"), "with its logged reason")
	var ni: Dictionary = _reading(w.by_id["nisha"], 0)
	_check(str(ni.get("data", {}).get("block", "")) == "docks" and ni.get("data", {}).get("seen", ["x"]).is_empty(), "Nisha watches the Docks, where nobody stirs (%s)" % str(ni.get("data", {})))

func _night_1() -> void:
	var g = _game()
	var w = g.w
	w.player_vigil = "market"
	w.resolve_night()
	_check(not w.by_id["bart"].alive, "night 1: Dorian kills Bartholomew")
	_check(w.by_id["greta"].poisoned, "Hollis poisons Greta")
	_check("hollis" in w.player_vigil_seen and w.player_vigil_seen.size() == 1, "the Vigil on the Market sees only Hollis leave (%s)" % str(w.player_vigil_seen))
	var ni: Dictionary = _reading(w.by_id["nisha"], 1)
	_check(str(ni.get("data", {}).get("block", "")) == "hill" and "hollis" in ni.get("data", {}).get("seen", []), "Nisha watches Chapel Hill and sees Hollis (%s)" % str(ni.get("data", {})))
	var co: Dictionary = _reading(w.by_id["constance"], 1)
	_check(co.get("data", {}).get("pair", []) == ["greta", "nisha"] and not bool(co.get("data", {}).get("yes", true)) and bool(co.get("true", false)), "Constance gets a true No on Greta and Nisha")
	_check(not w.dlog.entries.any(func(e): return e["type"] == "protect" and e["actor"] == "bart" and int(e["day"]) == 1), "Bartholomew guards no one, and stays home")
	# The Magistrate reads at night (Codex on #670): night 1's lie is about day 1's first town
	# nomination (Agnes on Nisha), ready for day 2's meeting.
	var dl: Dictionary = {}
	for e in w.by_id["dorian"].info_log:
		if e.get("fake", false) and int(e.get("day", -1)) == 1:
			dl = e
	_check(dl.get("data", {}).get("nominator", "") == "agnes" and dl.get("data", {}).get("nominee", "") == "nisha" and not bool(dl.get("data", {}).get("same", true)),
		"night 1: Dorian makes up that Agnes and Nisha are on different sides (%s)" % str(dl.get("data", {})))

func _ordinary_untouched() -> void:
	var g = Game.new()
	g.log_dir = "user://test_logs"
	g.detailed_logging = false
	g.new_case(TutorialCase.SEED, 7)
	_check(g.w.scripted.is_empty(), "an ordinary case has no script")


## Codex on #670: a replay of the log deals the case that was played.
func _replay_deals_the_same() -> void:
	var g = _game()
	var events: Array = JSON.parse_string(JSON.stringify(g.w.dlog.entries))
	var r = LogReplay.new_game(events)
	var same: bool = r != null and r.w.npcs.size() == g.w.npcs.size()
	if same:
		for i in range(g.w.npcs.size()):
			var a = g.w.npcs[i]
			var b = r.w.npcs[i]
			same = same and a.id == b.id and a.role == b.role and a.home_block == b.home_block
	_check(same, "a replay from the log deals the same scripted case")
