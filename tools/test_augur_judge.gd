## The judge's half of the Augur's new rulings (Michael, Dec 23; docs/roles/augur.md, Part 3): an Augur learns
## its day that night, after the Poisoner strikes.
##   - A reading of the day its reader was hanged, or turned by the curse that evening, was never learned; one the
##     Demon killed that night had learned it first.
##   - The poison that breaks it is that night's, and the omen that breaks it is from that evening's hanging.
##   - It can read an evening, weighed against where people were that evening, evening sightings included.
## The view is a real listener's, at a real meeting; the hangings, curses and sightings are laid on top.
##   godot --headless --path . --script res://tools/test_augur_judge.gd
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const Solver = preload("res://workshop/solver.gd")
const History = preload("res://workshop/live_history.gd")
const Chronology = preload("res://workshop/chronology.gd")
const Connections = preload("res://workshop/connections.gd")
const SourceDoubt = preload("res://workshop/source_doubt.gd")
const ReadingChallenges = preload("res://workshop/reading_challenges.gd")
const Validity = preload("res://workshop/live_assessment_validity.gd")
const Caches = preload("res://workshop/caches.gd")

var checks := 0
var fails := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
	print(("PASS: " if ok else "FAIL: ") + label)


func _init() -> void:
	_run()
	print("Augur, the judge's half: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)


func _run() -> void:
	var script := func():
		var sc = ScriptDef.default_script()
		sc.town = sc.town.filter(func(r): return r != "seer") + ["augur"]
		sc.forced = ["augur"]
		return sc
	# Setup only: a good Augur who read day 1 or 2, and a listener with a judged view.
	var f: Dictionary = Seeds.search(3, func(g):
		var a = g.w.living_with_role("augur")
		if a == null or a.is_evil() or a.info_log.is_empty():
			return {}
		var held: Array = g._workshop_plans.get(a.id + ":good", {}).get("prepared", {}).get("view", {}).get("cards", []).filter(func(c): return c.kind == "report" and str(c.get("role", "")) == "augur" and str(c.source) == a.id)
		return {"a": a.id, "card": held[-1]} if not held.is_empty() else {}, 7, Seeds.SEEDS_FROM, 30, script)
	check(not f.is_empty(), "a deal whose Augur has read a day")
	if f.is_empty():
		return
	var plan: Dictionary = f.g._workshop_plans[f.a + ":good"]
	var base: Dictionary = plan.prepared.view
	var card: Dictionary = f.card.duplicate(true)
	var day: int = int(card.observed_at.day)
	_timing(base, card, day, f.a)
	_doubt(plan, base, card, day, f.a)
	_evening(base, card, day, f.a)


## The view with `events` added to its public record.
func _with(base: Dictionary, events: Array) -> Dictionary:
	Caches.clear_all()
	var v: Dictionary = base.duplicate(true)
	v.timeline = History.from_events(base.timeline.events + events)
	return v


func _timing(base: Dictionary, card: Dictionary, day: int, a: String) -> void:
	check(str(card.observed_at.phase) == "evening" and History.learned_at(card) == {"day": day, "phase": "night"}, "a reading stamped that evening was learned that night")
	var seer := {"kind": "report", "role": "dowser", "observed_at": {"day": 2, "phase": "afternoon"}}
	check(History.learned_at(seer) == seer.observed_at and History.poison_night(seer, 2) == 1 and History.poison_night(card, day) == day, "that night's poison breaks it; a Dowser's by day is still the night before's")
	check(Solver.valid_table(_with(base, []), card).count(1) > 0, "a living Augur's reading may be sound")
	var at := func(phase: String) -> Dictionary: return {"day": day, "phase": phase}
	check(Solver.valid_table(_with(base, [{"kind": "execution", "subjects": [a], "at": at.call("evening"), "by": ""}]), card).count(1) == 0, "hanged that evening: never learned, so nothing real is in it")
	check(Solver.valid_table(_with(base, [{"kind": "demon_death", "subjects": [a], "at": at.call("night"), "by": ""}]), card).count(1) > 0, "killed by the Demon that night: it had learned it first")
	# The omen from a hanging that evening covers it, as LiveAssessment and WorkshopOwnership mark cards; the one before is over.
	var t: int = Chronology.tick(History.learned_at(card))
	var covers := func(d: int) -> bool: return t >= d * 4 + 3 and t < (d + 1) * 4 + 3
	check(covers.call(day) and not covers.call(day - 1), "that evening's omen covers it, the evening before's doesn't")
	var receipt := func(phase: int) -> Dictionary:
		return {"kind": "info", "source": a, "observed_at": {"day": day, "phase": "evening"}, "content": {"role": "augur", "data": {"level": "warm", "phase": phase, "loc": "tavern"}}}
	check(_reading_ok(base, receipt.call(2)) and not _reading_ok(base, receipt.call(3)), "an evening is a part of the day it can read")


func _reading_ok(base: Dictionary, receipt: Dictionary) -> bool:
	return Validity.reading_valid(receipt, base.people.map(func(p): return p.id), [])


## The honest doubt of the reading is the poison chance of its own night.
func _doubt(plan: Dictionary, base: Dictionary, card: Dictionary, day: int, a: String) -> void:
	var v: Dictionary = _with(base, [])
	var asked: Dictionary = plan.duplicate()
	asked.prepared = plan.prepared.duplicate()
	asked.prepared.view = v
	var asker: Dictionary = plan.prepared.listener
	var honest: Dictionary = SourceDoubt.derive(asked).honest
	var want: float = ReadingChallenges.poison_chance(v, asker, day)
	check(want > 0.0 and absf(float(honest.get("%s:%d" % [a, day], -1.0)) - want) < 1e-9, "its reader's own doubt is that night's poison chance (%s, wanted %.3f)" % [honest.get("%s:%d" % [a, day]), want])


func _evening(base: Dictionary, card: Dictionary, day: int, a: String) -> void:
	var v: Dictionary = _with(base, [])
	var eve: Dictionary = card.duplicate(true)
	eve.data = {"level": "hot", "phase": 2, "loc": "tavern"}
	var spec: Dictionary = Solver.augur_day_spec(v, v.cards, eve)
	check(spec.has_day_evidence, "an evening reading is weighed against where people were that evening")
	var who: String = v.people.filter(func(p): return p.id != a and p.alive)[0].id
	var seen: Dictionary = {"id": "seen_eve", "kind": "evening", "source": "player", "subject": who, "subjects": [who], "day": day, "night": day, "block": Solver.C.loc_block("tavern"), "loc": "tavern", "observed_at": {"day": day, "phase": "evening"}}
	var i: int = Solver.person_index(v, who)
	var with: Dictionary = Solver.augur_day_spec(v, v.cards + [seen], eve)
	check(float(with.pres[2 * i]) == 1.0 and float(spec.pres[2 * i]) < 1.0, "someone seen at the place that evening was there")
	var by_id: Dictionary = {eve.id: eve, seen.id: seen}
	var ids: Array = v.people.map(func(p): return str(p.id))
	var together := func() -> bool:
		return Connections.items(by_id, [eve.id, seen.id], ids, Connections.row(v)).any(func(it): return eve.id in it.ids and seen.id in it.ids)
	check(together.call(), "and the listener weighs the reading and that evening's sighting together")
	eve.data.phase = 1
	check(not together.call(), "a reading of the afternoon isn't weighed with the evening's sightings")
