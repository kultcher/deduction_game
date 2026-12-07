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
	# A core member with no lean of its own still names its teller: the core's lean on that
	# teller is a self lean (Codex on #765).
	var c3_teller = g.w.living().filter(func(n): return n.id != self_n.id and n.id != target_n.id)[0]
	var fake_core := fake_g.duplicate(true)
	fake_core["w"] = g.w
	var ev_c: Dictionary = fake_core["_workshop_evaluations"][self_n.id + ":good"]
	ev_c["input"][0]["view"]["cards"][2]["source"] = c3_teller.id
	ev_c["proposal"]["connections"]["core"]["lean"] = {target_n.id: 0.31, c3_teller.id: -0.2}
	var core_acc: Dictionary = EvidenceStats.new_acc()
	EvidenceStats.sample(core_acc, fake_core)
	var core_b: Dictionary = EvidenceStats.finalize(core_acc).evidence_combos.get("core:archivistx2+seer", {})
	check(int(core_b.get("n_self_neg", 0)) == 1 and int(core_b.get("n_neg_good", 0)) + int(core_b.get("n_neg_evil", 0)) == 0,
		"a core's lean on the teller of a member with no lean of its own is a self lean (%s)" % str(core_b))

	# The fixes for reading the numbers (Quill, Dec 4): leans that clear someone evil, leans
	# about the dead kept apart, a once-per-card count beside card-days, a teller split, and
	# the chance line.
	var listener = g.w.living().filter(func(n): return not n.is_evil())[0]
	var evil_t = g.w.living().filter(func(n): return n.is_evil())[0]
	var good_t = g.w.living().filter(func(n): return not n.is_evil() and n.id != listener.id)[0]
	var teller = g.w.living().filter(func(n): return not n.is_evil() and n.id != listener.id and n.id != good_t.id)[0]
	var dead_t = g.w.npcs.filter(func(n): return n.id not in [listener.id, evil_t.id, good_t.id, teller.id])[0]
	var dead_was_alive: bool = dead_t.alive
	dead_t.alive = false
	var fake2 := {
		"w": g.w,
		"_workshop_evaluations": {
			listener.id + ":good": {
				"input": [{"view": {"cards": [{"id": "s1", "kind": "report", "role": "seer", "source": teller.id},
					{"id": "s2", "kind": "report", "role": "seer", "source": evil_t.id},
					{"id": "s3", "kind": "report", "role": "seer", "source": good_t.id}]}, "listener": {"connections": {"cases": []}}}],
				"proposal": {"connections": {
					"items": [
						{"key": "j1", "cards": ["s1"], "lean": {evil_t.id: 0.5, good_t.id: -0.3, dead_t.id: 0.4}},
						{"key": "j2", "cards": ["s2"], "lean": {evil_t.id: -0.6, good_t.id: 0.2}},
						{"key": "j3", "cards": ["s3"], "lean": {evil_t.id: -0.4}},
					],
					"core": {}, "cases": {"entries": []},
				}},
			}
		},
	}
	var acc2: Dictionary = EvidenceStats.new_acc()
	EvidenceStats.sample(acc2, fake2)
	EvidenceStats.sample(acc2, fake2)
	var out2: Dictionary = EvidenceStats.finalize(acc2)
	var seer: Dictionary = out2.evidence_kinds.get("seer", {})
	var seer_once: Dictionary = out2.evidence_kinds_once.get("seer", {})
	check(int(seer.get("n_neg_evil", 0)) == 2 and is_equal_approx(float(seer.get("sum_neg_evil", 0.0)), 0.8),
		"a lean that clears someone evil is counted (%s)" % str(seer))
	# Teller split (Michael, Dec 6): s2's lean on its own teller is counted apart, not as a clear.
	check(int(seer.get("n_self_neg", 0)) == 2 and is_equal_approx(float(seer.get("sum_self_neg", 0.0)), 1.2) and int(seer.get("n_self_pos", 0)) == 0,
		"a card's lean on its own teller goes to the self counts (%s)" % str(seer))
	check(int(seer.get("n_dead", 0)) == 2 and int(seer.get("n_pos_evil", 0)) == 2 and int(seer.get("n_pos_good", 0)) == 2,
		"a lean about the dead is counted apart, not as a push on someone good")
	check(int(seer.get("n", 0)) == 12 and int(seer_once.get("n", 0)) == 6,
		"card-days count every sample (12); once counts each card, listener and target once (%d)" % int(seer_once.get("n", 0)))
	var ev_row: Dictionary = out2.evidence_kinds_by_teller_once.get("seer|evil", {})
	var gd_row: Dictionary = out2.evidence_kinds_by_teller_once.get("seer|good", {})
	check(not gd_row.is_empty() and int(ev_row.get("n_self_neg", 0)) == 1 and int(ev_row.get("n_neg_evil", 0)) == 0 and int(gd_row.get("n_neg_evil", 0)) == 1,
		"by teller: an evil teller clearing itself isn't 'clearing evil'; a good teller's clear of evil is (%s / %s)" % [str(ev_row), str(gd_row)])
	# Each push's chance leaves out the card's own teller as well as the listener (Codex on #765):
	# s1's push (told by `teller`) and s2's (told by `evil_t`).
	var share = func(skip: String) -> float:
		# dead_t was dead while sampling (restored since), so it isn't among the living others.
		var others: Array = g.w.living().filter(func(n): return n.id != listener.id and n.id != skip and n.id != dead_t.id)
		return float(others.filter(func(n): return n.is_evil()).size()) / float(others.size())
	# The living as sampled: dead_t was dead then (it's restored only after this).
	var expect: float = share.call(teller.id) + share.call(evil_t.id)
	dead_t.alive = dead_was_alive
	check(is_equal_approx(float(seer_once.get("sum_chance_pos", -1.0)), snappedf(expect, 0.0001)),
		"the chance line is the evil share among the listener's living others, leaving out the teller (%.3f)" % expect)

	# A teller turned evil mid-game (the Revenant's curse) moves its card to the evil row in the
	# once count, rather than counting it under both (Codex on #736).
	var acc3: Dictionary = EvidenceStats.new_acc()
	EvidenceStats.sample(acc3, fake2)
	var was_align: String = str(teller.alignment)
	teller.alignment = "evil"
	EvidenceStats.sample(acc3, fake2)
	teller.alignment = was_align
	var out3: Dictionary = EvidenceStats.finalize(acc3)
	var good_row: Dictionary = out3.evidence_kinds_by_teller_once.get("seer|good", {})
	var turned_row: Dictionary = out3.evidence_kinds_by_teller_once.get("seer|evil", {})
	check(int(good_row.get("n", 0)) == 1 and int(turned_row.get("n", 0)) == 3 + 2,
		"a teller who turns evil moves its card to the evil row once, not both (%s / %s)" % [str(good_row.get("n", 0)), str(turned_row.get("n", 0))])

	print("Evidence stats: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
