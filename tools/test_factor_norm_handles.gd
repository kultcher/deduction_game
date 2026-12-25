## A movement factor's compiled handle is shared only between uses on the same scale
## (LiveActivity._ensure_factor_handle, Lantern, Nov 19). A mixed list's or count's broken
## branch is scored on the sound branch's scale (the kernel's SetListNorm writes it into the
## broken branch's compiled factor). Before the fix the handle was keyed by content alone, so
## a broken branch identical to a factor used on its own rewrote that factor's scale, and
## whichever mix attached last decided how it scored: beliefs depended on judgement order,
## and the caches changed them (Quill's seed-900 cache parity, the Lamplighter fix (b)).
##   godot --headless --path . --script res://tools/test_factor_norm_handles.gd
extends SceneTree

const LiveActivity = preload("res://workshop/live_activity.gd")
const CaseEval = preload("res://workshop/case_eval.gd")
const SolverBackend = preload("res://workshop/solver_backend.gd")
const Caches = preload("res://workshop/caches.gd")

var _checks: int = 0
var _fails: int = 0


func _check(ok: bool, label: String) -> void:
	_checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		_fails += 1


func _initialize() -> void:
	call_deferred("_run")


func _profiles(goods: Array) -> Array:
	return goods.map(func(gv): return {"good": float(gv), "minion": 0.3, "demon": 0.2})


## A plain factor (`plain`), and a mixed one whose broken branch has the same content
## (a broken count that says nothing leaves the case's factor without it).
func _factors() -> Dictionary:
	var plain: Dictionary = {"profiles": _profiles([0.5, 0.4, 0.6])}
	var sound: Dictionary = {"profiles": _profiles([0.9, 0.2, 0.7])}
	var top: Dictionary = sound.duplicate(false)
	top["list_mix"] = {"watcher": 0, "broken": 0.5, "scale": 1.0, "cursed": false, "next": sound,
		"alt": plain.duplicate(true), "key": "test-mix"}
	return {"plain": plain, "top": top}


func _run() -> void:
	# Person 1 evil, person 0 (the mix's teller) good: the mix weighs both branches.
	var world: Dictionary = {"evil": 1 << 1, "demon": 1}
	Caches.clear_all()
	var f: Dictionary = _factors()
	var alone: float = LiveActivity.score(world, f.plain)
	var mixed: float = LiveActivity.score(world, f.top)
	var after: float = LiveActivity.score(world, f.plain)
	# A fresh copy of the plain factor, so no shortcut hands back the same object.
	var after_copy: float = LiveActivity.score(world, f.plain.duplicate(true))
	_check(is_equal_approx(alone, after) and is_equal_approx(alone, after_copy),
		"a factor scores the same before and after a mix whose broken branch shares its content (%.6f, %.6f, %.6f)" % [alone, after, after_copy])

	# Order: the mix judged first, then the plain factor, scores as the other order.
	LiveActivity._factor_handles.clear()
	LiveActivity._mru_factor = null
	var g: Dictionary = _factors()
	var mixed_first: float = LiveActivity.score(world, g.top)
	var alone_second: float = LiveActivity.score(world, g.plain)
	_check(is_equal_approx(mixed_first, mixed) and is_equal_approx(alone_second, alone),
		"the scores don't depend on which was judged first (mix %.6f vs %.6f, plain %.6f vs %.6f)" % [mixed_first, mixed, alone_second, alone])

	# The broken branch really is normed (the test would pass vacuously if it weren't): its
	# score inside the mix differs from the plain factor's own scale.
	_check(not is_equal_approx(mixed, LiveActivity.score(world, f.top.list_mix.next)),
		"the mix weighs its broken branch (it scores differently from its sound branch alone)")

	_check_mid_compile_cap()

	print("%d checks, %d failures" % [_checks, _fails])
	quit(1 if _fails > 0 else 0)


func _check_mid_compile_cap() -> void:
	var data: Dictionary = JSON.parse_string(FileAccess.open("res://tests/fixtures/workshop_checkpoint_v5.json", FileAccess.READ).get_as_text())
	var core: Dictionary = data.examples[0]
	var view: Dictionary = core.view.duplicate(true)
	view["live_activity"] = true
	var universe: Array = CaseEval.Solver.universe(view)
	var n: int = universe.size()
	var dead := PackedByteArray()
	dead.resize(n)
	dead.fill(0)
	var premise := PackedByteArray()
	premise.resize(n)
	premise.fill(0)
	if n > 0:
		premise[0] = 1
	var np: int = view.people.size()
	var movement: Array = []
	for fi in range(3):
		var profs: Array = []
		for pi in range(np):
			profs.append({"good": 0.4 + 0.1 * fi + 0.01 * pi, "minion": 0.25 + 0.05 * fi, "demon": 0.15 + 0.03 * fi})
		movement.append({"label": "mid_cap_%d" % fi, "joint_live": true, "profiles": profs})

	Caches.clear_all()
	LiveActivity._factor_handle_cap = 1024
	var cc_ref: Dictionary = CaseEval._compile_classes_cs(view, universe, "mid_cap_ref", "mid_cap_ref", core.case.conclusion, [], [], [], [], dead, premise, true, movement, true, [], [])
	var ref_scores: Array = movement.map(func(mf): return LiveActivity.score(universe[0], mf))

	Caches.clear_all()
	LiveActivity._factor_handle_cap = 1
	var bridge = SolverBackend._bridge()
	var ep_before: int = int(bridge.GetMovementEpoch())
	var cc_cap: Dictionary = CaseEval._compile_classes_cs(view, universe, "mid_cap_test", "mid_cap_test", core.case.conclusion, [], [], [], [], dead, premise, true, movement, true, [], [])
	var ep_after_compile: int = int(bridge.GetMovementEpoch())
	var cap_scores: Array = movement.map(func(mf): return LiveActivity.score(universe[0], mf))
	var scores_match: bool = ref_scores.size() == cap_scores.size() and range(ref_scores.size()).all(func(i): return absf(float(ref_scores[i]) - float(cap_scores[i])) < 1e-12)
	_check(ep_after_compile == ep_before and LiveActivity._factor_clear_pending,
		"hitting the factor handle cap mid-compile sets pending flag instead of clearing arenas (%d == %d, pending=%s)" % [ep_after_compile, ep_before, str(LiveActivity._factor_clear_pending)])
	_check(cc_cap.move == cc_ref.move and scores_match and CaseEval._handle_for(cc_cap) >= 0,
		"mid-compile cap leaves all compiled movement factors and case handle intact")

	LiveActivity._factor_handle_cap = 1024
	var _next_cc: Dictionary = CaseEval.compile(view, [], core.case)
	_check(int(bridge.GetMovementEpoch()) == ep_before + 1 and not LiveActivity._factor_clear_pending,
		"next CaseEval.compile flushes deferred movement-arena clear at compile entry")
	Caches.clear_all()
