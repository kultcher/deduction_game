## The case judge weighs worlds in groups, one standing for all of its group, so every world in a group
## must fit the case's roles alike. A reading whose content fails is read again as a bare claim of its
## gift, which the deal's placement table can rule out (a Rumormonger never holds a burden alone; the
## Unrequited never has a night-walking gift). The groups didn't split on that, so a possible world could
## stand for an impossible one and give it a small weight (Astra, #1245; Michael, Dec 22).
## Each grouped weight is compared with every world weighed alone, on real listeners' views.
##   godot --headless --path . --script res://tools/test_grouped_worlds.gd
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const Mind = preload("res://sim/mind.gd")
const Solver = preload("res://workshop/solver.gd")
const Caches = preload("res://workshop/caches.gd")
const C = preload("res://sim/content.gd")
const CaseEval = preload("res://workshop/case_eval.gd")

const VIEWS := 3   # of each kind
const SEEDS := 14

var checks: int = 0
var fails: int = 0


func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1


func _init() -> void:
	var left: Dictionary = {"rumormonger": VIEWS, "night walker": VIEWS}
	for seed_v in range(Seeds.SEEDS_FROM, Seeds.SEEDS_FROM + SEEDS):
		if left.values().all(func(x): return x == 0):
			break
		var g = Seeds.play_to_meeting(seed_v, 2, 7)
		if g == null:
			continue
		Mind.flush_beliefs(g.w)
		for n in g.w.living_good():
			var plan: Dictionary = g._workshop_plans.get(n.id + ":good", {})
			if plan.is_empty() or not plan.get("ready", false):
				continue
			var view: Dictionary = plan.prepared.view
			# One listener a deal, and the night walkers' readings where no Rumormonger's is.
			var rumour: bool = view.cards.any(func(c): return _of_kind(c, "rumormonger"))
			var kind: String = "rumormonger" if rumour else "night walker"
			if left[kind] > 0 and (rumour or view.cards.any(func(c): return _of_kind(c, kind))):
				left[kind] -= 1
				_compare(view, "seed %d, %s, a %s's reading" % [seed_v, n.id, kind])
				break
	for kind in left:
		check(left[kind] < VIEWS, "(fixture) a listener's view with a %s's reading" % kind)
	print("Grouped worlds: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)


func _of_kind(c: Dictionary, kind: String) -> bool:
	if str(c.get("kind", "")) != "report" or c.get("quoted", false) or c.get("testimony_only", false):
		return false
	var role: String = str(c.get("role", ""))
	return role == "rumormonger" if kind == "rumormonger" else bool(C.ROLES.get(role, {}).get("night_walk", false))


func _compare(view: Dictionary, label: String) -> void:
	Caches.clear_all()
	var cards: Array = view.cards
	var case_data: Dictionary = Solver.empty_case()
	case_data.cards = cards.map(func(c): return str(c.id))
	case_data.conclusion = {"type": "evil", "target": str(view.people[0].id), "at": str(view.alignment_epoch)}
	var universe: Array = Solver.universe(view)
	var cc: Dictionary = CaseEval.compile(view, cards, case_data)
	var grouped: PackedFloat64Array = CaseEval._fits_over(view, cc, cards, {}, range(cc.team.size()))
	var each := PackedInt32Array(range(universe.size()))
	var alone: PackedFloat64Array = CaseEval._fits_over(view, {"team": each, "rep": each}, cards, {}, range(universe.size()))
	var apart: int = 0
	var worst: float = 0.0
	var kinds: Dictionary = {}   # the burdens of the worlds apart
	for i in range(universe.size()):
		var d: float = absf(grouped[cc.class_of[i]] - alone[i])
		if d > 1e-12:
			apart += 1
			var kind: String = "Marked" if int(universe[i].get("marked", -1)) >= 0 else str(universe[i].get("modifier", "?"))
			kinds[kind] = int(kinds.get(kind, 0)) + 1
			worst = maxf(worst, d)
	check(apart == 0, "%s: every world weighs what its group does (%d worlds in %d groups; %d apart, by up to %.7f %s)" % [label, universe.size(), cc.team.size(), apart, worst, kinds if apart > 0 else ""])
