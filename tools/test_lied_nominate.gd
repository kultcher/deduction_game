## Lie-about-me part 5 (docs/design/lied_about_me.md §5): lied about to its face today, an NPC
## nominates the liar today only if the town already leans against them (its mean suspicion at
## least LIED_NOMINATE_TOWN_MIN); otherwise from the next meeting on. The normal threshold
## still applies.
##   godot --headless --path . --script res://tools/test_lied_nominate.gd
extends SceneTree

const Game = preload("res://game/game.gd")
const MM = preload("res://sim/mind_meeting.gd")
const Tuning = preload("res://sim/tuning.gd")
const C = preload("res://sim/content.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")

var checks: int = 0
var fails: int = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _nominee(w, n) -> String:
	var r = MM._good_nomination_impl(w, n, {"nominated": []}, "", 0)
	return str(r.get("nominee", "")) if r is Dictionary else ""

func _init() -> void:
	var g := Game.new()
	g.detailed_logging = false
	g.new_case(FixtureSeeds.SEEDS_FROM, 10)
	var w = g.w
	w.day = 3
	var goods: Array = w.living_good()
	var v = goods[0]
	var liar = goods[1]
	for m in w.living():
		m.suspicion = {}
	v.suspicion[liar.id] = 1.0  # well over any threshold
	v.traits["confidence"] = 1.0
	v.dialogue_memory["lied_about_me"] = [{"liar": liar.id, "night": 2, "day": 3}]
	check(_nominee(w, v) == "", "lied about today, with the town cold on the liar, it doesn't nominate them today")
	for m in w.living():
		if m != v and m != liar:
			m.suspicion[liar.id] = Tuning.Meeting.LIED_NOMINATE_TOWN_MIN + 0.05
	check(MM.town_view_of(w, liar.id, [v.id]) >= Tuning.Meeting.LIED_NOMINATE_TOWN_MIN, "the town leans against the liar")
	check(_nominee(w, v) == liar.id, "then it nominates the liar the same day")
	for m in w.living():
		if m != v and m != liar:
			m.suspicion[liar.id] = 0.0
	w.day = 4
	check(_nominee(w, v) == liar.id, "from the next meeting on, it nominates whatever the town thinks")
	v.dialogue_memory["lied_about_me"].append({"liar": liar.id, "night": 3, "day": 4})
	check(_nominee(w, v) == liar.id, "a second lie today doesn't take back what the first, a day earlier, allowed")
	v.suspicion[liar.id] = 0.0
	check(_nominee(w, v) == "", "and the lie alone isn't a nomination: with no suspicion, the normal threshold holds")
	print("Lie nomination gate: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
