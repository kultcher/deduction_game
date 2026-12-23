## Playtest 89077 (Coroner, Nov 17): the end-of-case "evidence that was reachable" listed a
## dead townsperson's Night Watch reading with no Medium alive to hear it. A dead
## townsperson's evidence counts only while a living good Medium could reach it.
extends SceneTree
const Game = preload("res://game/game.gd")
const CaseMetrics = preload("res://game/case_metrics.gd")
var checks = 0
var fails = 0

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		fails += 1
		print("FAIL: ", message)

func _init() -> void:
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(89077, 10)
	var w = g.w
	var demon = w.by_id[w.demon_id]
	var good: Array = w.npcs.filter(func(n): return not n.is_evil())
	var witness = good[0]
	witness.beliefs.append({"kind": "saw", "who": demon.id, "phase": 3, "day": 2, "block": demon.home_block})
	var line: String = "%s saw %s out on night 2" % [witness.name, demon.name]
	check(line in CaseMetrics.demon_evidence(w, []).reachable, "a living witness's sighting of the Demon is reachable")
	witness.alive = false
	for m in w.npcs:
		if m.role == "medium" and m != witness:
			m.alive = false
	check(not (line in CaseMetrics.demon_evidence(w, []).reachable), "a dead witness's sighting isn't, with no Medium alive")
	# Told before dying: a living good listener still holds it (Codex, #202).
	var heard = good.filter(func(n): return n.alive and n != witness)[0]  # (good[2] may be the Medium killed above)
	heard.hearsay.append({"kind": "sighting", "from": witness.id, "about": demon.id, "day": 2, "block": demon.home_block})
	check(line in CaseMetrics.demon_evidence(w, []).reachable, "a dead witness's sighting a living townsperson heard stays reachable")
	heard.hearsay.pop_back()
	var medium = good[1]
	var old_role: String = medium.role
	medium.role = "medium"
	medium.alive = true
	witness.death_cause = "demon"
	check(line in CaseMetrics.demon_evidence(w, []).reachable, "a living good Medium could still reach a Demon victim's")
	# Playtest 73881: a Delusional Medium reads nothing true, and it never visits the hanged. Poison
	# lasts a night: a Medium poisoned tonight reaches the dead once it wears off.
	var was_poisoned: bool = medium.poisoned
	medium.poisoned = true
	check(line in CaseMetrics.demon_evidence(w, []).reachable, "a Medium poisoned tonight still reaches it once the poison wears off")
	medium.poisoned = was_poisoned
	var was_mod: String = medium.secret_mod
	medium.secret_mod = "delusional"
	check(not (line in CaseMetrics.demon_evidence(w, []).reachable), "a Delusional Medium can't reach it")
	medium.secret_mod = was_mod
	witness.death_cause = "executed"
	check(not (line in CaseMetrics.demon_evidence(w, []).reachable), "nor can a Medium reach someone hanged")
	medium.role = old_role
	# The summary's lie counts (Michael, Dec 22; playtests 38229 and 84166). Logged as Social logs
	# them: one lie told to three people is one lie, heard three times. A made-up reading that was only
	# prepared and an honest false reading are on the "Every lie and false reading" page, but aren't told lies.
	var told_before: int = CaseMetrics.lies_told(w)
	var heard_before: int = CaseMetrics.exchange_stats(w).lies_heard
	w.dlog.think(demon.id, "lie", "Told the town it saw %s, though it never did." % good[0].name, {"lie": true})
	for l in good.slice(0, 3):
		w.dlog.add("npc_share", demon.id, l.id, {"kind": "sighting", "lie": true}, "a lie")
	w.dlog.add("npc_share", good[0].id, good[1].id, {"kind": "sighting", "lie": false}, "the truth")
	w.dlog.add("fake_info", demon.id, "", {"text": "made up, untold", "day": 1, "role": "seer"}, "prepares")
	w.dlog.add("info", good[0].id, "", {"text": "wrong, and honest", "day": 1, "role": "seer", "true": false}, "misled")
	check(CaseMetrics.lies_told(w) == told_before + 1, "one lie told is one lie, however many heard it")
	check(CaseMetrics.exchange_stats(w).lies_heard == heard_before + 3, "and counts once for each person who heard it")
	var page: Array = Array(preload("res://game/game_screens.gd")._lies(g).split("\n")).slice(1)
	check(page.filter(func(l): return not ("false reading:" in l or "fabricated:" in l)).size() == CaseMetrics.lies_told(w), "the total is the lies on the dev page (%d lines)" % page.size())
	check(CaseMetrics.summarize(w, {}, false).lies_told == CaseMetrics.lies_told(w), "and it's in the case summary")
	print("case metrics dead: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)
