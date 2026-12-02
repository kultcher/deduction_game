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

	# Multi-card item with repeated same label or mixed duplicates must preserve multiplicities.
	check(EvidenceStats._combo_sig(["archivist", "archivist"]) == "archivistx2", "repeated same-label combo formats as archivistx2")
	check(EvidenceStats._combo_sig(["seer", "seer", "sighting"]) == "seerx2+sighting", "mixed duplicate combo preserves multiplicity (seerx2+sighting)")
	check(EvidenceStats._combo_sig(["a", "b", "c", "d", "e"]) == "a+b+c+d+e" and EvidenceStats._combo_sig(["a", "b", "c", "d", "e"]) != EvidenceStats._combo_sig(["a", "b", "c", "d", "f"]),
		"5+ label signatures stay distinct without truncation")
	var self_n = g.w.living().filter(func(n): return not n.is_evil())[0]
	var target_n = g.w.living().filter(func(n): return n.id != self_n.id)[0]
	var syn_acc: Dictionary = EvidenceStats.new_acc()
	var fake_g := {
		"w": g.w,
		"_workshop_evaluations": {
			self_n.id + ":good": {
				"input": [{"view": {"cards": [{"id": "c1", "kind": "report", "role": "archivist"}, {"id": "c2", "kind": "report", "role": "archivist"}, {"id": "c3", "kind": "report", "role": "seer"}]}, "listener": {"connections": {"cases": []}}}],
				"proposal": {"connections": {
					"items": [
						{"key": "i1", "cards": ["c1", "c2"], "lean": {target_n.id: 0.42}},
						{"key": "i2", "cards": ["c3"], "lean": {}},
					],
					"core": {"seed": ["i1", "i2"], "members": [], "lean": {target_n.id: 0.31}},
					"cases": {"entries": []},
				}},
			}
		},
	}
	# _workshop_evaluations has only self_n:good, so other living NPCs skip cleanly.
	EvidenceStats.sample(syn_acc, fake_g)
	var syn_out: Dictionary = EvidenceStats.finalize(syn_acc)
	check(syn_out.evidence_kinds.is_empty() and syn_out.evidence_combos.has("item:archivistx2"),
		"2-card same-label item goes to evidence_combos (item:archivistx2), not evidence_kinds")
	check(syn_out.evidence_combos.has("core:archivistx2+seer"),
		"multi-seed core without extra members records in evidence_combos (core:archivistx2+seer)")

	print("Evidence stats: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
