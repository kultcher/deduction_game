## The Psychologist's pair (F25; Michael, Dec 12): "one of these two statements was a lie or a
## misreading". In each world where the Psychologist reads soundly, the pair's chance is
## 1 - tA x tB: a good speaker's statement holds but for the usual error, an evil one's only
## Tuning.Workshop.PSYCH_UNTRUSTED_TRUE of the time. So suspicion goes to whoever likelier told it,
## and a pair naming two souls known good doubts the Psychologist instead. It replaces the old hard
## rule that ruled out every sound-Psychologist world once both statements were cited.
##   godot --headless --path . --script res://tools/test_psychologist_pair.gd
## The view is made by hand: the reading's shape is the sim's (sim/roles/psychologist.gd, mode
## "pair" naming two statements and their speakers), and a real deal rarely names the two speakers
## a check needs on cue.
extends SceneTree

const Solver = preload("res://workshop/solver.gd")
const CaseEval = preload("res://workshop/case_eval.gd")
const Tuning = preload("res://sim/tuning.gd")

var checks = 0
var fails = 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
	print(("PASS " if ok else "FAIL ") + label)


func _view(cards: Array) -> Dictionary:
	var people: Array = []
	for id in ["a", "b", "c", "d", "e", "f", "g"]:
		people.append({"id": id, "name": id, "home": "square", "alive": true})
	return {"people": people, "cards": cards, "evil_count": 2, "day": 3, "alignment_epoch": "Original alignment",
		"world_options": {"roles": false, "identities": false, "modifiers": []},
		"timeline": {"events": [], "deaths": {}, "death_ticks": {}, "executions": {}}}


func _pair(speakers: Array) -> Dictionary:
	return {"id": "psy", "fact_id": "psy", "kind": "report", "source": "a", "role": "psychologist", "night": 2,
		"data": {"mode": "pair", "day_heard": 2, "statements": [
			{"source": speakers[0], "fact_id": "st_%s" % speakers[0]}, {"source": speakers[1], "fact_id": "st_%s" % speakers[1]}]},
		"observed_at": {"day": 2, "phase": "night"}}


func _evil_chance(cards: Array, target: String, knowledge: Dictionary = {}) -> Dictionary:
	var v: Dictionary = _view(cards)
	if not knowledge.is_empty():
		v["knowledge"] = knowledge
	var case_d: Dictionary = Solver.empty_case()
	case_d.cards = cards.map(func(c): return c.id)
	case_d.conclusion = {"type": "evil", "target": target, "at": "Original alignment"}
	return CaseEval.evaluate(v, case_d)


func _init() -> void:
	var pair: Dictionary = _pair(["b", "c"])
	var named: Dictionary = _evil_chance([pair], "b")
	var bystander: Dictionary = _evil_chance([pair], "d")
	print("b: %.3f -> %.3f; d: %.3f -> %.3f" % [named.prior, named.posterior, bystander.prior, bystander.posterior])
	check(named.posterior > named.prior + 0.05, "a pair naming b's statement raises the chance b is evil (%.3f -> %.3f)" % [named.prior, named.posterior])
	check(bystander.posterior < bystander.prior, "and lowers it for someone it doesn't name (%.3f -> %.3f)" % [bystander.prior, bystander.posterior])
	check(named.posterior < 0.95, "but leaves it open: either of the two may have told it, or the Psychologist be wrong (%.3f)" % named.posterior)
	# The Psychologist itself: a pair is weighed in the worlds where it reads soundly, so its
	# teller's own chance of being evil moves too, but by less than the named speakers'.
	var teller: Dictionary = _evil_chance([pair], "a")
	check(teller.posterior < named.posterior, "the Psychologist is suspected less than the speakers it names (%.3f against %.3f)" % [teller.posterior, named.posterior])
	# A listener who rejects the reading outright weighs nothing from it, and one who half doubts
	# it, half as much (Michael, Dec 4: doubt fades a whole reading; Codex on #961).
	var v_doubt: Dictionary = _view([pair])
	var cd: Dictionary = Solver.empty_case()
	cd.cards = ["psy"]
	cd.conclusion = {"type": "evil", "target": "b", "at": "Original alignment"}
	var rejected: Dictionary = CaseEval.evaluate(v_doubt, cd, {"reading_reliability": {"psy": 0.0}})
	var halved: Dictionary = CaseEval.evaluate(v_doubt, cd, {"reading_reliability": {"psy": 0.5}})
	check(absf(rejected.posterior - rejected.prior) < 0.005, "a reading the listener rejects moves no one (%.3f -> %.3f)" % [rejected.prior, rejected.posterior])
	check(halved.posterior > halved.prior + 0.01 and halved.posterior < named.posterior - 0.01, "half doubted, it moves b part way (%.3f, against %.3f in full)" % [halved.posterior, named.posterior])
	# Option (b) (Michael, Dec 12): a good speaker's gift reading can be false at the deal's
	# broken-gift chance, with a Poisoner or Delusion on the script; a sighting can't.
	var v_b: Dictionary = _view([pair])
	v_b["script_minions"] = ["poisoner"]
	v_b.world_options.modifiers = ["delusional"]
	var reading_st: Dictionary = {"source": "b", "kind": "info", "role": "seer", "day": 1}
	var sighting_st: Dictionary = {"source": "b", "kind": "sighting", "role": "", "day": 1}
	var CEC0 = preload("res://workshop/case_eval_classes.gd")
	var br: float = CEC0._psych_statement_broken(v_b, reading_st)
	check(br > 0.0 and CEC0._psych_statement_broken(v_b, sighting_st) == 0.0, "a Seer reading can be broken (%.3f); a sighting can't" % br)
	var v_none: Dictionary = _view([pair])
	v_none["script_minions"] = ["maniac"]
	check(CEC0._psych_statement_broken(v_none, reading_st) == 0.0, "with no Poisoner or Delusion on the script, a reading can't be either")
	# A broken reading can explain the pair without a lie, so a pair of two readings points at
	# its speakers less than a pair of two sightings does, there.
	var pr_read: Dictionary = pair.duplicate(true)
	for st in pr_read.data.statements:
		st["kind"] = "info"
		st["role"] = "seer"
		st["day"] = 1
	var cd_b: Dictionary = Solver.empty_case()
	cd_b.cards = ["psy"]
	cd_b.conclusion = {"type": "evil", "target": "b", "at": "Original alignment"}
	var vr: Dictionary = v_b.duplicate(true)
	vr.cards = [pr_read]
	var on_reads: Dictionary = CaseEval.evaluate(vr, cd_b)
	var on_sights: Dictionary = CaseEval.evaluate(v_b.duplicate(true), cd_b)
	check(on_reads.posterior < on_sights.posterior and on_reads.posterior > on_reads.prior, "a pair of readings still points at b, but less than a pair of sightings (%.3f against %.3f)" % [on_reads.posterior, on_sights.posterior])
	# The broken chance is in the compile key (Codex on #961): the same pair judged next under a
	# script with no Poisoner gives what a fresh judgement does, not the Poisoner-weighted result.
	var vp: Dictionary = vr.duplicate(true)
	vp.world_options.modifiers = []
	var vq: Dictionary = vp.duplicate(true)
	vq["script_minions"] = ["maniac"]
	var with_poison: Dictionary = CaseEval.evaluate(vp, cd_b)
	var after: Dictionary = CaseEval.evaluate(vq, cd_b)
	preload("res://workshop/caches.gd").clear_all()
	var fresh: Dictionary = CaseEval.evaluate(vq.duplicate(true), cd_b)
	check(absf(after.posterior - fresh.posterior) < 1e-12 and absf(with_poison.posterior - fresh.posterior) > 1e-6, "judged after a Poisoner script, a script without one gives the fresh result (%.4f, fresh %.4f, with the Poisoner %.4f)" % [after.posterior, fresh.posterior, with_poison.posterior])
	# A Medium relaying a dead Psychologist's pair (Codex on #961): where the Medium is evil, it may
	# have made the pair up, so the pair points at its speakers less than told firsthand.
	var relayed: Dictionary = pair.duplicate(true)
	relayed["relay_source"] = "e"
	relayed["relay_observed_at"] = {"day": 3, "phase": "night"}
	var cd_r: Dictionary = Solver.empty_case()
	cd_r.cards = ["psy"]
	cd_r.conclusion = {"type": "evil", "target": "b", "at": "Original alignment"}
	var on_relay: Dictionary = CaseEval.evaluate(_view([relayed]), cd_r)
	check(on_relay.posterior > on_relay.prior and on_relay.posterior < named.posterior, "relayed by a Medium who may be evil, the pair moves b less (%.3f against %.3f firsthand)" % [on_relay.posterior, named.posterior])
	# A player's answer naming the false slot weighs the reading through the answer path, so the
	# factor steps aside rather than count it twice (Quill on #961).
	var CEC = preload("res://workshop/case_eval_classes.gd")
	var v: Dictionary = _view([pair])
	check(CEC._psych_factors(v, [pair], {}, true).size() == 1, "(fixture) an unanswered pair makes one factor")
	check(CEC._psych_factors(v, [pair], {"answers": {"psy": {"false_slot": "0", "false_reason": "lying"}}}, true).is_empty(), "an answered pair makes none")
	check(CEC._psych_factors(v, [pair], {"answers": {"psy": {"false_slot": "0"}}}, true).size() == 1, "a slot picked with no reason yet keeps it (Codex on #961)")
	check(CEC._psych_factors(v, [pair], {"answers": {"psy": {"false_slot": "0", "false_reason": "misled"}}}, true).size() == 1, "so does an honest-mistake answer, which brings no factor of its own (Codex on #961)")
	print("Psychologist pair: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
