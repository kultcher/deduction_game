## Verifies tools/evidence_stats.gd: samples good NPCs' belief leans, combos, and cases
## without drawing RNG or mutating game state, and summarizes cleanly.
##   godot --headless --path . --script res://tools/test_evidence_stats.gd
extends SceneTree

const EvidenceStats = preload("res://tools/evidence_stats.gd")
const SweepRecord = preload("res://tools/sweep_record.gd")
const Game = preload("res://game/game.gd")

var checks: int = 0
var fails: int = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _initialize() -> void:
	call_deferred("_run")

func _step_cmd(g) -> String:
	match str(g.state):
		"approach": return "decline"
		"nomination": return "vote no"
		"meeting": return "done" if g.town_quiet else "wait"
		"night": return "sleep"
		_: return "wait"

func _run() -> void:
	var g := Game.new()
	g.new_case(42, 7)
	for _i in range(30):
		if g.state == "over" or g.w.day >= 2:
			break
		g.command(_step_cmd(g))

	var acc: Dictionary = EvidenceStats.new_acc()
	var rng_before: int = g.w.rng.state
	EvidenceStats.sample(acc, g)
	check(g.w.rng.state == rng_before, "sample() leaves world RNG untouched")

	var out: Dictionary = EvidenceStats.finalize(acc)
	check(out.has("evidence_kinds") and out.has("evidence_combos") and out.has("evidence_cases"),
		"finalize() emits evidence_kinds, evidence_combos, and evidence_cases")
	check(not out.evidence_kinds.is_empty(), "evidence_kinds recorded entries (%d keys)" % out.evidence_kinds.size())

	var all_ok: bool = true
	for section in ["evidence_kinds", "evidence_combos", "evidence_cases"]:
		for k in out[section]:
			var b: Dictionary = out[section][k]
			if int(b.get("n", 0)) <= 0 or float(b.get("sum_abs", -1.0)) <= 0.0 or float(b.get("max_abs", -1.0)) <= 0.0:
				all_ok = false
	check(all_ok, "every bucket has positive counts and abs sums")

	var rec: Dictionary = SweepRecord.build(g, {"seed": 42, "evidence_stats": acc})
	check(rec.get("evidence_kinds", {}) == out.evidence_kinds, "SweepRecord.build merges evidence_stats")

	print("Evidence stats: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
